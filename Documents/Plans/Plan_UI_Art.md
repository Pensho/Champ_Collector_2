# Plan: UI Art

Replaces the default-looking UI with one coherent set of frames, panels and buttons,
starting from the look of the Haul button, `MapBorder` and Attention Waystone on the
Adventure screen. The look is approved and in use on `master`. The target is Act 1: the
Reclaimed City and its places, adventures and shared screens.

## Working files

- Competing versions of an asset sit side by side as numbered files (`window_frame_1.png`,
  `window_frame_2.png`) and are compared by swapping the texture in the theme.
- Raw generations stay outside the repository. Unused versions are deleted.

## Decisions

| Decision | Proposal | Settled in |
|---|---|---|
| Material | Dark slate for structure, dull gold for rims, iron for hanging parts, parchment for navigation; prompt reference in `Art_Style_Guide.md` 13.1.1 | Phase 2 |
| Plaque text | Pale slate with a dark edge, gold on hover | Phase 3 |
| Building hover | Grey ink flows out around the building's outline (`ink_surround.gdshader`) | Phase 3 |
| Saturated color | Only where it carries meaning, as the Waystone's fill does | Phase 2 |
| Hierarchy | Three levels: quiet (rows, tooltips), framed (windows, buttons), signature (one or two per screen) | Phase 2 |
| Style rules | **Decided:** UI art follows Lit Woodcut (`Art_Style_Guide.md` 1) wherever possible; any exception joins the exemption registry (1.1) | — |
| Asset resolution | Native 1280×720 size, unless the sharpness test fails | Phase 2 |
| Navigation sign | **Decided:** dark text on a strip of parchment, ripped at the left and right ends, cut clean along the top and bottom | — |
| Navigation click area | The building is the button and the sign belongs to it; both are clickable. Pointing at either lifts the sign and brings out the building. Signs drop into place one after another when the scene opens | Phase 3 |
| Buttons that leave a scene | `PlaqueButton`: Quit in the hubs, Back in the Adventurers Guild and on the region maps; hung from chains (`Hung_Plaque_Button.tscn`) at the top of the screen | Phase 3 |

## Button types

Each type is a named variation in `default_theme.tres`, chosen per node through
`theme_type_variation`. The base `Button` keeps its current look, so a screen changes only
when it is converted. Checkboxes, sliders, scrollbars, progress bars, separators, text fields and dropdown
lists get their look on every screen from `controls_theme.tres`, the project theme.

| Variation | Purpose | First used on |
|---|---|---|
| `NavigationSign` (a `Label`) | Names a place in a scene's art; part of `Scenes/Hubs/Navigation_Place.tscn` | Reclaimed City |
| `PlaqueButton` | An action in a scene, outside any window; placed as `Plaque_Button.tscn`, `Hung_Plaque_Button.tscn` at the top of the screen, or `Laid_Plaque_Button.tscn` (drop shadow) on top of a window or a map | Every converted screen |
| `PlaqueButtonSmall` | Small spots: Buy, sorting | Shop, collection |
| `PlaqueButtonLarge` | The main action of a screen, unless it shares a row with other buttons | Pre-Adventure, Finish Adventure |
| `WindowPanel` | A window: dark cloth in a thin slate frame with a gold rim | Every window that is not a document |
| `WindowPanelDark` | The same window in darker cloth, where the scene behind it is teal | Shop cards |
| `WindowPanelSheer` | The same window in see-through cloth, where a panel is part of the scene | Armory |
| `WindowPanelDanger` | The same window in dark red cloth, before a fight | Node preview, pre-battle opponents |
| `ThreadButton`, `ThreadButtonSmall`, `ThreadOptionButton` | An action or dropdown in a cloth window: gold thread frame, filled with gold on hover | Every cloth window |
| `QuietPanel` | Small or frequent panels: near-black cloth, a narrow slate edge, gold rim and drop shadow | Tooltip, notification, status list |
| `SlatePanel` | A slate board in a scene, holding choices | Pre-Adventure difficulty board |
| `InsetPanel` | Plain dark area without a rim, behind text that is only read | Armory attributes, skills and name plate |
| `PaperPanel` | A window that is a document: a sheet of paper, with ink text and buttons; short texts without keyword colors | Quest details |
| `InkButton` | An action printed on paper: ink frame, filled with ink on hover | Tally Board, quest details |
| `InkLabel` (a `Label`), `InkFrame` (a `Panel`) | Text and picture frames printed on paper; `ink_portrait.gdshader` draws the picture in ink | Tally Board |
| `ListRowButton` | A choice in a list: no frame, a highlight on hover | Battle menu, Renown window |

Places:

- **Hubs:** Adventurers Guild, Shop, Armory, Adventure
- **Adventurers Guild:** Recruitment, Hollow Ledger, Tally Board
- **Region maps:** Quests, Caravan, Adventure

## Asset list

Files go in `Assets/Champ_Collector/UI/Frames/`. Sizes are starting points at 1280×720.

