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

## Steps

### 1. Tutorial stage
`ProgressHandler` gains the stage enum, `GetTutorialStage()`/`SetTutorialStage()`, and
`Serialize`/`Deserialize`/`Reset` entries.
Tests (`test_progress_handler.gd` or a new `test_tutorial_stage.gd`): round trip, missing key
loads as `COMPLETE`, `Reset` returns `ADVENTURE`.

### 2. Authored adventure graph
- New resource `Scripts/Adventure_Scripts/authored_adventure_node.gd`: node type, depth,
  indices of the next nodes, and the node's context (a `Context_Battle`, or the buff for a
  Rest Stop / Gamble).
- `AdventureData` gains `authored_nodes: Array[AuthoredAdventureNode]`.
  `AdventureGenerator.GenerateAdventure` builds the fixed graph when it is non-empty, so
  `AdventureState.Deserialize` and the background preview rebuild it with no change.
- `ContextGamble` gains a win chance (default from `GameBalance`, replacing the literal 0.5
  in `adventure_interaction_panel.gd`); the tutorial's Gamble sets it to 1. The panel text
  states the chance instead of a fixed "50/50".
- Data: `Data/Adventure_Data/Adventures/adventure_tutorial_jungle.tres` (jungle biome; Fight →
  Rest Stop | Gamble → Fight), using the battle variants from step 3.

Tests (`test_adventure_generator.gd`): an authored graph has the authored links, depths,
indices and contexts; a Gamble at win chance 1 always wins.

### 3. Tutorial encounters (design, with the user)
Each fight is tailored to its lesson: new battle variants in `Data/Battle_Variants/` and
tutorial-only opponent presets in `Data/Character_Enemy_Variants/`, reusing existing art and
skills where they fit. Both are Fodder tier. Required properties:
- Fight 1 (zones): more than one opponent; every opponent survives until Miasma has triggered
  on it at least once; nothing kills the Plague Doctor before the scripted opening ends; no
  opponent places, clears or dodges zones, and none removes debuffs.
- Fight 3 (targeting): opponent attacks are single-target and pick targets by the standard
  priority only. No area attacks and no target-priority multipliers, which would hide who
  is being chosen.

### 4. Guest champion
- `Context_Battle` gains `_guest_champions: Array[CharacterPreset]`.
- `pre_battle_menu.gd` places each guest in a chosen slot the player cannot remove (removing
  it notifies why). Guests count toward the battle size and the one-per-Role rule.
- A guest is a fresh `Character` with `_instance_ID` -1 and never enters the collection.
  Every roster write-back from battle skips it (experience in `battle.gd` around line 999,
  the Symbiote collection lookup around line 1160).

Tests (`test_guest_champion.gd`): the chosen list built from a roster plus guests; a guest
blocks a same-Role roster pick; roster write-back skips the guest.

### 5. Scripted opening turns
- `Context_Battle` gains `_scripted_opening: Array[int]`: the skill index the player must use
  on each of their first turns, in order.
- New `Scripts/Battle/scripted_opening.gd` answers which skill, if any, the current player
  turn requires. `battle.gd` asks it in `_on_battle_ui_battle_skill_selected` and refuses
  any other skill with a notification naming the skill to use. Zone section choice stays
  free.
- The first tutorial fight scripts Outbreak, then Miasma.

Tests (`test_scripted_opening.gd`): required skill per turn, none once the list is used up,
none for an empty list.

### 6. Tutorial info boxes
- New resource `Scripts/UI/tutorial_prompt.gd`: a trigger, the text, and an optional anchor
  (the UI node to point at). Triggers: battle start, a given player turn starting, a zone
  skill selected, the first opponent turn starting.
- `Context_Battle` gains `_tutorial_prompts: Array[TutorialPrompt]`.
- New scene `Scenes/ui/General_UI/Tutorial_Prompt_Box.tscn` with
  `Scripts/UI/tutorial_prompt_box.gd`, authored statically per the UI scene conventions.
  The battle waits while a box is open and continues when it is dismissed. Each prompt
  shows once per battle.
- Prompt text is written with the user. The first fight explains zones; the guest fight
  explains that opponents attack the most durable champion.

Tests (`test_tutorial_prompt.gd`): which prompts a trigger selects, and a shown prompt not
firing again.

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
