# Plan: Act Content

Defines what an Act contains and connects each element only far enough to test it. When
the player can reach each element (unlock order, gating, the Mandatory tag, story) is
decided by a separate progression and story plan.

## Decisions

- An Act holds a hub (Armory, Adventurer's Guild, shop), the Region Map, a quest board,
  two Adventures with their own opponents, Act gear, and a way to travel to the Overworld.
- The Statues area is removed. The three Reanimating Statue encounters serve as placeholder
  mini-bosses in the Adventure mini-boss pools until dedicated mini-bosses replace them.
- Mini-boss nodes appear in Adventures and guarantee a gear drop from one slot, which the
  pre-battle drop preview shows. They sit on forked depths where possible, so the player
  opts into them.
- Quests attach to the next Adventure run in their Act; the rules are Concept Document
  5.2 and the catalog is `Quest_Design.md`.
- An Adventure has a top-left button that aborts the current run so a new one can start.

## Steps

Design steps record their outcome in `Concept_Document.md` after the user approves it, and
touch no code. Code steps follow the design steps they depend on.

1. **Done. Record the Act contents (design).** Concept Document 3.6.1, 3.9, 5.1, 5.2.1 and 5.4:
   the quest board joins the 5.4 Act tree, mini-boss nodes and their shown slot
   join 3.9, the abort button joins 5.1, the 5.2.1 stub is replaced. Net-neutral.
2. **Done. Remove the Statues area (code).** Delete `Scenes/Hubs/Statue_Selection/` (scene and
   particle scene), `Scripts/UI/statues_selection_menu.gd`, and the Statues button and its
   handler in `region_map_menu.gd` and the four `*_Region_Map.tscn` scenes. Fix the
   Technical Design Document section 4 Region Map row. The Statue encounters, enemies,
   trait, skills, tests and Encounter Design Document entries stay for step 3.
3. **Done. Mini-boss node (code).** `Node_Type.MINI_BOSS`, a frequency on `AdventureLayout`,
   `mini_boss_battle_variants` on `AdventureData`; the three `Battle_Statue_*.tres` go into
   both Act 1 Adventures. The generator places one per chosen depth, forked depths first,
   and rolls each one's drop slot from the seed. The guaranteed drop is `LootTable` primary loot
   restricted to that slot from the Adventure's gear pool. Bait applies. Test placement and
   the slot-restricted drop.
4. **Done. Abort Adventure (code).** A top-left button in `Adventure.tscn` with a confirmation
   resets the run through `AdventureStateHandler.Reset()` and returns to the pre-adventure
   menu, refunding nothing. Test that the run state clears and difficulty progress stays.
5. **Done. Quest board (design).** Concept Document 3.6.1, 5.1 and 5.2; parts and
   catalog in `Quest_Design.md`.
6. **Done. Quest board (code).** A `QuestBoardHandler` on the shop and Tally Board pattern, one
   board per Act: real-time restock up to the maximum (10 minutes and 6 side quests to
   start); on a full board the countdown stops at zero and the next quest posts as soon as
   a spot frees. The challenge slot (a completed Adventure posts to it), the main quest,
   active flags and withdrawal, `stock_changed` to autosave, save serialization. Each
   posted quest keeps the board position rolled when it is posted; the main quest takes the
   centre and pushes notes in its way radially outward. Active notes are tinted, with a
   stamp node for the symbol art. A full-screen board scene with a Back button and no
   resource bar, opened by each Region Map's Quests button in place of
   `_on_experience_quests_pressed`: a preallocated pool of notes (1 main, 1 challenge, 6
   side) on placeholder art, and a detail panel with Accept or Withdraw, and Cancel.
   Quests are placeholder entries holding a name, kind and text. Test restock, the stopped
   countdown, the challenge slot replacement, withdrawal and note spacing.
7. **Done. Unique node (code).** `Node_Type.UNIQUE` with `ContextUnique` variants, each with its
   own map icon. `AdventureState.PlaceUniqueNode` replaces any reachable node but the boss and
   saves the placement; completion is recorded once in `ProgressHandler`, which emits
   `unique_node_completed`. Placement is tried from the debug page. What each Unique node
   unlocks belongs to the progression plan.
8. **Done. Hint node (design).** Cut, with its code and data. The boss hint keeps the
   pre-battle tooltip and combat text.
9. **Done. New node types (design).** Gauntlet and Quiet, Concept Document 3.9; code in
   steps 16 and 18.
10. **Quest types (design).** A `/brainstorm` against the `Quest_Design.md` entry format,
    including challenge quests. Code steps are added per new part; the first also builds
    the run side: run start consumes active quests and claims their nodes, and completion
    pays through the target battle's drops and notifies. A Retrieval quest places its Unique
    node and completes on `unique_node_completed`; a main quest left incomplete stays posted.
    Test consumption, stacking and the one-replacement-per-node rule. Builds on step 12.
11. **Adventure modifiers (design).** A modifier applies across node types, changing node
    costs, encounter starting conditions, or node behavior, and is shown on the Adventure
    screen. It draws on the quest modifier parts settled in step 10. Settle:
    Adventure-wide or tied to biome zones (`AdventureBackgroundGenerator` already assigns
    zones); how many are active at once against the kit readability budget.
12. **Done. Node placement order (code).** Generation runs in three phases: a line of Fight nodes,
    then every fork, so the full node set exists, then replacement by a strict type order.
    - Order: boss, quest-claimed nodes (Unique, authored battle), mini-boss, Rest Stop, Hint,
      Gamble, Escalate. A new type is added by inserting an entry; nothing else changes.
    - A replacing type takes only Fight nodes, so an earlier type is never overwritten. A type
      with too few candidates places fewer.
    - Each entry's count comes from the layout frequency, and its rules filter or weight the
      candidates against the map placed so far: the boss takes the end node only; a depth
      band; line or fork; a minimum distance from another type, which can be the same type;
      a weight near or behind another type. The mini-boss's one-per-depth fork preference and
      the even spacing of special nodes become rules.
    - Rules are small `Resource` classes with exported values; the order is a resource,
      shared by default and overridable per `AdventureLayout`.
    - Quest claims are a generation input saved next to the seed, replacing step 7's
      after-generation `PlaceUniqueNode`; the debug button queues its variant for the next run.
    - Test: the order holds, only Fight nodes are replaced, each rule kind once, seeded
      determinism, and the claim save round trip.
13. **Done. Adventure pressure (design).** Concept Document 3.7, 3.9 and 5.1: the haul,
    Attention and its danger markers, the lost-battle payment, the Quiet node. Settled before
    steps 9 and 11 continue.
14. **Done. Haul (code).** To Concept Document 5.1. `AdventureState` holds the haul; every grant
    point in a run routes to it. The backpack button and haul window (a 4-column grid of 30
    preallocated slots that grows when full), the payout window on the Adventure screen for
    completion, Retreat and the tutorial's end, and Abort renamed Retreat. Save
    serialization. Test routing, every payout, and the save round trip.
15. **Done. Attention (code).** To Concept Document 3.9. Attention on `AdventureState`, with
    integer gains and the level step in a `.tres`: Fight 10, Rest Stop and Gamble 20,
    Mini-boss, Gauntlet and Bait 30, Escalate 40, Quiet −30, a level every 50. Each level
    crossed places a seeded marker on a reachable combat node; Ambush, Hardened, Harried and
    Watched are resources, so new ones are added as data. A lost battle halves Attention and
    clears its node's markers. UI: the mirrored level bar, a `NotificationHandler` notice on
    crossing, a placeholder count badge that pulses on a newly marked node, and the effects
    in the node preview. Test gains, placement, stacking, each effect once, and the loss
    rule.
16. **Quiet node (design, then code).** Its UI and flow first, then `Node_Type.QUIET` as a
    placement order entry; resolving it lowers Attention. Test the reduction.
17. **Adventure pressure polish (design, then code).** Art, sound, animation and particles,
    once steps 14–16, 18 and 19 are playable:
    - Haul: backpack button art; payout window effects that differ for Victorious and
      Retreated.
    - Lost-battle payment: how the loss screen presents what was lost.
    - Attention: a themed representation in place of the bar (needs a brainstorm); visuals,
      animation and sound on crossing a level.
    - Danger markers: marker art and a stack's intensity.
    - Quiet and Gauntlet nodes: map icons and feedback.
18. **Gauntlet (design, then code).** Its UI and flow first, then `Node_Type.GAUNTLET` as a placement order entry; fight count and
    per-fight loot budget growth in a `.tres`. Its fights chain with the same team, carrying
    each champion's Health, and count as one combat for Adventure-spanning effects. Rewards go
    to the haul only after the last win; a loss pays nothing, takes the lost-battle payment
    and spends the node. Test the Health carry, the one-combat count, the all-or-nothing
    payout and the loss rule. Builds on steps 15 and 19.
19. **Done. Lost-battle payment (code).** To Concept Document 5.1. The payment and the haul's
    maximum loss share in a `.tres`. Each gear, reagent and Favor counts as one item; losses
    round down. The post-battle loss screen shows the Supplies paid and the lost Silver and
    items in its reward area. Test full payment, a partial payment's haul share, rounding,
    and an empty haul. Comes before step 15.

## Watch for

- No plan or step references in code comments, data comments or commit messages.
- UI is static scenes with typed `@export` references; repeated rows use preallocated pools.
- Tuning values (quest timer and maximum, quest rewards, mini-boss frequency) live in `.tres` files; exported
  script defaults stay neutral.
- No unlock gating or story ordering; leave hooks for the progression plan.
- Run the suite in both the default and `--mode playtest`.

## Documentation

Concept Document 3.6, 3.9, 5.1, 5.2 and 5.4; `Quest_Design.md`; Technical Design
Document sections 4 and 6.1.