| Asset | Size | Slicing | Phase | Status |
|---|---|---|---|---|
| Window frame with cloth | 176 × 176 | Nine-slice, middle tiles | 2 | draft `window_frame_1.png` |
| Window frame with red cloth | 176 × 176 | Nine-slice, middle tiles | 2 | draft `window_frame_red_1.png` |
| Choice card, plain and chosen | 96 × 41 | Nine-slice | 2 | draft `thread_card_1.png`, `thread_card_chosen_1.png` |
| Tooltip frame | 116 × 116 | Nine-slice | 2 | draft `tooltip_frame_1.png` |
| Paper sheet | 384 × 288 | Nine-slice | 2 | draft `paper_1.png` |
| Thread button, plain and filled | 96 × 41 | Nine-slice | 2 | draft `thread_button_1.png`, `thread_button_filled_1.png` |
| Action button plaque | 128 × 47 | Nine-slice | 2 | draft `plaque_1.png`, cut from the Haul button and Waystone art |
| Large action button plaque | 128 × 64 | Nine-slice | 2 | draft `plaque_large_1.png`, same source |
| Ink button, plain and filled | 96 × 41 | Nine-slice | 2 | draft `ink_button_1.png`, `ink_button_filled_1.png` |
| Navigation parchment strip | 232 × 47 | Ripped ends fixed, middle stretches | 2 | `parchment_1.png` |
| Item slot frame, tinted by rarity | 100 × 120 | None | 4 | done, `character_frame_3.png`; dimmed when empty |
| Reward and drop slots | 90 × 108, 60 × 72 | None | 4 | done, `Rarity_Frame.tscn` behind gear and reagents only |
| Checkbox, slider, scrollbar, dropdown and separator parts | Various | Various | 4 | draft, in `UI/Controls/` |
| Shop card, hung on ropes from the top of the screen | 380 × 160 | Nine-slice | 5 | done, `Shop_Slot.tscn` |
| Rope | 12 × 60 | Vertical tile | 5 | draft |
| Save slot card | 400 × 136 | Nine-slice | 5 | done, `Profile_Data_Slot.tscn` |
| Profile screen background | 1280 × 720 | None | 5 | done, `wagon_camp.jpg` with `wooden_pole.png` |
| Turn bar path, dressed by the battle stage | 1160 × 108 | None | 5 | done, `turn_bar_path.gdshader` |
| Thread spool, Graft roots | 80 × 120, 75 × 75 | None | 5 | done, `thread_spool.png`, `graft_button.png` |
| Resource bar | 547 × 46 | None | 5 | done, `Resource_Bar.tscn` |
| Quest board, shared by every act | 1240 × 620 | None | 5 | done, in `UI/Quest_Board/` with the parts below |
| Wall behind the quest board, one per act | 1280 × 720 | None | 5 | Act 1 done, `quest_board_background_act1.jpg`; the scene continues its shadow over the board |
| Quest notes: side, challenge with its dagger | 102 × 150, 154 × 290 | None | 5 | done, `quest_note_side_1.png`, `quest_note_challenge_1.png` |
| Main quest banner | 196 × 270 | None | 5 | done |
| Timber sign on posts | 128 × 82 | Nine-slice | 5 | draft |
| Accepted stamp: sigil of the God of Adventure | 176 × 176 | None | 5 | draft |
| Post-battle banners: victory, defeat | 1020 × 384, 1020 × 356 | None | 5 | done, in `UI/Battle_Result/` |
| Torch | 61 × 180 | None | 5 | done, `torch.png` |
| Torch flames, 4 shapes in a row | 192 × 252 | None | 5 | done, `Particles/Torch_Flame_sheet.png` |
| Torch smoke, 4 shapes in a row | 240 × 96 | None | 5 | done, `Particles/Torch_Smoke_sheet.png` |
| Bar fill in slate grain, tinted per bar: gold, experience plum, health green, damage red, barrier blue | 164 × 18 | Horizontal tile | 5 | draft, in `UI/Controls/` |
| Recruitment casket, three Favors with needles and light maps | Various | None | 5 | done, in `UI/Recruitment/` |
| Fortune's Favor icons | Various | None | 5 | done, in `Icons/Resources/Fortunes_Favor/` |
| Difficulty emblems, five motifs | 44 × 44 | None | 5 | placeholder, in `Icons/Difficulty/`; final motifs by the user |
| Region map outside the city | 1280 × 720 | None | 5 | needed, replaces `Atlas_Screen.jpg` |
| Loading screen | 1280 × 720 | None | 5 | needed |
| Silver and Supplies icons | 256 × 256, 48 × 48 | None | 5 | done, in `Icons/Resources/` |
| Adventure map node icons | 72 × 72 | None | 5 | done, in `Assets/Adventure/Node_UI/` |
| Restock sign, a wooden post | Various | None | 5 | needed |
| Empty roster slot | Various | None | 5 | needed |

Requirements for every sliced asset:

- Ornament stays inside the corners; edges carry only even grain that can stretch or tile.
- The center is calm: dark enough for white text, or for the parchment, light enough for
  dark text.
- One texture serves every button state.

