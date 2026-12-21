# Feature Ideas

Quick-capture list for future features. Add new ideas under the relevant section.

Format per idea:
`- **[Title]** *(Priority: High/Medium/Low | Effort: S/M/L)*`
`  1–2 sentence description.`

Priority: **High** = core loop impact, **Medium** = meaningful addition, **Low** = polish/nice-to-have
Effort: **S** = hours, **M** = days, **L** = week+

---

## Combat

- **True Revive Reagent** *(Priority: Low | Effort: M)*
  If true revival ever exists, it should be a Legendary-only reagent rather than any role's skill. Currently the Deathward Charm reagent (prevention, not resurrection) is the only death counterplay; whether resurrection should exist at all is undecided.

- **Alternative Battle Objectives** *(Priority: Low | Effort: L)*
  Win/loss conditions beyond defeating all enemies: survive N rounds, protect a target, defeat a specific enemy before their Nth turn. A combat-core extension (coordinate with Plans/Plan_Headless_Combat_Core.md if picked up); would serve story-mode escape and protection beats. Not planned for now.

- **Rework Orphaned Turn Bar Effects** *(Priority: Medium | Effort: M)*
  Three of the seven turn bar effects in Concept_Document 3.2.3.1 (Anchor, Steadfast, Resonance) are still unclaimed, largely because their effects are too weak to spend a skill slot on. Revisit them — strengthen, replace, or design new turn bar effects — before assigning them to future kits, opponent skills, or the passive pass. Slipstream left the list by being granted as a rider bundled with Haste rather than costing a slot (Role_Kit_Design.md section 9.13), which is one answer to the weakness.

- **Second Empower carrier** *(Priority: Medium | Effort: S)*
  Empower's only source is the Tactician's Plan passive, which is too little for a core Attack buff. Give it a second carrier, one slot under the commodity-buff limit of two (Role_Kit_Design.md section 10.1).

- **Zone placement should not be blocked outright** *(Priority: Medium | Effort: M)*
  Concept_Document 3.2.4.1 blocks placing a zone into an occupied section until that zone is gone, so a zone cast can be dead on arrival. Proposal: placement resolves to the nearest free section instead of failing, keeping one-zone-per-section. Affects all six player zones and both enemy zones, and removes section-occupancy denial as an emergent tactic — hence its own pass rather than riding in on one kit. The Gilded Deck (Role_Kit_Design.md section 9.13) already needs a local fallback because it is auto-placed.

- **Knowledge-Bypass Variant of Cracked Facet** *(Priority: Low | Effort: S)*
  Alternative effect for the Appraiser's Cracked Facet debuff: instead of flat bonus Critical Damage taken, the target's Knowledge does not blunt critical hits while the debuff holds (bypassing the `Defender's Knowledge * 0.5` term in the Critical Damage formula). Thematic for the Knowledge-scaling Appraiser but swingy — worthless against low-Knowledge enemies, huge against high-Knowledge ones. Shelved in favor of the flat bonus.

- **Calibration Zone "Upgrade" Feel** *(Priority: Low | Effort: S)*
  Final Calculation's tier-3 effect (7+ charges) re-erects the Architect's construction zone for free, or "upgrades" it if one is already standing (Concept_Document.md 3.1.3 / 3.2.4.3). The current implementation collapses "upgrade" to simply setting the existing zone's remaining charges to 8 — functionally correct but flavorless. Brainstorm a more distinct upgrade effect (e.g. a stronger Barrier size, bonus duration, or a visual/mechanical tell that the zone was reinforced rather than merely refilled) before this reads as a real tier-3 payoff.

- **Additive Damage Bonuses as a Distinct Lever** *(Priority: Low | Effort: S)*
  Per-use ramps (`ramp_per_use`, e.g. Heap On) scale the attack *before* mitigation, so each use improves Defence penetration as well as raw size and the curve is super-linear. A bonus applied additively at the end of the damage formula instead grows strictly linearly and is blunted by high Defence — worth 5–26% less on the ramp skills at 3–5 uses, more the tankier the target. Both forms read as "+X% damage" but behave differently; the additive one suits effects that should stay honest against armored targets (conditional riders, buff-count scaling), the pre-mitigation one suits "this skill grows" identities. Consider using the split deliberately when designing future scaling skills. See Technical_Design_Document.md section 7.4.

