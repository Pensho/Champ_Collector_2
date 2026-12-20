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
- Quests attach to the next Adventure run in their Act; the rules and catalog are
  `Quest_Design.md`.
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
10. **Done. Quest types (design).** Catalog and parts in `Quest_Design.md`. Code steps are
    added per new part; the first also builds the run side: run start consumes active
    quests and claims their nodes or areas, and completion
    pays through the target battle's drops and notifies. A Retrieval quest places its Unique
    node and completes on `unique_node_completed`; a main quest left incomplete stays posted.
    Test consumption, stacking and the one-replacement-per-node rule. Builds on step 12.
11. **Done. Adventure modifiers (design).** Covered by step 10: modifiers are quest changes
    on a node, an area or the run, and active quests stack.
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
16. **Done. Quiet node (design, then code).** Concept Document 3.9; `Node_Type.QUIET` as a
    placement order entry, with Lie low and Move on.
17. **Adventure pressure polish (code).** Looks and sounds are drafted in
    `Adventure_Pressure_Art_Draft.md`; the code runs on placeholder textures and sound cues
    until the art exists. One code step each:
    - Done. Waystone: replaces the Attention bar with a groove glow that resets at each level,
      pulses on a crossing and plays the spawn, travel and land sequence for each marker
      placed. Test the glow fraction and which placed markers still fly.
    - Done. Marker stakes: a preallocated ring of 8 stakes on the node in place of the count
      badge, with no numbers; drop-in on landing and crumble on removal. Test the stake
      positions and which markers were removed between refreshes.
    - Done. Haul payout: timed pop-in with a rising tick pitch, the Silver count-up, particle burst
      and chime, for the payout only; the backpack view stays instant. Test the interval and
      pitch curves.
    - Done. Loss screen: Supplies paid first, lost items tint, drop and fade, Silver counts down,
      one sting.
    - Skipped. Node icons: Quiet, Gauntlet and Mini-boss wait for the art; node sounds get a
      pass of their own.
    - Done. Modifier zones (an area quest's target): a saved `ModifierZone` of node indices
      and a presentation resource (outline and fill colours, particle scene, fade on
      completion); a seeded node pick by map distance; a pooled zone layer in the graph UI; a
      pure outline function; a debug button adds a placeholder zone to the current run. Area
      quests bring their own presentation. Test the seeded pick, that the outline encloses its
      nodes, and the save round trip.
18. **Done. Gauntlet (design, then code).** Concept Document 3.9; `Node_Type.GAUNTLET` as a
    placement order entry, `GauntletSettings` in a `.tres`, an in-memory `GauntletRun`.
19. **Done. Lost-battle payment (code).** To Concept Document 5.1. The payment and the haul's
    maximum loss share in a `.tres`. Each gear, reagent and Favor counts as one item; losses
    round down. The post-battle loss screen shows the Supplies paid and the lost Silver and
    items in its reward area. Test full payment, a partial payment's haul share, rounding,
    and an empty haul. Comes before step 15.
20. **Done. Attention levels (design, then code).** Concept Document 3.9: reaching level N places
    N markers; dropping below a level removes that level's markers at random. The level step
    rises to 75–100 and the gains are retuned to a target number of levels per run. Comes
    before the Hunted and Marked Trail quests. Test placement per level and removal.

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
