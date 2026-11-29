# Plan: Tutorial Adventure

Implements the new-save tutorial and the recruitment step after it, as specified in
`Concept_Document.md` 5.4.

## Decisions

- Tutorial progress is one stage on `ProgressHandler`: `ADVENTURE` → `RECRUITMENT` →
  `COMPLETE`. A new game starts at `ADVENTURE`; a save without the key loads as `COMPLETE`.
- New-game content stays on `ContentPool`, set the same in both pools: `starting_champions`
  holds only the Plague Doctor, `starting_silver` is 300, every other starting grant is 0.
  New fields: `tutorial_adventure: AdventureData`, `tutorial_recruits: Array[CharacterPreset]`
  (Diviner, Thief) and `tutorial_fortunes_favor_bone: int` (2).
- The tutorial is not an adventure; it only looks like one. It reuses the adventure scene and
  the `AdventureData` node format, but adventure rules (generation, completion, abort, run
  end) stay unchanged, and the tutorial owns its own ending. Its `AdventureData` is not listed
  in any `ActData.adventures`, so the pre-adventure menu never offers it.
- Tutorial info boxes appear in battles only.
- All tutorial data lives in `Data/Tutorial/`. Game-wide content sweeps do not cover it.
- Tutorial code stays out of general code: tutorial classes live in `Scripts/Tutorial/`, and
  general files gain at most a hook or a call into them.

## Steps

### 1. Tutorial stage — done
`ProgressHandler` gains the stage enum, `GetTutorialStage()`/`SetTutorialStage()`, and
`Serialize`/`Deserialize`/`Reset` entries.
Tests (`test_progress_handler.gd` or a new `test_tutorial_stage.gd`): round trip, missing key
loads as `COMPLETE`, `Reset` returns `ADVENTURE`.

### 2. Authored adventure graph — done (fights get their variants in step 3)
- `AdventureData.BuildNodes()` builds an adventure's nodes; the pre-adventure menu,
  `AdventureState.Deserialize` and the background preview call it.
- `TutorialAdventureData` overrides it with a fixed graph of `TutorialAdventureNode`s (node
  type, depth, next-node indices, battle variant, loot table, buff, rigged Gamble), built by
  `TutorialAdventureGenerator`, a subclass of `AdventureGenerator`.
- `ContextGamble.RollWin()` holds the 50/50 roll; `TutorialGamble` overrides it to always
  win. The panel keeps its 50/50 text.
- Data: `adventure_tutorial_jungle.tres` (jungle biome; Fight →
  Rest Stop | Gamble → Fight), using the battle variants from step 3.

Tests (`test_tutorial_adventure_generator.gd`): an authored graph has the authored links,
depths, indices and contexts; a rigged Gamble always wins.

### 3. Tutorial encounters — done
Each fight gets a new battle variant and tutorial copies of existing opponents with retuned
stats. Both are Fodder tier.
- Fight 1 (zones): one tutorial Sporeback Matron, keeping Stab and a tutorial copy of
  Sporeburst Mend with a cooldown long enough that she casts it once, a Regeneration
  duration long enough to read as ongoing healing, and all allies as its target so she heals
  herself (the original heals only other allies). Intended sequence: Outbreak → Mend →
  Miasma (Blight and a Plague tick) → two or so Stabs → she dies. She acts after the Plague
  Doctor, survives until Miasma has triggered on her, and never threatens the Plague Doctor's
  life.
- Fight 2 (targeting): two tutorial Spore Hounds (Stab only), tuned so the fight lasts
  Fodder length and the Bar Brawler survives it.
- `Tests/unit/test_tutorial_encounters.gd` plays both timelines through `BattleResolver`
  across 20 seeds; retune against it before tuning by playtest.

### 4. Guest champion — done
- `Context_Battle` gains `_guest_champions: Array[CharacterPreset]`.
- `pre_battle_menu.gd` places each guest in a chosen slot the player cannot remove (removing
  it notifies why). Guests count toward the battle size and the one-per-Role rule.
- A guest is a fresh `Character` with `_instance_ID` -1 and never enters the collection.
  Every roster write-back from battle skips it (experience in `battle.gd` around line 999,
  the Symbiote collection lookup around line 1160).
- Guests are AI-controlled: on a guest's turn the battle picks its skill and target the way
  it does for an opponent, aimed at the opponent side. The tutorial's guest is a Bar Brawler
  copy whose only skill is Heap On.

Tests (`test_guest_champion.gd`): the chosen list built from a roster plus guests; a guest
blocks a same-Role roster pick; roster write-back skips the guest; a guest's turn targets
an opponent.

### 5. Guided opening turns — done
- `Context_Battle._scripted_opening: Array[int]` holds the skill slot the player uses on each
  of their first turns, in order. Fight 1 scripts Outbreak, then Miasma.