- **Crit-Conditional Combined_Damage_Modifier Contribution** *(Priority: Medium | Effort: S)*
  Critical Hit stays deliberately outside `Combined_Damage_Modifier` (Concept_Document.md 3.2.1) — the base crit roll is a baseline per-swing expectation every character has, not a built condition, so folding it into the channel would silently compound it with the mitigation-ratio effect the same way Daunting Strength is. A crit-focused build-around mechanic instead — a trait or buff contributing its own factor to `Combined_Damage_Modifier` specifically when a hit crits — would give crit-focused kits a blowout hook without touching the universal baseline roll.

- **Taut Weave — turn-bar section occupancy as a damage condition** *(Priority: Medium | Effort: S)*
  Skill sketch, unassigned: deals damage to one enemy, +20% per *other* character standing in the same turn-bar section as the target. Opens **section occupancy** as a Channel 2 condition surface — listed as legitimate in Role_Kit_Design.md section 2 and currently read by nothing in the roster. Rewards bunching enemies and composes indirectly with any kit that drags characters around the bar. Designed during the Herald of the Loom kit pass and set aside there because the Herald needed a Channel 2 skill that also feeds its own resource; this one does not, so it suits a Role whose resource comes from elsewhere. Check against the Chronophage's turn-bar identity before assigning.

- **Per-Source Burst Attribution** *(Priority: Medium | Effort: M)*
  Concept_Document.md 1.1.5 asks for each Echo to land "attributed to its source", but nothing in battle names a source: floating combat text spawns at the target with no label, and there is no combat log. The `Debuff_Tick` branch in `battle.gd` even collapses `amount_by_source` into one aggregate number despite the per-source breakdown already being on the result — splitting that is the cheapest first step. Fuller options (source-labelled floating text, a per-Echo mechanic banner naming the `Cascade_Triggered` mechanic key, or a scrolling combat log) each add a new UI surface with a screen-space cost, so none were taken alongside the tempo and magnitude escalation.

- **Turn Bar Positions in the Combat Core** *(Priority: Medium | Effort: M)*
  `TurnBarPositions` reads zone presence and marker positions from the turn bar node, so the bar is combat state as well as view, and turn-bar results must present the moment they are produced. Move positions and zone occupancy into the resolver, leaving the bar to animate toward them; turn-bar changes could then land on their impact markers, and zone triggering becomes testable headlessly.

- **Boss Presentation Set Pieces** *(Priority: Medium | Effort: L)*
  Bosses get bespoke presentation beyond the skill archetype library: trait visuals that persist and react to released results, and effects fired by traits rather than casts. The Hue-Eater's Gathered Light is the first case (`Encounter_Design_Document.md` 2.2).

---

## Characters & Progression

- **Trinket: a talent-tree-gated fourth gear slot** *(Priority: Low | Effort: M)*
  A fourth equipment slot unlocked by a talent tree node, on top of the committed three (Weapon, Off-Hand, Boots). Cut from itemization scope as unlikely to fit the schedule; the `Trinket` slot enum value and its UI plumbing remain in code. Picking it up needs an attribute pool in `Game_Balance.ITEM_TYPE_ATTRIBUTES` — without one `EquipmentPreset.Setup()` rolls a blank item and `Equipment.Upgrade()` crashes on the missing dictionary key — plus a reason for the slot to exist that the other three do not already cover.

- **New Role: The Abacist (Control/Sustain)** *(Priority: Medium | Effort: M)*
  A stillness-control role — the Chronophage's opposite: it forbids turn-bar movement instead of causing it, claiming the orphaned Anchor, Steadfast, and Sequence Lock effects. Unblocks the shelved turn-bar-tyrant boss concept and completes the Reanimating Statues 1 answer set; lore home: the Silent Monks of the Abacus (World_Building 5.2).

