# Plans

One document per topic, sized so each can be executed and reviewed as an isolated
body of work.

Design-only plans (no code; can run at any time):

- `Plan_Encounter_Solution_Design.md` — the long-run encounter content plan:
  designing encounters the Role kits solve (fodder / mini-boss / boss tiers),
  progression-agnostic with volume floors (at least 20 fodder / 10 mini-boss /
  10 boss), tiered overlap tolerance, an optional theme palette, and a coverage
  ledger tracking which kit answers which encounter. The Role kits it depends on
  are complete (`Concept_Document.md` 3.2.4.2); output lands in
  `Encounter_Design_Document.md`.
- `Plan_Story_Mode.md` — the narrative campaign: captures the four-act hub order
  and slum arc, then iterates a drama-curve pass, act beat sheets, lore-gap fills,
  and an integration pass. Output lands in a new `Story_Design_Document.md` plus
  `Concept_Document.md` 3.4.1; story battles route through
  `Plan_Encounter_Solution_Design.md`.
- `Plan_Particle_Effects.md` — living inventory of battle and environmental
  particle effects (archetype library, Adventure map overlays, hub ambience).
  Mostly design; skill-effect infrastructure is in `Technical_Design_Document.md` 7.9. Soft ties to the completed data-driven status effects work (status-effect
  mapping home, see `StatusEffectData`) and `Adventure_Background_Visuals_Checklist.md`
  (fog and campfire props).
- `Plan_Lighting.md` — systemized 2D lighting for battles, the Adventure map, and
  hubs: one `LightingProfile` mood resource, a shared ambient rig, living
  (flicker/pulse) light archetypes. Design with a staged rollout; independent, but
  soft ties to `Plan_Particle_Effects.md` (paired light/emitter scenes) and
  `Adventure_Background_Visuals_Checklist.md` (glow-accent props).

Code plans:

- `Plan_Character_Data_Structure.md` — splits `CharacterPreset` and `Character` so champion-,
  opponent-, and boss-only fields live only on their own type.

- `Plan_Hue_Eater_Implementation.md` — finishes the prototyped Hue-Eater: art, effects, sound,
  placement and text.

- `Plan_Battle_Presentation_Split.md` — moves result presentation and effect-scene orchestration
  out of `battle.gd`, then restores its 1200-line limit.

- `Plan_Adventure_Map_Scene_Layers.md` — builds the Adventure map once per scene from
  static layer nodes, refreshes only node states, and moves ambient particles onto
  `BiomeVisualData`.

- `Plan_Localization.md` — the six-step localization rollout and its conventions. Each
  step gets a detailed plan when the step before it completes.
- `Plan_Localization_Text_Preparation.md` — step 1: every player-facing string routed
  through translation.
- `Plan_Reagent_Attunement.md` — an account-wide Attunement experience track earned by
  consuming reagents, capping obtainable reagent rarity, plus lower reagent sell values.
- `Plan_Act_Content.md` — what an Act contains: Statues area removed, mini-boss nodes with
  a shown gear slot, an Adventure abort button, the quest board, the Unique node, and
  design steps for the Hint node, new node types and Adventure modifiers. Access and
  ordering are left to a later progression plan.
- `Plan_Test_Suite_Audit.md` — cuts or merges tests that restate code, test one use of a
  shared mechanism, or only fail on intentional edits; reviewed in batches with user approval.

Held (revise before scheduling):

- `Plan_Story_Mode_Systems.md` — the systems that deliver story mode (story state
  handler, dialogue overlay, flag-driven hub variants, act gating, scripted battle
  openings, guest champions). Held while the game's scope is being cut: what story
  mode needs from these systems is moving, so the plan is reviewed against the
  settled scope before it enters the order. Design counterpart: `Plan_Story_Mode.md`.

## Findings section

A plan reviewed mid-flight (`/review-implementation` against a phase, or a fresh-context
reviewer) carries the surviving findings in a `## Findings` section, placed after the
phases and before `Watch for`. Each finding names a severity — **Blocker** (the phase it
names cannot be authored correctly until it is resolved), **Concern** (a real defect or
gap; fix within the named phase), **Nit** (cosmetic or bookkeeping) — and the phase that
resolves it.

The section lists **open work only**: fixing a finding deletes it, rather than annotating
it as fixed. A finding that is a standing property to preserve rather than a piece of work
belongs in `Watch for` instead, and a deviation from the plan belongs in its own phase
entry, phrased as what shipped. Plans with no open findings have no such section.

When a plan completes: run `/review-implementation` against the plan, then update
the documentation sections it names, **delete** the matching entries from
`Technical_Design_Document.md` section 15 — never annotate them as resolved — and
**delete** the plan file. A completed
plan's content belongs in the living documents; the file itself is history and git
keeps that. Archive to `Archive/` only when the file stays useful as a future
reference in its own right but doesn't fit the shape of an existing living document —
content the living documents do not absorb. If it does fit that shape, it moves to
`Documents/` as a design doc in its own right instead. `Role_Kit_Design.md` is the
latter case: the channel contract, synergy grammar, and per-Role coverage ledger
`Plan_Role_Kit_Rework.md` produced remain the balancing reference for every kit,
superseding the older `Plan_Role_Skill_Kits.md` it replaced there.