- The player makes every click; nothing is preselected and no text is shown. A spotlight
  guides each click in turn: the required skill button, then its target — the opponent for
  a single-enemy skill, or the turn-bar section the first living opponent stands in for a
  zone skill.
- New scene `Scenes/ui/General_UI/Spotlight_Overlay.tscn` with
  `Scripts/UI/spotlight_overlay.gd` and a shader: partly transparent black over the screen,
  with a clear circle over the next click and a short gradient at its edge. It fades in and
  out quickly. Clicks inside the circle pass through; every other click is blocked, and
  skill hotkeys are off while it shows. It hides while actions resolve and on opponent
  turns.
- `Scripts/Battle/scripted_opening.gd` (`ScriptedOpening`) tracks the step: skill button,
  then target, then free.

Tests (`test_scripted_opening.gd`): the steps of each scripted turn in order, free turns once
the list is used up, nothing guided for an empty list; the circle's click test.

### 6. Info box
- `Context_Battle` gains `_info_box_text: String`, shown once when the first opponent turn
  starts. The battle waits until the player dismisses it.
- New scene `Scenes/ui/General_UI/Info_Box.tscn` with `Scripts/UI/info_box.gd`, authored
  statically per the UI scene conventions.
- Fight 2's text: "Opponents attack the most durable champion."

Tests: none beyond the battle wiring; the box holds no logic.

### 7. New game, resume and skip
- `main_instance.gd`: `StartNewGame` sets the tutorial stage; a new `EnterTutorial()` starts
  the tutorial `AdventureState` (seeded, active) or resumes it, then opens the adventure
  scene with the Reclaimed City hub as its hub.
- The main menu's Start Game and Continue, and `profile_menu.gd`'s new game, call
  `EnterTutorial()` while the stage is `ADVENTURE`, otherwise `EnterHub()`.
- `adventure_ui.gd`: in the tutorial, Abort reads Skip Tutorial. Skipping, or returning from
  the won final fight, calls a new `FinishTutorial()` on `main_instance.gd`: reset the
  adventure state, grant `tutorial_fortunes_favor_bone`, set the stage to `RECRUITMENT`,
  autosave, `EnterHub()`. The tutorial never shows the adventure's Finish button.
- Both content pool `.tres` files get the starting values and tutorial fields from Decisions.

Tests: `StartNewGame` leaves the Plague Doctor, 300 Silver, no reagents and no Favors, at
stage `ADVENTURE`; `FinishTutorial` grants 2 Bone Favors and sets `RECRUITMENT`. Update
existing tests that assume the old starting roster.

### 8. Fixed recruits
- `RecruitmentManager.ResolveUse` takes an optional forced champion: the first reward is
  that champion, the rest roll as normal filler. Pity is untouched.
- `recruitment_menu.gd`: during `RECRUITMENT`, a Bone Favor recruits the first unowned
  `tutorial_recruits` entry. Once all of them are owned, the stage becomes `COMPLETE`.

Tests (`test_recruitment_manager.gd`): the forced champion is the first reward; recruits come
in list order; the stage completes after the last one.

### 9. Hub lock
- During `RECRUITMENT`, these stay enabled: the Adventurer's Guild button in `hub_menu.gd`,
  the Fortune's Favor button in `adventurers_guild_menu.gd`, the Bone Favor and Back buttons
  in `recruitment_menu.gd`, and the hub's quit to main menu. Everything else is disabled,
  with a tooltip saying to recruit in the Adventurer's Guild first.
- The menus gain typed `@export` references for the buttons they disable.

Tests: one test of the shared rule that decides whether a button is locked at a stage.

### 10. Debug shortcut
`currencies_progression_page.gd` (and its scene) gains a Skip Tutorial button: reset the
adventure state if the tutorial is active, add the unowned `tutorial_recruits`, set the stage
to `COMPLETE`, autosave, `EnterHub()`. No Favors are granted.

### 11. Documentation
`Technical_Design_Document.md` gains authored adventures, guest champions, scripted openings
and tutorial prompts. Update `Test_Design_Document.md` only if the test strategy changes.

## Watch for

- `battle.gd` is over its 1200-line limit (`Plan_Battle_Presentation_Split.md`); put new
  battle logic in its own classes and keep the `battle.gd` additions to calls.
- Guests have `_instance_ID` -1; any new roster lookup from battle must skip them.
- Existing saves must load as `COMPLETE` and never enter the tutorial.
- The tutorial adventure must rebuild the same on load: authored nodes, seeded loot.
- Player text follows the notify-why rule: a refused skill, a locked guest slot and a locked
  hub button each say why.