- **New Role: The Outrider (Buffer/Control)** *(Priority: Medium | Effort: M)*
  A momentum support giving the God of Adventure / Khasar Fleet its first playable role, claiming Wanderlust plus ally turn-bar pushes. Slipstream is no longer available to it — the Tidal Corsair claims it (Role_Kit_Design.md section 9.13).

- **New Role: The Underwriter (declared wagers)** *(Priority: Medium | Effort: L)*
  A role built on a mechanic type new to the genre: its skills declare a wager on an outcome before it happens (e.g. "this enemy dies within 3 of the Underwriter's turns", "this ally takes no Health damage before my next turn") and settle later — a party payoff if the prediction holds, a penalty on the Underwriter if it fails. Skill effects are placeholders to be tweaked; the declare-then-settle structure is the idea. Lore home: Iron Ledger actuarial insurance or the Arrears' Grey Ledger.

- **Nature Reroll for Tallies** *(Priority: Low | Effort: S)*
  Spend the duplicate-conversion currency to reroll an owned champion's Nature, with the current Nature excluded from the pool so the roll always changes. Sits on the existing inspect screen as a button and a confirm. The price is the design: it must stay worse in expectation than pulling for the Nature, so it reads as a pity valve for a champion the player has already committed to rather than a replacement for the hunt.

---

## Content & Encounters

- **World Boss (Timed)** *(Priority: Medium | Effort: L)*
  A powerful boss that only appears during special real-time windows (e.g. weekends or seasonal events). Ties into the God-themed event rotation from the concept doc.

- **Echo-Disrupting Boss** *(Priority: Medium | Effort: M)*
  A boss mechanic that targets Echo build-up — draining the resources Echo counts read (Instability, Tension) or cutting a cascade short — giving engine-targeting locks (Concept 1.2) a Channel 3 target.

- **Run Multiplier** *(Priority: Medium | Effort: S)*
  Let the player select a multiplier (e.g. x3, x5) before entering a repeatable encounter to auto-run it that many times and batch the rewards. Reduces friction for grinding.

- **Caravan Node** *(Priority: Medium | Effort: M)*
  An adventure node themed on the God of Adventure's caravan, selling 3 rolled offers for Supplies: a borrowed reagent in an extra slot that is lost when the adventure ends (5), +15% to one champion's highest primary attribute for 3 combats (8), or removal of an active Gamble or Escalate debuff (6). Needs a new node type, a small shop panel, and adventure-spanning effects that can target a single champion.

---

## UI & Quality of Life

- **Show a character's Role** *(Priority: Medium | Effort: S)*
  The UI never shows a Role, so the one-per-Role notification does not explain Knight against Centaur Lancer.

- **Explain the haul and Attention on first encounter** *(Priority: High | Effort: M)*
  Teach how the haul works (what waits in it, Retreat, the lost-battle payment) and how Attention and danger markers work when the player first meets them in a real adventure, rather than in the tutorial run.

- **Enemy Passive Reveal-on-Trigger with Bestiary** *(Priority: Medium | Effort: L)*
  Enemy passives show only a name and a flavor line until the effect triggers once, then the full mechanical text unlocks — for the rest of the battle and permanently in a bestiary, so knowledge transfers across encounters re-using the variant. Upgrade path from the current rule (enemy passives not inspectable at all, Concept_Document 3.2); needs investigation of screen-space budget and reveal handling first.

- **Luck and Hexed roll callout** *(Priority: Medium | Effort: S)*
  Show "Lucky" or "Hexed" combat text when the second roll from Luck or Hexed changed an outcome (a dodge, a crit, a resist), so these statuses visibly matter. `BattleResolver.RollFavoring` returns only the kept value today, so it needs to report whether the second roll decided the outcome.

- **On-character trait state markers** *(Priority: Medium | Effort: M)*
  Show trait state on the character representations instead of in passive tooltips: the Cultist's Vessel, marked by a start-of-combat passive effect; each enemy's Infraction tally; and the stack and charge counts passives write into their tooltip today (Instability, Calibration, Tension, Devotion).

