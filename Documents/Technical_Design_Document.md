# Technical Design Document — champ_collector

## 1. Purpose and scope

This document describes **how champ_collector is built** — the runtime architecture, module
boundaries, data model, and the code paths that drive combat, progression, and persistence. It
is an **as-built** record: it documents the architecture that exists today so that future
architecture changes have a baseline to reason from (per the note in `CLAUDE.md`). Where the
current design has known weaknesses, those are gathered in
[Section 15: Known weaknesses and recommendations](#15-known-weaknesses-and-recommendations)
and clearly marked as forward-looking — the rest of the document states only what the code does.

This document does **not** restate game design or lore. For those, see:

- `Concept_Document.md` — game mechanics, attributes, roles, formulas, economy (the design source of truth)
- `World_Building.md` — narrative, factions, locations, lore
- `Test_Design_Document.md` — testing strategy and per-area coverage

When a mechanic's *intent* matters, this document links to `Concept_Document.md` and describes
only the *implementation* here.

Engine: **Godot 4.6** (`config/features = ["4.6", "Mobile"]`), Mobile renderer, 1280×720
base viewport, `canvas_items` stretch. Language: GDScript with full type hints.

---

## 2. High-level architecture

champ_collector is a single-process Godot game built around three pillars:

1. **Three autoload singletons** that hold all global state and constants
   ([Section 3](#3-autoloads-and-global-state)).
2. **A context-container scene-management pattern**: there is no persistent scene graph of
   gameplay screens — `Main_Instance` swaps the current scene in and out and hands each new
   scene a `ContextContainer` describing what to show ([Section 5](#5-scene-management-the-context-container-pattern)).
3. **Resource-defined content**: champions, skills, gear, loot tables, and adventure templates
   are authored as Godot `Resource` files (`.tres`) and duplicated into runtime instances
   ([Section 6](#6-data-and-resource-model)).

Subsystem map (directory → responsibility):

| Directory | Responsibility |
|---|---|
| `Scripts/` (root) | Autoloads: `main.gd`, `game_balance.gd`, `common_enums.gd`; `Main_Instance` |
| `Scripts/Worldview/` | App state, scene switching, save/load, resource and progress handlers, context objects |
| `Scripts/Character/` | Character instance/preset model, skills, leveling, attribute weights, traits |
| `Scripts/Gear/` | Equipment instance/preset model, item collection |
| `Scripts/Battle/` | Combat orchestration (`battle.gd`), the `Skills` static utility, zones, loot |
| `Scripts/Adventure_Scripts/` | Adventure generation, state, templates, biomes |
| `Scripts/UI/` | All user-interface controllers (battle UI, turn bar, hub, adventure, menus) |

Runtime ownership at a glance:

```
SceneTree
└── main (autoload, main.gd)
    └── Main_Instance (main_instance.gd) ── owns ──┐
        ├── CharacterCollection                    │
        ├── ItemCollection                         │ all added as children,
        ├── ResourceHandler                        │ several joined to the
        ├── ProgressHandler                        │ "saveable" group
        ├── ShopHandler                            │
        ├── TallyBoardHandler                      │
        ├── QuestBoardHandler                      │
        ├── SaveManager                            │
        ├── AdventureStateHandler                  │
        ├── LoadingScreen, ActPackLoader (5.1)     │
        └── _current_scene (the active gameplay screen) ─┘
```

Two other autoloads, `Game_Balance` and `Types`, are stateless: they hold only constants and
enums and are referenced globally.

---

## 3. Autoloads and global state

Declared in `project.godot`:

```
[autoload]
Audio_Handler         = "*res://Scripts/Audio/audio_handler.gd"
main                  = "*res://Scripts/main.gd"
Game_Balance          = "*res://Scripts/game_balance.gd"
Types                 = "*res://Scripts/common_enums.gd"
Game_Settings         = "*res://Scripts/settings.gd"
Notification_Handler  = "*res://Scripts/UI/notification_handler.gd"
Frames_Per_Second_Overlay = "*res://Scenes/ui/General_UI/Frames_Per_Second_Overlay.tscn"
```

### 3.1. `main` → `Main_Instance`

`Scripts/main.gd` is a thin autoload. On `_ready()` it creates a `Main_Instance`, calls
`Init()`, and adds it as a child. Any code reaches global state through:

```gdscript
main.GetInstance()._item_collection   # etc.
```

`Scripts/main_instance.gd` (`class_name Main_Instance`) is the heart of the application. `Init()`:

- Constructs and adds the long-lived state nodes: `CharacterCollection`, `ItemCollection`,
  `ResourceHandler`, `ProgressHandler`, `ShopHandler`, `TallyBoardHandler`, `QuestBoardHandler`,
  `SaveManager`, `AdventureStateHandler`.
- Adds `AdventureStateHandler` to the `SaveManager.GROUP_SAVEABLE` group.
- Calls `StartNewGame()`, which resets every saveable node and grants the active `ContentPool`'s
  starting roster, reagents and resources.
- Runs the boot asset load point ([5.1](#51-asset-load-points)).
- Builds the initial `ContextContainer` and calls `change_scene()` to load the first scene.

`Main_Instance` also owns scene switching — see [Section 5](#5-scene-management-the-context-container-pattern).
The menus enter a loaded or new game through `EnterGame()`: the tutorial adventure while the
tutorial stage is `ADVENTURE`, otherwise the hub (see [11.1](#111-tutorial)).

Note: `Scripts/main.gd` also contains editor-only debug input in `_process` (gated on
`OS.has_feature("editor")`): `KEY_0` prints the scene tree, `KEY_8` grants a legendary item.

### 3.2. `Game_Balance` (`class_name GameBalance`)

`Scripts/game_balance.gd` is a constants bag. It defines tuning values referenced throughout the
code, including:

- Combat: `TURN_DURATION_SECONDS = 2.5`, `NUMBER_OF_TURN_BAR_ZONES = 5`,
  `MAX_STATUS_EFFECTS = 8`, `MINIMUM_DMG_PERCENT = 0.1`, `DEFENCE_SCALE_CONSTANT = 100.0`,
  `MINIMUM_CRIT_DAMAGE = 125.0`, `ATTRIBUTE_HEALTH_MULTIPLIER = 4`.
- Progression: the experience-curve constants (`EXPERIENCE_FACTOR`, `EXPERIENCE_EXPONENT`,
  `EXPERIENCE_CONSTANT_1..3`), `LEVEL_UP_POINTS_TO_DISTRIBUTE = 20`.
- Collections, items, adventure Rest Stop, Prepare and Bait values, and the `ITEM_TYPE_ATTRIBUTES` map describing
  which attributes each gear slot can roll.

It is referenced both as the autoload `Game_Balance.X` and, in a few files, by the class name
`GameBalance.X`. Both resolve to the same constants (see
[Section 15](#15-known-weaknesses-and-recommendations)).

### 3.3. `Types` (`common_enums.gd`)

`Scripts/common_enums.gd` is the single source for all shared enums: `Rarity`, `Faction`,
`Role`, `Slot`, `Skill_Target`, `Attribute`, `Buff_Type`, `Debuff_Type`,
`Combat_Event`. Every system references attributes and targeting through `Types.Attribute.*`,
`Types.Skill_Target.*`, and so on, which keeps enum values consistent across data files and code.

### 3.4. `Game_Settings` (`class_name Settings`)

`Scripts/settings.gd` owns user preferences (audio volumes, screen shake, targeting help, skip skill effects (7.9), fullscreen, frames-per-second overlay, V-Sync, frame rate limit, locale),
persisted to `user://settings.cfg` via `ConfigFile`. This is deliberately separate from
`SaveManager`'s per-profile `user://profile_<slot>.save` files: settings apply regardless of
which save slot is active. On `_ready()` it loads the config and applies every value to the
engine (`AudioServer` bus volumes for the `Master`/`Music`/`Sound Effects` buses, window mode and V-Sync via
`DisplayServer`, frame rate limit via `Engine.max_fps`, locale via `TranslationServer`). Each setter applies its side effect immediately
and re-saves, so the settings menu (`Scenes/ui/Settings_Menu.tscn`,
`Scripts/UI/settings_menu.gd`) is a thin view over this autoload. The menu itself is an overlay
`Control` instantiated by `MainMenu` and toggled with `show()`/`hide()`, following the same
pattern as `HollowLedgerWindow`.

The `Frames_Per_Second_Overlay` autoload (`Scripts/UI/frames_per_second_overlay.gd`) is a
`CanvasLayer` label in the top-left corner, shown and processed only while
`frames_per_second_overlay_enabled` is on; it follows `Settings.frames_per_second_overlay_changed`.

The autoload key (`Game_Settings`) intentionally differs from the class name (`Settings`) —
matching `Game_Balance`/`GameBalance` — because an autoload's registered name shadows a
same-named `class_name` in the global scope, which would otherwise make `Settings.new()`
resolve to the singleton instance instead of the class.

### 3.5. `Notification_Handler` (`class_name NotificationHandler`)

`Scripts/UI/notification_handler.gd` is a `CanvasLayer` that shows a small text box
centred on screen, on request, from any system: `Notification_Handler.Notify("Game saved")`
(optionally with a `Types.Notification_Kind` — `Info` or `Failure` — to tint the text).
It owns a queue: only one `NotificationBox` (`Scripts/UI/notification_box.gd`,
`Scenes/ui/General_UI/Notification_Box.tscn`) is shown at a time, capped at
`MAX_QUEUE_LENGTH` pending entries. Each box fades in, holds, then rises while fading out
and frees itself, emitting `finished` so the handler can promote the next queued entry.
Centring uses `get_viewport().get_visible_rect().size`, the `CanvasLayer` equivalent of
the `get_viewport_rect().size` convention documented in
[Section 4.1](#41-ui-positioning-and-viewport-space).

### 3.6. `Audio_Handler` (`class_name AudioHandler`)

`Scripts/Audio/audio_handler.gd` plays every sound. It is registered before `main`, whose
first scene change already starts music. All sound is non-positional stereo.

- **Cues.** Code plays a `SoundCue` resource (`stream`, `bus`, `volume_db`,
  `maximum_simultaneous`, `minimum_interval`), never a raw `AudioStream`. Owners hold typed
  `@export var x: SoundCue` fields; cue resources live in `Data/Sound_Cues/`. A `null` cue or
  stream is a silent no-op. Variants and pitch or volume spread come from an
  `AudioStreamRandomizer` stream, not from code.
- **Pool.** `_ready` creates a fixed pool of `AudioStreamPlayer`s, never freed or grown.
  `Play(cue, pitch_scale)` is one-shot; `PlayLoop(cue)` returns a handle (`-1` if refused) for
  `StopLoop(handle, fade_seconds)`, and a stale handle is a no-op. `SoundPlaybackRules` decides
  each request: a cue over its simultaneous limit or inside its interval is dropped; a player is
  chosen idle-first, else the oldest non-looping one is stolen. Players belong to the autoload, so
  a sound survives the scene change it triggers.
- **Music.** Two players on the `Music` bus crossfade. `PlayMusic(track, fade_seconds)` is a
  no-op for the track already playing, and `null` fades to silence. After each scene's `Init`,
  `Main_Instance._deferred_change_scene` plays the track at `MusicTrackPathFor(context, act)`
  from `AssetCache`: the context's `_adventure_state.adventure.music_track_path`, else none for
  the main menu and save/load screens, else the current act's `ActData.music_track_path`. One
  area has one track, and every track is imported with `loop=true`. Audio files live in
  `Assets/Audio/Music/<Region>/` (undecided tracks in `Music/Unassigned/`, left out of every
  export) and
  `Assets/Audio/Sound_Effects/<UI|Battle>/`.
- **Buttons.** Button sounds are opt-in: a scene's one `UISounds` node
  (`Scripts/Audio/ui_sounds.gd`) lists its sounding buttons as
  `buttons: Dictionary[NodePath, ButtonSoundProfile]`, and an entry without a profile uses
  `Data/Sound_Cues/Sound_Cue_Profiles/button_standard.tres`. A listed button plays its profile's `hover_cue` on
  `mouse_entered`, and on `focus_entered` unless the mouse is over it (a click focuses the
  button it hovers); it plays `press_cue` on `pressed`, and nothing while disabled.

---

## 4. Scene and node architecture

The main scene (`run/main_scene`) is `Scenes/main.tscn` — a near-empty `Node`. Gameplay screens
are not embedded in it; they are instantiated on demand by `Main_Instance._deferred_change_scene()`.

Representative scenes:

| Scene | Root | Purpose |
|---|---|---|
| `Scenes/ui/Battle_UI/battle.tscn` | `Node2D` (`battle.gd`) | 3-versus-3 combat arena |
| `Scenes/ui/Battle_UI/battle_ui.tscn` | `Control` (`battle_ui.gd`) | In-combat UI overlay, instanced under `battle.tscn`'s `CanvasLayer` |
| `Scenes/Battle_Stages/*.tscn` | `Node2D` (`battle_stage.gd`) | One hand-authored battle stage, instanced under `battle.tscn`'s `Stage_Anchor` |
| `Scenes/Adventure_Scenes/Adventure.tscn` | `Control` (`adventure_ui.gd`) | Adventure run / node graph |
| `Scenes/Hubs/Reclaimed_City_Scene/Reclaimed_City.tscn` | `Control` (`hub_menu.gd`) | Home base / resources; the Act 2–4 hubs (`Clockwork_Spire`, `Pirate_Coves`, `Iron_Ledger`) share its script and navigation |
| `Scenes/Hubs/Region_Map/<Act>_Region_Map.tscn` | `Control` (`region_map_menu.gd`) | An act's navigation: its hub, Quests, Adventure, and the Caravan to the Overworld |
| `Scenes/Hubs/Quest_Board/Quest_Board.tscn` | `Control` (`quest_board_menu.gd`) | The current act's quest board: eight preallocated `Quest_Note.tscn` notes placed by the static `QuestBoardLayout`, and a `Quest_Detail_Panel.tscn` to accept or withdraw |
| `Scenes/Hubs/Overworld/Overworld.tscn` | `Control` (`overworld_menu.gd`) | Sets the current act and enters its hub |
| `Scenes/ui/MainMenu.tscn` | `Control` | Top-level navigation |
| `Scenes/Characters/Character.tscn` | `Node2D` (`character.gd`) | Character logic node |
| `Scenes/Characters/Character_Battle_Repr.tscn` | `Node2D` | Visual battle representation |
| `Scenes/Hubs/Adventurers_Guild/Recruitment.tscn` | `Control` (`recruitment_menu.gd`) | Selects and spends a Favor. One `Casket_Favor.tscn` per `FortuneFavorTier`; `RecruitmentYard` fills its `Yard_Champion.tscn` places with random champions of the selected tier. Rewards resolve once `CasketFavor.Burn()` finishes |
| `Scenes/Hubs/Adventurers_Guild/Fortunes_Favor_Reveal.tscn` | `Control` (`fortunes_favor_reveal.gd`) | Presents a spent Favor's rewards after `RecruitmentManager.ResolveUse()`; instanced in `Recruitment.tscn`. Nine `Fortunes_Favor_Panel.tscn` shards clip their reward image to a `Polygon2D`; panel assignment and geometry live in the static `FortunesFavorRevealLayout`. Reward art and particle scenes come from `FortuneFavorTier` |

`battle.tscn` holds one `Camera2D` (world space: the stage, character representations,
the turn indicator) and one `CanvasLayer` holding `battle_ui.tscn` (screen space, so camera
shake never moves the UI). `Battle.WorldToUI()` converts a world position through
`get_viewport().get_canvas_transform()` for the one place they meet: combat text spawn
points (`Battle.CombatTextPosition()`).

**The stage seam.** A battle's visual environment is a separate scene rooted in
`BattleStage`, laying out the four visual bands of `Art_Style_Guide.md` 10.3 as authored
nodes. `Battle.BuildStage()` instances the one at `Context_Battle._stage_scene_path` under
`Stage_Anchor`, falling back to `battle_stage_default.tscn`; `AdventureGenerator` stamps a
stage picked from `BiomeData.stage_scene_paths` onto each generated encounter. The characters
live in `battle.tscn` rather than in the stage, so the stage's foreground band carries
`z_index = 10` to draw over their sprite, and `Weather_Anchor` — where the context's
`_environment_effect_paths` play — sits above that again at `15`. A character's life bars,
barrier bar, and status/trait icons carry `z_index = 16`, clearing both bands so they
always read as UI.

The one thing the stage decides at runtime is floor clutter: `BattleStage.GenerateClutter`
passes the characters' foot positions to `StageClutterView`, which draws what
`StageClutterGenerator` scatters from the stage's authored rules, seeded from
`Battle.BattleSeed()` so a re-entered fight scatters identically. The generator is pure and
node-free, like `AdventureBackgroundGenerator`, and shares its `DecorPlacement` result type.

A key split: **`Character` (logic) is separate from `CharacterRepresentation` (visuals).** The
`battle.gd` orchestrator holds `_characters: Dictionary[int, Character]` for game state and an
exported `_character_repr: Array[CharacterRepresentation]` for the on-screen sprites, life bars,
and status-effect icons. Combat logic mutates the former and pushes results into the latter.

By convention, combat uses integer slot IDs: player characters count up from `0` and enemies
from `ENEMY_ID_OFFSET` (`3`, fixed so enemy slots always index the same `_character_repr`
entries even when a wave fields fewer than three enemies). Team membership is owned by a
single abstraction built in `Battle.Init` from the actual roster sizes:
`CombatSides` (`Scripts/Battle/combat_sides.gd`) holds a player and an enemy
`CombatTeam` (`Scripts/Battle/combat_team.gd`) and answers every ally/enemy question
(`SideOf`, `AlliesOf`/`EnemiesOf`, `AreAllies`/`AreEnemies`); `CombatTeam` owns membership,
alive-filtering (`AliveMembers`), and random selection (`RandomAliveMember`, `-1` when no
member lives). Targeting, zone checks, and battle-over scanning all go through it — no code
outside `Battle.Init` assumes a fixed 3-versus-3 layout.

**Dismissing windows.** A window's cancel or close button carries the shared
`Data/Cancel_Shortcut.tres` (`ui_cancel`, Escape by default), so Escape dismisses the window
as the button does.

### 4.1. UI positioning and viewport space

The project uses `window/stretch/mode="canvas_items"` with a fixed 1280×720 base viewport
(see section 1). Control nodes lay out in that logical 1280×720 canvas space, not in physical
OS-window pixels.

UI positioning must use the logical canvas space. Use `get_viewport_rect().size` (logical
1280×720 base viewport) for layout/centering math — never `get_window().size`, which returns
physical OS-window pixels and breaks on Android, where physical size differs from the base
viewport. On PC the window is usually near 1280×720 so the bug is hidden; on Android it is not.
`test_ui_viewport_sizing.gd` guards against the wrong pattern reappearing.

---

### 4.2. Localization

Player-facing text is English source text, translated through gettext at display. Data
resources, the battle core, identity keys and save files hold English. Translations
follow `Documents/Localization_Glossary.md`; `Documents/Localization_Workflow.md` lists the steps
for new text and new languages.

- Labels, buttons and rich text labels translate any whole string assigned to them. Code calls
  `tr()` (`Types.tr()` in static functions, which template generation finds) only where it transforms text
  before it reaches a node: keyword colouring in `tooltip.gd` and `ButtonWithOptions`, and
  `StatusEffectData.FormatDescription`.
- A sentence with variable parts is one template with `{name}` placeholders, translated and then
  filled with `String.format`; counts use `tr_n()`. Data text placed in a template is translated
  first.
- Enum values reach the screen through display-name helpers: `Types.RarityName`,
  `AttributeName`, `SlotName`, `BuffName` and `DebuffName` (from `StatusEffectData.display_name`),
  `FortuneFavorTier.TierName`, `WeftAndWarpTrait.ThreadName` and `DropPreview.TypeLabel`.
- A trait's `_body` holds its English template and `_body_values` the numbers; views read
  `Body()`, which writes float values through `Types.DecimalText`. That helper takes the decimal
  separator from the translation of `"."` in the context `decimal separator`.
- Keywords are marked in source text as `[keyword]Attack[/keyword]`; a translation names the
  keyword and wraps its own form (`[keyword=Attack]Angriffs[/keyword]`). After translation,
  `KeyWordColors.Resolve` turns the markup into colour, and `Strip` removes it for plain labels.
- The template `Data/Localization/messages.pot` comes from the editor's template generation.
  `Tools/refresh_translation_sources.gd` lists its sources, leaving out debug, test, tool and
  addon folders. The `translation_extraction` plugin adds the player-facing resource fields
  (`TranslatableText.RESOURCE_FIELDS`) and, through the marker
  `Data/Localization/trait_text_source.tres`, the trait `_title` names and `_body` templates, and the combat texts
  passed to `EmitTraitText` in trait and battle scripts, and the `tab_N/title` values of scenes.
  Other script text is passed to `tr()` as a
  literal, never through a constant, so template generation finds it.
- Each language is one `.po` file beside the template, registered by the same refresh script.
  `Tools/update_translations.gd`, run headless after the template is regenerated, merges the
  template into every `.po` file through `TranslationCatalog`, creating missing ones from its
  `PLURAL_RULES`. Untranslated text shows in English. The language dropdown names each
  language in itself and is not translated.
- The game font `Default_Font.tres` (IM Fell) falls back to Old Standard TT (Cyrillic), Noto Serif
  SC (Chinese) and Noto Serif KR (Korean), in that order, for any character the main font lacks.
  Exports carry the text server data that breaks Chinese lines without spaces.
- Labels that only show numbers set `auto_translate_mode` to disabled. A label short of room
  shortens its text with an ellipsis, its tooltip holding the full text, rather than widening its
  panel.

## 5. Scene management: the context-container pattern

There is no scene-stack or router object; scene transitions are a single mechanism on
`Main_Instance`.

`ContextContainer` (`Scripts/Worldview/context_container.gd`) is a plain `Node` envelope:

```gdscript
class_name ContextContainer extends Node
var _scene: String                              # UID of the scene to load
var _static_context: Static_Context             # typed payload (e.g. Context_Battle)
var _player_battle_characters: Array[Character] # roster passed into combat
var _arguments: Dictionary                      # free-form key/value (difficulty, results…)
var _previous_scene: String
var _adventure_state: AdventureState
```

Transition flow (`Main_Instance.change_scene` → `_deferred_change_scene`):

1. If the current scene is a real gameplay screen (not `"Main"`/`"RunFromEditor"`), remove it and
   `call_deferred("free")` it.
2. Wait for the scene's required assets ([5.1](#51-asset-load-points)), then load and
   `instantiate()` the new scene.
3. Add it as a child of `Main_Instance` and store it as `_current_scene`.
4. Call **`_current_scene.Init(p_context)`** — every gameplay scene exposes an `Init()` that reads
   what it needs out of the context.

`Static_Context` (`Scripts/Worldview/static_context.gd`) is the base for typed scene payloads;
`Context_Battle` (`Scripts/Worldview/Context_Battle.gd`) extends it with battle-specific data
(stage scene, lighting, enemy waves, environment effects, loot table, and a boss's hint text, which
nothing reads), plus
guest champions, a scripted opening and an info box text (see 7.3). Combat reads this in
`Battle.Init()` via `p_context._static_context as Context_Battle`.

This is a **one-way initialization** contract: the scene receives a context once at load and does
not hold a live reference back to global state except through `main.GetInstance()`. Results that
must survive the transition (battle outcome, damage dealt, chosen difficulty) are written back
into `_arguments` on the same context, which is then re-used for the next `change_scene` call. The
post-battle screen reads `_arguments` for damage dealt, battle time, each champion's
`ExperienceGain` and the `BattlePicture`, and reads the battle's `LootTable`
(via `_static_context`) to render a `RewardSummaryUI` of what was granted.

### 5.1. Asset load points

Logic resources (acts, adventures, biomes, battle variants) reference scenes, textures and music
as `@export_file` paths, so loading content data loads no presentation assets. Presentation
resources reference each other directly.

`AssetCache` (`Scripts/Worldview/asset_cache.gd`) keeps those assets keyed by `res://` path, so
a `uid://` and a `res://` reference share one entry: `RequestBundle` starts threaded loads,
`IsBundleReady` and `BundleProgress` report on them, `Get` returns an asset, `ReleaseBundle`
drops it. `Get` on an asset no load point requested loads it anyway, and debug builds report it.

`AssetLoadPoints` (`asset_load_points.gd`) requests bundles at the load points and releases
everything one act requested when the act changes:

| Load point | Requests |
|---|---|
| Boot (`Main_Instance.Init`) | The Continue slot's act bundle (`SaveManager.GetSlotActPath`), behind the main menu |
| `EnterGame()` | The loaded or new game's act bundle |
| `EnterAct()` (Overworld) | The picked act's bundle |
| Hub entry | Every adventure bundle of the act, in the background |

An act bundle (`ActData.CollectBundlePaths`) is the act's music, hub and Region Map scenes and
its adventures' selection textures. An adventure bundle (`AdventureData.CollectBundlePaths`) is
the adventure's music, its biome's visual data and stages, and its battle variants' stages and
effects (`Context_Battle.CollectBundlePaths`). `change_scene` waits on
`AssetLoadPoints.RequiredPaths`: nothing for the silent menus, the act bundle elsewhere, plus the
context's adventure and battle bundles. While any is loading, the placeholder `LoadingScreen`
shows progress. An act change that skipped a load point is reported, then prepared. The Web
build has no thread support, so its background loads run on the main thread.
Three other places load at run time: logic data looked up by path (save loading, presets),
trait and graft icons when a trait is built, and images a preset names, which load on first
display through `TextureCache`. `test_load_call_guard.gd` lists every runtime `load` call in
`Scripts/` per file; a new or removed call fails until the list changes.

**Act packs (web).** An act's `pack_folders` hold its presentation assets only: logic data
stays in the base pack, since save loading reads it before any pack mounts. On the web they
ship as `act_<name>_<version>.pck` beside `index.pck`: the Web preset's `exclude_filter` leaves
them out of the base pack, and `Tools/build_act_packs.gd` packs them, unencrypted like the base
pack under the official template, with a `uid://` to path list. `Tools/export_web.sh <folder>`
exports both. When an act is prepared, `ActPackLoader` downloads its missing pack from the page's
folder, writes it to `user://act_packs/`, mounts it and registers its UIDs; until then
`AssetLoadPoints` holds the act's requests and the loading screen shows the download. Failed
downloads retry with a notification, and other versions' packs are deleted at start.
`test_act_pack_boundary.gd` checks the exclude filter and that nothing outside a pack loads its
files through `ext_resource` or `preload`.

---

## 6. Data and resource model

Content is authored as Godot `Resource` files under `Data/` and turned into runtime instances at
load time. There is a consistent **preset (template) vs instance (runtime)** split.

### 6.1. Resource templates

| Class | File | Role |
|---|---|---|
| `CharacterPreset` | `Scripts/Character/character_preset.gd` | Champion archetype: base stats, skills, available attribute-weight presets, trait, `_preset_path`, `_thematic_hint` (vague pre-battle tooltip text for enemy variants), `_headshot_region` (normalized crop drawn by `TextureCache.GetHeadshot` where slots want a face rather than the full figure), `_phase_two_skills`/`_phase_two_trait`/`_phase_two_text` (a boss's phase 2 kit, see 7.3), `_hurt_cue`/`_death_cue`/`_vocal_pitch` (non-verbal cues, null is silent, see 9.3) |
| `Skill` | `Scripts/Character/skill_data.gd` | Skill definition: name/description/icon, default target, type, cooldown, an ordered `effects` array, and an optional `presentation` |
| `SkillEffect` | `Scripts/Battle/Skill_Effects/skill_effect.gd` | Base class for one self-resolving skill effect (see [Section 7.4](#74-skill-resolution-battleresolverresolveskill)); `impact_index` picks the effect scene marker that releases its results (7.9) |
| `SkillPresentation` | `Scripts/Battle/skill_presentation.gd` | A skill's effect: archetype scene, `EffectVariant`, spawn mode, stagger (7.9) |
| `EffectVariant` | `Scripts/Battle/effect_variant.gd` | A skill's look on a shared archetype: textures, tint, scale, cast and impact cues |
| `PresentationArchetypes` | `Scripts/Battle/presentation_archetypes.gd` | The default archetype per category plus the generic echo pulse, read by `PresentationDefaults` (`Data/Presentation/Presentation_Archetypes.tres`) |
| `ResultReactions` / `ResultReaction` | `Scripts/Battle/result_reactions.gd`, `result_reaction.gd` | The shared reaction to a hit, heal, death or buff/debuff landing: flash color, archetype, variant, cue (`Data/Presentation/Result_Reactions.tres`, see 9.3) |
| `AttributeWeightPreset` | `Scripts/Character/attribute_weight_preset.gd` | Per-attribute weight distribution used at level-up |
| `EquipmentPreset` | `Scripts/Gear/equipment_preset.gd` | Gear template: slot, rarity, attribute composition, `_sub_type` (null on a Relic) |
| `ItemSubType` | `Scripts/Gear/item_sub_type.gd` | A standard item's kind within its slot: name, slot and `ItemImplicit` (`Data/Item_Sub_Types/`) |
| `ItemImplicit` / `AttributeImplicit` | `Scripts/Gear/item_implicit.gd`, `attribute_implicit.gd` | An implicit's attribute bonus and text at a rarity; each kind is a subclass. `AttributeImplicit` is `_base_value` × `GameBalance.ITEM_IMPLICIT_RARITY_MULTIPLIER` on one attribute |
| `LootTable` | `Scripts/Battle/loot_table.gd` | Encounter rewards: primary (guaranteed) and secondary (weighted) loot, a budget-free `_equipment_chance`, and the `_gear_pool` a gear drop picks from |
| `ActData` | `Scripts/Adventure_Scripts/act_data.gd` | An act's two selectable `AdventureData`, its `gear_pool` (the hub shop's standard stock), music, and its hub and Region Map scenes, all by path, plus its `pack_folders` (5.1). `ProgressHandler` holds and saves the current act (Reclaimed City when unset or unreadable); `Main_Instance.EnterHub()` / `EnterRegionMap()` follow it |
| `AdventureData` | `Scripts/Adventure_Scripts/adventure_data.gd` | One selectable adventure: selection name and texture, `AdventureLayout`, `BiomeData`, weighted `battle_variants` and `mini_boss_battle_variants`, `boss_battle_variants` (`Context_Battle` resources), reward tables, a `gear_pool` (a subset of its Act's), an `AdventureBuffPool` (the buffs its Rest Stops and Gamble wins roll from; none falls back to every buff); its `resource_path` keys difficulty progress and the saved run |
| `AdventureLayout` | `Scripts/Adventure_Scripts/adventure_layout.gd` | Depth range and node-type frequencies |
| `BiomeData` | `Scripts/Adventure_Scripts/biome_data.gd` | An adventure's look: paths to its `BiomeVisualData` and the battle stages its encounters draw from |
| `StageClutterEntry` | `Scripts/Battle/Visuals/stage_clutter_entry.gd` | One floor-clutter scatter rule, authored on a stage's `StageClutterView` |
| `CharacterTrait` | `Scripts/Character/character_traits/character_trait.gd` | Base class for character special abilities (see [Section 9](#9-trait-hook-system)) |
| `StatusEffectData` | `Scripts/Battle/status_effect_data.gd` | Buff/debuff definition: magnitude, magnitude kind, default duration, overwrite/stack rules, self-tick behavior, icon, its own effect (archetype, variant) and `effect_moment` (7.9) |
| `ReagentData` | `Scripts/Battle/reagent_data.gd` | Reagent definition (one rarity tier per resource): effect kind, target kind, rarity, binary flag, magnitude(s), icon |
| `ReagentCollection` | `Scripts/Gear/reagent_collection.gd` | Persistent player-owned reagent counts, keyed by `ReagentRegistry` identifier string |
| `ContentPool` | `Scripts/Battle/content_pool.gd` | One game mode's content, as a resource under `Data/Game_Modes/`: its `mode_name`, whether it `is_default_mode`, the reagent families and Relic keys random draws (loot, shop) may produce, the champions `FortuneFavorTier.RecruitableChampions()` may offer, the starting roster, reagent count, silver, supplies and Fortune's Favor, the buffs and debuffs the Hollow Ledger glossary lists, and the tutorial's adventure, Bone Favor grant and recruits. The full game is one of these, not the absence of one. Key lookups, save loading and debug tools always read the full registries |
| `GameModeRegistry` | `Scripts/Battle/game_mode_registry.gd` | Selects the mode this run obeys. `ResolveModeName()` takes the first of two sources that names one: the `CHAMP_COLLECTOR_BUILD_MODE` environment variable, then the `champ_collector/build/content_pool_mode` project setting (Project Settings -> Champ Collector -> Build, the editor play-run switch, and what an exported build carries). Both unset runs the default mode, and an unrecognized name warns and does the same. Selection reads only these two, never `OS.has_feature()`, so a mode is never chosen by anything the project does not state as text. `Active()` returns that mode's pool and never returns null, with a test pin (`PinForTest`) overriding everything. `POOLS` preloads every mode, so adding one is its resource plus a line there. `MainInstance` prints the resolved mode at boot |

`Skill` holds only what the UI and turn machinery read directly — everything a skill *does* is an
ordered array of self-resolving `SkillEffect` resources instead of an optional flat field per
mechanic. A new skill mechanic adds a `SkillEffect` subclass under `Scripts/Battle/Skill_Effects/`;
it never adds a flat `Skill` field plus a branch in `ResolveSkill`:

```gdscript
class_name Skill extends Resource
@export var name: String = "New Skill"
@export var description: String = ""
@export var icon_path: String = ""
@export var target: Types.Skill_Target      # default target group for the effects
# cooldown is the amount of turns until the skill can be used again.
@export var cooldown: int = 0
## Ordered, self-resolving effects.
@export var effects: Array[SkillEffect]
var cooldown_left: int = 0
```

`SkillEffect` (`Scripts/Battle/Skill_Effects/skill_effect.gd`) is the base class every effect
subclass extends. `ResolveSkill` (see [Section 7.4](#74-skill-resolution-battleresolverresolveskill))
knows nothing about effect kinds — it walks `Skill.effects` in authored order and calls
`Resolve(context)` on each one whose condition is met. Every subclass inherits five fields from
the base class:

```gdscript
class_name SkillEffect extends Resource
## Skill_Default means "use the skill's own target".
@export var target: Types.Skill_Target = Types.Skill_Target.Skill_Default
@export var condition: Types.Skill_Condition = Types.Skill_Condition.None
@export var condition_test: Types.Condition_Test = Types.Condition_Test.At_Least
@export var condition_threshold: float = 0.0
@export var chance: float = 1.0
```

`target` defaults to `Skill_Default`, meaning "resolve against the same targets the skill itself
was cast at"; any other value resolves that one effect's target group independently (e.g. a
self-buff on an otherwise offensive skill). `condition`/`condition_test`/`condition_threshold`
gate the whole effect on a trait's `GetConditionCount` reading for the primary target — see
[Section 9](#9-trait-hook-system). `chance` (default `1.0`) gates the effect on an independent roll,
checked in `SkillCastContext.ConditionMet` before the condition check — one roll per `Resolve` call,
covering the whole target group (e.g. Arc Lash's 25% chance to apply Warped).

The effect subclasses, all under `Scripts/Battle/Skill_Effects/`:

| Effect | Fields | Resolves |
|---|---|---|
| `DamageEffect` | `damage_scaling`, `defence_ignore_factor`, `defence_ignore_multiple`, `bonus_per: Dictionary[Types.Trait_Count_Source, float]`, `bonus_per_debuff_on_target: Dictionary[Types.Debuff_Type, float]`, `allow_critical` | Damage to the target group, scaled and bonused — see the damage-bonus discussion in [Section 7.4](#74-skill-resolution-battleresolverresolveskill). `bonus_per_debuff_on_target` contributes one independent combined-modifier bucket per debuff type currently on each individual target (e.g. Cataclysm's +30% against Warped), so a further matching debuff multiplies — see [Section 7.4](#74-skill-resolution-battleresolverresolveskill). Keyed by debuff type rather than `Trait_Count_Source` because the source is which debuff is present, not a count |
| `HealthChangeEffect` | `fraction`, `scaling: Dictionary[Types.Attribute, float]` | A signed max-Health-fraction transfer: negative is a cost (writes `context.health_paid` when the target is the caster), non-negative plus attribute scaling is a heal |
| `ApplyBuffEffect` | `buff_type`, `duration` | Applies one buff type, with its own duration, to the target group (a second buff on the same skill with a different duration is just a second `ApplyBuffEffect`) |
| `ApplyDebuffEffect` | `debuff_type`, `duration` | Applies one debuff type; consults `CharacterTrait.GetAppliedStatusValue` for a value override before casting |
| `BarrierEffect` | `source` (`Health_Paid` or `Target_Max_Health`), `fraction`, `duration` | Grants a Barrier sized as a fraction of `context.health_paid` or the recipient's own max Health; skips entirely on a non-positive value |
| `StealBuffEffect` | `count`, `to`, `duration_override` | Steals `count` buffs from the target group and re-applies them to one recipient rolled once from the `to` group; a target the same cast killed still yields the buffs it held |
| `ConsumeBuffsEffect` | `count` (`-1` = all) | Consumes buffs from the target group, adding the removed count to `context.buffs_consumed` |
| `ReduceBuffDurationsEffect` | `amount` | Shaves `amount` turns off every buff already on the target group |
| `AllyBasicsEffect` | *(none)* | Every living ally of the caster not under crowd control resolves their basic against the target through `StatusEffectResolver.ResolveFreeBasic` (Bar Fight) |
| `RemoveRandomDebuffEffect` | *(none)* | Removes one random active debuff from each target (Liquid Courage) |
| `TurnBarEffect` | `fraction` | Bumps the target group's turn bar by the skill's own contribution, independent of any trait turn-bar bump |
| `AlternatingEffect` | `effects: Array[SkillEffect]` | Cycles through `effects` by this cast's use count, so a skill can behave differently on alternating (or any N-way rotating) casts |
| `ZoneEffect` | `charges`, `section` (`Player_Chosen`/`Left_Most_Empty`/`Random_Empty`/`Most_Allies`), `on_trigger: Array[SkillEffect]`, `visual_scene: PackedScene` | Resolves a turn-bar section (see [Section 7.5](#75-zones)) and calls `ZoneResolver.PlaceZone` with itself; an ordinary effect in the effect loop like any other, so a skill can place a zone alongside a direct effect (e.g. Inscribe's damage-plus-glyph) |
| `BarrierZoneEffect` | *(none)* | The Architect's charge-scaled turn-bar Barrier (`Skills.ApplyBarrierZone`), kept as its own effect rather than a generic `BarrierEffect` zone case so the Calibration trait's charge-investment bonus and `Zone_Used` hook stay intact |
| `SeaLegsZoneEffect` | `per_stack_rate: float` | The Gilded Deck's own payload: grants the boarding character one Sea Legs stack sized on *their own* highest base primary attribute (Health excluded, `FieldOfStudyTrait.PRIMARY_ATTRIBUTES`' own list and tie order), via `StatusEffectResolver.ApplyStackingBuff`. Constructed by `tidal_corsair_trait.gd` with the rarity's own rate, not authored on a `.tres` |
| `ClearZoneEffect` | `damage_scaling_per_charge: Dictionary[Types.Attribute, float]`, `cooldown_reduction` | Removes one zone from the turn bar (Refutation): a player-chosen or random occupied section; damages the placing enemy scaled by remaining charges, or reduces the placing ally's zone skill's cooldown |

There are 81 `.tres` files under `Data/Character_Skill_Variants/` (skill variants, mostly split
into Attack/Support/Zone subfolders), plus player and enemy character variants, attribute weights, item
presets, loot tables, traits, and adventure data elsewhere under `Data/`. `Data/Example_Tree.json`
is an exported skill-tree definition (a design artifact, not yet wired into runtime).

`StatusEffectData` replaces the old hardcoded match blocks that used to duplicate buff/debuff
magnitudes across `skills.gd`. One `.tres` per implemented `Buff_Type`/`Debuff_Type` lives under
`Data/Status_Effects/`, looked up by `StatusEffectRegistry` (`Scripts/Battle/status_effect_registry.gd`,
preload-based like `Scripts/Debug/debug_catalog.gd`, not `DirAccess`-based, for Android export safety):

```gdscript
class_name StatusEffectData extends Resource
enum MagnitudeKind {
    AttributePercent, MaxHealthPercent, DamageMultiplier, TurnBarBump,
    AttributePercentagePointAdd, MaxHealthAttributePercent, PerTargetDebuffDamagePercent,
    AttackerCritChanceBonus, AttackerCritDamageBonus, CasterAttributeSnapshotPercent,
    IncomingHealReduction, TurnBarMovementDamagePercent, DamageAbsorb, RandomAttributePercent,
    SelfTurnBarLossOnDamage, AllyTurnBarGainOnDamage, IncomingDamageReduction,
    HolderMissingHealthDamagePercent, AttackerDamagePerHolderMissingHealth,
    HighestBasePrimaryAttributePercent, OutgoingDamagePercent,
}
@export var magnitude_kind: MagnitudeKind
@export var attribute_modifiers: Dictionary[Types.Attribute, float] = {}  # attribute -> sign
                                                             # (+1.0/-1.0); AttributePercent and
                                                             # AttributePercentagePointAdd only
@export var magnitude: float = 0.0                         # 0.0 = no static default; the
                                                             # applier sets the instance's value
                                                             # directly (e.g. Phalanx Guard)
@export var magnitude_max: float = 0.0                     # > magnitude: MaxHealthPercent ticks
                                                             # roll uniformly in [magnitude,
                                                             # magnitude_max], biased by Luck/Hexed
                                                             # (Burning)
@export var caster_scaled: bool = false                     # snapshot value = magnitude * sum of
                                                             # the applier's own attribute_modifiers
                                                             # attributes, independent of
                                                             # magnitude_kind (Keen Edge, Lethal
                                                             # Precision, Cracked Facet)
@export var duration_default: int = 2
@export var overwritable: bool = true                       # re-apply refreshes duration
@export var stackable: bool = false                         # re-apply adds an independent instance
@export var applies_on_self_tick: bool = true                # has a genuine per-turn tick effect
                                                             # (DoT/HoT, self-tick Health cost, a
                                                             # re-rolled random attribute, a damage
                                                             # multiplier) — does NOT gate
                                                             # attribute_modifiers, which are always
                                                             # live (see below)
@export var applies_on_target_snapshot: bool = false          # vestigial: no longer read anywhere;
                                                             # kept only so the existing .tres
                                                             # resources don't need a values
                                                             # migration
@export var self_tick_max_health_cost_percent: float = 0.0    # extra self-tick Health cost,
                                                             # independent of magnitude_kind (Exert)
@export var targeting_weight_multiplier: float = 1.0          # multiplies the holder's enemy-AI
                                                             # targeting priority, independent of
                                                             # magnitude_kind (Spotlight, 1.5x)
@export var permanent: bool = false                         # never expires or ticks its duration
                                                             # down (Sea Legs, Momentum)
@export var max_stacks_in_place: int = 0                    # > 0: re-apply adds a stack to the one
                                                             # instance, up to this cap
@export var icon: Texture2D
```

`StatusEffects.Buff`/`Debuff` (`Scripts/Battle/status_effects.gd`) carry the resolved per-instance
`value` (Empower/Fortify read `StatusEffectData.magnitude` by default; Phalanx Guard overrides it
per-rarity in `LancerTrait`). Debuffs resolve `value` the same way buffs do (`ApplyDebuff`/
`CastDebuff` default it to `data.magnitude`), so both buff and debuff read one instance value
instead of buffs reading `value` and debuffs reading `data.magnitude` directly. `ApplyBuff`/
`ApplyDebuff`/`_CastBuff`/`CastDebuff` (`StatusEffectResolver`)
all resolve `stackable`/`overwritable` from the registry instead of the old
`Skills.OverwritableBuff`/`OverwritableDebuff` match statements.

**Attribute modifiers are always live, not sampled at two checkpoints.** Earlier, an
attribute-modifying status (`AttributePercent`/`AttributePercentagePointAdd`) was only folded
into a combatant's attributes at two gated moments: the holder's own turn
(`applies_on_self_tick`) and when the holder was directly targeted (`applies_on_target_snapshot`).
Every other combat read — debuff-resist rolls, redirected/soaked damage, trait/DoT damage, the
Temporal Leak DoT, turn-bar Speed — used a status-blind base value the rest of the time, so a
status held its effect only in those two moments instead of continuously for its whole duration.
`BattleResolver.GetEffectiveAttributes(character_ID)` is now the single source of truth for a
combatant's current attributes, and every combat read that needs "this character's attributes
right now" calls it. It composes five ordered contributor steps live on every call — order
matters, since the trait delta and status percentages both read the running total:

```gdscript
func GetEffectiveAttributes(p_character_ID: int) -> Dictionary[Types.Attribute, int]:
    var character: Character = _characters[p_character_ID]
    var attributes: Dictionary[Types.Attribute, int] = character.GetBaseAttributes()  # 1. base + Renown
    character.ApplyEquipmentBonuses(attributes)                                      # 2. gear
    character.ApplyTraitAttributeBonus(attributes)                                   # 3. trait
    _ApplyLongAttributeBonus(p_character_ID, attributes)                # 4. reagent long-bonus
    Skills.ApplyActiveAttributeModifiers(character, attributes)         # 5. active statuses
    return attributes
```

Each step is its own function rather than a pre-baked bundle: `Character.GetBaseAttributes()`,
`ApplyEquipmentBonuses()`, and `ApplyTraitAttributeBonus()` (steps 1–3) also compose into
`Character.GetTotalAttributes()`/`GetTotalAttribute()`, the accessor non-combat and
battle-setup reads use when no active statuses are relevant (max Health display, AI targeting
priority, initial turn-bar seeding). Step 3 asks `Character._trait` generically via
`CharacterTrait.GetAttributeDelta(attribute, running_value)` (default: 0, no contribution) —
`Character` has no graft-specific code path; `GraftEffect` is simply the one `CharacterTrait`
subclass that overrides it today. This keeps `Character` unaffected if a future non-graft trait
ever needs to contribute a static attribute delta. `Skills.ApplyActiveAttributeModifiers`
(step 5) replaced the old `Skills.TriggerTargetBuffs`/`TriggerTargetDebuffs` pair and the
attribute-modifier branches inside `StatusEffectResolver._TriggerExistingCasterBuffs`/`Debuffs`;
it folds every active attribute-modifying buff then debuff (plus any debuff weakness rider) into
the given attributes dictionary unconditionally — there is no gating flag. The old
`GetCombatAttributes()` (base + gear + graft + reagent, but never statuses) is retired; the few
combat-time sites that deliberately want the pre-status value (reagent %-scaling in
`_ApplyReagentAttributeIncrease`, so a semi-permanent bonus can't compound off a temporary buff;
`StatusEffectResolver.SnapshotStatusValue`'s snapshot-at-application reads for
`CasterAttributeSnapshotPercent` DoTs)
call `Character.GetTotalAttributes()` plus `BattleResolver._ApplyLongAttributeBonus()` explicitly,
so no accessor silently hides statuses again.

Base and gear (steps 1–2) are combat-static — nothing mutates a character's base sheet or gear
once combat is running — so they are a trivial memoization point if profiling ever justifies it.
`GetEffectiveAttributes` deliberately does not cache them: the call volume is tiny (turn-based,
at most six combatants), and caching would add resolver state plus a static-layer invariant to
maintain for no measurable gain. The trait delta (step 3) is not static — a Symbiote can graft
mid-battle — so it must stay live regardless.

Turn order and the turn bar's advance rate now also read live Speed:
`Battle.RefreshTurnBarSpeeds()` rebuilds the normalized speed ratios
(`TurnBar.RefreshSpeeds`/`NormalizeSpeeds`) from every living character's
`GetEffectiveAttributes(id)[Speed]`, called once at battle start and again each time a turn
completes back into `BattleState.Advancing` — never every frame, since statuses only change
during a turn's resolution.

`Skills.ApplyAttributeModifiers`, the low-level helper `ApplyActiveAttributeModifiers` calls per
status, loops `attribute_modifiers` instead of touching one hardcoded attribute (needed for
effects like Frenzy that move several attributes with mixed signs in one status).
`AttributePercentagePointAdd` adds `magnitude` directly instead of a percent of the current
value, for the crit stats (Keen Edge, Lethal Precision) where a percent-of-attribute reading
would be nearly meaningless at low Crit Chance values.
Zone-applied debuffs (e.g. the Lava zone's Burning) come from the placing `Skill`'s own
`ZoneEffect.debuffs`, read by `ZoneResolver.PlaceZone`, rather than being hardcoded in
`ZoneResolver._ResolveZoneEffect`.

Three magnitude kinds are read directly at their own application site instead of through
`ApplyActiveAttributeModifiers`: `MaxHealthAttributePercent` (Vigor) is summed by
`BattleResolver._MaxHealth()` from the holder's active buffs, with a reclamp of current health to
the new max when such a buff expires; `PerTargetDebuffDamagePercent` (Opportunist) and
`AttackerCritChanceBonus`/`AttackerCritDamageBonus` (Exposed Facet/Cracked Facet) are read in
`BattleResolver._ResolveDamage` — the former from the caster's own active buffs (scaled by the
target's debuff count), the latter from the target's active debuffs (added to the attacker's roll
for that hit only). Sequence Lock has no dedicated field: `ApplyBuff`/`ApplyDebuff`/`_CastBuff`/
`CastDebuff` block any status whose `attribute_modifiers` touches Speed when the target already
has an active `Sequence_Lock` debuff, generic over any current or future Speed-touching status.

The health-gain application point and three more self-contained magnitude kinds:
`BattleResolver._ApplyHeal` (mirroring `_ApplyHealthLoss`)
is the single site all healing flows through — reagent heals and Regeneration's self-tick alike —
and now returns the Health actually gained instead of void, since `IncomingHealReduction` (Blight)
halves the request there before the caller's `CombatResult.Kind.Heal` is built, keeping the
reported amount honest. `CasterAttributeSnapshotPercent` (Bleed, Attack; Plague, Mysticism) is
resolved once, at application, by `StatusEffectResolver.SnapshotStatusValue()` — called from `CastDebuff`,
`ApplyDebuff`, and the zone path alike — into the instance's `value`, per the Phalanx Guard
per-instance precedent; the self-tick loop then just reads that already-resolved `value` instead of
re-deriving it from the source's current (possibly changed) attributes. Plague stacks, and each
stack ticks independently; it carries no expiry behaviour of its own. (It previously spread to a
random other living member of its own side on expiry, through a dedicated per-type hook and later a
cascade listener. That clause was removed with the Plague Doctor's kit rework — nothing in the
project spreads a debuff on expiry, and `_SpreadPlague` no longer exists.) No other effect
needs "copy myself onto someone else on expiry" today. `TurnBarMovementDamagePercent` (Temporal
Leak) is the one magnitude kind with no self-tick or target-snapshot involvement at all: it is read
by the new public entry point `BattleResolver.AccumulateTurnBarMovement(character_ID, fraction_moved)`,
called every frame from `Battle.AdvanceTurnBar()` with the fraction `TurnBar.Update()` reports it
just advanced the character's marker by. The resolver accumulates fractional progress per holder
and deals damage scaled by the holder's live `GetEffectiveAttributes` Speed (so a Speed buff/debuff
changes the tick, not just the base sheet) each time `GameBalance.TURN_BAR_PROGRESS_TRIGGER_FRACTION`
(0.1) is crossed — the only application site backed by the view layer instead of purely resolver-internal
state, since turn-bar position is tracked in `TurnBar`, not the resolver; `TurnBar.Update()` and
`Battle.AdvanceTurnBar()` are thin unconditional pass-throughs, so the actual behavior stays in the
resolver and is tested without the view. `CombatResult.Kind.Burning_Tick` was renamed to
`Debuff_Tick` since Bleed and Plague now report through the same self-tick damage result Burning
used exclusively before.

`StatusEffects.Effect` carries `trait_riders: Dictionary[StringName, Variant]`, one generic
container for mechanic-specific per-instance state instead of a named field per claimant — the
shape three one-off claimants converged on: Comorbidity's `&"repeats_per_distinct_debuff"` flag,
Field of Study's `&"weakness_attribute"`/`&"weakness_reduction"` pair (stamped in `OnDebuffApplied`
onto whichever debuff triggered it, read by `Skills.ApplyWeaknessRider` wherever
`GetEffectiveAttributes` folds in active statuses, always live), and the Tidal Corsair's Sea Legs
`&"attribute"`/`&"stacks"` pair (section 7.5). `TraitSkillResult._trait_riders` carries the same
shape for a rider not yet attached to an applied instance — Comorbidity's flag, read off the trait
hook's own result by `ApplyDebuffEffect` before the debuff is cast.

A buff whose `max_stacks_in_place` is above 0 (Sea Legs, Momentum) goes through
`StatusEffectResolver.ApplyStackingBuff`, beside Barrier's "keep the larger one" rule (both bypass
the standard overwritable/stackable pair, which can express "replace" or "duplicate" but not
"accumulate in place"). It finds the existing instance and increments its stack count and value in
place, up to the data's cap, rather than creating a second instance — the runtime's usual stacking shape (a new
independent instance per application, e.g. Burning) would otherwise cost each stack its own
slot against the shared 8-status cap. Restacking re-emits `Status_Applied` under the buff's own
existing `status_ID`, so `battle.gd`'s `ShowStatusApplied` now checks `_status_visual_IDs` and calls
`CharacterRepresentation.UpdateStatusEffect` (new, alongside `AddStatusEffect`) rather than
allocating a second icon slot for a status that, in combat state, never left the character — the
same one-instance-per-`status_ID` assumption `SetStatusEffectDuration`/`RemoveStatusEffects` already
made. `StatusEffectData.FormatDescription` fills the tooltip's tokens: `{percent}` reads
`CombatResult.fraction`, which `_EmitBuffApplied` and `_EmitDebuffApplied` stamp from the status's
own `value`; `{attribute_percent}` scales that fraction by `attribute_modifiers`' own weight; and
`{attacker_damage_percent}` reads `CombatResult.status_value`, the raw `value` before attribute
amplification, times `attacker_damage_value_multiple` (Sanction carries both).

The consumed and event-triggered effects: two more `MagnitudeKind` values
(`DamageAbsorb` for Barrier, `RandomAttributePercent` for Wanderlust) and three more
`CombatResult.Kind` entries (`Attack_Missed`, `Debuff_Blocked`, `Barrier_Absorbed`). The
consume-on-trigger buffs (Premonition, Deathward, Aegis, Rehearsed) each get one dedicated
resolver method checking their own trigger condition and calling the existing `RemoveBuff()` to
consume themselves, in the same spirit as `_BlockedBySequenceLock` — no shared
"consumable" field, since each trigger site differs (an incoming hit, a fatal hit, a landing
debuff, a cooldown assignment). Barrier is read directly in `_ApplyHealthLoss` ahead of the normal
clamp, absorbing as much of an incoming loss as its per-instance `value` covers and consuming
itself when exhausted; its reapplication rule is the one exception to the standard
duration-refresh overwrite logic — `ApplyBuff`/`_CastBuff` special-case it to replace the existing
instance only when the new value is larger. Mirror Coat is wired only at `CastDebuff` (it needs a
real attacker): a debuff that lands on a Mirror Coat holder is rolled again, holder Accuracy vs.
attacker Resistance, and copied directly onto the attacker on success, a direct append rather than
a recursive `CastDebuff` call (which is what keeps mutual Mirror Coat from looping). Overflow is an
expiry hook, dealing Mysticism-scaled damage (30%) to every living enemy through the existing
`ResolveTraitDamage` entry point when the buff's duration lapses — one instance per expiry, which
is why `Concept_Document.md` 3.2.3 tags it Channel 1 despite it resolving through the cascade
listener machinery. Wanderlust's
`RandomAttributePercent` case lives in `_RollCastAttributeBuffs`, called from `ResolveSkill`, picking
one attribute each cast via `ReagentResolver.RandomTinctureAttribute()` (the same random-primary-attribute pool
reagents already use) and applying it only to that turn's `p_caster_attributes` copy — never
written back to the `Character`, so the bonus does not persist. Mana Burn is cast-triggered, not
tick-triggered: `ResolveSkill` computes `is_non_basic := cast_skill.cooldown > 0` once and a
dedicated `_TriggerManaBurn()` call deals 30%-Mysticism-scaled self-damage whenever a Mana Burn
holder casts a non-basic skill; the same `is_non_basic` flag gates Rehearsed's cooldown skip.
Luck and Hexed wrap every pass/fail chance roll in combat (crit chance, `CastDebuff`'s two
resist-roll components, the `SkillEffect.chance` gate, Glamour Graft's incoming redirect, Double
the fun!'s avoidance roll) through the public `BattleResolver.RollFavoring()`
helper, which rolls twice and keeps the better or worse result for whichever character owns that
roll; a holder with both active cancels out to a single normal roll (user decision).
`_ResolveDamage`'s damage-variance roll is the one deliberate exception, staying a bare
`randf_range` — its spread is too small for a reroll to matter. `Skills.RollsCritical` is no longer
called by the resolver (replaced by `RollFavoring` at the crit-chance site) but remains for its own
direct unit tests.

The turn-bar reactions and rule switches, the last of the status-effect catalog. Three more
`MagnitudeKind` values: `SelfTurnBarLossOnDamage` (Dead Weight), `AllyTurnBarGainOnDamage` (Battle
Orders), and `IncomingDamageReduction` (Spotlight, mirroring `IncomingHealReduction`), each read
directly at its own application site rather than through the generic self-tick loop. Every other
effect in this group is a pure rule check with no numeric payload —
`magnitude_kind = AttributePercent` (unused) and `applies_on_self_tick = false`, the convention
already established by Aegis/Sequence Lock/Rehearsed; Rush is the one exception, reusing
`AttributePercent` with the same `attribute_modifiers` set as Exert (every attribute except
Health). A new `_EmitTurnBarBump()` is now the sole site that emits `CombatResult.Kind.Turn_Bar_Bump`
(replacing the two inline emissions in `ResolveSkill` and `_ResolveZoneEffect`'s Flicker Zone case):
it no-ops for a target holding Anchor, and blocks negative fractions for a target holding Steadfast.
`_ApplyHealthLoss` gained two more steps ahead of the existing Barrier absorption: `_DamageTakenMultiplier`
(Spotlight's `IncomingDamageReduction`, mirroring `_HealingMultiplier`) reduces the incoming amount,
and — once real Health is lost — `_TriggerDamageTakenReactions` fires Dead Weight's self-bump and
Battle Orders' ally-bump (excluding the holder) through `_EmitTurnBarBump`, gated on `_ApplyHealthLoss`
receiving a real attacker ID (the same `-1` sentinel `_TriggerAttackerDebuffOnDamage` already used),
so DOT ticks and self-inflicted Health costs never trigger them. Stun's
turn-skip needed a resolver entry point outside `ResolveSkill`: `ResolveStunTurn()` still counts
the caster's statuses down (so Stun's own duration decrements and clears itself) and ticks
cooldowns/zones/`EndOfTurn`, but casts no skill, reporting a new
`CombatResult.Kind.Turn_Skipped`; `Battle.StartTurn` checks the active character's debuffs directly
(the same direct `_active_debuffs` access `EndBattle` already uses) rather than adding another
public resolver method, and a factored-out `Battle.CompleteTurn()` is shared between the stun-skip
path and the normal `ResolveTurn` tail. The cooldown-decrement loop that used to live inline in
`ResolveSkill` is now `_TickCooldowns()`, gated on Fatigue, and reused by `ResolveStunTurn()`; the
cooldown *assignment* for the skill just cast is untouched by Fatigue. Signed Writ is a single
shared `_RollsResistDebuff()` check (returns "not resisted" immediately for a Signed-Writ-holding
defender) used at both existing resist-roll sites, `CastDebuff` and `_TriggerMirrorCoat`, so a
holder can't resist a debuff regardless of whether it arrives directly or via a Mirror Coat
reflection. Severance is a blanket `_BlockedBySeverance()` check alongside `_BlockedBySequenceLock`
in `ApplyBuff`/`_CastBuff`, the same precedent as Sequence Lock's blanket block for Speed-touching
statuses. Warped is read once in `_ResolveDamage`: if the caster holds it, the triggering `DamageEffect`'s
`damage_scaling` weights are summed and collapsed into a single `{Mysticism: total_weight}`
dictionary before the aggregate calculation — damage only, per the catalog's own open question
about broader forcing. Refracted is read in the resolver's `FindSkillTargets` wrapper: a
Refracted caster's `Single_Enemy`/`Single_Ally` target type is overridden to `Random_One` before
delegating to `Skills.FindSkillTargets`, which already draws from both sides via
`CombatSides.RandomAliveMember`. Rush's expiry is collected the same way Overflow's is in
`_TriggerExistingCasterBuffs`, then `_TriggerRushStun()` direct-appends an unresistable 1-turn Stun
after the tick's other expiry hooks run. Zone interactions (Slipstream, Resonance) are read in
`ZoneResolver.TriggerZones` right before `_ResolveZoneEffect`: a Slipstream holder skips a matched zone entirely
(no effect, no duration decrement) when its owner is an enemy of theirs; otherwise `_ResolveZoneEffect`
runs twice instead of once when the character holds Resonance and the zone's owner is an ally — a
generic "double effect" that works for both Flicker Zone's turn-bar bump (two bumps sum) and Lava
Zone's stackable Burning (two independent instances) with no per-zone-type special-casing. Sanction
lands as a resource only (`gdlintrc`'s `max-public-methods`/`max-file-lines` bumped to
23/1250 for `battle_resolver.gd`'s growth): its
`attribute_modifiers`/`magnitude_kind` are wired but `magnitude = 0.0` (the applier sets the
instance value, the same "applier sets the instance's value directly" convention `magnitude`'s own
doc comment already describes, used today by Phalanx Guard/Bleed) since its magnitude source (the
Emissary's Infraction tally) is deferred. Catalyst Cloud (`Data/Character_Skill_Variants/Zone_Skills/Catalyst_Cloud.tres`)
applies the Catalyst buff; `BattleResolver.ResolveReagent` consumes it via
`StatusEffectResolver.ConsumeCatalystIfPresent`, adding its value to potency for scalar reagents
only, additively alongside the `Reagent_Consumed` trait hook and a brew's own potency bonus.

`ReagentData` (`Concept_Document.md` 3.3.3) is the reagent-system data model. The persistent
inventory, loot-drop acquisition, and in-battle combat consumption are all landed (see
`ReagentCollection` below, [Section 10](#10-collections-and-the-save-system), and
[Section 7.7](#77-reagent-consumption)).
Unlike `StatusEffectData`, one resource covers exactly
one rarity tier — `Data/Reagents/<Family>/<Family>_<Rarity>.tres`, one subfolder per reagent
family — since reagent magnitudes scale with rarity only, never with the consumer's attributes
(deliberately no attribute-snapshot fields on the resource). Looked up by `ReagentRegistry`
(`Scripts/Battle/reagent_registry.gd`, same preload-not-`DirAccess` pattern as
`StatusEffectRegistry`) through a stable string identifier matching the `.tres` base file name
(e.g. `"Sigil_Speed_Uncommon"`):

```gdscript
class_name ReagentData extends Resource
enum EffectKind {
    Attribute_Increase, Heal, Remove_Debuffs, Destroy_Enemy_Buffs, Reduce_Cooldown,
    Turn_Bar_Reset, Clear_Zone, Random_Attribute_Increase, Health_Cost_Damage_Bonus,
}
enum TargetKind { Self_Target, One_Ally, One_Enemy, Zone_Section }
@export var rarity: Types.Rarity
@export var binary: bool = false                            # unaffected by potency modifiers
@export var effect_kind: EffectKind
@export var target_kind: TargetKind
@export var affected_attribute: Types.Attribute             # Attribute_Increase / Random_Attribute_Increase only
@export var magnitude: float = 0.0                          # units depend on effect_kind, see script
@export var secondary_magnitude: float = 0.0                # Health_Cost_Damage_Bonus's damage-dealt bonus only
@export var icon: Texture2D
```

The catalog currently covers the "feasible subset" whose combat mechanics already exist:
Sigils (one family per primary attribute), Mending Icon, Absolving Tablet, Thief's Regret,
Rewinding Cog, Second Wind Chime, Unbinding Shard, Chaotic Blessing, and Fractured Idol —
68 `.tres` files (17 families × 4 rarity tiers). Rewinding Cog targets one ally directly
(`One_Ally`) and reduces the cooldown of every skill that ally has currently on cooldown, rather
than requiring a skill-choice target kind. The Alchemist brew pool (Lesser Restorative Brew,
Lesser Tincture, Lesser Barrier Brew, Lesser Purging Brew) has since shipped as well, brewed
rather than dropped — see `FreshBatchTrait` (Section 7.4) — and is no longer part of this deferred
list. Reagents still deferred until their blocking mechanic lands: Barrier Stone, Deathward Charm,
Chant Fragment, Notarized Seal, Wayfarer's Compass.

### 6.2. Runtime instances

- `Character` (`Scripts/Character/character.gd`, `extends RefCounted`) is built from a `CharacterPreset`
  via `InstantiateNew(preset, instanceID)`. It copies preset stats into an
  `_attributes: Dictionary[Types.Attribute, int]`, picks a random `AttributeWeightPreset` from
  those the preset allows, duplicates the trait, and stores `_preset_path` for later save/restore.
  Equipped gear lives in `_held_items: Dictionary[Types.Slot, int]` (slot → item instance ID).
- `Equipment` (`Scripts/Gear/equipment.gd`) is the runtime gear instance, holding its slot,
  rarity, sub-type and rolled attributes. Its implicit is derived (`GetImplicitBonus`), never
  stored in `_attributes`. `GetItemText()` returns an `ItemText` (type line, implicit, body)
  that item tooltips and popups lay out separately.

**Attribute aggregation** is centralized: `Character.GetBattleAttribute()` /
`GetBattleAttributes()` return base attributes plus equipment bonuses (the latter summed by
`GetEquipmentBonus()`, which looks items up in the global `ItemCollection` and adds each
implicit). Combat always reads
attributes through these methods so gear is automatically included. Note that effective HP is
`Health * Game_Balance.ATTRIBUTE_HEALTH_MULTIPLIER` (×4), applied wherever current health is set.

Player-roster templates are duplicated with `duplicate(true)` when added to the
`CharacterCollection`, so two player instances of the same preset never share mutable state.
`Character.InstantiateNew` additionally deep-duplicates each `Skill`, so enemies built
directly from a preset in `Battle.Init` also own their skills and never share mutable state
such as `cooldown_left`.

---

## 7. Combat system (as implemented)

Combat is split across two layers:

- **`BattleResolver`** (`Scripts/Battle/battle_resolver.gd`, `extends RefCounted`) — the headless
  resolution core. It owns all per-combat transient state (Heap-On stacks, damage multipliers,
  zones, status-effect identity), a seedable `RandomNumberGenerator` that every combat roll goes
  through, and the battle-over check. It mutates `Character` state and reports everything that
  happens as **`CombatResult`** records (`Scripts/Battle/combat_result.gd`) — each result is both
  appended to the returned array and emitted through the `result_produced` signal. The resolver
  never touches `CharacterRepresentation` or `BattleUI`.
- **`Battle`** (`Scripts/Battle/battle.gd`, `extends Node2D`) — the scene. It feeds input into the
  resolver and renders the results: life bars, combat text, status icons, turn-bar effects, the
  turn indicator. Turn flow is an explicit `BattleState` state machine (`Advancing`,
  `Awaiting_Player_Input`, `Selecting_Zone`, `Enemy_Acting`, `Presenting_Turn_Start`, `Resolving`,
  `Battle_Over`); zone
  selection is a sub-state of player input, not a boolean.

Stateless helpers (targeting, zone-target checks, status-effect rules, attribute-snapshot
modifiers) remain as statics on `Skills` (`Scripts/Battle/skills.gd`). For the *design* of the
combat formulas, see `Concept_Document.md`; this section describes the *code path*.

### 7.1. Setup (`Battle.Init`)

1. Reads `Context_Battle` from the container: stage, lighting, enemy wave, loot table, and
   builds the stage through `BuildStage()` (section 4).
2. Builds `CombatSides` from the fielded rosters and constructs the `BattleResolver` over the
   shared characters dictionary, connecting `result_produced` to the scene's renderer. When the
   encounter comes from a generated adventure, the resolver is seeded from the adventure's
   generation seed and current node index (`Battle.BattleSeed()`), making the battle's rolls
   reproducible; otherwise the seed is randomized.
3. Loads player characters into `_characters[0..2]`, setting `_current_health` to scaled max HP,
   and applies adventure buffs/debuffs through `resolver.GetStatusResolver().ApplyBuff`/`ApplyDebuff`.
4. Computes `_targeting_order` via `SetTargetingOrder()` — characters sorted by
   `Skills.TargetingPriority` descending (Concept Document 3.2.1), used by enemy AI to pick the
   highest-priority valid target. `Lowest_Priority_Enemy` targets read the same value.
5. Instantiates enemies into `_characters[3..5]`, jitters their speed by `randi_range(-3,3)` on
   the **resolver's** generator, and scales them to the encounter difficulty with
   `LevelSystem.SetOpponentLevel()`, and sizes its sprite by the preset's `_art_scale`.
6. Fires each character's `StartOfBattle` trait hook (logic reset only), then unconditionally
   calls `trait.BrewReagentKey()`/`GetBrewPotencyBonus()` — a no-op for every trait except the
   Alchemist's Fresh Batch, which adds a brewed slot to `_reagent_loadout` here (section 7.7) —
   and paints the initial trait visuals via `trait.RefreshVisuals(repr)`, then initializes the
   battle UI and turn bar, bumping the player champions forward if the adventure node was
   entered with Prepare (`CombatPreparation`, `Scripts/Adventure_Scripts/combat_preparation.gd`).

### 7.2. Turn order (the turn bar)

`Scripts/UI/Battle_UI/turn_bar.gd` advances each character along a horizontal bar every frame.
Each character's progress increases by `base_velocity * normalized_speed * delta`, where
`base_velocity = bar_width / TURN_DURATION_SECONDS` and `normalized_speed = speed / highest_speed`.
When a character reaches the right edge, the bar reports that ID as the active turn.

`Battle._process` drives this only in the `Advancing` state: it calls `turn_bar.Update()` for
every living character until `GetActiveTurnID()` returns a non-`-1` ID, then calls `StartTurn()`.
`turn_bar.Update()` also returns the fraction of the bar's width that character just moved (`0.0`
while it is already someone's turn); `Battle.AdvanceTurnBar()` forwards any non-zero fraction to
`resolver.AccumulateTurnBarMovement()`, the only place turn-bar position feeds back into the
resolver outside the `TurnPositions` queries (see section 6.1's Temporal Leak note).

The turn bar is still both state and view: zone occupancy and Plan-trait reach are positional
questions only it can answer. The resolver reaches them through the **`TurnPositions`** interface
(`Scripts/Battle/turn_positions.gd`) — `IsCharacterInZone` and `GetCharactersBehindBy` — with
`TurnBarPositions` (`Scripts/UI/Battle_UI/turn_bar_positions.gd`) adapting the live node and the
base class doubling as the headless default for tests. Long term the positions belong in the core.

`TurnBarPath` draws the bar as ground: zones and targeting highlights color its sections through
one shader, and `Battle.BuildStage()` dresses it with the stage's path color and clutter textures.

### 7.3. Taking a turn (`StartTurn` and the state machine)

- Positions the turn indicator over the active character and calls `resolver.BeginTurn(ID)`,
  which runs the character's own status per-turn effects (e.g. Burning deals 4% of max HP,
  reported as a `Debuff_Tick` result with a per-source damage split; Regeneration heals 4% of max
  HP, reported as `Heal`) and drains their cascades, then fires the `StartOfTurn` trait hook (e.g.
  the Plan trait's reach-based Empower) if the character survived. These results are held; when
  they include a cascade, the turn waits in `Presenting_Turn_Start` while its echoes release (see
  7.9), and `ContinueTurn()` runs the steps below.
- If the active character died at turn start, `StartTurn` arms the presentation wait (see 7.9)
  and the turn completes without a skill.
- If the active character holds Stun, `StartTurn` calls `resolver.ResolveStunTurn(ID)` (ticks
  cooldowns/zones, but casts no skill), skipping skill-button population and
  enemy-turn handling entirely, then arms the same presentation wait `ResolveTurn` does (see 7.9)
  rather than calling `CompleteTurn()` inline.
- **Player turn** (`_sides.IsPlayerControlled(ID, ...)`): populates the skill buttons (icon, name,
  description, cooldown) and enters `Awaiting_Player_Input`. While `Context_Battle._scripted_opening`
  lists a skill slot for this turn, `OpeningGuide` (state in `ScriptedOpening`) spotlights that skill
  button and then its target through a `SpotlightOverlay`, which blocks every other click. While an enemy is Spotted,
  `Skills.SpottedForbidsTarget` rejects a single-enemy skill aimed at anyone else. Selecting a zone skill enters
  `Selecting_Zone` and enables the zone buttons; selecting a non-zone skill returns to
  `Awaiting_Player_Input`.
- **Guest champions** (`Context_Battle._guest_champions`) are placed by the pre-battle menu in slots
  the player cannot clear. A guest is a fresh `Character` with `_instance_ID` -1, so
  `IsInRoster()` is false: it takes the enemy-turn path below, aimed at the opponent side, and every
  roster write-back and collection lookup skips it.
- **Enemy turn** (any other character): on the first opponent turn, a non-empty
  `Context_Battle._info_box_text` shows in the `InfoBox` and the turn waits for its `dismissed`
  signal. It then enters `Enemy_Acting` and calls `HandleEnemyTurn()`,
  which selects the first off-cooldown skill via `SelectEnemySkillID()` (skipping zone skills when
  no zone is free), then either places a random free zone (`resolver.PlaceZone`, rolled on the
  resolver's generator) or walks `Skills.EnemyTargetOrder(_targeting_order, ...)` — the order with
  a Spotted opponent moved to the front — for a living valid target via `resolver.FindSkillTargets()`.

Every resolution path funnels through `Battle.ResolveTurn(target_IDs)`: it enters `Resolving`,
calls `resolver.ResolveSkill`, then arms a presentation wait rather than completing the turn
inline (see 7.9). Once that wait ends, `CompleteTurn()` marks the turn complete on the bar,
refreshes trait visuals, hides the skill UI, and returns to `Advancing` (or ends the battle).

**Boss phase 2.** After any Health loss that leaves a character alive, `BattleResolver._TryEnterPhaseTwo`
checks a character with phase 2 data: once, at or below 50% max Health, `Character.EnterPhaseTwo`
swaps in the phase 2 skills (a skill sharing a name keeps its cooldown) and, when set, the phase 2
trait, whose `ResetForBattle` and `StartOfBattle` then run. It emits `Phase_Changed` carrying the
preset's `_phase_two_text`, which the battle shows as combat text. A lethal hit takes the death path
instead, so damage is never capped.

### 7.4. Skill resolution (`BattleResolver.ResolveSkill`)

`ResolveSkill(caster_ID, target_IDs, skill_ID) -> Array[CombatResult]` is the core sequence:

1. Read the caster's live attributes via `GetEffectiveAttributes()` (base + gear + graft + any
   battle-long reagent attribute bonus + active statuses, see section 6.1).
2. Fire the `OnSkillCast` trait hook → returns a `TraitSkillResult` carrying a damage multiplier
   and turn-bar bump.
3. Roll each `RandomAttributePercent` buff (Wanderlust) onto this cast's attributes
   (`_RollCastAttributeBuffs`). Attribute modifiers are applied at step 1, per-turn effects in
   `BeginTurn` (7.3), durations at step 9.
4. Compute this cast's use count (`_SkillUseCount`, per (caster, skill name), read by
   `DamageEffect`'s ramp and `AlternatingEffect`'s rotation), build a `SkillCastContext`, then run
   the skill's own effects:
   ```gdscript
   var context := SkillCastContext.new(self, caster_ID, target_IDs, cast_skill, caster_attributes,
           use_count, trait_result)
   for effect in cast_skill.effects:
       if(context.ConditionMet(effect)):
           effect.Resolve(context)
   ```
   `ResolveSkill` knows nothing about effect kinds — see "The effect loop and cast context" below.
5. `ResolveEffectDamage` (called by `DamageEffect`, above) folds per-target attribute reads,
   `OnDefend`, mitigation, and death handling into one entry point, so step 4's loop is also where
   damage lands and targets die — there is no separate per-target damage step after the loop.
6. For each of the cast's original targets still present: bump them on the turn bar by the
   *trait's* `_turn_bar_bump` only (`Turn_Bar_Bump`) — a skill's own turn-bar contribution is a
   `TurnBarEffect` inside the loop above, resolved independently. The two never combine into one
   result: a skill whose caster's trait already bumps the turn bar (step 2) and which also carries
   its own `TurnBarEffect` reports two separate `Turn_Bar_Bump`s rather than their sum, so a
   sign-gating trait (Anchor, Steadfast) or `Skills.TurnBarTithe` sees each independently.
7. Decrement all of the caster's cooldowns and set the used skill's `cooldown_left = cooldown`.
8. Run `GetZoneResolver().TriggerZones()` and fire the `EndOfTurn` trait hook. Because a `ZoneEffect`
   placement already happened inside step 4's loop, a zone placed this same cast can immediately
   trigger here if a character other than the caster already occupies its section (see
   [Section 7.5](#75-zones)).
9. `StatusEffectResolver.TickStatusDurations()` counts the caster's statuses down and clears the
   ones that run out (reported as `Status_Duration` / `Statuses_Removed`). Running last is what
   makes a status hold for the whole turn it lapses on: a Severance holder casting on Severance's
   final turn is still blocked from gaining the buffs. Each status carries the
   `applied_on_turn_ordinal` it was placed on (`BattleResolver.GetTurnOrdinal()`, advanced by
   `BeginTurn`) and skips the tick of that turn, so a self-buff keeps its full count of later
   turns.

**Result stamps.** `_Emit` stamps every result with `cascade_depth` (7.8), `phase`
(`Skill_Effects` from the start of `ResolveSkill` through its `Skill_Resolved` drain, `Post_Cast`
after it and outside `ResolveSkill`), `effect_index` (the top-level `Skill.effects` index
resolving, inherited by nested effects, -1 outside one), and `target_health_after` /
`target_max_health_after` (`NO_HEALTH_SNAPSHOT` without a target). A status's own damage or heal
(a tick, Mana Burn, Temporal Leak, Overflow, Exert's cost, Regeneration) also names the status in
`triggered_by`, set by the site that builds the result. The battle view's timeline
reads them (7.9).

**The effect loop and cast context.** `SkillCastContext`
(`Scripts/Battle/Skill_Effects/skill_cast_context.gd`, `RefCounted`) carries the read-only inputs
every effect needs (`resolver`, `caster_ID`, `target_IDs`, `skill`, `caster_attributes`,
`use_count`, `trait_result`) plus two accumulators effects write for later effects in the same cast
to read: `health_paid` (written by a cost-phase `HealthChangeEffect`, read by a later
`BarrierEffect`) and `buffs_consumed` (written by `ConsumeBuffsEffect`, read by a later
`DamageEffect` scaling off `Trait_Count_Source.Buffs_Consumed`). This is a deliberate, visible
coupling channel — it does not remove ordering-dependence between effects, it makes it explicit
and author-controlled instead of implicit in resolver structure. `TargetsFor(effect)` resolves one
effect's target group (`Skill_Default` reuses the skill's own targets, filtered to characters still
alive); `ConditionMet(effect)` answers the base class's `condition`/`condition_test`/
`condition_threshold` fields by reading `CharacterTrait.GetConditionCount` (see
[Section 9](#9-trait-hook-system)) for the primary target.

A `Skill`'s `effects` are authored data, deep-copied per character instance the same as any other
`CharacterPreset` field — an effect resource must stay stateless. Per-battle state that persists
across casts (use counts, alternation position) lives on the resolver instead: `_skill_use_counts`,
keyed by `(caster_ID, skill name)`, is what `DamageEffect`'s ramp and `AlternatingEffect`'s rotation
both read via `SkillCastContext.use_count`.

**Canonical effect order.** A skill's `effects` array should be authored
**costs → buff manipulation → statuses → damage → heals** — an authoring convention the pipeline
does not enforce (a mis-ordered `.tres` is a silent behaviour bug, not a compile error), asserted
for two skills by `Tests/unit/test_skill_effect_order.gd`. Heals resolving last is deliberate:
Fateful Glimpse authors `[DamageEffect, HealthChangeEffect]`, so its `Most_Injured_Ally` heal
target is chosen *after* its own damage has landed — including any `GlassRefractionGraft` backlash
the hit triggered on the caster. That is the intended reading, not an artifact of migration.

**Unified damage bonuses and the Combined_Modifier channel.** `DamageEffect.bonus_per:
Dictionary[Types.Trait_Count_Source, float]` replaces what used to be four separate
fraction-times-count mechanisms; the bonus is `fraction × Count(source)`, so a binary condition
(`Trait_Condition`) folds in as count 0 or 1. Every damage-relevant multiplicative contribution —
`bonus_per`, a caster's trait-resource multiplier, buff- and reagent-sourced damage bonuses — is a
contribution to `CombinedDamageModifier` (`Scripts/Battle/combined_damage_modifier.gd`, `RefCounted`), the
multiplicative channel from Concept Document 1.1.3-1.1.4: `Contribute(key, fraction)` adds into
`key`'s bucket, and `Product()` returns `Π over keys (1 + bucket[key])`. Contributions sharing a
key add; distinct keys multiply. Keys are mechanic identity (buff type, debuff type, trait
resource, skill name), never character identity, so which champion supplied a contribution never
changes the result. A `CombinedDamageModifier` is built fresh for one damage resolution and discarded
with it — never cached on a character, a skill, or the resolver — so a cascade's repeat instances
each read live conditions rather than a stored product.

`Uses_This_Battle` is the one exception with its own bucket rather than joining the skill's
additive one: it scales the caster's pre-mitigation damage aggregate as a ramp, and keeping it
separate preserves the same multiplicative relationship to the skill's other contributions that
existed before unification. Folding the ramp into the same additive bucket instead would have cost
Heap On and Cinder Sermon between 5% and 26% of their ramped damage, growing
with both use count and target Defence, because the ramp's pre-mitigation placement also improves
Defence penetration (mitigation rises with attack size, so `mitigation(S) < mitigation(S·R)`).
Every other `bonus_per` source (`Buffs_On_Caster`, `Buffs_Consumed`, `Trait_Condition`,
`Trait_Counter_On_Target`, `Trait_Counter_Raw_On_Target`) sums into one bucket keyed to the skill.
`bonus_per_debuff_on_target` contributes one independent bucket per debuff type present on the
target, rather than one summed lump, so satisfying a further target debuff multiplies the result.

The implemented damage formula (`BattleResolver._ResolveDamage`, via the shared
`_ContributePersistentCasterFactors` helper):

```
combined_damage_modifier.Contribute(...)  # DamageEffect's own contributions, seeded before the call
combined_damage_modifier.Contribute(trait_damage_bonus, Skills.OutgoingDamageBonus(caster, ...))  # summed across every hook source
combined_damage_modifier.Contribute(reagent_damage_bonus, damage_dealt_bonus[caster])
for key in OpportunistDamageFactors(caster, target):  # one bucket per debuff *type* present on target
    combined_damage_modifier.Contribute(key, opportunist_factors[key])
for key in OutgoingDamagePercentFactors(caster):     # one bucket per OutgoingDamagePercent buff type (Momentum)
    combined_damage_modifier.Contribute(key, outgoing_factors[key])
for key in ConsumeDamageMultiplierFactors(caster):    # one bucket per DamageMultiplier buff type, consumed here
    combined_damage_modifier.Contribute(key, damage_multiplier_factors[key])
caster_scaled = (Σ over attrs ( damage_scaling[attr] * caster[attr] )) * combined_damage_modifier.Product()
scaled_defence = defender.EffectiveDefence(include_debuffs=true) * defence_ignore_factor * Skills.OutgoingDefenceIgnoreFactor(caster, ...)
ignore_rate = caster.trait.GetBaseDefenceIgnoreRate(caster)              # 0.0 for any trait without an override
ignore_points = ignore_rate * defence_ignore_multiple * defender.EffectiveDefence(include_debuffs=false)
effective_defence = max(0, scaled_defence - ignore_points)
defence_ratio = effective_defence / (effective_defence + DEFENCE_SCALE_CONSTANT)
mitigation = 1 - (1 - MINIMUM_DMG_PERCENT) * defence_ratio
crit (if rng.randi(1..100) <= CritChance): max(MINIMUM_CRIT_DAMAGE, CritDamage - defender.Knowledge*0.5) * 0.01
damage = mitigation * caster_scaled * crit * rng.random(0.95..1.05)
```

`damage_scaling`, `defence_ignore_factor` and `defence_ignore_multiple` are the triggering
`DamageEffect`'s own fields. The two ignore levers are independent: `defence_ignore_factor` is a
general-purpose multiplicative ignore any skill may set directly (1.0 = no ignore, 0.0 = ignores
all Defence), applied first against the defender's actual `EffectiveDefence(include_debuffs=true)`.
`defence_ignore_multiple` is a multiple of the caster's own `GetBaseDefenceIgnoreRate` (0.0 for any
trait without an override, e.g. the Thief's Between the Plates), never a rate of its own, and is
base-referenced rather than multiplicative: its points come off
`EffectiveDefence(include_debuffs=false)` (base + equipment + trait deltas + battle-long bonuses +
Defence buffs) so a teammate's Defence debuff on the defender is never eaten by the caster's own
bypass, then subtracted from the already-scaled effective Defence and floored at zero
(`BattleResolver._EffectiveDefenceAfterIgnore`).
`GetOutgoingDamageBonus` (an always-on trait effect — its one live override is `BloodscentGraft`'s
target-Health-based bonus/penalty) keys to the trait's own class identity, and `damage_dealt_bonus[caster]`
(the battle-persistent reagent/graft bonus, e.g. `GlamourGraft`) keys to the shared
`reagent_damage_bonus` constant — kept as one mechanic deliberately, since its sources are already
summed into one running total before the modifier ever sees them (`AggregateDamageMultipliers`).
Both are resolver-owned contributions added on top of whatever `DamageEffect` already seeded the
modifier with; they are not folded back into `damage_dealt_bonus[caster]` itself.
`_OpportunistDamageFactors` and `ConsumeDamageMultiplierFactors` (Daunting_Strength and any other
"next attack" buff) key per debuff type and per buff type respectively — the same
`StringName(Types.Debuff_Type.keys()[type])` / `Types.Buff_Type.keys()[type]` pattern
`DamageEffect._ContributeDebuffFactors`'s `bonus_per_debuff_on_target` already uses — so two
distinct mechanics compose multiplicatively instead of one class of source sharing a bucket.
`ConsumeDamageMultiplierFactors` removes every active `DamageMultiplier` buff it reads, so
Daunting_Strength's fraction is banked exactly once, at the resolution that actually deals damage,
not at the buff's self-tick; a `DamageMultiplier` buff's duration decrements and expires normally
except for a one-tick grace (`duration < 0`, not `<= 0`) so it survives to be read by the
resolution that would otherwise strip it a step early. The Alchemist's Fresh Batch passive
(`FreshBatchTrait`, `Scripts/Character/character_traits/CharacterSpecificTraits/fresh_batch_trait.gd`)
uses this same path for its team-wide factor rather than adding a new one:
`BattleResolver.ResolveReagent` calls `Skills.TriggerAllyReagentConsumedHook` after resolving the
reagent's own effect (`battle_resolver.gd:356-370`), which broadcasts a new `Ally_Reagent_Consumed`
`Combat_Event` to every living member of the consumer's own team, consumer included — a broadcast
to each ally's *own* trait, not a consumer-side lookup, because the Alchemist must react to any
teammate's consumption. `FreshBatchTrait.OnAllyReagentConsumed` applies a `Volatile_Mixture`
`DamageMultiplier` buff to every living ally, which then flows through the same
`ConsumeDamageMultiplierFactors` call as any other granted buff. The bucket key (`Volatile_Mixture`,
the buff-type name) is deliberately distinct from Fractured Idol's shared `reagent_damage_bonus`
key — the two mechanics multiply rather than add, since the composition law keys by mechanic
identity, and colliding two independent mechanics onto one key would silently sum them instead. Bleed, Plague, and Temporal_Leak read the
same persistent factors through `_ContributePersistentCasterFactors`, but only once, at the moment
the status is applied — `StatusEffectResolver.SnapshotStatusValue` multiplies the attribute term
(or, for Temporal_Leak, the bare per-crossing Speed tax) by the modifier's `Product()` at that
instant and stores the combined number in `debuff.value`, so a caster who grows stronger after
applying the status does not retroactively empower a tick already running. Citation's
Infraction-rate scaling, for example, is entirely `bonus_per = {Trait_Counter_On_Target: 1.0}` on
its `DamageEffect`: the skill states *that* it scales off the target's Infraction tally,
`StandingRecordTrait.GetConditionCount` supplies the rate, and no shared code names Infractions
(Concept Document 3.1.3: "skills state what scales, never their own rate"). `CombatResult` carries
the assembled `CombinedDamageModifier` on `Kind.Damage` results for attribution, unconsumed by any
presentation code yet.

Status effects are capped at `MAX_STATUS_EFFECTS` (8) per character, a **shared pool across buffs
and debuffs** (Concept Document 1.1.4); Burning is non-overwritable while the others refresh
duration. `Skills.HasMaxStatusEffects` gates five call sites in `StatusEffectResolver` (`ApplyBuff`,
`ApplyDebuff`, `CastDebuff`, `_CascadeMirrorCoat`, `_CascadeRushStun`); a status
denied by the cap emits a `Kind.Status_Effect_Denied` `CombatResult` (`target_ID`, `is_buff`, the
denied buff/debuff type) instead of applying silently or dropping with no trace. The resolver
assigns each applied status a battle-unique ID (carried on `Status_Applied` results); the scene
maps those IDs to the representation's icon slots when rendering.

### 7.5. Zones

`Zone` (`Scripts/Battle/zone.gd`) is a persistent effect placed on a turn-bar section, matching
`Concept_Document.md` 3.2.4.1: zones hold **charges**, not a duration, and a character is affected
**once per visit** — not again until they leave the section and re-enter it.

```gdscript
var _charges: int = -1                        # -1 = infinite
var _owner_ID: int
var _target: Types.Skill_Target                # ZoneAll / ZoneAlly / ZoneEnemy
var _owner_knowledge: int = 0                   # snapshotted at placement, see below
var _owner_attributes: Dictionary[Types.Attribute, int] = {}  # full snapshot, see below
var _on_trigger: Array[SkillEffect] = []        # the zone's effect, as ordinary skill-effect data
var _visual_scene: PackedScene
var _affected_since_entry: Array[int] = []      # character IDs already affected this visit
var _source_name: String = ""                   # placing skill, or graft/trait; see below
```

**Placement.** A `ZoneEffect` (see [Section 6.1](#61-resource-templates)) is an ordinary
`SkillEffect`: its `Resolve` picks a turn-bar section per its `section` mode
(`Player_Chosen` reads a pending section the UI set via `BattleResolver.SetPendingZoneSection`,
consumed once by `ConsumePendingZoneSection`, falling back to random if none is pending — e.g. an
enemy AI cast; `Left_Most_Empty` / `Random_Empty` pick from `ZoneResolver.AvailableZoneIDs()`
directly; `Most_Allies` delegates to `ZoneResolver.SectionWithMostAllies(owner_ID)`, the free
section holding the most of the owner's living allies, ties toward the highest index, falling back
to random when no free section holds one) and calls `ZoneResolver.PlaceZone(zone_ID, owner_ID, zone_effect, target,
owner_attributes, source_name)`, which snapshots the owner's full effective attributes
(`BattleResolver.GetEffectiveAttributes`, not only Knowledge) and reports `Zone_Placed`. The Tidal
Corsair's Gilded Deck (`Most_Allies`) is placed without the player choosing a section, since
Corsair's Reckoning spends its targeting on an enemy, and is raised trait-side rather than through a
skill's own `ZoneEffect` — the same shape Calibration's `_ReErectZone` uses: the trait calls
`ZoneResolver.PlaceZone` directly, or `SetZoneCharges` on an already-standing deck to resupply
instead of raising a second, with a charge count the consumed hand decides, which a static
`.tres`-authored `ZoneEffect.charges` export can't express. Because
`ZoneEffect` is just one effect among a skill's `effects`, a skill can place a zone *and* do
something else in the same cast (Inscribe: a direct `DamageEffect` at the skill level plus a
`ZoneEffect` placing a Wild Glyph). An already-occupied target section is a silent no-op for
`Player_Chosen`/explicit picks and for `Left_Most_Empty`/`Random_Empty` when the bar is full — the
rest of the skill's effects still resolve. `battle.gd`'s `Selecting_Zone` state carries a
`_clearing_zone_mode` flag rather than a separate state: the same turn-bar click handler validates
against an empty section for a placement and an occupied one for a `ClearZoneEffect` (Refutation),
picking the zone ID the effect consumes the same way either way.

**Triggering.** `ZoneResolver.TriggerZones(active_ID)` runs at the end of every `ResolveSkill`
(including the one that just placed a zone, so a section already occupied when the zone lands
triggers immediately — see [Section 7.4](#74-skill-resolution-battleresolverresolveskill) step 8).
For every living, non-active character standing in a zone (`TurnPositions.IsCharacterInZone`) whose
side matches the zone's `ZoneAll`/`ZoneAlly`/`ZoneEnemy` target (`Skills.CorrectZoneTarget`) and who
is not already recorded in `_affected_since_entry` this visit, `_ResolveZoneEffect` builds a
`SkillCastContext` (`caster_ID` = the zone owner, `target_IDs` = `[affected_ID]`, the snapshotted
owner attributes, `is_zone_trigger = true`, `zone_target` / `zone_ID` / `zone_magnitude` /
`zone_source_name` set) and
walks `zone._on_trigger` through the same `ConditionMet` / `Resolve` loop as any skill's own
`effects` — a zone's effect is ordinary `SkillEffect` data, not a hardcoded match on a zone kind.
`ApplyBuffEffect`/`ApplyDebuffEffect` snapshot their status value from `StatusEffectRegistry` scaled
by `zone_magnitude` when triggered this way (see Knowledge scaling below) and set
`context.status_effect_attempted`/`status_effect_landed`, so `ZoneResolver` can skip the
`Zone_Affected` hook when a status was attempted but blocked (status cap, Aegis). An effect can
override its own `target` (`ZoneAlly`/`ZoneEnemy`) independently of the zone's own target — Unstable
Rift's zone is `ZoneAll` but authors two `DamageEffect`s, one `target = ZoneEnemy` at 30%, one
`target = ZoneAlly` at 15%, so both sides are affected by the same trigger but scaled differently.

Each trigger decrements the zone's charges by one and reports `Zone_Triggered`; a zone reaching zero
charges is cleared and reports `Zone_Cleared` (the same result a natural expiry and a
`ClearZoneEffect` clear both route through — there is no silent-free path). Before the per-character
pass, any character `_affected_since_entry` records for a zone they are no longer standing in is
forgotten (`_ForgetDepartedVisitors`) — that is the "left the section" edge that allows a fresh
trigger on re-entry. At most one zone fires per character per round (`break` after the first zone
that matches), and the number of live zones is capped at `NUMBER_OF_TURN_BAR_ZONES` (5). Slipstream
lets an ally pass through an enemy's zone untriggered; Resonance triggers an ally's own zone twice
(for one charge) on the character carrying it.

**Knowledge scaling.** When a zone is created, the placing character's full effective attributes
are snapshotted (`_owner_attributes`, `_owner_knowledge` for convenience). Later attribute changes on
that character do not retroactively affect the zone. Every zone-triggered effect's magnitude is
scaled by `context.zone_magnitude`, set once per trigger to
`Skills.ZoneMagnitude(1.0, owner_knowledge) * trait.GetIncomingZoneEffectMultiplier(...)`:

```
ZoneMagnitude = base * (1.0 + owner_knowledge * ZONE_KNOWLEDGE_SCALING)
```

`ZONE_KNOWLEDGE_SCALING` is `0.005` (+0.5% per point of Knowledge). Unlike the old model, this
applies uniformly regardless of which side is affected — `TurnBarEffect`, `ApplyBuffEffect`,
`ApplyDebuffEffect`, and `BarrierEffect` (via `BarrierZoneEffect`/`Skills.ApplyBarrierZone`) all
multiply by `zone_magnitude`, which is `1.0` outside a zone trigger, so non-zone casts are
unaffected. `GetIncomingZoneEffectMultiplier` (default `1.0`) lets a character's own trait amplify
or dampen what they receive from *any* zone, independent of the owner's Knowledge (e.g.
`RootfeederGraft` at 150% against enemy-owned zones).

**Visuals.** `ZoneEffect.visual_scene` is an exported `PackedScene`, resolved when the `.tres` loads
at battle setup; `SpawnZoneEffect` only pays `instantiate()`, no per-placement `load()`. The three
lore families the Concept Document describes (order / unstable / momentum) are expressed by which
scene a zone authors, not by an enum — there is no zone-kind enum left in `Types` at all. The six
Batch 5 zone-carrying skills (Catalyst Cloud, Unstable Rift, Temporal Sinkhole, Miasma, Weight of
Law, Inscribe's Wild Glyph) all point at `Turn_Bar_Flicker.tscn` as a placeholder visual — bespoke
scenes per the three lore families are follow-up art work, not yet built.

**Clearing.** Besides natural expiry, `ClearZoneEffect` (Refutation) is the other dedicated removal
path (Concept 3.2.4.1: "Zones are removed only by dedicated clearing effects... There is
deliberately no universal zone-clearing skill"). It resolves a section the same way `ZoneEffect`
does for `Player_Chosen` (the pending-section channel) or picks a random occupied one for an AI
cast, then clears it and either damages the placing enemy (`damage_scaling_per_charge` × charges
remaining, via `BattleResolver.ResolveEffectDamage`) or reduces the placing ally's zone skill's
`cooldown_left` — found by matching `Zone._source_name` against the owner's `_skills`, which
is why `PlaceZone` threads the casting skill's name through from `ZoneEffect.Resolve`
(`p_context.skill.name`); the grafts/traits that construct a `ZoneEffect` directly rather than
through a cast skill (Living Bloom, Calibration's Raise the Frame) pass their own name instead,
which matches no skill and so is a no-op here — it still identifies the zone for
`CombinedDamageModifier` keying (Section 7.4). A reagent-consumed clear (`ReagentData.EffectKind.Clear_Zone`)
is a separate, simpler path straight to `ZoneResolver.ClearZone` with no damage/refund branch.

### 7.6. Ending combat

`BattleResolver.IsTheBattleOver()` returns `Player_Won` / `Monsters_Won` / `Ongoing` by scanning
team aliveness. `Battle.EndBattle()` enters `Battle_Over`, records the result in `_arguments`, and
on victory: computes the loot budget (`LootManager.CalculateBudget`), distributes rewards
(`LootManager.DistributeRewards`), adds any dropped equipment to the `ItemCollection`, awards
experience via `ExperienceGain.Grant`, restores player HP, has `BattlePicture` capture the
battlefield without its interface, then transitions to the post-battle scene through `main.GetInstance().change_scene()`. The resolver (and all its
per-combat state) is simply discarded with the scene — there is no global state to reset.
`DistributeRewards` clears the `LootTable`'s previous `DropResult` on entry, since the table is a
shared `Resource` that would otherwise accumulate rewards across a replayed encounter.

### 7.7. Reagent consumption

Reagents (`Concept_Document.md` 3.3.3) apply through a resolution path parallel to, but
independent of, `ResolveSkill` — consuming a reagent is a **free action**: it never ticks a
cooldown, never fires `Start_Turn`/`End_Turn`, and never advances the turn bar.

- **Loadout.** `Pre_Battle_Menu` writes up to 3 chosen reagent registry keys to
  `ContextContainer._battle_reagents`. `Battle.Init()` wraps them in a
  `ReagentLoadout` (`Scripts/Battle/reagent_loadout.gd`, `RefCounted`) — a small class kept
  independent of the `Battle` scene node specifically so once-per-battle enforcement and
  inventory deletion are unit-testable headlessly. `ReagentLoadout.TryConsume(index,
  reagent_collection)` marks an entry spent and calls `ReagentCollection.Consume()`
  immediately (so a mid-battle defeat still keeps it consumed); unused entries need no
  "return to inventory" step, since they were never debited from the collection at
  loadout-selection time in the first place.
- **Resolution core.** `BattleResolver.ResolveReagent(consumer_ID, reagent_key, target_ID,
  extra_potency := 0.0)` starts potency at `1.0 + extra_potency`, then fires the consumer's
  `Reagent_Consumed` trait hook (binary reagents never call it — see section 9) for an
  additional additive contribution — all potency modifiers (a trait's own amplification, the
  brewed slot's potency bonus, future battle-long modifiers) stack additively on one
  consumption (`Concept_Document.md` 3.3.3). It then dispatches on `ReagentData.effect_kind` to
  `_ResolveReagentEffect`. The per-kind math (percent-to-fraction conversion, potency scaling,
  the random-Tincture-attribute roll, the flat-value `Barrier` scaling) lives in
  `ReagentResolver` (`Scripts/Battle/reagent_resolver.gd`), stateless static functions
  mirroring `skills.gd`'s style; `BattleResolver` applies the result and reports it as
  `CombatResult`s.
- **Brewed slot (the Alchemist's Fresh Batch).** `ReagentLoadout` carries parallel `_brewed` and
  `_potency_bonus` arrays alongside its keys/spent flags. `AddBrewed(key, potency_bonus)`
  appends a slot beyond the three brought reagents; `TryConsume` skips
  `ReagentCollection.Consume()` for a brewed slot, so it never touches the persistent
  inventory and is simply lost if unconsumed when the battle ends. `Battle.gd` passes
  `_reagent_loadout.PotencyBonusAt(index)` as `ResolveReagent`'s `extra_potency` on consumption,
  so the bonus travels with the slot rather than the consumer — any champion can spend a brewed
  reagent, and the Alchemist's own rarity (fixed at brew time) still sets its potency.
  `ReagentData.brew_only` marks the four brew-pool reagents (`Data/Reagents/Alchemist_Brews/`)
  so `ReagentRegistry.GetRandomKeyForRarity` (ordinary loot rolls) never returns one.
- **Refilled slot (Catalyst Cloud).** `ReagentLoadout.RefillWithBrew(index, key,
  potency_bonus)` overwrites an already-spent slot in place — key, potency and the `_brewed`
  flag replaced, `_spent` cleared — rather than appending, since the battle UI exports a fixed
  four reagent buttons. `BattleResolver.TryRefundBrew` calls it when the consumer held the
  Catalyst buff before the cast (checked via `StatusEffectResolver.HasBuffOfType` ahead of
  `ResolveReagent`, since the binary-reagent path never consumes Catalyst) and the spent slot
  was not itself brewed — a brewed slot refunding itself would never terminate.
- **Battle-long mechanisms.** Two effects persist for the rest of the battle without being a
  `StatusEffects.Buff` (undispellable, unstealable, invisible to buff-counting):
  `_battle_long_attribute_bonus` (Sigils — folded into
  `GetEffectiveAttributes()` via `_ApplyLongAttributeBonus()`) and `_damage_dealt_bonus` (Fractured Idol — folded into
  `_ResolveDamage` via `Skills.DamageDealt`). Both are plain resolver-owned dictionaries
  that disappear with the resolver at battle end, needing no explicit cleanup.
- **Deferred turn-bar reset.** Second Wind Chime's reset can't apply at consumption time
  (the consumer's turn hasn't ended yet), so `ResolveReagent` reports a
  `Turn_Bar_Reset_Pending` result instead; `Battle` stores it in a local dictionary and
  consults it at the one call site where `TurnCompleteForCharacter` actually resets the bar,
  passing the stored percent instead of the default 0.
- **Battle scene wiring.** `BattleUI` exposes up to 4 `ReagentButton`s (the fourth for a brewed
  slot, shown only when one exists) — a simpler sibling of
  `SkillButton` — no cooldown countdown, just an available/permanently-spent state via
  `MarkSpent()`), held in a `ReagentPouch` shown on the player's turn, whose button slides
  them out of and back into the pouch, with mouse input disabled mid-slide. Selecting one
  branches on `ReagentData.target_kind`: `Self_Target` resolves immediately; `One_Ally`/
  `One_Enemy` enters a new `BattleState.Selecting_Reagent_Target` that reuses the existing
  character-click signal (`_on_character_battle_target_selected`); `Zone_Section` enters
  `BattleState.Selecting_Reagent_Zone` and reuses the turn bar's zone-click callback,
  requiring an *occupied* zone (the opposite condition from skill-driven zone placement,
  which requires an empty one). Resolution always returns `_state` to
  `Awaiting_Player_Input` rather than routing through `ResolveTurn` — the defining trait of
  a free action.

### 7.8. Cascade resolution

`CascadeResolver` (`Scripts/Battle/cascade_resolver.gd`, `RefCounted`) is the cascade channel from
Concept Document 1.1.3 — effects that trigger off other effects — as a declared system rather than
per-effect branches. It is a fourth resolver helper alongside `ZoneResolver` and
`StatusEffectResolver`, constructed in `BattleResolver._init` and reached through
`GetCascadeResolver()`.

**Post and drain.** A trigger point builds a `CascadeEvent` (`Scripts/Battle/cascade_event.gd`, a
flat union record in the `CombatResult` style: `trigger`, `subject_ID`, `origin_ID`, `buff_type`,
`debuff_type`, `zone_ID`, `fraction`, `amount`, `instance_count`, `depth`) and calls
`CascadeResolver.Post(event)`, which stamps `depth` and enqueues — it does not resolve inline.
`Drain()` runs the pending queue iteratively (a plain `while` loop, not call-stack recursion).
`BattleResolver.BeginTurn`/`ResolveSkill`/`ResolveStunTurn` call it explicitly after each phase
that can post (the character's own status ticks, and the effect loop) so a cascade still resolves relative to
the rest of the cast the way the branches it replaces did — deferring every cascade to the end of
the action would read post-cast attributes and reorder results past effects meant to precede them.
`_EndBatch` also calls `Drain()` at the `_batch_depth` 1→0 transition as a catch-all (a no-op if
nothing is pending), *before* decrementing, so a deferred trigger's own `_BeginBatch`/`_EndBatch`
calls land in the still-open outer batch; the per-action dedup set and instance counters reset only
once depth actually reaches 0, so multiple `Drain()` calls within one action share the same bounds.

**Deferred triggers.** `SubscribeDeferredTrigger(trigger, mechanic_key, matches, callback)`
registers a callback that resolves after its matched event but produces no Echo — no
`BeginEchoInstance`, no `Cascade_Triggered` marker, no Echo strength. `trigger` alone is not enough to dispatch on — every status that can expire shares
`Status_Expired`, for instance — so `matches(event)` is checked before any dedup or fan-out
accounting runs. Overflow's expiry AoE and Rush's expiry self-Stun (both `Status_Expired`, matched
on `buff_type`) and Mirror Coat's reflection (`Status_Landed`, posted from `CastDebuff`, matched
unconditionally) register here instead of through `SubscribeCascadeContributor`: Concept Document
tags them Channel 1 (Overflow, Rush) and Enabler (Mirror Coat), not Channel 3, so they need the
post-and-drain queue for ordering only, and carry their own fan-out bound rather than sharing
Channel 3's (below). Registered in `StatusEffectResolver._RegisterDeferredTriggers`, code-driven
rather than data-driven — at this trigger count, a `StatusEffectData` schema field isn't warranted
yet. `IsResolvingEcho()` (see "What counts as an Echo", below) is false throughout, so Threefold
Bite's non-Echo penalty applies to their damage same as any base hit — correct, since none of the
three is a Channel 3 mechanic.

**Termination (Concept Document 1.1.4).** Two independent bounds, neither substituting for the
other, hold on both the contributor and deferred-trigger paths:
- `MAX_CASCADE_DEPTH` (4) bounds chain length. `depth` is 0 outside any cascade; `Post` stamps a
  new event one level deeper than whichever is currently resolving — an open Echo
  (`BattleResolver.CurrentEchoDepth()`) or, for a deferred trigger which opens none, the event
  `CascadeResolver._ResolveEvent` is itself mid-resolving (`_current_event_depth`) — and refuses
  outright past the cap.
- Fan-out is bounded separately per path: `MAX_CASCADE_INSTANCES_PER_ACTION` (16) for Channel 3
  contributions, checked in `BeginEchoInstance`; `MAX_DEFERRED_TRIGGER_INSTANCES_PER_ACTION` (16)
  for deferred triggers, checked in `CascadeResolver`'s own loop. Neither shares the other's
  budget.

A trigger source fires at most once per originating action: the dedup set is keyed
`"mechanic_key:subject_ID"`, checked once a deferred trigger or contributor has already matched, and
cleared at the same boundary as the instance counters. Its single firing yields `instance_count` instances without
re-triggering itself, so a site with several simultaneously expiring instances (e.g. a future
stackable status) must fold that count into one `Post` rather than posting once per instance — a
second `Post` for the same mechanic and subject in one action is dropped by the dedup rule, not
added. Instance count is also the mechanism a repeated cast or a count-driven detonation would
scale through, unauthored by this phase but expressible by this shape today. An instance count
read from a live quantity is fixed at `Post` time, immune to that quantity draining while
instances resolve.

**Stream shape.** Each instance is bracketed by a `CombatResult.Kind.Cascade_Triggered` result
(mechanic identity in `text`, the firing `Types.Cascade_Trigger` in `cascade_trigger`, and
`skill_ID`, the cast skill a `Skill_Resolved` echo repeats) emitted immediately before it resolves; every result produced by an instance carries the same
`cascade_depth` via `BattleResolver._echo_depth`, stamped centrally in `_Emit` rather
than by each result's own construction site.

**Vocabulary.** `Types.Cascade_Trigger` covers `Status_Expired`, `Status_Landed`, `Skill_Resolved`,
`Debuff_Ticked`, `Zone_Triggered` and `Debuff_Tick_Forced`. A threshold-crossing trigger (health or
status-count) or a cascade-on-cascade trigger (an effect listening for another Echo landing, per
Concept Document 1.1.3's compounding case) still needs a new enum value and a `Post` call site
added at the relevant point before it is authorable — the post-and-drain queue and the two
termination bounds do not themselves need to change to support one.

**The governing rule: `CascadeResolver` is the only thing that produces an Echo.** Every Channel 3
effect — skill repeat, status re-tick, zone re-trigger — declares a contribution and a resolution,
never its own loop. `BattleResolver.BeginEchoInstance`/`EndEchoInstance` are called from exactly one
place, `CascadeResolver._ResolveContributions`, and resolve only Channel 3 contributions — the
deferred-trigger loop above calls neither, and nothing else calls them, which is what makes the
fan-out bound, the depth bound, the `Cascade_Triggered` marker, `IsResolvingEcho()` and the strength
channel (below) unbypassable rather than merely
conventional. `Tests/unit/test_cascade_resolution.gd` scans `Scripts/` and fails if any file other
than `cascade_resolver.gd` calls `BeginEchoInstance`, so a kit reaching for a private repeat loop
fails the suite instead of shipping a sixth isolated handler.

**Contributors: `CascadeContribution` and the attribution table.**
`CascadeResolver.SubscribeCascadeContributor(callback: (CascadeEvent) -> CascadeContribution,
trigger: Variant = null)` registers a callback. An omitted `trigger` means queried
for every posted event; a given `trigger` filters to that one, so callbacks no longer hand-roll
their own `p_event.trigger` check. A `CascadeContribution` (`Scripts/Battle/cascade_contribution.gd`)
carries `mechanic_key`, `instances`, `strength_multiplier`, a `Kind` (`Base`, `Extender` or `Sole_Base`), and an
optional `resolve` Callable — an unset `resolve` means the canonical skill replay
(`ResolveSkillEcho`, below). `_ResolveContributions` queries every applicable contributor for the
drained event, then:
1. Sums `Base` instances and `Extender` instances separately, applying the same once-per-action
   dedup (`"mechanic_key:subject_ID"`) contributors and deferred triggers share.
2. **If no Base contributed, Extenders contribute nothing** — an extender extends, it cannot enable.
   This is what makes Black Thread a pure extender. A `Sole_Base` counts as a Base only when no
   Base contributed.
3. **Extenders are queried only for `Skill_Resolved`** — the one restriction that keeps Black
   Thread off Comorbidity, the only status-triggered contributor. Overflow, Rush and Mirror Coat
   never reach Black Thread at all: they are deferred triggers, not contributors.
4. The attribution table: each Base owns a slice of `instances` at its own `strength_multiplier`
   and `resolve`. Extender instances append to the slice of the Base with the most instances (ties
   by registration order) — the cascade's dominant mechanic.
5. Loops the total, calling `BeginEchoInstance` per instance at that slice's strength; still
   truncated by `MAX_CASCADE_INSTANCES_PER_ACTION` and refused past `MAX_CASCADE_DEPTH`.

**The canonical skill replay.** `BattleResolver.ResolveSkillEcho(caster_ID, skill_ID, target_IDs,
strength_multiplier)` builds a fresh `SkillCastContext` (use count 0, new `TraitSkillResult`), sets
`repeat_bonus = strength_multiplier - 1.0`, and re-resolves only the `DamageEffect` entries whose
`ConditionMet` holds. It is the default `resolve` for any Base contribution that supplies none.

**The strength channel.** `BeginEchoInstance` takes a fifth argument,
`p_strength_contributions: Dictionary[StringName, float]`, keyed by contributing mechanic so
Concept Document 1.1.3's composition law (contributions group by mechanic identity; distinct
mechanics multiply) is preserved for Echo strength too. It is pushed/popped in its own
`_echo_strength_stack`, alongside `_echo_depth_stack`, and read back via
`CurrentEchoStrengthContributions()`. `DamageEffect.Resolve` and
`StatusEffectResolver._ApplyEchoStrength` both fold it through
`CombinedDamageModifier.ContributeAll`, beside the existing `repeat_bonus` bucket — every Echo path
picks this up for free, including one that supplies its own `resolve`.
`SubscribeStrengthModifier(callback: (CascadeEvent) -> CascadeStrength)` returns a `CascadeStrength`
(`mechanic_key`, `multiplier`), a scalar applied to every Channel 3 Echo its scope matches — never a
deferred trigger, which opens no Echo — multiplied on top of the slice strength, where the Herald's
self-bonus and The Sealed Docket's team-wide ×0.5 live. `CascadeResolver._StrengthContributionsFor`
sums same-key modifiers into one bucket rather than the last one overwriting, matching
`CombinedDamageModifier`'s own composition law. A modifier scopes by `CascadeEvent.origin_ID`, the
Echo's producer, not `subject_ID`: the two coincide for a skill replay (the caster is both) but not
for a Zone_Triggered event (subject is the character the zone affected, origin is the zone's owner)
or a Comorbidity re-tick (subject is the debuff-bearer, origin is whichever source's debuff is
re-ticking, one per instance via `CascadeContribution.origin_for_instance`).
`_ResolveContributions` stamps `origin_ID` right before computing an instance's strength
contributions. `repeat_bonus` keeps its own job, the *intrinsic* strength a mechanic defines for its
own Echoes; external scalars go through this channel instead.

**The five skill-replay mechanics as contributors.** Cut the Cloth (`WeftAndWarpTrait`), the
Sorcerer's Cataclysm Echoes, The Long Furrow, Borrowed Time and Comorbidity all register a Base
contributor rather than running a private loop:
- **Cut the Cloth.** `OnSkillCast` banks `_pending_cut_the_cloth_instances = _tension` and zeros
  Tension; a Base contributor on `Skill_Resolved` (matched on `subject_ID == owner_ID`) returns
  those instances at strength 1.0, consuming the pending count — the skill's own 90% scaling lives
  on `Cut_the_Cloth.tres`, not the contribution.
- **Sorcerer.** `OnSkillCast` sets `_echoes_for_this_cast` to the Instability held when the cast is
  Cataclysm, 0 otherwise; a Base contributor returns that many instances with its own `resolve`
  (`_OnSkillResolvedRepeat`), since each Echo's strength compounds by index
  (`REPEAT_FRACTION * ECHO_COMPOUNDING^i`) — genuinely the mechanic's own business rather than a
  flat `strength_multiplier`. The cast's Instability gain runs in `EndOfTurn`, after the cascade
  drains, so a gain past the maximum releases the Surge after the cast's own Echoes. A free basic has
  no `End_Turn`, so `OnFreeBasicResolved` settles its gain at once.
- **The Long Furrow.** A Base contributor returns 1 instance at `Magnitude()`, gated on the
  charge-span check already computed in `OnSkillCast`.
- **Borrowed Time.** A Base contributor on `Skill_Resolved`, gated on the holder carrying the buff
  and the cast skill carrying a `DamageEffect` (`_CastSkillHasDamageEffect`); its own `resolve`
  consumes the buff and calls `ResolveSkillEcho` at the buff's fraction, passing the event's
  `cast_context` so the replay inherits the cast's trait result, use count, consumed counts and
  consumed `DamageMultiplier` factors (repeated on the replay's first hit). A `Sole_Base`, it stays
  out of a cast where a Base contributed, and returns null on a skill whose trait answers
  `SkillHasOwnCascade` (Cataclysm, Cut the Cloth) whatever its Echo count; either way the buff stays held.
- **Comorbidity.** A Base contributor on `Debuff_Ticked`. Every debuff tick posts `Debuff_Ticked`
  (`StatusEffectResolver._PostDebuffTick`, called from both the natural tick path and
  `_ForceExtraDebuffTick`), carrying the tick's `distinct_debuff_type_count` and
  `repeating_source_ids` on the event — a plain Burning tick posts the event and the contributor
  returns null, resolving no Echo. When a `repeats_per_distinct_debuff`-flagged debuff (the Plague
  Doctor's Comorbidity) is present, the contributor returns `(distinct_count - 1) *
  repeating_source_ids.size()` instances, its `resolve` cycling through the source IDs so each
  source's own flagged debuffs re-tick independently at their own unmultiplied magnitude.

**Black Thread**, the one pure Extender: 1 instance, once per originating action (reset in
`OnSkillCast`), gated on `subject_ID == owner_ID` and the event concerning an enemy
(`_EventConcernsEnemyOf`) — self-only, never an ally's or enemy's own cascade. Extenders are
queried only for `Skill_Resolved` and need a Base, so it cannot inflate Comorbidity (`Debuff_Ticked`);
Mirror Coat and Overflow are deferred triggers, unreachable by any contributor at all.

**Golden Thread and the generic self-bonus.** `OnOtherAllySkillCast` (`Combat_Event.Other_Ally_Skill_Cast`,
dispatched at the start of `ResolveSkill`) grants Tension once, and `StartOfTurn` reopens the gain. The Herald's
self-bonus is a `SubscribeStrengthModifier` scoped to `origin_ID == owner_ID`, so it applies to
any Echo the Herald produces regardless of mechanic, not only Cut the Cloth's.

**Borrowed Time's grant side** is a `Combat_Event.Ally_Turn_Bar_Increased` hook, dispatched from
`BattleResolver._EmitTurnBarBump` via `Skills.DispatchAllyTurnBarIncreased` — the positive/ally
mirror of `Skills.TurnBarTithe`, gated on a positive fraction and the source and target being
allies. `TimeTitheTrait.OnAllyTurnBarIncreased` checks
`TurnPositions.GetSectionIndex(character_ID) -> int` (the bar's five sections, matching
`Game_Balance.NUMBER_OF_TURN_BAR_ZONES`; the base class returns `-1` for "unknown", the headless
default, which declines the grant rather than assuming aloneness) against every living ally of the
target — the trait's own owner included, since the alone-clause treats the Chronophage as an
occupant of its own section like anyone else.

**A one-turn buff surviving its own holder's next cast.** `Borrowed_Time` needed the same duration
trick `DamageMultiplier` buffs (Daunting Strength, Volatile Mixture) already use:
`StatusEffectResolver._IsBuffExpired` treats both kinds as `duration < 0` rather than `<= 0`, so the
start-of-cast decrement in `_TriggerExistingCasterBuffs` brings a 1-turn buff to 0 without expiring
it, leaving that same cast's own `Skill_Resolved` cascade the chance to consume it before natural
expiry would.

**The two previously-uncounted paths.** Lantern of the Standing Ward posts a `Zone_Triggered` event
(zone ID, affected character) with a Base contribution of 1 instance at strength 1.0, whose
`resolve` calls `ZoneResolver.ResolveZoneEffectEcho(zone_ID, character_ID, Magnitude())` directly —
a plain "resolve this zone against this character at this strength", with no bounds responsibility
of its own. `TriggerDebuffTicksEffect` posts a `Debuff_Tick_Forced` event per target; the Base
contribution for it is registered inline in `_RegisterDeferredTriggers` (`Debuff_Tick_Forced` has
no condition of its own, only the trigger), `resolve` is `_ForceExtraDebuffTick`. Both now consume
fan-out budget and no longer take Threefold Bite's non-Echo penalty.

### 7.9. Battle presentation timeline

`BattleResolver` stays headless and synchronous (see 7.8): every `CombatResult` of an action is
produced and applied to game state in one frame. The battle view decides when each is shown. A
released result drives all of its visuals together: combat text, bars (from the result's own
Health snapshot, 7.4), status icon, impact reaction and reaction effects (9.3), and death.

**Held results.** `Battle` sets `_holding_results` around `ResolveSkill` (in `ResolveTurn`) and
`BeginTurn` (in `StartTurn`), so `_on_resolver_result_produced` skips their results and the
returned batch is presented later. Turn-bar results (`Turn_Bar_Bump`, `Zone_Placed`,
`Zone_Triggered`, `Zone_Charges_Changed`, `Zone_Cleared`) present as they are produced even
while held: `TurnBarPositions` reads zone presence and marker positions from the turn bar node,
so the bar is combat state. Reagent, graft, Stun-turn, turn-bar-movement and debug results present
immediately.

**Effect scenes.** `SkillEffectScene` (`Scripts/Battle/skill_effect_scene.gd`, `Node2D`) is the
root of every effect scene. Its `AnimationPlayer` holds one animation whose method tracks call
`Impact(index)`, `CasterLunge()`, `PlayCastSound()`/`PlayImpactSound()` (the variant's cues),
`PlaySound(cue)` and `StartLoop`/`StopLoop` (loops stop when the animation ends). `anchor`
(`Caster`, `Caster_Feet`, `Target`, `Target_Feet`, `Target_Top`, `Field_Center`, `Caster_Marker` —
the `Marker2D` named by the scene's `anchor_marker` in the caster's trait visuals, the caster's
centre without one) places it and `aim_at_target`
rotates it toward the target; otherwise it mirrors to face away from the caster.
`variant_sprites` and `variant_particles` take an `EffectVariant`'s texture, particle texture and
tint, and a pooled instance restores its own look wherever the variant leaves a field null. A
`SkillPresentation` names the archetype scene, the variant, the spawn mode (`Per_Target`,
`Per_Target_Staggered`, `Field_Wide`, `Per_Effect`) and the stagger. `Per_Effect` serves a skill whose
effects each pick their own target (Prismatic Rain): `PresentationTimeline.PlanInstances` starts one
instance per top-level effect that produced a result, aimed at that effect's first result, and the
timeline keys those instances by effect index (`InstanceStart.instance_key`) instead of by target;
`SkillEffect.impact_index` picks the `Impact` marker that releases that effect's results.
A trait plays its own effect scene with `BattleResolver.EmitTraitEffect` (a `Trait_Effect` result
naming the archetype, reserved through `CharacterTrait._effect_archetypes`): the results before it
land at once, the rest when the scene ends. One emitted from `OnSkillCast`, before any skill effect
(`PresentationTimeline.CastTraitEffect`), plays ahead of the skill's own instances, which wait its
length.
`PresentationDefaults.ForSkill` returns a skill's own presentation or derives one from its
effects against `Data/Presentation/Presentation_Archetypes.tres`: a damage effect picks the
physical or arcane impact by its scaling attributes, otherwise the first heal, barrier, buff or
debuff effect picks its slot. A null slot means the skill shows no effect. The archetype
inventory lives in `Plans/Plan_Particle_Effects.md`.

**Release order.** `ActionPresentation` (`Scripts/Battle/action_presentation.gd`, one per action,
advanced by `Battle._process`) starts the instances (one per target, staggered for
`Per_Target_Staggered`, one for `Field_Wide`) and releases
`PresentationTimeline.ResultsForImpact` as each reaches a marker. A result whose target has no
instance releases at its own effect's impact on the final instance, a result outside any effect at
the final impact of the final instance, and an impact past the last marker counts as the last.
Only the first instance's lunge moves the caster. After the final impact, echoes release one
`Cascade_Triggered` bracket at a time, `BurstPacing.DelayForStep` apart, each with anything still
held from before it; then the remainder. With no instance (no presentation, the
`skip_skill_effects` setting, or no targets) the caster lunges as before, the results before the
first echo show at once, and echoes still pace. A start-of-turn cascade holds the turn in
`BattleState.Presenting_Turn_Start` until it is released. Every release flushes the combat text
queue, so numbers land with their bars.

**Status effects.** Every status has an effect: `StatusEffectData.effect_archetype` and
`effect_variant`, or the `status_effect` default (`status_icon_burst.tscn`) showing its icon. A
status that deals damage or heals is `Effect_Moment.Triggered` and plays its effect on each result
naming it in `triggered_by` (7.4), at the character hit or healed; every other status is
`Applied` and plays on each `Status_Applied`, refreshes included. Every `Status_Applied` also plays
the `buff_applied` or `debuff_applied` reaction row (9.3).

**Echo effects.** A skill echo's `Cascade_Triggered` names the cast skill (7.8), and the view
replays that skill's effect on the action's targets. A status echo is a re-tick naming the status,
so it plays the status's own effect. Both scale by `BurstPacing.EffectScaleForStep` through the
cascade.

**Effect pool.** `BattleEffectLayer` (`Battle_Effect_Layer` in `battle.tscn`) reserves every effect
scene at `Battle.Init`: each skill archetype (phase 2 skills included) once per possible target,
each skill and `Triggered` status effect enough times to overlap echoes at
`BurstPacing.MINIMUM_DELAY` pace, each status effect once per combatant, and each reaction
archetype once per combatant. Instances stay hidden until played and are never freed
during battle.

**Escalation curve.** `BurstPacing` (`Scripts/Battle/burst_pacing.gd`, static functions only) maps
an Echo ordinal to a per-item spawn delay, text scale, spawn-pop overshoot, color shift toward red,
and echo effect scale, each independently bounded (`DelayForStep` floors at `MINIMUM_DELAY`,
`ScaleForStep` caps at `MAXIMUM_SCALE`, `OvershootForStep` caps at `MAXIMUM_OVERSHOOT`,
`EffectScaleForStep` caps at `MAXIMUM_EFFECT_SCALE`,
`ColorForStep` clamps to `Color.RED` from `FULL_RED_STEP` on). Step `0` — outside any cascade —
returns each function's unescalated base value, so ordinary combat text is unaffected. The ordinal
is bounded by construction: `Battle._cascade_instance_ordinal` increments once per
`Cascade_Triggered` result (`Battle.PresentResult`, `Scripts/Battle/battle.gd`),
which is itself bounded by `CascadeResolver.MAX_CASCADE_INSTANCES_PER_ACTION`.

**Spawn queue.** `BattleUI` (`Scripts/UI/Battle_UI/battle_ui.gd`) already queued combat text and
released it one pooled `CombatEffectText` at a time; this layer makes that release rate a function
of the curve instead of a fixed constant. `SpawnCombatText` takes the ordinal as a defaulted fourth
argument, stamped onto the queued `CombatEffectText`. On release, `ApplyEscalation` sets the text's
color and — via the Label's font size override, independent of `LabelContainer.scale` — its settled
size, before the animation plays; the next release is scheduled by `BurstPacing.DelayForStep` for
that instance's ordinal rather than a fixed interval. `LabelContainer.scale` itself carries a
separate, transient spawn-pop tween built in `CombatEffectText.Animate()`: it grows from near-zero
past the settled size to `BurstPacing.OvershootForStep(escalation_step)`, then settles back to
`Vector2.ONE` and holds until the scene animation's fade/shrink takes over — so a deeper cascade
instance punches in harder on top of being larger and redder. The scene's
`Damage_Number_Animation` (`Scenes/ui/Battle_UI/Damage_Number.tscn`) no longer keys
`LabelContainer:scale` itself; it retains only the modulate fade and the `remove()` method track
that defines the 2.0s lifetime.

**Turn gating.** `Battle._AdvancePresentation` counts down `_presentation_deadline`
(`PRESENTATION_DEADLINE`, 2.0s, plus the longest instance's `Length()` and its stagger when the
action has an effect) and finishes once the `ActionPresentation` is done and the text queue has
drained. At the deadline it flushes both, stopping the instances. `Resolving` then calls
`CompleteTurn()` and `Presenting_Turn_Start` calls `ContinueTurn()`, so the battle-over check runs
after everything is released.

Coverage: `test_combat_result_presentation_stamps.gd`, `test_presentation_timeline.gd`,
`test_action_presentation.gd`, `test_presentation_defaults.gd`, `test_result_reactions.gd` and
`test_burst_pacing.gd`.

### 7.10. Burst reachability scoring

Answers Concept Document 1.1.2's actual question — what burst can a given team reach — as an
executable function instead of a per-entry channel tag or a hand-computed sample. Four files,
each with one job:

* **`Scripts/Debug/kit_contribution_manifest.gd`** (`KitContributionManifest`) — a `const`
  dictionary, one entry per `Types.Role` passive plus its three skills, stating what the kit can
  put on the table by burst time: the `CombinedDamageModifier` bucket key it lands in (or `""` for
  Channel 1 or a pure Enabler), its magnitude at Legendary rarity, a stack cap, its
  `Contribution_Class` (`Channel1`, `Channel2`, `Channel3_Cascade`, `Enabler`), a precondition, a
  `file.gd:line` citation, and — on an Enabler entry that grants a teammate a modifier-bearing
  status (Tactician's Fatal Flaw, Thief's Cut Purse, Scholar's Expose Fallacy) — an optional
  `granted_status` field (`bucket_key`, `magnitude`, `per_debuff_anchored`, `citation`) carrying
  the magnitude the grant contributes once it lands, since that value lives on the status's own
  `StatusEffectData` resource rather than the granting entry's own bucket. Derived by reading the
  code, not `Concept_Document.md` 3.1.3/3.2.4.2 — where the two disagree, the disagreement is
  recorded in the entry's precondition text (and, where it affects a design claim rather than only
  an implementation detail, corrected in the Concept Document directly — see 3.1.3's Architect and
  Lancer entries, and 3.2.4.2's Thief entry). To add a new or reworked kit: add one entry with
  these fields, including `granted_status` if the kit grants a teammate a modifier-bearing status;
  nothing else reads the Concept Document's tags, so the entry is the only edit needed.
* **`Scripts/Debug/burst_reachability.gd`** (`BurstReachability`) — given three `CharacterPreset`
  instances and nothing else, enumerates every damaging skill on the team as a candidate burst
  resolution, composes the manifest's reachable contributions at each through a real
  `CombinedDamageModifier`, and ranks candidates by contrast ratio. `ScoreTeam` takes an optional
  `p_manifest` parameter (defaulting to `KitContributionManifest.MANIFEST`) so a hypothetical kit
  change can be modeled by passing a duplicated, modified copy — the mechanism Phase 6 prescription
  modeling uses; nothing mutates the real manifest. Five contract quantities are reported per
  candidate — combined modifier product, burst contrast ratio (split into a base term and a
  modifier term, so a skill cannot pass Concept Document 1.1.6's rejection test purely by having a
  fatter Channel-1 base), total contrast ratio, combined contrast ratio (the ranking key), and a
  critical-strike factor — read straight off the real `CombinedDamageModifier.Product()` and
  `Skills.MitigatedDamage` rather than a third mirror of either. The crit factor is an EXPECTED
  VALUE (`1 + (crit_chance/100) * (crit_damage_multiplier - 1)`), mirroring
  `battle_resolver.gd`'s own crit roll and multiplier formula (Concept Document 3.2.1 #4) but as an
  expectation rather than a per-roll ceiling, since the scorer has no battle to roll a crit
  against; an always-crit ceiling would make crit CHANCE sources (Appraiser's Flaw Analysis, Keen
  Edge, its own base 30) contribute nothing to any score. Crit stays outside
  `CombinedDamageModifier`, matching the real resolver's own crit-before-`Product()` ordering, and
  is blended per skill by `DamageEffect.allow_critical` share. Because a caster's crit factor is
  symmetric between a candidate's burst skill and its basic-skill baseline, it cancels out of
  contrast ratio for any skill where every `DamageEffect` allows crit (true of every current
  `.tres`) — it becomes visible in the reported `crit_chance`/`crit_damage_multiplier`/
  `crit_factor` fields and in ranking wherever that symmetry breaks (`allow_critical = false`).
  Boss Knowledge (which blunts crit damage) is read off
  `BlowoutCalibration.REFERENCE_PROFILES[0]`'s own 4th tuple element. Each candidate's effective boss Defence is computed the same two-step way
  `battle_resolver.gd` does — a team-reach shred first, then a caster-side base-referenced ignore
  off the unshredded reference — from the manifest's own `defence_ignore`/`defence_reduction`
  fields (documented in `kit_contribution_manifest.gd`'s own header). Also enforces the shared
  eight-status cap (`GameBalance.MAX_STATUS_EFFECTS`,
  reporting which buckets were dropped rather than silently scoring them), per-trait stack
  ceilings, Echo bounds, and an `ENABLER_FLOOR` below which a team is marked
  non-viable and excluded from ranked output (currently `0`; the right value is a design call for
  once curated teams exist). Six stated simplifications, all documented at the top of the file:
  uncapped per-instance sources are scored at exactly one instance; caster attributes are each
  preset's base values plus manifest-granted one-shot buffs, with no accumulated trait mutation; a
  `gated_bonus`'s precondition is assumed satisfied and surfaced on `assumed_gates`; zone-trigger
  damage is scored from its enemy-facing payload only; and a caster-side crit buff is excluded from
  the shared status cap while a target-side crit facet debuff is scored as granted regardless of
  the boss's own state.
* **`Scripts/Debug/team_corpus.gd`** (`TeamCorpus`) — the curated teams: three presets, a `Tier`
  (`Intent`, `Plausible_But_Wrong`, `Control`), and the team's payoff, setup, protection and
  sequence, per row. The scorer derives the bursting champion and skill unless a row pins them.
  The scorer reads this file and nothing else knows it exists.
* **`Scripts/Debug/blowout_calibration.gd`** (`BlowoutCalibration`) — the calibration harness for
  Concept Document 1.1's contrast targets, gained one public entry point:
  `ContrastRatioForFactors(p_factors: Array[float], p_scaled_aggregate: float, p_defence: float)`,
  generalizing the file's former uniform `pow(size, count)` shortcut to an arbitrary,
  heterogeneous factor list — e.g. a composed team's mixed bucket values. `burst_reachability.gd`
  does NOT call this; it calls `Skills.MitigatedDamageUnrounded` directly against its own
  already-composed `CombinedDamageModifier.Product()`, which is a single factor rather than a
  list of factors. `Skills.MitigatedDamage` itself now wraps an unrounded `float`-returning core,
  `MitigatedDamageUnrounded`, with its existing `int(ceil(...))` — both `blowout_calibration.gd`'s
  own `_Damage` and `burst_reachability.gd` call the unrounded core directly, since both compose
  ratios of ratios and rounding each intermediate value first would introduce a quantization
  artifact the real single-roll formula does not have. The file's own five reports (baselines,
  placement comparison, factor requirements, Defence-ignore sweep, health implications) are
  unchanged by the split — verified by diffing the pre-split output against the post-split one.

**Entry paths.** `BurstReachability.ScoreTeam` constructs `Character` via `Character.new()` and
`InstantiateNew`, which requires the `main` autoload to be resolvable — a bare
`godot --headless -s Scripts/Debug/some_script.gd` SceneTree entry fails this, because a custom
main-loop script's own static dependency graph compiles before autoloads are available.
`blowout_calibration.gd` itself now also hits this: `Skills.MitigatedDamageUnrounded`
transitively pulls in `Character` through `Skills`'s other static helpers, so its bare `-s` entry
path (still documented in the file's own header as a historical note) no longer compiles either.
Anything that calls `ScoreTeam` or `Skills.MitigatedDamageUnrounded` — the unit tests and the
three manual scripts below, including `blowout_calibration_report.gd` — therefore runs through
GUT (`addons/gut/gut_cmdln.gd`), a different bootstrap path where this resolves cleanly, not
through a bare `-s` script.

**Manual scripts** (`Tests/manual/`, run explicitly, not part of the default `Tests/unit/` suite):
`team_corpus_sweep.gd` scores every corpus row plus a full `C(20,3) = 1140`-team sweep of the
roster, reporting the distribution's median, 90th percentile, and maximum combined-modifier
product — the direct measurement of whether team choice matters at all — and the single best
team's bucket decomposition as the roster's current ceiling. Both sweep scripts list the *full*
known preset roster and reduce it through `TeamSweep.DedupeByRole`
(`Scripts/Debug/team_sweep.gd`) before scoring — several presets can field the same Role (same
trait, same three skills; e.g. `Centaur_Lancer.tres` and `Knight.tres` both field Lancer), and
burst reachability is a property of the Role's kit, not of the preset fielding it, so scoring
more than one preset per Role would only add duplicate-kit teams to the distribution.
Deduplicating at run time rather than hand-curating the preset list means a future preset
sharing an existing Role is excluded automatically. `prescription_sweep.gd` re-runs that
same full sweep against four modified copies of the manifest (never the real one), reporting each
prescription's effect on the median as well as the ceiling, since a prescription that lifts both
equally fails Concept Document 1.1.3's realisation requirement even if it reaches the target.
`blowout_calibration_report.gd` runs `BlowoutCalibration`'s five reports (now `static`, callable
without instantiating a `SceneTree`) through the same GUT entry path, since the bare `-s` path
documented in the file's own header no longer compiles (see "Entry paths" above).

---

## 8. Character progression

`LevelSystem` (`Scripts/Character/level_system.gd`, static) owns all progression math.

- **Experience curve** — `GetExperienceRequirement(level)` implements
  `round((level / EXPERIENCE_FACTOR)^EXPERIENCE_EXPONENT * EXPERIENCE_CONSTANT_1
  + EXPERIENCE_CONSTANT_2 * level + EXPERIENCE_CONSTANT_3)` from `Game_Balance`.
- **Level up** — `AddExperience` adds XP and loops `LevelUpReward` while the threshold is met.
  `LevelUpReward` raises Health by a flat 2, then distributes
  `LEVEL_UP_POINTS_TO_DISTRIBUTE + floor(level^1.1)` points randomly, weighted by the character's
  `AttributeWeightPreset` (built into a cumulative-weight table for weighted sampling).
- **Opponent scaling** — `SetOpponentLevel(character, level)` raises an enemy to the
  encounter level, distributing points proportional to each attribute's current share of the
  total. Speed scales faster (`+level*2`) than other attributes (`+(level*3)^1.1`).

Test coverage for these formulas is described in `Test_Design_Document.md` (`test_level_system.gd`).

---

## 9. Trait hook system

Character special abilities are implemented as an **event-hook system**, the project's primary
extension point for bespoke behavior.

`CharacterTrait` (`Scripts/Character/character_traits/character_trait.gd`, `extends Resource`) is
the base class. It declares an `_execution_steps: Dictionary[Types.Combat_Event, Callable]` map and
provides default (no-op, debug-printing) implementations of each hook. The combat hooks are
**logic-only**: they mutate trait/`Character` state and report effects through the
`BattleResolver` they receive (`GetStatusResolver().ApplyBuff`/`RemoveBuff`, `EmitTraitText`,
`GetRandom`, `GetTurnPositions`, …), never through UI types:

| Hook | `Combat_Event` | Fired when… | Returns |
|---|---|---|---|
| `ResetForBattle()` | — (unconditional, not gated by `_execution_steps`) | during `Battle.Init`, before `StartOfBattle`, on every hook source | — |
| `StartOfBattle(owner_ID, resolver)` | `Start_Combat` | during `Battle.Init`, once per character; also re-fires mid-battle when a graft lands on a symbiote | — |
| `StartOfTurn(owner_ID, resolver)` | `Start_Turn` | in `BeginTurn` for the active character, after their status ticks, if alive | — |
| `EndOfTurn(owner_ID, resolver)` | `End_Turn` | at the end of `ResolveSkill` | — |
| `OnSkillCast(owner_ID, target_IDs, skill_name, caster_attributes, resolver)` | `Skill_Cast` | at the start of `ResolveSkill` | `TraitSkillResult` |
| `OnDefend(defender_ID, defender_attributes, characters)` | `Defend` | when snapshotting a target's attributes | — |
| `OnDamageTaken(owner_ID, resolver)` | `Damage_Taken` | before damage lands; returns the incoming-damage multiplier | `float` |
| `OnDeath()` | `On_Death` | when a character drops to 0 HP (logic reset) | — |
| `OnReagentConsumed(consumer_ID, reagent, resolver)` | `Reagent_Consumed` | in `ResolveReagent`, for non-binary reagents only; returns an additive potency contribution (0.0 base) | `float` |
| `OnCriticalHit(owner_ID, target_ID, resolver)` | `Critical_Hit` | in `_ResolveDamage`, after a critical hit lands, on the caster's trait | — |
| `OnDamageDealt(owner_ID, target_ID, amount, resolver)` | `Damage_Dealt` | in `_ResolveDamage`, after damage lands (unconditionally, not only on a crit), on the caster's trait | — |
| `OnAllyAttackLanded(owner_ID, attacker_ID, target_ID, resolver)` | `Ally_Attack_Landed` | in `_ResolveDamage`, once a damaging effect is past the Premonition miss check, after the hit's persistent damage factors are read and before any Health loss, on every living ally of the attacker, the attacker included | — |
| `OnAllyDeath(owner_ID, dead_ally_ID, resolver)` | `Ally_Death` | in `_HandleDeath`, on every living ally of the character who just died | — |
| `OnOtherAllyDamageTaken(owner_ID, damaged_ally_ID, resolver)` | `Other_Ally_Damage_Taken` | in `_ResolveDamage`, polled on the target's living allies before mitigation; returns the fraction of the incoming hit this owner redirects to itself (0.0 base) | `float` |
| `TakesOtherAllyDebuffTurn(owner_ID, ally_ID, resolver)` | `Other_Ally_Debuff_Landed` | in `CastDebuff`, once an enemy's debuff has landed with at least 2 turns on the owner's ally; true takes 1 turn of it through `ApplyDebuff` (Shield Wall) |
| `OnFreeBasicResolved(owner_ID, resolver)` | `Free_Basic_Resolved` | in `ResolveFreeBasic` once the basic's effects finish and the owner is alive (Premonition's counter, Bar Fight) |

`StartOfBattle`'s `owner_ID`/`resolver` parameters were added specifically so traits can subscribe
to resolver signals (`resolver.result_produced`) or apply battle-start status effects (e.g. the
Cultist's Vessel) before the character's own first turn — a lazily-initialized equivalent would
miss events that fire before then. Because it re-fires mid-battle for a symbiote gaining a graft,
it cannot double as a reset: a hook source holding battle-scoped state (a `RelicEffect` in
particular, since it is duplicated once at item creation and outlives every battle) clears that
state in `ResetForBattle()` instead, the one hook every source receives unconditionally and
exactly once per battle.

One **view hook** complements them: `RefreshVisuals(character_repr)` repaints the trait's icons,
tooltips, and battlefield effects (e.g. sprite echoes) from current trait state. The battle scene
calls it after `StartOfBattle` and after every resolved action; the resolver never does.

A concrete trait subclasses `CharacterTrait`, registers the events it cares about in
`_execution_steps`, and overrides the matching hooks.

`Character.HookSources() -> Array[CharacterTrait]` is every hook source a character carries: its
own `_trait` (if any) followed by each equipped item's `RelicEffect`
(`Scripts/Character/character_traits/Relics/relic_effect.gd`, `extends CharacterTrait`, read off
`_held_items` through `ItemCollection`). `Skills.ActiveHooks(character, event) -> Array[CharacterTrait]`
filters that list to the sources whose `_execution_steps` holds `event`; a call site iterates it
rather than firing a single trait, so a trait only pays for the hooks it opts into and a Relic
reaches every hook the same way its wearer's trait does. A hook returning a value composes across
however many sources fired: `Skills.OutgoingDamageBonus`/`IncomingDebuffDurationBonus`/
`OutgoingDebuffDurationBonus` sum; `Skills.OutgoingDefenceIgnoreFactor`/`DamageTakenMultiplier`/
`IncomingHealMultiplier`/`TargetingPriorityMultiplier`/`IncomingZoneEffectMultiplier`/
`IncomingHealthLossMultiplier` multiply — the last read in `BattleResolver._ApplyHealthLoss`, so it
covers ticks and trait damage as well as hits (the Hue-Eater's Translucent);
`Skills.DebuffsCannotBeResisted(character, owner_ID, target_ID)`/`BlocksForwardTurnBarBump` are
true if any source says so — the former takes the debuff's target as well as its owner, since a
source's opinion can be scoped to one target rather than blanket (Signatory's Seal's first-N-per-
enemy guarantee); `Skills.AppliedStatusValue`/`AppliedBuffValue` take the first source with a
non-negative opinion, the debuff- and buff-side halves of the same override pattern;
`Skills.DispatchSkillCast` merges every source's own `OnSkillCast` `TraitSkillResult` (damage
multiplier and turn-bar bump add, trait riders union). `Skills.RewardMultiplier(fielded_team)`
takes the single largest `GetRewardMultiplier()` across every fielded character's own hook
sources, applied to `LootManager.DistributeRewards`'s budget before rewards are rolled.

`GetBaseDefenceIgnoreRate`, `BrewReagentKey`, `GetBrewPotencyBonus`, and
`GetIncomingSingleTargetRedirectChance` stay read off `_trait` only, unconditionally, relying on a
no-op base-class default instead of an opt-in guard — `BrewReagentKey`/`GetBrewPotencyBonus` are
called once per character during `Battle.Init`'s `StartOfBattle` loop so the Alchemist's Fresh
Batch passive can add a brewed slot to the `ReagentLoadout` (section 7.7) without `Battle.gd`
needing an Alchemist-specific branch.

`OnSkillCast` returns a `TraitSkillResult`
(`Scripts/Character/character_traits/TraitHookResults/trait_skill_result.gd`) carrying a
`_damage_multiplier` and `_turn_bar_bump`, which `ResolveSkill` folds into the damage and turn-bar
calculations. Example: the Tidal Corsair trait
(`Scripts/Character/character_traits/CharacterSpecificTraits/tidal_corsair_trait.gd`) accumulates
stacks as skills are cast and, on its finisher, consumes them to return amplified
damage/turn-bar values.

Traits that deal damage outside the casting skill's own resolution (e.g. the Sorcerer's Surge,
`Scripts/Character/character_traits/CharacterSpecificTraits/sorcerer_trait.gd`) call
`BattleResolver.ResolveTraitDamage(caster_ID, target_IDs, caster_attributes, damage_scaling,
allow_critical := true)`. It calls `_ResolveDamage` directly with the given `damage_scaling`
dictionary (no `Skill` or `DamageEffect` involved) and routes each target through the same
mitigation, `Damage_Taken` hook, and death handling as normal skill damage — `allow_critical =
false` skips the crit roll without touching any other part of the shared path, so a trait effect
can never crit while still mitigating and killing normally.

**Buff manipulation:** two more unconditional query getters, the same category as
`GetOutgoingDamageBonus`/`GetIncomingDebuffDurationBonus` above.
`CharacterTrait.GetAppliedStatusValue(owner_ID, target_ID, debuff_type, resolver) -> float`
(default `-1.0`, no opinion) is read in `ApplyDebuffEffect.Resolve` before a debuff is cast; a
non-negative return becomes the new debuff's value instead of the usual snapshot/template value.
`StandingRecordTrait` overrides it for `Sanction` only, returning
`GetInfractions(target_ID) * _rate_per_infraction` — this is Sanction's magnitude source
(section 3.2.3.2) going live; every other debuff type still falls through to the existing
`SnapshotStatusValue` path. `CharacterTrait.GetAppliedBuffValue(owner_ID, target_ID, buff_type,
resolver) -> float` is the buff-side twin, read in `ApplyBuffEffect.Resolve` the same way; Relics
that strengthen a buff they apply (The Even Tread, Prism of Small Favors) read
`StatusEffectResolver.SnapshotStatusValue` themselves to get the un-amplified base before scaling
it, rather than duplicating the registry lookup.

`CharacterTrait.GetConditionCount(owner_ID, target_ID, source: Types.Trait_Count_Source,
resolver) -> float` (default `0.0`) is the shared answer to two different questions: a
`DamageEffect`'s `bonus_per` count (see [Section 7.4](#74-skill-resolution-battleresolverresolveskill))
and a `SkillCastContext.ConditionMet` condition test. It has no opinion of its own on which source
it is answering — a concrete trait matches on `source` and returns 0 for anything it does not
recognize. `StandingRecordTrait` (Citation, Signed Writ) answers two:
`Trait_Counter_On_Target` (Infraction count × the trait's own rarity-scaled rate — the skill
states *that* it scales, never the rate) and `Trait_Counter_Raw_On_Target` (the plain Infraction
count, always what `Skill_Condition`'s member of the same name reads, regardless of which
`Trait_Count_Source` member shares its name); it returns 0 for `Trait_Condition`, which is instead
answered by the Jester's `DoubleTheFunTrait`, tracking `_avoided_since_last_turn` — set on a
successful avoidance and cleared on the Jester's own `End_Turn` — for Pratfall Sting's conditional
bonus. `LancerTrait` answers `Turn_Bar_Section_Span` — the inclusive turn-bar section count between
the Lancer and Rending Charge's target, cached at cast (`OnSkillCast`) and multiplied by the
trait's own rarity-scaled rate, the same "skill states that it scales, trait states the rate"
split as `Trait_Counter_On_Target`.
Both getters are consulted from inside the effect loop (see
[Section 7.4](#74-skill-resolution-battleresolverresolveskill)), not gated by `_execution_steps`,
the same "always polled" shape as the rest of this getter family — `CharacterTrait`'s `Get*`,
`Blocks*`, `Denies*`, `Suppresses*` methods and `DebuffsCannotBeResisted`, all required to be pure
(no state of their own; `Tests/unit/test_trait_contract.gd` asserts this for every shipped trait,
graft and Relic).

`CharacterTrait.GetAppliedAttributeAmplification() -> float` (default `0.0`) is a further
unconditional getter in the same family, read once per applied status rather than per effect:
`Skills.AppliedAttributeAmplification(source_ID, characters, sides)` sums every hook source's own
value across the source's own living side (so a second amplifying teammate, or a Relic's own
amplification, adds onto the rest) and
`StatusEffectResolver._InsertOrRefresh` stamps it into the status instance's own `trait_riders` under
`&"attribute_amplification"` at apply time, covering both the new-instance and refresh paths.
`Skills.ApplyAttributeModifiers` reads the stamp and adds it onto the modification's own percentage
before the attribute math, for every attribute but Critical Chance and Critical Damage.
`FieldOfStudyTrait` (the Scholar's passive) overrides it unconditionally; `QuorumBellRelic` overrides
it conditionally, caching whether a zone stands on the turn bar each `StartOfTurn` since the getter
itself takes no resolver to check live.

A further category reaches past the hook's own owner to every living member of that owner's side,
the owner included: `Skills.CritChanceOverflowRate`, `TeamCooldownlessDamagePenalty`,
`AllyDeniesCriticalHits`, and `TeamBarrierMultiplier` each walk `CombatSides.AlliesOf(...).
AliveMembers(...)` and poll every member's own `HookSources()`, rather than only the ID passed in —
the shape a compositional drawback needs to tax or deny the wearer's whole team, not just the
wearer's own cast. `CharacterTrait.GetTeamCooldownlessDamagePenalty() -> float` (default `0.0`,
summed) is subtracted from `Skills.DispatchSkillCast`'s merged damage multiplier whenever the cast
skill carries no cooldown, for whichever character casts it (Quorum Bell). `DeniesAlliesCriticalHits()
-> bool` (default `false`, any-true) gates the crit roll in `BattleResolver._ResolveDamage` for
every ally but the trait's own owner (The Even Tread). `GetTeamBarrierMultiplier() -> float`
(default `1.0`, product) is read by `BarrierEffect.Resolve` and `Skills.ApplyBarrierZone` against
the Barrier's target, covering both the skill-cast and zone paths a Barrier can be granted through
(The Frayed Hour). `CharacterTrait.GetTeamReagentPotencyBonus(owner_ID, resolver) -> float`
(default `0.0`, summed) follows the same shape: `Skills.TeamReagentPotencyBonus` walks the
consumer's own side and is added into `BattleResolver.ResolveReagent`'s potency alongside the
consumer's own `OnReagentConsumed` contribution, so a compositional drawback can tax any
teammate's reagent, not only the wearer's own (Lantern of the Standing Ward).

`CharacterTrait.SuppressesOwnCriticalHit(owner_ID, skill_name) -> bool` (default `false`,
any-true) lets a trait deny a critical hit for one named skill of its own owner's, read by
`DamageEffect._AllowCritical` alongside `allow_critical`'s own `.tres` export (The Long Furrow's
drawback on Rending Charge) — the catalog's one hook keyed to a skill name rather than a mechanic.

**What counts as an Echo.** Every Echo resolves through `CascadeResolver`'s own per-instance loop
(`_ResolveEvent`/`_ResolveContributions`) — skill repeats (Cut the Cloth, the Sorcerer, The Long
Furrow, Borrowed Time), status re-ticks (Comorbidity, a forced debuff tick), and zone re-triggers
(Lantern of the Standing Ward) alike, per the governing rule in 7.8. A successful
`BeginEchoInstance` call increments the action's Echo ordinal, opens the Echo scope, and emits the
`EmitBurstInstance` marker the battle view escalates burst text from. `IsResolvingEcho() -> bool`
and `EchoOrdinalThisAction() -> int` are the single answer to "is this damage an Echo, and which
one of this action" — the pair Threefold Bite reads. The ordinal resets with
`CascadeResolver.ResetForNextAction()` at batch depth 0.

`BattleResolver.BeginEchoInstance(mechanic_key, subject_ID, trigger, depth := 0,
strength_contributions := {}) -> bool` is the single choke point `CascadeResolver` calls, refusing
past `MAX_CASCADE_INSTANCES_PER_ACTION`. `depth` left at its default `0` means "one deeper than
`CurrentEchoDepth()`"; `CascadeResolver` passes `p_event.depth` instead, so a drained event keeps
its stamped depth. `BattleResolver._echo_depth` holds the currently-resolving instance's depth,
saved and restored by
`BeginEchoInstance`/`EndEchoInstance` across nesting, and is what `CombatResult.cascade_depth` is
stamped from in `_Emit`.

`Types.Combat_Event.Zone_Used`/`CharacterTrait.OnZoneUsed(owner_ID, user_ID, zone_ID, resolver)`
fires from `ZoneResolver.TriggerZones` whenever any zone spends a charge, for every zone type —
not only `Skills.ApplyBarrierZone`, which no longer fires it itself. A zone ID is a turn-bar
section, reused once the zone standing in it clears, so a trait keying per-zone state off one
registers it on `OnZoneConstructed` rather than on first use: re-registration is what separates a
later zone in that section from the one before it (Lantern of the Standing Ward).

`ZoneResolver.ResolveZoneEffectEcho(zone_ID, character_ID, strength_multiplier)` re-resolves a
zone's own `on_trigger` effects against one character at a fraction of their normal strength — the
zone-side counterpart to a skill repeat's Echo, and the one entry point a trait uses rather than
assembling a zone `SkillCastContext` itself. `_ResolveZoneEffect`'s `p_strength_multiplier` scales
both `zone_magnitude` (what every status and turn-bar zone effect reads) and
`zone_strength_multiplier` (what `DamageEffect` and `BarrierZoneEffect` read), since a scaled repeat
owes the same fraction whatever kind of effect the zone carries. `Skills.ApplyBarrierZone`'s
`p_magnitude_multiplier` (default `1.0`) is how the Barrier arm receives it.

`CharacterTrait.BlocksIncomingDebuffType(debuff_type) -> bool` (default `false`, any-true) is
checked against the target in `StatusEffectResolver.ApplyDebuff`/`CastDebuff` alongside the existing
Sequence-Lock guard, letting a trait refuse specific debuff types outright rather than only
resisting them probabilistically (The Solvent Mark shields its own four amplified types).
`Skills.DisplayedAttributeModifierFraction(data, value, trait_riders) -> float` is the read-only
counterpart consulted by `_EmitBuffApplied`/`_EmitDebuffApplied` when stamping `CombatResult.fraction`
(see the Sea Legs `{percent}` token above), so a status's own description reads the amplified number
rather than the `.tres`'s flat one. `Skills.IsAmplifiableKind` widens the stamping gate (and this
display check) to `MaxHealthAttributePercent` (Vigor) on top of `IsAttributeModifierKind`'s own three
kinds — Vigor's own max-Health math lives in `BattleResolver._MaxHealth`, entirely outside
`ApplyAttributeModifiers`/`GetEffectiveAttributes`, so it reads the `&"attribute_amplification"` rider
directly off the buff rather than through that shared path.

**The Bloodmage's missing-Health surface.** `Trait_Count_Source.Wounded_Allies` is answered
directly in `DamageEffect._Count` rather than through `GetConditionCount`, since the count (living
allies of the caster, caster excluded, below half their own max Health) is world state, not
trait state. Two `StatusEffectData.MagnitudeKind` values —
`HolderMissingHealthDamagePercent` (Sanguine Pact: the holder's own missing Health raises the
holder's own outgoing damage) and `AttackerDamagePerHolderMissingHealth` (Hemorrhage: the target's
own missing Health raises any attacker's damage against it) — share one computation
(`StatusEffectResolver._MissingHealthDamageFactors`, called from
`_ContributePersistentCasterFactors` alongside the existing Opportunist read), each keyed to its
own status type name so the two stack as distinct `CombinedDamageModifier` buckets rather than one.
Sanguine Pact's read is skipped while `IsResolvingEcho()`.
A third field, `StatusEffectData.attacker_damage_value_multiple` (Sanction), contributes a debuff's
own snapshotted value as a fixed multiple into the same kind of `CombinedDamageModifier` bucket,
independent of `magnitude_kind`, via a sibling `StatusEffectResolver._DebuffValueDamageFactors` read
from the same `_ContributePersistentCasterFactors` call site.
A new `StatusEffectData.damage_redirect_to_applier_fraction` field (Sanguine Pact) lets
`Skills.FindDamageRedirect` check the target's own buffs, by applier `source_ID`, ahead of the
existing ally-trait sweep (Shield Wall) — a status-named redirect takes precedence over a
positional one. `CharacterTrait.GetOutgoingRestorationMultiplier(owner_ID, resolver) -> float`
(default `1.0`) is a new unconditional getter, the same category as `GetIncomingHealMultiplier`,
read by `HealthChangeEffect`'s heal branch and `BarrierEffect` so Hemoclarity's curve scales the
Bloodmage's own healing and Barrier grants.

---

## 10. Collections and the save system

### 10.1. Collections

`CharacterCollection` (`Scripts/Character/character_collection.gd`) and `ItemCollection`
(`Scripts/Gear/item_collection.gd`) are `Node`s owned by `Main_Instance`. Each holds a dictionary
keyed by an auto-incrementing instance ID (`Dictionary[int, Character]` / `Dictionary[int, Equipment]`)
and exposes `Serialize()` / `Deserialize()`.

`ReagentCollection` (`Scripts/Gear/reagent_collection.gd`) is likewise owned by `Main_Instance`
and in the saveable group, but holds a `Dictionary[String, int]` of owned counts keyed by the
`ReagentRegistry` identifier string rather than an instance-ID dictionary, since reagents are
fungible (no per-instance state). `Deserialize` tolerates both pre-reagent saves (missing data)
and stale keys no longer in `ReagentRegistry.REAGENTS`.

`ShopHandler` (`Scripts/Worldview/shop_handler.gd`) is likewise owned by `Main_Instance` and in
the saveable group. It holds the six current stock entries plus a restock anchor and a Fortune's
Favor purchase timestamp, both wall-clock unix seconds so restock and cooldown state survive
offline time (`Concept_Document.md` 3.6.4). Standard gear stock draws from the current act's
`gear_pool`; Relic stock from every Relic.

`TallyBoardHandler` (`Scripts/Worldview/tally_board_handler.gd`) mirrors `ShopHandler`'s shape:
owned by `Main_Instance`, in the saveable group, holding its three current champion offers plus
a restock anchor in wall-clock unix seconds (`Concept_Document.md` 3.6.3).

`QuestBoardHandler` (`Scripts/Worldview/quest_board_handler.gd`) has the same shape, with one
board per Act keyed by the Act's resource path. A board holds its posted quests (the quest `.tres`
path, active flag, note position and seed) and a restock anchor; each Act's `QuestBoardData`
holds the interval, maximum and quest pools (`Quest_Design.md`).

### 10.2. Save format and ordering

`SaveManager` (`Scripts/Worldview/save_manager.gd`) implements **group-based serialization**.
Saveable nodes join the `"saveable"` group (`GROUP_SAVEABLE`); on `Save(slot)` the manager walks
the group, calls each node's `Serialize()`, attaches a metadata block, and writes the whole thing
as JSON to a temporary file. It then renames a readable `user://profile_<slot>.save` to its
`.backup` and the temporary file to the slot. A slot exists if either file does; `Load` and `GetSlotMetadata` read
the backup when the slot file is missing or unreadable.

`Load(slot)` parses the JSON and deserializes with a deliberate ordering constraint: **items load
before characters**, so that gear referenced by a character's `_held_items` already exists in the
`ItemCollection` when the character is restored. `_deserialize_group_by_type` is used to force this
order, and remaining saveable nodes are deserialized afterward.

Both `Save(slot)` and `Load(slot)` return `bool` (`false` on a failed write, or on a slot with no
readable file) so callers can report success or failure to the player via
[`Notification_Handler`](#35-notification_handler-class_name-notificationhandler).

What persists: per-character `_preset_path`, level, experience, attributes, and held-item IDs;
per-item slot/rarity/attributes; plus resource and adventure state. On load, characters are
rebuilt from their preset's `res://` path and then have their saved progression re-applied.

Serialization roundtrips are covered by `test_collection_serialization.gd`
(see `Test_Design_Document.md`).

### 10.3. Auto-save

A successful `Save` or `Load` sets the **active slot**, the slot the game in session saves to, and
persists it to `last_active_slot.cfg` as the **last active slot** `GetContinueSlot()` reads. The
active slot is unset at launch and by `ClearSession()`, and `RequestAutosave()` does nothing while
it is unset.

`RequestAutosave()` coalesces a frame's requests into one deferred `Save`. Every action that
changes serialized state calls it once the whole action finishes, from the menu or scene running
the action: rewards land in `PostBattleMenu.Init`, and `_resources._silver +=` bypasses
`resources_changed`, so handler mutators and resource signals are never triggers. The exception is
restocking, which saves through `stock_changed`. Graft and reagent saves run mid-battle, so battle
code does not write to serialized `Character` fields.

The project setting `champ_collector/build/use_blank_saves` (registered by the `game_mode_setting`
plugin, honored in editor runs only) makes `PrepareSaveDirectory()` empty `user://blank_saves/` at
launch and use it in place of `user://`.

---

## 11. Adventure generation

The adventure (run) system lives in `Scripts/Adventure_Scripts/`:

- `adventure_generator.gd` builds a node graph from an `AdventureData`: a line of FIGHT nodes, then
  its forks, then replacement in the order of a `NodePlacementOrder` (`Placement/`; the layout's,
  else `Default_Node_Placement_Order.tres`). Each entry names a node type and its
  `NodePlacementRule`s, which filter and weight the remaining FIGHT nodes, measuring distance in
  steps along walkable routes (`NodePlacementMap`), so parallel branches never block each other; the count comes from
  the layout frequency, and the end node becomes the boss through `EndNodeRule`. Each FIGHT node rolls one weighted `battle_variants` entry and the BOSS
  node one `boss_battle_variants` entry; the node gets a copy of it
  (`duplicate_deep(DEEP_DUPLICATE_NONE)`, so its enemy lists are its own) carrying a copy of the
  adventure's loot table with its `gear_pool`, and the biome's stage when the variant names none.
  Escalate nodes get the same loot-table copy. The copy draws no random numbers, so
  seeded regeneration on load rebuilds the same nodes. A run's seed decides its map and
  its Escalate rewards (`AdventureState.DistributeNodeRewards`); every `seed()` call is
  followed by `randomize()`, so nothing else rolls from it.
- `adventure_state.gd` / `adventure_state_handler.gd` track current progress, adventure-spanning
  effects, the haul, and serialization; the handler is in the `"saveable"` group.
- `AdventureHaul` holds a run's Silver, gear, reagents and Fortune's Favor in a `DropResult`. The
  post-battle menu and Escalate add to it; experience and Supplies pay at once. The Adventure
  screen's `_EndRun` pays it out and saves before its `HaulWindow` shows the payout; the same
  scene views the haul from the Haul button. On a loss the post-battle menu takes the
  adventure's `LostBattlePayment` (`Lost_Battle_Payment.tres`): Supplies, then
  `AdventureHaul.TakeShare` for the unpaid share, shown in its `LossSummaryUI`.
- A GAUNTLET node's `ContextGauntlet` holds its fights, rolled at generation from the
  adventure's `GauntletSettings`. Engaging it puts a `GauntletRun` in the `ContextContainer`
  arguments, in memory only: it marks the node complete when the first fight starts, and
  through `BattleSettlement` it records carried Health, scales each fight's loot budget and
  holds rewards and experience until the player leaves after a win or wins the last fight.
- Attention lives on `AdventureState`, tuned by the adventure's `AttentionSettings`
  (`Attention_Settings.tres`): node-type gains, applied once a node completes, Bait's gain at
  its battle's end, and the level step. Reaching level N places N seeded markers, each a
  `DangerEffect` resource (`Danger_Effects/`) on a reachable combat node, and dropping below it
  removes up to N seeded markers and puts Attention at the start of the level it lands in; every Attention change first clears the markers on unreachable
  nodes. `DangerMarkers` reads
  a node's stack for the battle and the preview. `AttentionWaystone` shows the level,
  `StakeFlightLayer` flies each newly placed marker to its node, and the node plants one stake per
  marker; stakes lost since the screen last showed the map crumble.
- A Unique node comes only from a claim: `AdventureState.unique_claims` (`ContextUnique` variants,
  each with its own name, description and map icon) is a generation input, saved with the seed.
  The pre-adventure menu takes it from `AdventureStateHandler.pending_unique_claims`. Resolving the
  node records the variant in `ProgressHandler`, which emits `unique_node_completed`.
- A modifier zone is a saved `ModifierZone` on `AdventureState.modifier_zones`: node indices,
  heart first, and a `ModifierZoneDefinition` (size, reach, colours, particles).
  `ModifierZonePicker` picks by node distance on the `AdventureNodePlacement` layout at a fixed
  width. `ModifierZoneOutline` builds the outline; the graph UI's pooled `ModifierZoneView`s draw
  it between the ground and the nodes.
- Rewards flow through `LootManager` (`Scripts/Battle/loot_manager.gd`) and `LootTable` resources:
  a difficulty-scaled budget feeds primary (guaranteed) and secondary (weighted) loot. A gear
  drop picks a random `_gear_pool` preset, and a Relic roll swaps in a Relic for that slot;
  `DropResult._equipment` is an array.
- `Visuals/` holds the pure, seeded map-art generators: node placement, structure layout,
  roads and background decor. `AdventureGraphUi` builds one shared `StructureLayout` for the
  map's layers; see `Adventure_Background_Visuals_Checklist.md` "Rendering integration".

- `AdventureData.BuildNodes()` builds a run's nodes; the pre-adventure menu and
  `AdventureState.Deserialize` call it. An authored adventure overrides it:
  `TutorialAdventureData` (`Scripts/Tutorial/`) lays out a fixed graph of `TutorialAdventureNode`s
  through `TutorialAdventureGenerator`, which rolls whatever a node leaves unset. A rigged
  Gamble is a `TutorialGamble`, overriding `ContextGamble.RollWin()`.

Coverage: `test_adventure_state.gd`, `test_adventure_haul.gd`, `test_lost_battle_payment.gd`, `test_attention.gd`, `test_adventure_generator.gd`, `test_act_data.gd`,
`test_loot_manager.gd`, `test_gear_pool_invariants.gd`, `test_adventure_node_placement.gd`,
`test_structure_layout_generator.gd`, `test_adventure_road_generator.gd`,
`test_adventure_background_generator.gd`, `test_tutorial_adventure_generator.gd` (see
`Test_Design_Document.md`).

### 11.1. Tutorial

`ProgressHandler` holds the tutorial stage, `ADVENTURE` → `RECRUITMENT` → `COMPLETE`; a save without
it loads as `COMPLETE`. Tutorial code lives in `Scripts/Tutorial/` and its data in `Data/Tutorial/`;
general code gains only calls into it.

- `TutorialFlow` (static) starts the tutorial run, recognises and finishes it, and picks the
  forced recruit. `Main_Instance.EnterTutorial()` starts or resumes the run with the act's hub as
  its hub. Winning its final fight or Skip Tutorial (the adventure's Retreat) pays out the
  haul on the Adventure screen; closing the payout calls `FinishTutorial()`: the run resets, the pool's Bone Favors are granted and the stage
  becomes `RECRUITMENT`.
- During `RECRUITMENT` a Bone Favor passes the first unowned tutorial recruit to
  `RecruitmentManager.ResolveUse` as a forced champion (first reward, pity untouched); owning
  them all sets `COMPLETE`. A `RecruitmentGuide` in the hub, guild and recruitment scenes
  spotlights each click on the way there.
- The debug Currencies & Progression page's Skip Tutorial adds the recruits and sets `COMPLETE`
  without Favors.

Coverage: `test_tutorial_flow.gd`, `test_tutorial_encounters.gd`, `test_guest_champion.gd`,
`test_scripted_opening.gd`.

---

## 12. Communication patterns

The codebase mixes several inter-node communication mechanisms. In rough order of how often they
appear:

1. **Signals at the battle-to-UI seam.** `BattleResolver` emits every `CombatResult` through its
   `result_produced` signal; the battle scene connects once in `Init` and renders each record
   (`Battle._on_resolver_result_produced`). The battle UI likewise emits
   `battle_skill_selected(skill_ID)`, handled by `battle.gd`. This is the project's
   highest-traffic boundary and it is signal-driven.
2. **Direct method/property calls** (still common elsewhere). Scene code reaches into `Character`
   fields and `CharacterRepresentation` members directly, and global state is reached through
   `main.GetInstance()`.
3. **Callables passed as parameters.** The turn bar receives `_on_turn_bar_zone_selected` as a
   `Callable` in `turn_bar.Init()`; zone buttons invoke it with a bound index.
4. **Resource UID references.** Scenes, presets, and icons are referenced by `uid://…` strings.
   Presentation assets load through `AssetCache` at the load points (5.1); the rest by
   `ResourceLoader.load` / `preload`.
5. **Dictionary arguments.** `ContextContainer._arguments` carries free-form, stringly-typed data
   across scene transitions (difficulty, per-character damage, battle result).

The `CLAUDE.md` convention (prefer signals for cross-node communication) applies to cross-subsystem
boundaries, not every node interaction: the combat seam is signal-driven, while view-internal
wiring and `main.GetInstance()` access stay direct calls.

---

## 13. Testing architecture

Tests use **GUT** (Godot Unit Test, 9.5.x), run headlessly from the project root:

```
./Tests/run_tests.sh
```

`Tests/run_tests.sh` wraps the `gut_cmdln.gd` invocation and filters its output down to
GUT's run summary; see `Test_Design_Document.md`.

Tests target **pure logic only** — combat resolution (`BattleResolver`, including a full seeded
3-versus-3 battle in `test_battle_resolver.gd`), combat math, targeting, leveling, loot,
serialization — and deliberately avoid the scene tree, rendering, and UI. Shared fixtures live in
`Tests/unit/helpers/test_factory.gd` (`make_character`, `make_full_roster`, `make_resolver`,
skill builders, and the `FakeTurnPositions` stub).
The full coverage matrix and the rationale for what is *not* tested are maintained in
`Test_Design_Document.md`; this document does not duplicate that detail.

---

## 14. Conventions

Code and naming conventions are defined in `CLAUDE.md` and are not repeated here. In summary:
`snake_case` for variables/functions/files, `PascalCase` for classes/nodes, full type hints
everywhere, one responsibility per script, and **words spelled out** in identifiers and document
names (with a small accepted-acronym allowlist: `UI`, `RPG`, `XP`, `ID`, `UID`, `JSON`, `URL`,
`GUT`, `HP`, `AoE`). New documents must be named by their full meaning.

### 9.1. Trait-driven battlefield visuals: `CharacterVisualEffects`

`CharacterVisualEffects` (`Scripts/Battle/character_visual_effects.gd`, `extends Node2D`) is a
generic, trait-agnostic visual-augmentation component on `Character_Battle_Repr.tscn`, separate
from `CharacterRepresentation` so view-only effects don't leak trait-specific methods into the
shared view. It owns a fixed pool of translucent `TextureRect` "echo" copies, positioned and faded
in the scene, and exposes one generic method:

```gdscript
func SetSpriteEchoes(p_count: int) -> void
```

A trait drives the count from its own state; the component only renders it. `CharacterRepresentation`
exposes the component via `GetVisualEffects()`. The first consumer is `DoubleTheFunTrait`
([Section 9](#9-trait-hook-system)), which sets the echo count to its avoidance-stack count and
clears it on a successful avoidance, battle start, or the character's own death (`OnDeath` hook).
This is intended as the home for future trait-driven battlefield visuals (auras, etc.), not
specific to this one trait. `SetTranslucent` fades the sprite and hides the silhouette outline,
which fills the whole silhouette behind it.

**Trait visuals.** Props belonging to one character live in that character's own scene, never in
this component. `TraitVisuals(scene)` instances the scene into the `Trait_Visuals` mount on the
first call and returns it afterwards; the trait preloads its scene and drives it from
`RefreshVisuals`. `SpritePoint(fraction, offset)` places a prop on the sprite box off the art scale
alone, so it holds still while the sprite breathes, and `MarkerPosition(name, fallback)` exposes a
`Marker2D` in the mounted scene to `SkillEffectScene.Anchor.Caster_Marker`. The Hue-Eater's
`hue_eater_visuals.tscn` is the first: Gathered Light's shape right of her under the `Gathered_Light`
marker its launch starts from, and the crystal die left of her under the `Die` marker her beams
start from. `GatheredLightShape` drives one scene per part count; a Gatherer's shape uses it too.

### 9.2. The Graft passive: `GraftEffect`

`GraftEffect` (`Scripts/Character/character_traits/graft_effect.gd`, `extends CharacterTrait`)
models the Symbiote's Graft passive as two reused systems layered together rather than a bespoke
subsystem:

- **Effect** — a graft *is* a `CharacterTrait`, so it inherits the full hook surface
  ([Section 9](#9-trait-hook-system)) and the existing dispatch: grafting sets the Symbiote's
  `_trait` to the graft effect, so every existing hook call site fires it with no new dispatch
  code. Concrete grafts (`Scripts/Character/character_traits/Grafts/`, e.g.
  `ReactivePlatingGraft`) subclass `GraftEffect`, override `_BonusForRarity(rarity)` and
  `_Drawback()`, and register hooks in `Init` exactly like any other trait.
- **Attribute layer** — `GetAttributeDelta(attribute, base_value)` is declared on `CharacterTrait`
  itself (default: 0, no contribution), not on `GraftEffect` — `Character.ApplyTraitAttributeBonus()`
  (see section 6.1's `GetEffectiveAttributes` contributor steps) asks whatever `_trait` a
  character holds, generically, the same way `ApplyEquipmentBonuses` applies `GetEquipmentBonus`.
  `GraftEffect` overrides it to return a percent-of-base delta (a rarity-scaled bonus plus a
  flat-percent drawback, both expressed as `Dictionary[Types.Attribute, float]`) — `_attributes`
  itself is never mutated, so there is one source of truth (the graft identity) and no
  double-application on load. `Character` never references `GraftEffect` or grafts by name for
  this; a future non-graft trait needing a static attribute delta overrides the same base-class
  method with no change to `Character`.

`Character` holds two independent `GraftEffect` references: `_graft_effect` is the offer an
enemy preset carries (`CharacterPreset._graft_effect`, populated per-enemy as the graft pool is
authored) and `_graft` is what a Symbiote has actually acquired. `ApplyGraft(effect)` duplicates
the effect, calls `Init(_rarity)`, and assigns it to both `_graft` and `_trait`.

**Battle flow** (`Battle._on_battle_ui_battle_graft_selected` / `_OnGraftTargetSelected` /
`_ResolveGraft`, `Scripts/Battle/battle.gd`): the Graft button appears only for a Symbiote with
`_graft == null`; targeting a living enemy with a non-null `_graft_effect` shows a description
window then a permanence confirm (`ButtonWithOptions`, mirroring the reagent-consumption flow);
`_ResolveGraft` calls `ApplyGraft` on both the battle-local `Character` and the canonical
`CharacterCollection` instance (they are not guaranteed to be the same reference) so the graft
persists regardless of battle outcome, then returns to `Awaiting_Player_Input` without
`CompleteTurn()` — the free action never advances the turn bar.

**Persistence:** `CharacterCollection.Serialize`/`Deserialize` save only the acquired graft's
resource path (`_graft_UID`); the effect and attribute layer are re-derived from `load(path)` +
`Init(rarity)` on load. Old saves without a `"graft"` key deserialize as ungrafted.

Coverage: `test_graft.gd` (machinery, via a test-only `GraftEffect` subclass) and
`test_symbiote_graft_pool.gd` (concrete grafts) — see `Test_Design_Document.md`.

The four grafts buildable with no new engine
primitive — `WretchedConscriptGraft` (pure `Defence` bonus), `SpreadingRotGraft`
(`Skill_Cast` applies Blight to enemy targets, `Start_Turn` self-damages 3% max Health),
`ReactivePlatingGraft` (`Damage_Taken` adds a Hardened stack to `Defence`, capped at 9, alongside
a flat Speed drawback), and `StrengthInNumbersGraft` (`Start_Combat`/`Start_Turn`/`Ally_Death`
recompute a Resistance+Defence bonus scaled by living-ally count, or a no-ally Resistance
penalty). All four live under `Scripts/Character/character_traits/Grafts/` with one `.tres` each
under `Data/Character_Traits/Grafts/`.

Three more grafts landed on two new primitives —
`HollowHungerGraft` (`Damage_Dealt` heals the owner by a rarity-scaled fraction of damage dealt,
alongside a flat max-Health drawback), `CarrionBloomGraft` (`Start_Turn` heals the lowest-current-
Health living ally, including the owner itself, by a rarity-scaled fraction of that ally's max
Health; overrides `GetIncomingHealMultiplier` to permanently halve healing the owner itself
receives — kept off the Buff/Debuff system as an inherent graft property), and `OvergrowthGraft`
(`Start_Turn` stacks a self-heal that grows each turn, spilling over into team-wide Regeneration at
6 stacks before resetting). The primitives: `ResolveTraitHeal`
(`BattleResolver`) gained an optional `p_raw_amount` so a raw healed amount (lifesteal) can reuse
the same path as its existing max-Health-fraction heals, and `CharacterTrait.GetIncomingHealMultiplier(owner_ID)`
is a permanent, unconditional multiplier `_HealingMultiplier` composes with the existing
`IncomingHealReduction` debuff scan — the same "plain getter, no `Combat_Event`" shape as
`GetTargetingPriorityMultiplier`/`GetZoneChargeBonus`.

Three more grafts landed on the shared turn-bar push/pull
primitive — `CaravanCadenceGraft` (`Start_Turn` finds the furthest-behind living ally via
`TurnPositions.GetCharactersBehindOrdered` and pushes them forward with `BattleResolver.BumpTurnBar`,
alongside a Knowledge bonus and a graft-inherent forward-bump block on itself),
`GraviticRotGraft` (`Start_Turn` pulls every living enemy within the existing rear-proximity window
back with a negative `BumpTurnBar`, alongside a flat Speed drawback), and `ContagionBondGraft`
(`Buff_Applied`/`Debuff_Received` duplicate whatever buff/debuff the owner just gained or received,
at 1-turn duration, onto the nearest ally/enemy found via the new
`TurnPositions.GetCharactersByProximityOrdered`, alongside a permanent incoming-debuff-duration
extension on the owner). The primitives: `BattleResolver.BumpTurnBar` is a public wrapper around
the existing private `_EmitTurnBarBump`, so grafts can push/pull turn-bar position directly and get
Anchor/Steadfast/turn-bar-tithe handling for free; `CharacterTrait.BlocksForwardTurnBarBump(owner_ID)`
is a new hook (default `false`), checked in `_EmitTurnBarBump` to suppress only positive bumps — the
inverse of Steadfast's negative-only block — kept off the Buff/Debuff system as a graft-inherent
property. `TurnPositions`/`TurnBar`/`TurnBarPositions` gained the two
ordered queries (`GetCharactersBehindOrdered`, furthest-first; `GetCharactersByProximityOrdered`,
nearest-first), matching the shape of the existing `GetCharactersBehindBy`/`GetCharactersWithinProximity`.
`Types.Combat_Event.Debuff_Received` is a new receiver-side hook dispatched from
`StatusEffectResolver._EmitDebuffApplied` (mirroring the target-side `Buff_Applied` dispatch in
`_EmitBuffApplied`; `Debuff_Applied` itself stays applier-side, an existing asymmetry left
unchanged), and `_EmitBuffApplied`'s dispatch was broadened to pass the applied buff itself to
`OnBuffGained` (`OnTheHouseTrait` updated to the new signature, ignoring the added parameter).
`CharacterTrait.GetIncomingDebuffDurationBonus(owner_ID)` (default `0`) is added to the debuff
duration in `StatusEffectResolver._InsertOrRefresh` before it is stored, the same "plain getter"
shape as `GetIncomingHealMultiplier`. Finally, the passive resist-then-land debuff path was
unified: `_CastDebuff` (which unpacked a `Skill` resource directly) is gone, replaced by one public
`StatusEffectResolver.CastDebuff(target_ID, debuff_template, caster_ID, tick_bonus_per_debuff := 0.0,
always_refresh_duration := false, trigger_mirror_coat := false)` that takes an already-built
`StatusEffects.Debuff` template; `ApplyDebuffEffect.Resolve` (see
[Section 6.1](#61-resource-templates)) builds that template from its own `debuff_type`/`duration`
and passes `always_refresh_duration=true, trigger_mirror_coat=true` for its pre-existing behavior,
while Contagion Bond's passive copy leaves both `false` (matching `ApplyDebuff`'s
unconditional-application scope — Mirror Coat only reflects skill-cast debuffs).

Three more grafts landed on an attacker-aware damage-taken
reaction — `GlassRefractionGraft` (`Damage_Taken` strikes a living, non-self attacker back for a
Mysticism-scaled backlash through `ResolveTraitDamage`, alongside a Mysticism bonus and a flat
Resistance drawback), `UndertowGraft` (`Damage_Taken` pulls a living enemy attacker back on the
turn bar via `BumpTurnBar` and self-reduces by a flat amount, alongside a Health bonus; the
self-reduction is a graft-inherent behavior, not an attribute), and
`GlamourGraft` (`Start_Combat` adds a flat dealt-damage bonus via the new
`AggregateDamageMultipliers`; `Damage_Taken` returns a flat 1.1 taken-damage multiplier; overrides
`GetIncomingSingleTargetRedirectChance` and the existing `GetTargetingPriorityMultiplier` for its
redirect chance and increased targeting — all effects are behavioral, both attribute layers
empty). The primitives: `CharacterTrait.OnDamageTaken(owner_ID, attacker_ID, resolver)` is a
broadened signature (previously `(owner_ID, resolver)`; every existing override —
`ReactivePlatingGraft`, `DoubleTheFunTrait` — updated to accept, and mostly ignore, the added
attacker ID), the same "broaden a hook, update its consumers" shape as `Buff_Applied`'s earlier
broadening above. `CharacterTrait.GetIncomingSingleTargetRedirectChance(owner_ID) -> float`
(default `0.0`) is read in `BattleResolver.FindSkillTargets`: a `Single_Enemy`/`Single_Ally` skill
whose resolved target rolls under this chance is redirected to a random other living combatant
(`_RandomOtherCharacter`), the defender-side counterpart to the existing caster-side Refracted
redirect at the same site — the two are mutually exclusive (a Refracted caster's redirect takes
priority) and neither ever touches AoE targeting. `BattleResolver.AggregateDamageMultipliers(
character_ID, amount)` is a public wrapper around the existing additive `_damage_dealt_bonus`
merge (multiple sources on the same character sum their percentages rather than compounding); the
Fractured Idol reagent path was refactored to call it instead of mutating the dictionary directly,
with no behavior change (its own test still passes unmodified).

Landing Glamour surfaced a pre-existing bug in `Battle.SetTargetingOrder`, fixed in the same pass:
the trait multiplier (previously `GetTargetingDefenceMultiplier`, renamed
`GetTargetingPriorityMultiplier` to match) was scaling only the Defence term of the
Health-plus-Defence targeting-priority score before the two were summed, so a trait like Glamour's
+20% or Double the Fun's +50% barely moved a low-Defence character's priority at all. It now scales
the whole `Health + Defence` sum before comparison, so "targeted N% more/less often" holds
regardless of the holder's Health/Defence split (`test_targeting_order.gd`'s
`test_targeting_priority_multiplier_scales_the_whole_score_not_just_defence` covers the regression).

One graft, `BloodscentGraft`, lands on two new
damage-path primitives. `Types.Combat_Event.On_Kill` and `CharacterTrait.OnKill(owner_ID,
victim_ID, resolver)` (no-op default) are a killer-side hook, dispatched from
`BattleResolver._ResolveDamage` right after the existing `Damage_Dealt`/`Critical_Hit` dispatch,
guarded by `target._current_health <= 0 and caster._current_health > 0` — this scopes it to attack
kills only (reagent-cost and turn-bar self-damage deaths never reach `_ResolveDamage`) and correctly
excludes a Deathward rescue, which pins the target at 1 Health rather than 0.
`CharacterTrait.GetOutgoingDamageBonus(owner_ID, target_ID, resolver) -> float` (default `0.0`) is an
unconditional per-attack getter, read in `_ResolveDamage` before `Skills.MitigatedDamage` and folded
additively into the existing `_damage_dealt_bonus.get(caster_ID, 0.0)` argument — a live computed
add, not persisted back to `_damage_dealt_bonus`, so it can vary by target on every attack.
`BloodscentGraft` registers only `On_Kill` in `_execution_steps` (`OnKill` heals the owner for 15% of
its own max Health via `ResolveTraitHeal`); `GetOutgoingDamageBonus` is read unconditionally and
implements "penalty wins" — a target above 50% Health always takes −25% regardless of whether it is
also the lowest-Health enemy, checked before the lowest-Health min-scan (mirroring `CarrionBloomGraft`'s
inline scan, but over `GetSides().EnemiesOf(owner)`) that grants +20/25/30/35% by rarity. Both
attribute layers are empty — all of Bloodscent's effects are behavioral.

Two more grafts land on three zone primitives —
`LivingBloomGraft` (`Start_Combat` seeds a 10-charge Spore zone in a free turn-bar-zone slot via
`ZoneResolver.PlaceZone`, no-op if every slot is full; `Start_Turn` tops the zone back up by 1
charge, capped at 10, via `ReplenishZoneCharge`; a Knowledge bonus by rarity, no drawback) and
`RootfeederGraft` (`Zone_Affected` heals the owner for a rarity-scaled fraction of max Health via
`ResolveTraitHeal` on top of whatever zone effect just landed, for either side's zones; overrides
`GetIncomingZoneEffectMultiplier` to make enemy-owned zone effects 150% as strong against it — a
graft-inherent behavioral drawback, not an attribute). The primitives:
`Types.Skill_Type.Spore_Zone` is a new dual-faction zone type resolved in
`ZoneResolver._ResolveZoneEffect` — it branches on `_resolver._sides.AreAllies(character, zone
owner)` to apply a 1-turn Regeneration to allies or a 1-turn Blight to enemies from the same
placement, both routed through `StatusEffectResolver.ApplyBuff`/`ApplyDebuff` (inheriting the
max-status/sequence-lock/Aegis/severance guards those already enforce) rather than building the
status inline the way the older Lava arm does; both values are `Skills.ZoneMagnitude`-scaled by
the zone owner's Knowledge snapshot, the existing ally-zone scaling convention.
`ZoneResolver.ReplenishZoneCharge(zone_ID, amount, max_charges)` raises a zone's `_duration`
toward a cap via the existing `SetZoneDuration` emitter, and is a no-op — it does not shrink the
zone — both below, at, and above the cap. `Types.Combat_Event.Zone_Affected` and two new
`CharacterTrait` virtuals, `OnAffectedByZone(owner_ID, zone_owner_ID, resolver)` (no-op default)
and `GetIncomingZoneEffectMultiplier(owner_ID, zone_owner_ID, sides) -> float` (default `1.0`),
give the character standing in a zone a reactive hook and an incoming-magnitude multiplier,
mirroring the owner-side `GetZoneChargeBonus`/`OnZoneUsed` shape from the opposite side of the
interaction. `_ResolveZoneEffect` computes the affected character's multiplier once up front and
threads it into the Flicker bump, the Lava debuff's value, and both Spore values — Barrier is left
unthreaded, since Barrier only ever targets `ZoneAlly` and so an enemy-owned Barrier can never
trigger on a multiplier-holding character in the first place. The `Zone_Affected` dispatch fires
only when the zone's own effect actually landed: the Lava arm already skipped it via its existing
early returns (max status effects, Aegis consumed), and the new Spore arm checks the `Array[CombatResult]`
`ApplyBuff`/`ApplyDebuff` return for emptiness (blocked, or silently no-op'd because the refreshed
duration wasn't longer) before falling through to the dispatch — so Rootfeeder's heal never fires
for a zone effect that didn't actually apply.

`character_trait.gd` cannot be split — its public surface *is* the hook interface, extended by every
trait and graft subclass — so each new hook consumes `gdlintrc`'s `max-public-methods` headroom
directly. It sits at that ceiling today (40 of 40); the next hook needs either a raise or a rework
of the interface shape.

One graft, `DetritivoreGraft`, lands on a broadcast-dispatch
primitive. `BattleResolver.BroadcastEvent(event: Types.Combat_Event) -> void` iterates every
character on either side and invokes the registered `_execution_steps` Callable directly (no new
`CharacterTrait` hook method — it reuses the existing per-trait `_execution_steps` dispatch table
in place), so any trait can react to something happening to *any* character, not just itself. It
calls the hook as `(owner_ID: int, resolver: BattleResolver)`, which is not every hook's shape
(`OnDamageTaken` also takes an attacker ID, `OnSkillCast` takes a target list, and so on), so it is
restricted to a `_BROADCASTABLE_EVENTS` allowlist checked by an `assert` — currently `Start_Combat`,
`Start_Turn`, `End_Turn`, and `Resource_Depleted`, the only `Combat_Event`s whose hook matches that
shape; broadening it to a differently-shaped hook needs its own dispatch, not this one. The
new `Types.Combat_Event.Resource_Depleted` is fired at three sites, once per occurrence:
`StatusEffectResolver._TriggerExistingCasterBuffs` (once per buff whose duration reaches 0 —
early `RemoveBuff` and death's `Statuses_Cleared` are untouched, and debuff expiry is deliberately
out of scope, per the design doc's "a buff expires"), `ZoneResolver.TriggerZones` (once per zone
freed at 0 duration), and `BattleResolver.ResolveReagent` (once per reagent consumed by anyone,
additive to the existing consumer-side `OnReagentConsumed` hook). `DetritivoreGraft` registers
`Start_Combat` and `Resource_Depleted`: each scavenge heals 2% of the owner's max Health via
`ResolveTraitHeal` and adds an uncapped Scrap stack, recomputing `_attribute_percent_delta[Resistance]`
from scratch each time as `STARTING_RESISTANCE_PENALTY + scrap_per_stack * stacks` (a graft-inherent
scaling mutation, not a Buff/Debuff) so the permanent −20% Resistance
drawback and the growing Scrap bonus — the same attribute — never drift apart; `StartOfBattle`
resets stacks to 0 and restores exactly `STARTING_RESISTANCE_PENALTY`, not `0.0`.

One graft, `SymbioticAnchorGraft`, lands on a cross-character
attribute-sharing primitive. `BattleResolver.AdjustLongAttributeBonus(character_ID, attribute,
delta)` is a public mutator over the existing `_battle_long_attribute_bonus` layer (previously
written only by the private `_ApplyReagentAttributeIncrease`, which now calls it for its
dict-merge instead of duplicating the logic) — a positive delta grants a flat attribute bonus for
the rest of the battle, negative removes one, and it is summed into every combat calculation via
`GetEffectiveAttributes`. `SymbioticAnchorGraft` registers `Start_Combat` and
`Ally_Death`: it tethers to a random living ally (the same pick-random-ally/re-tether-on-death
idiom as `StrengthInNumbersGraft`/`ChosenVesselTrait`), snapshotting 20% of the Symbiote's own
total Resistance and Attack at the moment of tethering and granting it to the tethered ally via
`AdjustLongAttributeBonus` — a one-time snapshot, not a live-tracked share, so later changes to the
Symbiote's stats do not retroactively adjust the ally's bonus, and the ally keeps its shared bonus
even if the Symbiote dies afterward (`OnDeath()` takes no resolver argument, so there is no cleanup
hook to remove it). The graft re-tethers only when its currently tethered ally dies, so the
previous tether target is always dead by the time a new one is picked — no bonus needs to be
stripped from a still-living prior ally. It also carries a rarity-scaled Resistance bonus (14–20%)
and a flat −30% Defence/CritDamage drawback on its own attribute layer.

Every enemy `_graft_effect` stays null until a future pass assigns sources.

### 9.3. Impact feedback layer: `CharacterSpriteAnimator` and `ImpactIntensity`

Art_Style_Guide.md 6.3's code-side impact layer (squash/stretch, hit flash, screen shake), built
as the parallel-to-VFX-art pass it calls for. Idle bob is scaffolded but disabled
(`CharacterSpriteAnimator.IDLE_SCALE_AMOUNT = 0.0`): scaling the sprite `TextureRect`'s own
`scale` — the same property the hit reaction uses — produced visible tearing between the texture
and its outline at most non-integer scale values, a playtest finding rather than a design
rejection. Death is the grayscale fade only; an earlier transform drop/skew read badly in
practice and was cut, with a particle-based replacement planned as art VFX rather than a code fix.
Hitstop was cut outright: a per-action budget that decayed across a cascade meant early hits in
a burst froze the game and later ones in the same burst didn't, reading as stutter rather than
weight.

`ImpactIntensity` (`Scripts/Battle/impact_intensity.gd`, static functions only, the same shape
as `BurstPacing`) maps a hit's damage as a fraction of the target's max health
(`Normalize(amount, max_health)`) to a stretch amount, screen-shake amplitude and duration, and
flash duration. Below `MINIMUM_SHAKE_INTENSITY`, shake returns zero — chip damage still flashes
and stretches but does not shake the camera.

`CharacterSpriteAnimator` (`Scripts/Battle/character_sprite_animator.gd`, `extends Node2D`) is a
second view-only component on `Character_Battle_Representation.tscn`, alongside
`CharacterVisualEffects` (9.1) and for the same reason: kept off `CharacterRepresentation` so
view-only effects don't leak trait-specific methods into the shared view. It owns the sprite's
transform outright — idle motion and Tween-driven reactions (`PlayImpact`, `PlayLunge`,
`PlayDeath`) each write to their own members, and `_process` composes them into one value
written to a `Sprite_Pivot` (`Node2D`, carries knockback/lunge translation and `skew`) and the
sprite `TextureRect` (carries stretch `scale`, pivot anchored at the feet) each frame, so idle
motion and a reaction never fight over the same property. `PlayImpact(intensity, direction)`
grows the sprite taller (not the original shrink-on-y squash — that read as the character being
crushed rather than hit) and knocks it back horizontally along `direction`; `Battle` derives that
direction from which side of the arena the target is on, not a tracked attacker position, since
players and enemies always face each other across a fixed left/right split. A `ShaderMaterial`
unique per character (`Assets/Champ_Collector/Shaders/Character_Shaders/character_sprite.gdshader`, `flash_amount`,
`flash_color` and `grayscale_amount` uniforms) replaced the shared grayscale material the death handler used to
assign; `Revive()` (used by the in-battle debug page) resets both the shader and the transform.
`CharacterRepresentation` exposes the component via `GetSpriteAnimator()`. It also owns
`Silhouette_Outline`, a child of the sprite `TextureRect` drawn behind it
(`character_silhouette_outline.gdshader`). This flat black dilated silhouette separates the
character from the stage. `Battle.VisualizeCharacter` syncs its texture via
`SyncSilhouetteOutline()`. It hides while the targeting outline shows and fades with the
death grayscale.

`Battle.PlayImpactReaction(target_ID, amount)` fires when a hit's result is released (7.9),
alongside `UpdateLifeBar`. Screen shake tweens `Battle`'s `Camera2D.offset` (see the
scene-architecture note in section 4) and is gated on `Settings.screen_shake_enabled`. The attack
lunge fires from the effect scene's `CasterLunge` key, or from `Battle.ResolveTurn` when the skill
shows no effect and has a target.

Every released result also plays its row of `ResultReactions` (`Battle._PlayResultReaction`): a
flash in the row's color (a heal uses `PlayFlash(color, intensity)`, a flash without stretch or
knockback), the row's reaction archetype at the target, and its cue; then the target's own
`_hurt_cue` (a hit or tick with an amount) or `_death_cue`, at `_vocal_pitch`.

Coverage: `test_impact_intensity.gd` (the curve), `test_result_reactions.gd` (the row and cue
lookup) and `test_character_sprite_animator.gd` (idle
bob, reaction settle-and-return, interrupted-reaction cleanup, death/revive), both built directly
rather than through the packed scene, matching `test_burst_pacing.gd`/`test_damage_trail_bar.gd`.

---

## 15. Known weaknesses and recommendations

Open items only. A weakness that gets fixed is deleted from this section, not annotated.

### 15.1. Turn-bar positions are still view state

The headless combat core leaves turn-bar *positions* on the view side, reached through the
`TurnPositions` interface ([Section 7](#7-combat-system-as-implemented)).

*Direction:* move them into the core.

### 15.2. Stringly-typed cross-scene arguments

`ContextContainer._arguments` passes data between scenes as untyped string keys
(`"Difficulty"`, `"Is_Boss"`, `"Combat_Preparation"`, `"character_dmg_<i>"`, `"Battle_Result"`).
`"Difficulty"` holds the battle's opponent level; the chosen `AdventureDifficulty` is on
`AdventureState.difficulty`.

*Impact:* no compile-time safety; typos surface only at runtime.
*Direction:* promote the recurring keys to typed fields on `Static_Context` subclasses (as
`Context_Battle` already does for battle setup), reserving the dictionary for genuinely dynamic data.

### 15.3. `Equipment._held_by` does not name its holder

`ItemCollection.EquipCollectionItem()` writes the item's own instance ID into `_held_by`, so the
field only distinguishes equipped from unequipped and cannot say which character holds an item.
Ownership lives solely in `Character._held_items`, and the two must be unwound together.

*Impact:* any path that removes a character has to know to unequip through `ItemCollection` as well,
or the gear stays permanently hidden.
*Direction:* store the holding character's instance ID, and derive the item list from it.

### 15.4. `CharacterTrait` grows one public method per hook

Every trait event is a virtual method on `CharacterTrait`, which Relics and grafts also extend,
so each new hook widens the interface every subclass inherits. The `max-public-methods` limit in
`gdlintrc` has been raised to keep pace.

*Impact:* the base class is the largest public surface in the project, and the lint limit no longer
constrains it.
*Direction:* route events through fewer, event-typed entry points.

### 15.5. Debug battles skip the one-per-Role check

`battle_launcher_page.gd` builds its team without `PreBattleMenu.RoleAlreadyChosen`, so a debug battle
can field two Plague Doctors. `CascadeEvent.repeating_source_ids` exists only to serve that case.

*Direction:* apply the check in the launcher, then remove `repeating_source_ids`.