The Tally Board's cards are part of its background, so only its Buy button changes.

## Phases

### Phase 1 — Theme and gallery with placeholders (done)

1. Add `NavigationSign`, `PlaqueButton` and a `WindowPanel` variation of
   `PanelContainer` to `default_theme.tres`, with flat placeholder styles.
2. Build `Scenes/debug/UI_Gallery.tscn` with four pages, the Haul button, `MapBorder` and
   Waystone art staying in view for comparison:
   - **Buttons:** every state, a window, and labels in English, German, Russian and Chinese
   - **Slots:** the item slots in a scrolling grid, and reward slots in a window
   - **Shop:** shop slots, one sold out
   - **Controls:** slider, checkbox, dropdown, text field, progress bar, tabs, plain panel

Done when changing a style in the theme changes every sample in the gallery.

### Phase 2 — Three test assets

1. Make the window frame, action plaque and parchment strip.
2. Replace the placeholders with `StyleBoxTexture` styles. Hover, pressed and disabled
   reuse the texture with a different `modulate_color`.
3. Compare them in the gallery at 1280×720, 1920×1080 and 2560×1440.

### Phase 3 — Test in three scenes and verdict (done)

1. Adventure (done): Back, Retreat and the Haul window's Close as `Plaque_Button.tscn`,
   which adds press movement; the Haul window's frame as `WindowPanel`.
2. Reclaimed City (done): a `Navigation_Place.tscn` for each place, Quit as a plaque.
3. Adventurers Guild (done): the same for its three places, Back as a plaque.
4. Verdict: **continue**.

### Phase 4 — Finish Adventure

Record the approved rules (see Documentation updates), then convert the Finish
button, retreat dialog, node preview, interaction panel and status panel.

### Phase 5 — Remaining screens

One screen group at a time, each reviewed and committed separately:

1. Battle UI
2. Pre-battle, post-battle and Collection
3. Hub windows
4. Save & Load, Settings

Left to convert in Act 1:

| Where | What is left |
|---|---|
| Region map outside the city | Glossy painting |
| Loading screen | Near-black, with a label and a bar |
| Battle | Passive icons and stacks beside every champion, see "Passives in battle" |
| Shop | Brown placeholder box behind the Restock label |
| Pre-battle | The opponents' level is missing; show it with the opponents so the player knows what they are up against (`opponent_preview.gd`) |

The arrow marker and the orb behind the trait counters stay as they are for now. The
main menu gets its own overhaul and plan.

While converting a screen, move its repeated font outline and shadow overrides into the
theme. Debug pages are left alone.

#### Passives in battle

A design topic to settle before any art. Every champion shows its passive as an icon
with a tooltip (`VBoxContainer_Trait_Elements` in `Character_Battle_Representation.tscn`,
filled by `CharacterTrait.RefreshVisuals`), which clutters the screen.

- The passive's icon and text leave the battlefield: moved elsewhere or removed.
- Stacks and other changing state are shown by a visual on or around the character
  or the turn bar, never by a tooltip.
- Opponents' passives stay hidden, as now.

What the passives show today:

| Shown as | Passives |
|---|---|
| Count written into the tooltip | Sorcerer's Instability, Calibration's charges, Double the Fun's avoidance chance, Chosen Vessel's Devotion, Weft and Warp's state; the Reactive Plating, Overgrowth and Detritivore grafts |
| Row of up to three icons | Tidal Corsair's Sea and Steel stacks, pixel art |
| Overlay on the turn bar (`trait_reach_overlay.gd`) | Contagion Bond, Foresight, Gravitic Rot, Plan, Shield Wall |
| Own visuals on the character (`CharacterVisualEffects.TraitVisuals`) | The opponents Hue-Eater and Gatherer |
| Icon and fixed text only | The rest |

Without a marker today: which ally is the Cultist's Vessel, and each opponent's
Infraction tally.

## Documentation updates

| Document | Update | When |
|---|---|---|
| `Art_Style_Guide.md` 13.1 | Materials, hierarchy, frame rules, button types; replaces the "Not yet written" note | Phase 4 |
| `Art_Style_Guide.md` 1.1, 6, 7.7 | Any exemption, the post-processing pass, the acceptance checklist | Phase 4 |
| `Technical_Design_Document.md` | Theme variations and the gallery scene | Phase 4 |

## Watch for

- **Layout shifts.** Current buttons have no padding, so a framed button is larger. Check
  neighbours and long translations on every converted screen.
- **Slice size.** Nine-slice corners draw at texture size: double-resolution art gives
  double-size corners.
- **References to the hub buttons.** `UISounds`, `RecruitmentGuide` and signal connections
  find them by path, so a converted place keeps its node name.
- **Tutorial spotlight.** It lets clicks through only inside the button's own rectangle, so
  the Adventurers Guild and Recruitment signs must lie within theirs.
- **Missing theme.** A variation works only where `default_theme.tres` is assigned to the
  node or an ancestor.
- **Styles set in code.** `button_with_options.gd` and others override colors from script.
- **Touch.** Nothing may depend on hover to be understood.