- **Backing out of the tutorial lands in the hub** *(Priority: Medium | Effort: S)*
  Bug: choosing "Back" during the tutorial sends the player to the hub instead of the main menu.

- **Tooltips open on clipped-out controls** *(Priority: Low | Effort: S)*
  Bug: `tooltip.gd` opens whenever the pointer is inside its control's rect while the control is visible in the tree, even when a `clip_contents` ancestor or the screen edge hides it. It should open only over the part of the control the player can see.

- **Shop items use the rarity backdrop** *(Priority: Low | Effort: S)*
  Shop slots mark rarity with an outline shader on the icon (`shop_slot.gd`); match the rarity backdrop the inspect screen's item slots use (`menu_item_slot.gd`).

- **Desktop Window Size Option** *(Priority: Low | Effort: S)*
  A window-size dropdown in settings for Windows/Linux windowed mode, clamped to the screen size and persisted in `settings.gd`. Add if playtesters ask for it. Switching the stretch aspect from `keep` to `expand` (no letterboxing on non-16:9 screens) is a separate, larger decision: every UI scene's anchors must hold, and `post_battle_menu.gd` hard-codes a 1280×720 background.

- **Designed loading screen** *(Priority: Low | Effort: M)*
  Replace the placeholder `Loading_Screen.tscn` (dark background, label, progress bar) with a designed loading screen, possibly a transition animation between scenes.

---

## Build & Tooling

- **Export-Time Content Stripping per Game Mode** *(Priority: Medium | Effort: L)*
  An `EditorExportPlugin` that ships only the content the exported mode's `ContentPool` names, so a demo or playtest build cannot be data-mined for unreleased content. `_export_begin()` picks the mode from the `champ_collector/build/content_pool_mode` setting the export carries; `_export_file()` calls `skip()` on every resource outside that pool's dependency closure, walked with `ResourceLoader.get_dependencies()`. Blocked by **Data-Driven Content Registries** below — `preload` is a compile-time dependency, so a skipped file both breaks the script that preloads it and gets pulled into the export anyway. `GameModeRegistry.POOLS` preloads every mode, which makes all listed content reachable from a const chain, so the plugin must swap or rewrite `POOLS` for the target mode rather than rely on reachability. Scope limit worth knowing before committing: GDScript compiles into the binary, so `Types.Role` entries, per-character trait scripts and any code naming absent content still ship. What the plugin protects is stats, skill data, portraits and playability — not the existence of a name.

- **Data-Driven Content Registries** *(Priority: Medium | Effort: L)*
  Replace the hand-maintained `preload` dictionaries with mode-driven `load()`: 121 calls today, 22 in `main_instance.gd`, 27 in `equipment_preset_registry.gd`, 72 in `reagent_registry.gd`. Each one hard-wires its resource into the compiled script, which is what makes a `ContentPool` a runtime filter rather than a definition of what the build contains. Converting them is the prerequisite for export-time stripping and worth doing on its own: adding content would stop meaning editing a dictionary. Must preserve the constraint the registry comments already state — runtime `DirAccess` discovery is unsafe on the Android export — so the replacement is a generated manifest or a per-mode preload list, not a folder scan.

- **Tuning Values in Resources** *(Priority: Medium | Effort: L)*
  Move trait, Relic and Graft tuning constants, rarity ladders included, out of their scripts into `@export` fields set in each `.tres`, so every tunable number lives in a resource. Script defaults stay neutral (0 or empty), because the editor drops a `.tres` value equal to the default; the Gathered Light, Hue-Eater and Slab Toss traits already follow this. Decide whether `Scripts/game_balance.gd` moves too.

---

## World & Narrative

- **Hub faction recruitment weighting** *(Priority: Low | Effort: M)*
  A hub's ruling faction weights which Champions its Adventurers Guild offers (Concept_Document section 3.6).

- **Faction Reputation Meter** *(Priority: Low | Effort: M)*
  Track player standing with each faction. Higher rep unlocks exclusive characters or gear in that faction's hub. Reinforces the faction/synergy system noted in Concept_Document section 3.1.2.
