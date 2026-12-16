# Game Concept Document: Writborn Uprising

---

## 1. Introduction
This game is a turn based combat RPG. The main idea is to collect characters that the player can use in combat, each of them with slightly different skill sets to manage to defeat enemy encounters.

### 1.1. Design Pillar: Building a Damage Engine

Sections 1.1 and 1.2 outrank every other part of this document. Where another section conflicts with them, they win and the other section is wrong.

**The target experience** has two halves. Out of battle, the player works out which champions form a damage engine and wants to try combinations to test that composition. In battle, the player builds that engine over several turns and releases it. The **blowout** is the payoff: numbers so far past the encounter's requirement that the player suspects they broke the game through composition and execution.

#### 1.1.1. Fight shape

Expected fight lengths in section 5.3 are unchanged: the pillar changes how damage is *distributed* across a fight, not how long the fight runs. Constant round budgets plus enormous numbers requires damage to be back-loaded.

A solved encounter therefore runs as **pressure and burst**: most of its rounds are spent building — placing effects, accumulating conditions, holding position — at unremarkable numbers, followed by one resolution that ends the fight. On a solved boss the burst accounts for the majority of total damage dealt, targeting 60–80%.

**The threat curve peaks before the burst, not after.** The tension is "can I survive to the trigger", not "can I out-damage it". A burst that is guaranteed once set up is a cutscene.

#### 1.1.2. Where the blowout is legible

Enemy Health scales alongside player power, so the burst is never large relative to the enemy's Health bar. The contrast is read **inside the fight**, against the numbers the player saw during the build-up.

The calibration target is that a burst resolution deals **30 times** a declared reference basic-skill output. Per tier:

* **Fodder:** no dedicated burst. Blowout here is overkill on trash — encounters die to routine kit output.
* **Mini-boss:** one realisation, a partial burst, target around 10x.
* **Boss:** layered realisations, full burst, target 30x.

Kit structures bring these ratios within tuning distance; `Role_Kit_Design.md` section 4 holds the measured figures. Against the Boss reference profile's Defence of 120, a 30x burst needs a 30x multiplier on the scaled attribute aggregate — about five independent factors of 2x, eight of 1.5x, or three of 3x. Spread across a three-champion team under the composition law below, that is roughly two factors per champion, which normal kits can carry.

Enemy Health is deferred: an absolute value means nothing until progression and gear tiers exist, so no boss or mini-boss Health attribute is sized against these ratios yet.

`Scripts/Debug/blowout_calibration.gd` holds the reference profiles (`REFERENCE_PROFILES`) and the basic-skill baseline (`CASTER_SCALED_BASE`) these ratios are measured against — declared constants that correspond to no shipped champion or enemy, so a roster change never moves the ruler — and recomputes all of the above when the formula or the profiles change.

A boss engine builds for 4–6 rounds before its payoff, so a fight has room for two payoffs; `Role_Kit_Design.md` section 4 holds each payoff's estimated build length.

#### 1.1.3. The three damage channels

Blowout requires terms that grow independently and combine multiplicatively. Damage is produced by three channels:

1. **Scaled attributes (additive).** Attributes and gear accumulate into the skill's scaled attribute sum, as described in section 3.2.1. This channel grows steadily and stays readable, and it is the only channel a champion has access to without setup.
2. **Combined modifier (multiplicative).** Not a meter that is filled — a product assembled at the moment a skill resolves, from every damage-relevant condition true at that instant: buffs on the caster, debuffs and statuses on the target, zone effects, and skill-specific conditions. Each contributing source supplies **its own factor**, so satisfying a further condition multiplies the result rather than adding to it. A buff that raises an attribute instead feeds channel 1; a buff that modifies damage contributes a factor here.
3. **Cascade (count).** Effects that trigger off other effects, each producing its own resolution — an **Echo**. A cascade is the sequence of Echoes one action releases, which is how a single action puts many separate damage instances on screen. Every Echo carries its own combined modifier, Sanguine Pact excepted, so Echo count and modifier size compound against each other. *Echo* names the individual resolution and is the term skill, status and item text uses; *cascade* names the sequence and stays a design and code term.

**Enablers.** A fourth class of effect produces no damage at all: it creates or protects the window in which the three channels fire. Denying the enemy an answer (Blight against a healing boss), blocking an incoming effect that would break the setup (Aegis, Premonition), and buying a turn (Stun, Anchor) are enablers. They are not a damage channel and are not to be converted into one — section 1.1.1 requires the threat curve to peak before the burst, and enablers are what the player answers that threat with. A roster where every status touches damage carries fewer decisions, not more.

**Channel tag vocabulary.** Role passives (3.1.3), status effects (3.2.3), skills (3.2.4.2) and
reagents (3.3.3) are each tagged with the channel they belong to: **[Channel 1]** moves an
attribute, continuously and additively; **[Channel 2]** supplies its own factor to the combined
modifier; **[Channel 3 — Cascade]** triggers a separate resolution; **[Enabler]** does neither and
is judged by 1.1.6's collapse test instead. A double tag is dual classification on purpose — a
mechanism and a role can differ. A skill that only applies an already-tagged status inherits that
status's tags. `Scripts/Debug/kit_contribution_manifest.gd` holds the full ledger and the evidence
behind each tag.

**The composition law:** *contributions grouped by mechanic identity — buff type, debuff type, trait resource, skill effect — add into one factor; distinct mechanics form separate factors that multiply.* Character identity never enters the grouping: the same combination of mechanics scores the same whether one champion contributes all of them or three do, and adding a champion who contributes nothing relevant never changes the result. A single champion stays tame and readable on their own because their kit is usually a small number of distinct mechanics. Two or three kits whose effects contribute independent mechanics are where the fight detonates. Collection is therefore the source of the power fantasy — more kits means more distinct mechanics in play, not additional bodies multiplying the same one.

#### 1.1.4. Rules the channels must obey

* **Stack ceilings:** watch automatic accrual: an uncapped stack that accrues on its own is flagged for review when its growth could outrun the fight's numbers, and is capped only when it does. A resource the player deliberately builds may run without a ceiling.
* **Cascade termination:** every cascade must terminate, under two independent bounds. **Depth** bounds chain length — an effect triggered from inside an Echo sits one level deeper, and a chain able to re-enter itself is a defect, not a large number. **Fan-out** bounds how many Echoes one originating action may release in total, which depth does not constrain: many Echoes at the same level are breadth, not depth. The two do not substitute for each other.
* **A trigger fires once; the Echoes it yields are not separately re-triggered.** Each trigger source fires at most once per originating action, and that single firing yields an Echo count. Repetition is therefore expressible without re-entry — an effect may deliberately resolve once per point of a status's remaining duration or once per remaining zone charge, and repeat Echoes are what make Echo count multiply against the other two channels rather than add to them. A count read from a live quantity is fixed when the trigger fires, not re-read as the Echoes drain it.
* **Every Channel 3 contribution to the same cascade adds into one Echo count.** A contribution is either an **enabler**, which can create a cascade where the action had none, or an **extender**, which only adds to a cascade an enabler already created — an extender contributes nothing when nothing else enabled.
* **The combined modifier multiplies the scaled attribute aggregate, not the final damage.** The placement is damage-equivalent either way, since Defence's mitigation ratio no longer depends on the aggregate (see the next bullet); it stays on the aggregate to keep one multiplicative pipeline, where the trait and ramp multipliers already apply.
* **Defence keeps its full percentage weight at burst scale.** Defence's mitigation ratio is taken against a fixed scale constant, not against the caster's own scaled aggregate, so a given Defence value cuts the same percentage of damage whether the hit is a basic swing or a burst: varying `Defense_Ignore_Factor` from 1.0 to 0.0 nearly doubles a burst's damage. Defence-ignore is a legitimate lever at every scale, not only on basic and mid-sized hits.
* **Base attribute values stay tame.** Growth belongs in the combined modifier and cascade channels. Inflating base attributes to chase the pillar breaks fodder tuning and Health-bar readability.
* **The combined modifier's boundary is the caster's scaled aggregate, not every damage-relevant term.** Three paths sit outside it by design, not as omissions to close later: target-side reductions (Spotlight's incoming-damage cut) apply to final damage, since pre-mitigation placement would make them stronger than intended; the crit path (Exposed_Facet, Cracked_Facet) stays its own, since crit chance saturates at 100 and crit damage is countered by target Knowledge; and Barrier absorbs after damage resolves.
* **The status-effect cap is eight, shared across buffs and debuffs.** Eight slots hold a mix of self-inflicted stacks, opponent debuffs, and ally buffs, several arriving with no cast at all (trait/graft/zone triggers). Assembling many distinct mechanics onto one target competes with your own stacks and with what the opponent has landed on you — a deliberate resource constraint, not to be raised or split by category. An application past the cap is denied outright (no application, no effect) rather than silently dropped, so the player can see why a status didn't land.

#### 1.1.5. Resolution and presentation

The burst is a mechanic, not an effect layer applied afterwards — how it resolves on screen carries as much of the emotion as the numbers do. A burst resolves as a **visible sequence**: each Echo lands one at a time, attributed to its source, with the tempo and magnitude escalating through the cascade rather than flushing at once. A skill's results land when its effect visibly hits, and each Echo lands with its own effect, growing through the cascade.

#### 1.1.6. Rejection test

Applied to every new mechanic, skill, item, and encounter:

> If a mechanic's best case is a linear improvement over not having it, it does not serve the pillar.

A mechanic passes one of two ways: by feeding one of the three channels in a way that multiplies with something else in the game, or by gating a burst that fails without it. A mechanic that only makes an existing number somewhat larger is rejected regardless of how well it fits the theme.

The second route is the enabler class in section 1.1.3, and it is held to the **collapse test**: removing the mechanic has to make the fight go materially differently — the burst does not happen, or does not survive to happen. An enabler that is merely useful to have fails, the same as a linear damage bump does.

#### 1.1.7. Engine anatomy and build steps

An engine is assembled from four parts, supplied across the team's kits; no single kit needs all of them:

* **Accumulator** — builds a resource over turns: stacks, charges, a skill that grows with use.
* **Accelerator** — makes an accumulator grow faster than its own accrual.
* **Threshold trigger** — fires once a condition has been met: an accumulator reaching a count, a quantity passing a value, or a set of conditions standing together.
* **Protector** — keeps the build-up and its window intact; the enabler class in 1.1.3.

A **step** is a player action whose value depends on what earlier actions set up. Waiting out a cooldown is not a step. A team's engine should show at least two of these properties across its kits:

* **Ordering** — doing A before B gives a different result than B before A.
* **Cash-out timing** — a real choice between converting now and building further.
* **Interruptible build-up** — the opponent can damage the build-up, giving an engine-targeting lock (1.2) something to hit.
* **External input** — another kit can feed it.

A sequence the player cannot read fails this guidance. A correct sequence may work in many encounters but not in every one; how often encounters contest it scales with its output, so a low-output engine may run uncontested.

`Role_Kit_Design.md` 10.4 classifies every kit by these parts and properties.

### 1.2. Design Pillar: Key and Lock

**The target experience:** the player works out what an encounter demands, matching key champions to its lock mechanic. The **realisation** ("that combination works together?") is the moment the key is found.

* A **lock** is an encounter mechanic that defeats a team lacking its answer. It either targets the engine, disrupting its build-up or its window, or stands independent of it.
* A **key** answers a lock. It is most often an enabler, and sometimes a specific damage engine.
* **Unsolved is a wall at Boss tier.** An encounter is solved when the team brings a key to each lock. Without one, the lock prevents the engine from ever resolving. A team with the key but no engine has a slow fight: the key leaves the opponent's damage untouched, so the team is usually overrun before its chip damage finishes the encounter. Fodder and mini-boss keep their own texture, per 5.3, which is the tie-breaker on this bullet.
* **A lock is taught before it is tested.** Most Fodder encounters on an Adventure carry light versions of that Adventure's boss lock, so the player meets the mechanic in part before the boss demands its key.

---

## 2. Core Gameplay Loop
The core gameplay follows a cyclical "Prepare, Engage, Reward, Grow" loop designed to balance short-term satisfaction with long-term strategic planning.

### 2.1. The Loop Overview

**Preparation & Management:** The player manages their roster, equipping gear (Weapons, Off-hands, Boots) and selecting a team of characters whose Roles and Attributes (like Speed and Mysticism) complement each other.

**Engagement Choice:** Players pick combat nodes to enter, such as routine "Grind" maps, high-stakes Boss encounters, or God-themed Events, and may spend Supplies where content offers it to temporarily empower their team.

**Turn-Based Engagement:** Players engage in combat where the Speed attribute determines turn order on the "turn bar."

- Routine Fights: Players use overwhelming power to clear enemies quickly for resources.

- Tactical Puzzles: Players must carefully time skills and manage Accuracy/Resistance to overcome specific boss mechanics.

**Reward Acquisition:** Victory grants Experience, Currencies (Area Unlocks/Thematic resources), and loot ranging from Common to Legendary rarity.

**Character Progression:** Players use rewards to Ascend characters, upgrade skills, and refine item affixes, increasing their power to unlock the next Tier of challenges.

### 2.2. Short-Term vs. Long-Term Loops
| Loop Type | Focus | Primary Activity |
|-----------|-------|------------------|
| Short-Term (Daily) | Efficiency | Running routine fights to gather crafting materials and XP; completing daily God-themed events. |
| Mid-Term (Weekly) | Strategy | Solving "Puzzle" encounters and bosses to acquire Role-specific gear or rare Relics; participating in rotating God events (e.g., God of Rules’ floor dungeon). |
| Long-Term (Monthly) | Collection | Using Commissions of guilds to acquire new characters, completing faction-specific synergies, and uncovering the "Forgotten God" through world exploration. |


---

## 3. Core Mechanics
- Collecting characters
- Turn based strategic combat
- Bosses
- Gearing characters
- Upgrading character skills
- Supplies, a spendable resource for temporary empowerment
- Applying effects onto the turn bar. If a character stops within applied zones of the bar, certain effects trigger. The turn bar is split into a set of "zones" that can have effects applied to them through skills.
- Central hub area to manage characters, gear and access different game modes.

### 3.1. Champions
The terms Champion, Character, Hero are synonymous for the playable characters a player can acquire and use.
For now there are no Common Characters that are usable by a player.
There is a maximum level of 50.

#### 3.1.1. Character Attributes
Each character is defined by a set of core attributes:
*   **Primary Stats:** 
    * Health
        * Determines how much damage a character can take before being defeated.
    * Speed
        * Influences turn order in combat.
    * Attack
        * A common scaling attribute for damaging skills (see 3.2.1 "1. Damage Calculation" — every skill defines its own attribute weighting).
    * Defense
        * Reduces incoming damage from every skill, regardless of which attributes it scales with.
    * Accuracy
        * Affects the likelihood of successfully landing debuffs or status effects on enemies.
    * Resistance
        * Reduces the chance of receiving debuffs or status effects.
    * Mysticism
        * A common scaling attribute for damaging skills, alongside Attack (see 3.2.1 "1. Damage Calculation").
    * Knowledge
        * Increases the effect of ally turn bar zones placed by this character. Also reduces critical damage taken.
    * Critical chance
        * The likelihood of landing a critical hit, which deals increased damage.
    * Critical damage
        * The multiplier applied to damage when a critical hit occurs.
* **Secondary attributes:**
    * Level
    * Experience
    * Skill levels
    * Role
    * Faction
    * Rarity
    * Name
    * Renown

#### 3.1.2. Progression Systems
* Renown
    * Five ranks per champion. Each rank costs one duplicate of that champion and grants +6% of
      the base value in a chosen attribute (Speed +3%), stacking uncapped within an attribute.
      Applied to the base sheet before gear. Critical chance and Critical damage are excluded.
* ~~Aura~~
* Synergy through combination of faction or characters
* Area?
* Home base upgrades?
* ~~Clan~~
* Events

#### 3.1.3. Character Role
Each character role should define a baseline for a character but not necessarily the specifics of it. It will restrict which skills it could use as well as define its starting primary attributes.

A role is not a 1 to 1 map of a character, it is a field to help describe the character. Much like any other field populated.

Each Role can have one or two main purposes in combat but it doesn't have to restrict their kit of skills. The types:
- Damage
    - Revolves around either or both relying on other characters or by themselves to deal significant amounts of damage onto the opponents.
- Sustain
    - The intent of the sustain purpose is to keep ally characters alive, either or both through being able to tank incoming damage or healing through buffs or abilities.
- Debuffer
    - Applies various debuffs to enemies to either make them weaker, take more damage, become slower etc. So to make the encounter easier by affecting opponents.
- Control
    - Manipulates turn order, skill availability or targeting of skills.
- Buffer
    - Applies various buffs to allies to make them stronger.

**Sustain, Control, and denial purposes are discharged through the enabler class of section
1.1.3.** They reach the burst rather than build it, so a Role carrying one of them needs no damage
channel allocated on that purpose's account. Those skills must be **authored with intent and
counted as kit content**, each held to 1.1.6's collapse test: a Role that fills all three slots
with damage while its declared Sustain or Control purpose goes unserved has failed its Role,
whatever its damage channels score.

A Role's contribution also has a **direction** — self-facing when its kit's value shows up in its
own output, exported when the value shows up on teammates, whether as a damage factor they carry or
as the window they survive in. Both are load-bearing; the intended per-Role allocation across the
roster lives in `Role_Kit_Design.md` section 5.

Every Role passive below carries a channel tag (see 1.1.3's tag vocabulary).

Current roles, their identity and purpose exist as follows:
- Emissary
    - A field agent of the Iron Ledger who wins by building a case against the enemy rather than overpowering them. Keeps a per-enemy tally of Infractions (see the Standing Record passive) and issues Edicts — formal rulings whose severity is read off the target's Infraction tally. Punishment effects stay gradual rather than binary: no hard skill sealing or turn bar manipulation; instead buff duration reduction, resistance bypass, and attribute sanctions, all scaling with the target's Infraction count. Primary attributes: Accuracy, Knowledge.
    - Purpose: Debuffer, Control
    - Passive: Standing Record [Enabler] - Every enemy has a personal Infraction tally that only grows and is never consumed. An enemy gains one Infraction whenever they gain a buff, place a zone, land a debuff on an ally, or has one of their own buffs stripped to zero duration by Signed Writ. The tally is counted up to a cap of 9 for skill effects. The passive owns a rarity-dependent rate per Infraction on the target; a skill may state its own multiple of that rate, never a rate of its own.
        - 2.5% per Infraction Uncommon, 3% Rare, 3.5% Epic, 4% Legendary
    - Fielded by: `Emissary.tres`
- Thief
    - A squishy damage dealer, focusing on set-up through skills and bypassing enemy defenses. Primary attributes: Attack.
    - Purpose: Damage.
    - Passive: Between the Plates [Channel 1] - Every attack ignores a percentage of the target's
      Defense, subtracted in points after every other Defense modifier has applied.
        - 12% Uncommon, 16% Rare, 20% Epic, 25% Legendary
    - Fielded by: `Thief.tres`
- Lancer
    - A shock cavalry fighter who reads distance on the turn bar and turns it into a heavier hit, at the cost of its own tempo. Primary attributes: Attack, Speed.
    - Purpose: Damage
    - Passive: Couched Lance [Channel 2] - Rending Charge deals x% more damage per turn-bar section between the Lancer and its target (counting both their own sections, so the same section is 1 and opposite ends of the bar is 5), then throws the Lancer back 10% of the turn bar per section charged.
        - +9% per turn-bar section Uncommon, +12% Rare, +15% Epic, +18% Legendary
    - Fielded by: `Centaur_Lancer.tres`, `Knight.tres`. `Hunter.tres`
- Alchemist
    - A support character that focuses on buffing allies and debuffing enemies through various concoctions. Signature zone: Catalyst Cloud (see section 3.2.4.1). Primary attributes: Knowledge, Mysticism.
    - Purpose: Debuffer, Buffer
    - Passive: Fresh Batch [Enabler + Channel 2] - At the start of combat the Alchemist brews one concoction: a reagent drawn at random from an Alchemist-exclusive pool, occupying its own slot beyond the three brought reagents. It follows normal reagent rules (consumable once, by any champion, on their turn) except that it is never added to the inventory - if unconsumed when the battle ends, it is lost. Each fielded Alchemist brews their own concoction. Whenever any ally, the Alchemist included, consumes a reagent (brewed or brought), the whole team gains a damage buff for 2 turns, under the Alchemist's own bucket key (distinct from Fractured Idol's reagent damage bonus, so the two multiply rather than add).
        - Brew potency: 90% Uncommon, 100% Rare, 110% Epic, 120% Legendary (relative to a standard reagent of equivalent effect); the brew pool holds 3 lesser reagents at Uncommon and Rare, 4 at Epic and Legendary (see section 3.3.3)
        - Brews are self-targeted (the consumer is always the recipient). Magnitudes: Lesser Restorative Brew heals 10% of max Health; Lesser Tincture grants +5% to one random primary attribute, battle-long; Lesser Barrier Brew grants a Barrier absorbing 40% of max Health; Lesser Purging Brew (Epic/Legendary pool only) removes 1 debuff.
        - Team damage buff: 20% Uncommon, 23% Rare, 26% Epic, 29% Legendary.
    - Fielded by: `Alchemist.tres`
- Sorcerer
    - A damage dealer that harnesses the power of magic to deal Area of Effect damage and control the battlefield. Wields the unstable, shunned magic left behind by the God of Magic, and excels at drawing power from reagents scavenged from that era's ruins. Signature zone: Unstable Rift (see section 3.2.4.1). Primary attributes: Mysticism, Knowledge.
    - Purpose: Damage, Debuffer, Control
    - Passive: Arcane Instability (implemented) [Channel 3] - Each skill grants one Instability after it resolves, once its Echoes finish (maximum 5); a skill used outside the Sorcerer's turn grants its own at once; Instability does not persist between combats. Consuming a reagent grants two and amplifies the reagent's effect. A gain that would carry Instability past 5 releases a Surge — damage to every character, the Sorcerer included, scaling 1.4x with the Sorcerer's Mysticism, never a critical hit — and resets Instability to 0. Only a Surge lowers Instability. Cataclysm Echoes once per Instability held when cast, the first Echo at 50% and each later one compounding on the previous; a repeated debuff is not reapplied, only the damage.
        - Echo compounding: 1.20 Uncommon, 1.30 Rare, 1.40 Epic, 1.50 Legendary
        - Reagent amplification: 20% Uncommon, 30% Rare, 40% Epic, 50% Legendary
        - First Echo fraction: 50% at every rarity
    - Fielded by: `Sorcerer.tres`
- Scholar
    - A support character that focuses on knowledge and strategy to enhance allies' abilities and exploit enemy weaknesses. The zone-clearing specialist: the Scholar's kit is one of the two dedicated ways to remove zones from the turn bar (see section 3.2.4.1). Primary attributes: Knowledge.
    - Purpose: Debuffer, Buffer
    - Passive: Field of Study [Channel 2, exported] - Every attribute buff or debuff the Scholar's team applies is amplified additional percentage points: Uncommon 7%, Rare 8%, Epic 9%, Legendary 11%. Critical Chance and Critical Damage are excluded.
    - Fielded by: `Centaur_Archivist.tres`
- Diviner
    - A squishy support.  Primary attributes: Mysticism.
    - Purpose: Sustain, Debuffer
    - Passive: Foresight [Enabler] - Place debuffs on enemies if they are close enough behind the Diviner on the turn bar when the Diviners turn starts. Applies Enfeeble for 1 turn, with no resist roll (symmetric to the Tactician's Plan applying Empower).
        - 10% Uncommon, 15% Rare, 20% Epic, 25% Legendary
    - Fielded by: `Diviner.tres`
- Appraiser
    - A master at exploiting enemy weaknesses, allowing opportunity for the team to easily deal critical hits. Primary attributes: Critical Chance, Knowledge.
    - Purpose: Debuffer, Buffer
    - Passive: No Wasted Margin [Enabler] - Team-wide. For every percentage point of an ally's Critical Chance above 100, that ally gains Critical Damage instead of the excess being discarded: 2 percentage points Uncommon, 3 Rare, 4 Epic, 5 Legendary.
    - Fielded by: `Appraiser.tres`
- Tactician
    - A squishy support. Primary attributes: Knowledge, Speed.
    - Purpose: Buffer
    - Passive: Plan [Channel 1] - Gives buffs to allies who are within x% behind the Tactician on the turn bar when their turn starts. Applies at every rarity; only the Tactician's own self is excluded.
        - 10% Uncommon, 15% Rare, 20% Epic, 25% Legendary
    - Fielded by: `Tactician.tres`
- Symbiote
    - A character weak by default, able to permanently graft itself onto an enemy in battle to gain that enemy's graft effect and an attribute bonus at the cost of a drawback. Primary attributes: Health, Resistance.
    - Purpose: Sustain, Buffer
    - Passive: Graft [Channel 1, mechanism only — the bound graft effect's own channel is
      pool-dependent, see `Symbiote_Graft_Pool.md`] - The Symbiote begins ungrafted and comparatively weak. Once per lifetime, during any battle and as a free action, the Symbiote may target a living enemy and graft onto it, confirmed through a warning that the choice is permanent. Grafting is irreversible: it binds that enemy's graft effect to the Symbiote for the rest of its existence, and can never be undone or replaced. A graft grants the Symbiote its bound effect, a bonus to attributes, and a drawback; the effect and attribute bonus scale with the Symbiote's own rarity, while the drawback does not. A graft takes hold immediately. Once grafted, the graft option is no longer offered for that Symbiote.
    - Fielded by: `Symbiote.tres`
- Jester
    - An unconventional tanking character that does not have significantly high Health or Defense but relies on skills that provoke hits to the Jester and dodge them. Primary attributes: Accuracy, Knowledge, Speed.
    - Purpose: Damage, Sustain
    - Passive: "Double the fun!" [Enabler] - A base 5% chance to completely avoid the damage of an incoming attack (debuffs from the attack still land). Each hit that lands instead of being avoided increases the chance by a rarity-dependent amount, up to 3 stacks: Uncommon +3%, Rare +4%, Epic +5%, Legendary +6% per stack. Avoiding damage resets the chance to the 5% base. Increases the chances of being targeted.
    - Fielded by: `Jester.tres`
- Cultist
    - Consumes ally buffs or health to empower their own skills, dealing damage or applying debuffs. Primary attributes: Mysticism, Attack.
    - Purpose: Debuffer, Damage
    - Passive: Chosen Vessel [Channel 1 + Channel 2] - At the start of combat the Cultist marks a random ally (the Cultist excluded) as their Vessel. Whenever the Cultist uses a non-basic skill, the Vessel loses 10% of their max Health and the skill gains a rarity-dependent power bonus. The drain can kill the Vessel. When the Vessel dies (from any source), the Cultist gains the Attune buff for 3 turns (see section 3.2.3.2), a new random ally is marked as the Vessel if any is alive, and the Cultist permanently gains Devotion: a rarity-dependent damage bonus for the rest of the fight, in its own bucket, uncapped and never spent. If all allies are dead then nothing happens.
        - Power bonus: 15% Uncommon, 20% Rare, 25% Epic, 30% Legendary
        - Devotion bonus: 65% Uncommon, 75% Rare, 85% Epic, 100% Legendary
    - Fielded by: `Cultist.tres`
- Bar Brawler
    - A health focused character, dealing damage, tanking and applying a few buffs. Attacks scales of health primarily. Primary attributes: Health.
    - Purpose: Sustain, Buffer
    - Passive: "On the House!" [Enabler] - Whenever the Bar Brawler gains a buff, from any source, he shares a round: all living allies (the Bar Brawler included) heal a rarity-dependent percentage of their own max Health. The round is poured at most once between each of the Bar Brawler's turns - further buffs gained before his next turn do not trigger it again.
        - Heal per round: Uncommon 6%, Rare 7%, Epic 8%, Legendary 9%
    - Fielded by: `Bar_Brawler.tres`
- Bloodmage
    - Spending their own or allies health for big pay-off skills in terms of damage or applying shields based on sacrificed health. Primary attributes: Health, Mysticism.
    - Purpose: Sustain, Damage
    - Passive: Hemoclarity [Channel 1] - For every 1% of max Health missing (capped at 80%), gain increased Mysticism, and the same percentage increases all healing and Barrier absorption the Bloodmage creates.
        - Per 1% missing: 0.7% Uncommon, 0.8% Rare, 0.9% Epic, 1.0% Legendary
    - Fielded by: `Bloodmage.tres`
- Herald of the loom
    - A stance character whose three threads shape how its Echoes and debuffs behave. Primary attributes: Mysticism, Accuracy.
    - Purpose: Debuffer, Buffer
    - Passive: Weft and Warp [Channel 3 — Cascade] - The Herald always holds exactly one thread, starting on Silver at battle start; switching is a free action available any number of times during the Herald's own turn, and the active thread persists as ordinary trait state (not a status effect) until changed again. Golden Thread: gain 1 Tension (capped at 7) the first time another ally acts between the Herald's turns. Silver Thread: the Herald's own applied debuffs cannot be resisted and last 1 turn longer. Black Thread: extends the cascade the Herald's own action produces by one Echo (an extender — it adds nothing on a cast that has no Echo of its own). Echoes the Herald produces deal bonus damage.
        - Self-bonus: +10% Uncommon, +13% Rare, +16% Epic, +19% Legendary
        - Starting Tension: 0 Uncommon/Rare, 1 Epic/Legendary. Tension does not persist between combats.
    - Fielded by: `Herald_of_the_loom.tres`
- Chronophage
    - A speed focused character, applying various speed modifying skills onto the turn bar and primarily deals damage based on the Speed attribute. Signature zones: Flicker Zone and Temporal Sinkhole (see section 3.2.4.1). Primary attributes: Speed.
    - Purpose: Control
    - Passive: Time Tithe [Channel 3 — Cascade] - When the Chronophage's skills remove or reduce an enemy's turn bar, the Chronophage absorbs a portion of the stolen amount as its own turn-bar progress. When the Chronophage's effects move an ally forward on the turn bar and no other ally (the Chronophage included) is in that ally's turn-bar section, the ally gains Borrowed Time for 1 turn (see section 3.2.3).
        - Tithe: 25% Uncommon, 35% Rare, 45% Epic, 55% Legendary
        - Borrowed Time strength: 30% Uncommon, 40% Rare, 50% Epic, 60% Legendary
    - Fielded by: `Chronophage.tres`
- Architect
    - A methodical charge & support character aligned with the God of Rules. Instead of raw aggression, they construct "Logic Chains" over the course of battle, eventually "solving" the encounter with a massive structural shift. Primary attributes: Knowledge, Defense.
    - Purpose: Buffer, Damage
    - Passive: Calibration [Channel 1 + Channel 2 + Enabler] - The Architect accumulates Calibration charges (maximum 12; charges do not persist between combats). Basic skills grant one charge, and the Architect's constructed zone (Raise the Frame) generates one charge per character that uses it. The Architect's non-basic skills consume charges and scale with the amount consumed: a few charges empower defensive ally buffs, while the finisher consumes all held charges and resolves in tiers - 1-4 charges deal damage only, 5-8 add a structural effect on top of the damage, 9-12 additionally re-erect the Architect's construction zone for free. Tier thresholds are fixed across rarities; rarity scales per-charge potency.
        - Per-charge potency: 4% Uncommon, 6% Rare, 8% Epic, 10% Legendary
    - Fielded by: `Architect.tres`
- Tidal Corsair
    - Damage dealer. Primary attributes: Attack, Speed.
    - The Tidal Corsair is a Combo character where you plan your moves ahead, highly mobile but not inherently strong unless you set up your attacks correctly.
    - Purpose: Damage
    - Passive: Wrangle the Sea [Channel 2 + Enabler] - Boarding Strike grants a Steel stack, Saltwater Shot grants a Sea stack (up to 3 held). Corsair's Reckoning consumes all stacks and resolves by composition: Steel only (Broadside) adds bonus damage per Steel stack; Sea only (Bring Her Alongside) raises or resupplies The Gilded Deck at 3 charges per Sea; mixed (Boarding Party) deals base damage, adds 1 Deck charge per Sea, and grants every other living ally Slipstream for 2 turns and Haste for 1 turn. An ally whose turn starts on the Deck gains a permanent Sea Legs stack, boosting their own highest primary attribute (not Health), scaled by the Corsair's Knowledge, capped at 5.
        - Damage per Steel stack: 45% Uncommon, 50% Rare, 55% Epic, 60% Legendary
        - Sea Legs bonus per stack: 6% Uncommon, 8% Rare, 10% Epic, 12% Legendary
        - Known bug: the in-combat Sea Legs tooltip has been observed showing a lower percent on a
          later stack than an earlier one on the same standing deck. The resolver's own stacking
          math and emitted `CombatResult` are confirmed correct (`Role_Kit_Design.md` section 9.13);
          the defect is somewhere in the live UI rendering, unreproduced outside actual play.
    - Fielded by: `Tidal_Corsair.tres`
- Plague Doctor
    - A debuff focused character, applying various damage over time and stat reducing debuffs to enemies. Signature zone: Miasma (see section 3.2.4.1). Primary attributes: Mysticism, Resistance.
    - Purpose: Debuffer
    - Passive: Comorbidity [Channel 2 + Channel 3] - An enabler: a debuff placed by the Plague Doctor's skills enables a cascade whose Echo count is every distinct debuff type present on the target beyond itself (any source, uncapped, subject to the shared cascade fan-out cap in section 1.1.4), damaging or not — a non-damaging debuff type raises the count without echoing itself. Each repeat resolves as its own Echo, visible to other Channel 3 effects that react to Echoes. Every tick of these debuffs, Echoes and forced ticks included, raises the damage of their later ticks on that target for the rest of the battle: 7/8/9/10% by rarity at first, each further rise smaller than the last.
        - Known gap: the zone-trigger debuff path (used by Miasma's Blight) does not thread the
          Comorbidity flag, so Blight itself never repeats — only debuffs placed by non-zone
          skills (e.g. Outbreak's Plague) do. See `Scripts/Debug/kit_contribution_manifest.gd`
          (Comorbidity entry) and `apply_debuff_effect.gd`'s zone-trigger branch.
    - Fielded by: `Plague_Doctor.tres`
- Warlord
    - A buffing tank character, applying various buffs to self and allies while being able to take a lot of damage. Primary attributes: Health, Defense.
    - Purpose: Sustain
    - Passive: Shield Wall [Enabler] - When an ally within 15% of the Warlord on the turn bar (in front or behind) takes attack damage, a portion of that damage is redirected to the Warlord instead. Proximity is checked at the moment the damage lands. Redirected damage is mitigated by the Warlord's Defense, not the ally's. AoE attacks are soaked separately for each affected ally within the window. A debuff from an enemy that lands on an ally within the window passes 1 turn of its duration to the Warlord, leaving the ally at least 1 turn.
        - Redirected portion: 15% Uncommon, 20% Rare, 25% Epic, 30% Legendary
    - Fielded by: `Warlord.tres`

### 3.2. Combat
The player fields a team of up to 3 characters in a battle, at most one per Role, and every character starts each battle at full Health, except inside a Gauntlet (section 3.9). The party is ordered left to right, in the order the characters are picked in the pre-battle menu; some skills target by battlefield position (see the targeting types in section 3.2.4). Combat is turn based, using the Speed attribute of each character to move a representation across a "turn bar". When a characters representation has crossed the entire bar, the game will pause for input to resolve their turn and then finish by putting the representation of the character back to the beginning. Then the system keeps going. The player can leave a battle at any time from the battle menu; leaving counts as a loss.

<br/>

There will be two types of combat, sharing all the core systems but one adds another layer of difficulty.

The first is simple fights to be routine and grind options to add to a players power fantasy, usually not requiring a specific combination of characters/skills but rather a numeric check of characters levels/gearing.

The second type is the main challenge in the form of puzzle of sorts. Each encounter should require one of two or three combinations of specific skills to defeat, or a significantly larger value of character levels/gearing than expected of the encounter.

Before a battle the player sees the enemy composition, not the enemies' skills. In battle, enemy passives are not inspectable (unlike the player's own): the player learns enemy mechanics by observing them in play, and that knowledge carries into later encounters that re-use the same enemy variants.

<br/>

After a combat event, the players characters are healed to full and their skill cooldowns reset. They are given some kind of reward, usually in terms of experience and sometimes equipment.


#### 3.2.1. Combat Formulas
##### 1. Damage Calculation
Damage is ratio-based rather than subtractive: the attacker's scaled attributes are weighed
against the defender's Defence to produce a mitigation percentage, so no hit is ever fully
negated by a stat gap.

```
Combined_Modifier = Π over every damage-relevant condition true at resolution (its factor)
Caster_Scaled = Σ over the skill's weighted attributes (attribute_weight * Caster's attribute) * Combined_Modifier
Effective_Defence = Defender's Defence * Skill's Defense_Ignore_Factor
Damage_Ratio = Caster_Scaled / (Effective_Defence + Caster_Scaled + 1)
Mitigation = Minimum_Damage_Percent + (1 - Minimum_Damage_Percent) * Damage_Ratio
Damage = Mitigation * Caster_Scaled * Critical_Multiplier * Random_Multiplier
```

- Every skill defines its own attribute weighting rather than a fixed Attack/Mysticism split,
  so a skill can scale off any mix of attributes (e.g. a Speed-scaling strike, or a hybrid of
  Attack and Knowledge) — there is no fixed damage-type split, only per-skill weighting.
- `Defense_Ignore_Factor` is a per-skill dial (0.0-1.0) for bypassing Defence — an armor-piercing
  skill sets it below 1.0, and 0.0 ignores Defence entirely.
- `Minimum_Damage_Percent` is a mitigation floor: no matter how far Defence outstrips the
  attacker's scaled attributes, every hit still chips away at the target.
- `Combined_Modifier` is the multiplicative channel described in section 1.1.3: one factor per
  contributing mechanic (caster buffs, target debuffs and statuses, zones, skill conditions),
  multiplied together at resolution time rather than accumulated into a stored value. It multiplies
  `Caster_Scaled` before `Damage_Ratio` is computed, per section 1.1.4 — not the final damage
  product — so it is the term the blowout is built out of.
- `Random_Multiplier` keeps a range of 0.95 to 1.05, preventing every hit from being the exact
  same value.

##### 2. Turn Order and Speed
Turn order is not resolved once per round; each character moves continuously along a turn bar
(see the combat overview above) at a rate proportional to their Speed relative to the fastest
combatant in the fight, and acts the instant they reach the end. A character with double
another's Speed reaches the end roughly twice as often, rather than simply going first — Speed
is a rate, not a priority ranking.

##### 3. Debuff and Status Effect Application
Main attributes: Accuracy and Resistance.

**Debuff Success Rate Formula:**
```
Contest = Caster's Accuracy * Random_Multiplier_A vs Target's Resistance * Random_Multiplier_B
```
- Both sides roll an independent random multiplier (0.85 to 1.0) against their stat; the debuff
  lands if the caster's rolled Accuracy exceeds the target's rolled Resistance.
- There is no base chance and no floor or ceiling: a sufficiently large Accuracy-Resistance gap
  makes a debuff land (or resist) with effective certainty. Encounters that rely on a debuff as
  the intended solution must be tuned so that counter-play's Accuracy beats the target's
  Resistance.
- A debuff a character places on itself skips the contest and always lands; Aegis still blocks it.

Accuracy is therefore a key stat for the Emissary and Jester, who rely on disrupting enemies rather than on raw damage, and high Resistance is what keeps a tank like the Warlord from being crippled by debuffs.

##### 4. Critical Hits
Critical Chance and Critical Damage are primary attributes, rolled per hit rather than fixed
per character.

**Critical Hit Chance Formula:**
```
Crits if: random_integer(1, 100) <= Attacker's Critical Chance
```

**Critical Damage Formula:**
```
Critical_Multiplier = max(Minimum_Crit_Damage, Attacker's Critical Damage - Defender's Knowledge * 0.5)
```
- A defender's Knowledge blunts incoming critical hits, giving Knowledge-scaling roles (Scholar,
  Appraiser, Architect) a secondary defensive niche.
- `Minimum_Crit_Damage` ensures a critical hit always deals meaningfully more damage than a
  normal hit even against a very high-Knowledge defender.

##### 5. Enemy Target Selection

**Targeting Priority Formula:**
```
Priority = (Health + Defence) * Trait_Weight_Multiplier * Buff_Weight_Multiplier
```
- Enemies attack the highest-priority character their skill can legally target, recomputed at the
  start of every turn. Selection is an ordering, not a chance roll — the same character stays the
  target until the ordering changes.
- The baseline is durability, so building a tank is what draws fire. Trait and buff multipliers
  (Spotlight's 1.5x) shift a character up or down that order; multiple multipliers combine.

#### 3.2.2. Magic system (only as a potential idea, might be discarded)
Strengths and weaknesses.
Most often require;
* Powerful reagents (consumable loot? Some reference to the 3rd god?)
* Chants (discoverable in e.g. ruins or hidden religious pagan texts, also reference to the 3rd god?)
    * The player might choose x numbers of chants to bring onto an adventure?
* Environmental conditions

#### 3.2.3. Status Effects
A status effect is a temporary condition that can affect a character's attributes, abilities, or behavior in combat. Status effects can be beneficial (buffs) or detrimental (debuffs) and can significantly influence the outcome of battles.

An attribute-modifying status holds its effect continuously for its whole duration: it affects
every relevant calculation, not only the holder's own turn or moments when the holder is
directly targeted. A Defense buff lowers incoming damage between the holder's own turns just as
much as a Speed buff changes how fast the holder advances on the turn bar.

Unless stated otherwise, a buff or debuff lasts 2 turns.

Status effect descriptions are surfaced to the player in two places: a hover
tooltip on each status icon during combat, and a browsable glossary tab in the Hollow
Ledger. Both read the same static, authored description per effect.

Every status effect below carries a channel tag (see 1.1.3's tag vocabulary); Blind and Warped are
the dual-classified cases.

##### 3.2.3.1 Turn Bar Effects
* Anchor (Debuff) [Enabler]: The character cannot be pushed forward or backward on the turn bar by skills.
* Temporal Leak (Debuff) [Channel 2]: Every time this character moves 10% of the bar, they take damage equal to 5% of their own Speed, multiplied by the applier's damage-scaling factors (the same channel-2 factors that scale their attacks) as they stood at the moment the debuff was applied.
* Dead Weight (Debuff) [Enabler]: When the character takes damage from an attacker, they lose 3% turn bar.
* Slipstream (Buff) [Enabler]: The character passes through enemy-placed zones without triggering them.
* Steadfast (Buff) [Enabler]: The character cannot be moved backward on the turn bar.
* Resonance (Buff) [Enabler]: Ally-placed zones affect the character at double effect.
* Battle Orders (Buff) [Enabler]: When the character takes damage from an attacker, all allies gain 5% turn bar.

##### 3.2.3.2 Common Status Effects

Debuffs:
* Expose Weakness [Channel 1]: Reduces Defense, by a fixed amount or an amount its applier sets. Defence keeps its full percentage weight at burst scale (section 1.1.4), so every attacker against the holder benefits, at burst magnitudes as much as during build-up.
* Enfeeble [Channel 1]: Reduces the Attack by 30%.
* Mana Burn [Enabler]: Deals damage whenever the target uses a non-basic skill, scaling based on the target's Mysticism. The damage is incidental to the punish; it is not a combined-modifier factor.
* Burning [Enabler]: Deals a rolled 2-10% of max Health as damage per stack (mean 6%), biased by the holder's Luck or Hexed; Burning stacks, so repeated applications (e.g. standing in a Lava zone) add independent instances up to the status-effect cap. Its composable value is as a debuff *type* other mechanics key off (Opportunist, and any effect counting distinct debuff types on the target), not a factor of its own.
* Sequence Lock [Enabler]: Speed cannot be increased or decreased.
* Suppress [Channel 1]: Reduces Mysticism by 30%.
* Slow [Channel 1]: Reduces Speed by 15%, including how fast the character advances on the turn bar.
* Blind [Channel 1 / Enabler]: Reduces Accuracy by 30%.
* Unravel [Channel 1]: Reduces Resistance by 30%.
* Confound [Channel 1]: Reduces Knowledge by 50%.
* Exposed Facet [Channel 2]: Attacks against the character gain +15 percentage points Critical Chance. Contributes through the crit path (section 1.1.4) rather than the combined modifier itself.
* Cracked Facet [Channel 2]: Critical hits against the character deal bonus Critical Damage equal to 60% of the applier's own Knowledge, snapshotted at application. Same crit-path note as Exposed Facet.
* Consigned [Channel 1]: Critical Chance and Critical Damage are reduced to zero.
* Bleed [Channel 1 + Channel 2]: At the start of the character's turn, they take damage equal to 40% of the caster's Attack, multiplied by the caster's damage-scaling factors, both snapshotted together at the moment of application.
* Plague [Channel 1 + Channel 2]: Deals damage each turn equal to 30% of the caster's Mysticism, multiplied by the caster's damage-scaling factors, both snapshotted together at the moment of application. Stacks, and each stack ticks independently.
* Blight [Enabler]: Healing received is reduced by 50%.
* Severance [Enabler]: The character cannot gain new buffs.
* Hexed [Enabler]: Roll every chance roll in combat twice and take the worse result (the damage-variance roll is not favored either way — its spread is too small to matter).
* Stun [Enabler]: The character skips their next turn.
* Fatigue [Enabler]: The character's skill cooldowns do not tick down.
* Refracted [Enabler]: The character's single-target skills hit a random character instead, allies included.
* Warped [Channel 1 / Enabler]: The character's damage dealt scales with Mysticism instead of the skill's normal attribute — damage-scaling only; non-damage calculations (healing, absorb values, turn-bar effects) stay on their native attribute. Dual-classified: channel 1 by mechanism, since it re-points which attribute channel 1 reads rather than adding a term of its own; enabler by role, since forcing a target's real damage through an attribute it's weak in is denial that protects the team, not a passive attribute swap.
* Signed Writ [Enabler]: The character cannot resist debuffs.
* Sanction [Channel 2]: Attacks against the character deal +2x the applier's Standing Record rate per Infraction on the target, and all primary attributes except Health are reduced by 0.5x that rate, both set at the moment of application (see the Emissary's passive in section 3.1.3). Readable by any attacker, not only the applier's.
* Hemorrhage [Channel 2]: Attacks against the character deal +6% damage per 10% of the character's own missing Health. Readable by any attacker, not only the applier's.
* Spotted [Enabler]: Opposing single-target skills must target the character; positional and area skills are unaffected. A new application replaces the old one.

Buffs:
* Empower [Channel 1]: Increases Attack by 30%.
* Fortify [Channel 1]: Increases Defense by 30%.
* Daunting Strength [Channel 2]: Doubles the damage of the next attack. Consumed the moment that attack resolves, so it cannot bank a second bonus across a turn where the holder is stunned or casts a non-damaging skill.
* Frenzy [Channel 1]: Increases Attack and Speed by 30% but reduces Defense and Accuracy by 30%.
* Rush [Channel 1]: Increases all primary attributes except Health by 30%; when the buff expires, it applies the Stun debuff to the character for 1 turn. This Stun cannot be resisted and is applied after other expiring buffs (such as Aegis) are removed.
* Exhert [Channel 1]: Increases all primary attributes except Health by 20%, but the character loses 5% of their max Health every time they take a turn.
* Luck [Enabler]: Roll every chance roll in combat twice and take the better result (the damage-variance roll is not favored either way — its spread is too small to matter).
* Phalanx Guard [Channel 1]: Gain bonus defense.
* Attune [Channel 1]: Increases Mysticism by 30%.
* Haste [Channel 1]: Increases Speed by 20%, including how fast the character advances on the turn bar.
* True Aim [Channel 1]: Increases Accuracy by 30%.
* Clarity [Channel 1]: Increases Resistance by 30%.
* Keen Edge [Channel 1]: Increases Critical Chance by the applier's own Critical Chance, snapshotted at application.
* Insight [Channel 1]: Increases Knowledge by 30%.
* Regeneration [Enabler]: Heals 4% of max Health at the start of each turn. Sustained self-healing is buying time to survive to the trigger, the same shape as Stun/Anchor buying a turn, only continuous and self-directed.
* Barrier [Enabler]: A shield that absorbs damage up to a set amount before Health is touched. Barriers do not stack; a new Barrier replaces an existing one only if it is larger.
* Deathward [Enabler]: The next hit that would be fatal instead leaves the character at 1 Health, then the buff is consumed.
* Aegis [Enabler]: Blocks the next debuff that would land on the character, then the buff is consumed.
* Mirror Coat [Enabler]: When a debuff lands on the character, a copy is applied to the attacker, checked against the attacker's Resistance as normal.
* Opportunist [Channel 2]: The character's attacks deal +10% damage per debuff *type* present on the target (stacked instances of one debuff type count once).
* Catalyst [Enabler, provisional]: The next reagent the character consumes has +50% effect. Stacks additively with other reagent potency modifiers; has no effect on binary reagents (see section 3.3.3). Passes the collapse test only if reagents gate a burst — ratified by the itemization channels work.
* Wanderlust [Channel 1]: At the start of each of the character's turns, gain +20% to one random primary stat until their next turn.
* Overflow [Channel 1]: When this buff expires, it deals damage to all enemies, scaling with the holder's Mysticism. Resolves through the cascade machinery but always yields exactly one resolution, never an Echo count that can vary, so it multiplies nothing (section 1.1.3) — a delayed area hit, not a cascade contribution.
* Vigor [Channel 1]: Increases max Health by 30%; anything scaling with Health reads the raised value.
* Lethal Precision [Channel 1]: Increases Critical Damage by the applier's own Critical Damage, snapshotted at application.
* Spotlight [Enabler]: The character is much more likely to be targeted by enemies (1.5x targeting weight) and takes 20% less damage. Both halves are one survival tool — drawing focused fire away from the pieces a burst depends on, and taking less of what lands.
* Premonition [Enabler]: The next attack against the character automatically misses, the buff is consumed, and the character immediately answers with their own basic skill against the attacker, at full strength and at no cost.
* Rehearsed [Enabler]: The character's next non-basic skill does not go on cooldown, then the buff is consumed.
* Sanguine Pact [Channel 2, granted]: Increases the holder's damage by 12% per 10% of the holder's own missing Health, and redirects 30% of damage the holder takes to whoever applied the Pact instead. Echoes do not benefit.
* Borrowed Time [Channel 3 — Cascade, granted]: An enabler only. The holder's next damaging skill with no Cascade gains a Cascade of one Echo, at 30-60% strength by the applier's rarity, repeating every bonus the cast consumed or read without consuming anything again. A skill with a Cascade of its own (Cataclysm, Cut the Cloth), at any Echo count, or a cast another effect gives a Cascade, does not interact with it. Does not stack. Consumed only when it creates a Cascade; any other cast leaves it for a later one.
* Momentum [Channel 1]: Increases damage dealt by 15% per stack. Permanent. Stacks in place up to 10 times.
* Sea Legs [Channel 1, granted]: Boosts the holder's own highest primary attribute other than Health, by an amount its applier sets. Permanent; never expires. Stacks in place up to 5 times rather than as separate instances, each stack recomputing the boost against the current stack count.

#### 3.2.4. Skills
Skills can be categorized into three main types: Turn Bar Skills, Role Specific Skills, and Universal Skills.
Every character can have up to 3 skills. Some may also have a passive skill that is always active depending on role.

Skill targeting types:
* Single Enemy
* All Enemies
* Random Enemy
* Single Ally
* All Allies
* Random Ally
* Zone All
* Zone Ally
* Zone Enemy
* Ally Not Self
* Random One
* All Characters
* Left-most Enemy
* Right-most Enemy
* Most Injured Ally
* Most Injured Enemy
* Lowest Priority Enemy

Positional targeting (Left-most Enemy, Right-most Enemy) is absolute: it follows the left-to-right party order (see section 3.2) and is not redirected by targeting-weight effects such as Spotlight.

Of the skills a character has, they always have 1 basic skill that has no cooldown but in general is weaker or more basic than other skills.

**Description length is soft-capped**: 60 words for a skill's effect line (3.2.4.2), 120 for a passive (3.1.3). Over it, cut a clause before accepting the length — a mechanic that genuinely needs more words earns them by saying what no shorter wording can.

##### 3.2.4.1 Zone System Rules
Turn bar skills apply effects to specific zones on the turn bar.

Zone system rules:
* The turn bar is divided into 5 sections. Each section can hold at most one zone at a time.
* When placing a zone, the player chooses which section it goes into. A section that already holds a zone cannot be targeted; the placement is blocked until that zone is gone. The Tidal Corsair's Gilded Deck is the sole exception: it auto-places to the free section holding the most allies (ties toward the end of the bar, then a random free section), since Corsair's Reckoning spends its targeting on an enemy.
* Trigger: when any character's turn starts, every character standing inside a zone is affected by it — but only once per visit. A character that has been affected by a zone is not affected by it again until they leave the section and re-enter it.
* Zones do not expire with time. A zone holds a set number of charges; each time it affects a character, one charge is consumed, and when the last charge is consumed the zone dissipates.
* Zones are removed only by dedicated clearing effects — the Scholar's kit and a zone-clearing reagent. There is deliberately no universal zone-clearing skill.
* Both sides place zones; the 5 sections are shared between allies and enemies.
* The effect of ally-placed zones scales with the placing character's Knowledge (see section 3.1.1).
* Each zone belongs to one of three lore families that define its visual language: order zones (God of Rules), unstable zones (God of Magic), and momentum zones (God of Adventure).

##### 3.2.4.2 Skills by Role
Skills allocated to a specific Role, listed in the same order as their entries in section 3.1.3. A Role with no skills assigned yet keeps a placeholder heading so its absence is visible at a glance.

Every skill's `Effect:` line below carries a channel tag (see 1.1.3's tag vocabulary); a skill
combining its own effect with an applied status is tagged with both. Named status effects are
cataloged in 3.2.3.

Where a skill entry disagrees with the shipped `.tres`, the disagreement is **flagged, not silently
rewritten** — section 1.1's precedence rule makes that a fix to make, and each flag names whether
the fix belongs in the data or the document.

###### Emissary
* Citation
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1 + Channel 2] Deals damage to a single target enemy, scaling with Knowledge, increased by the Standing Record rate per Infraction on the target.
* Signed Writ
    * Type: Debuff
    * Cooldown: 3 turns
    * Effect: [Enabler] Reduces the durations of all the target's buffs by 1 turn and applies the Signed Writ debuff for 1 turn. If the target has 6 or more Infractions, buff durations are reduced by 2 turns and Signed Writ lasts 2 turns instead. Every buff this strips to zero duration adds an Infraction to the target's tally.
* Levied Sanction
    * Type: Debuff
    * Cooldown: 4 turns
    * Effect: [Channel 2] Applies the Sanction debuff to a single enemy for 2 turns; its potency is set by the target's Infraction tally at the moment of application.

###### Thief
* Stab
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Attack.
* Pierce Weakness
    * Type: Damage
    * Cooldown: 2 turns
    * Effect: [Channel 1] Deals damage to a single enemy, scaling with Attack. Ignores 2.5x the
      passive's Defense-ignore rate.
* Cut Purse
    * Type: Damage, Buff
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Enabler] Deals damage to a single enemy, scaling with Attack. Steals one
      of its buffs, which lasts one extra turn on the Thief (a permanent buff lasts 3 turns), and
      grants the Thief the Opportunist buff for 2 turns.

###### Lancer
* Lance Thrust
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Attack.
* Rending Charge
    * Type: Damage, Debuff
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Channel 2] Deals heavy damage to a single enemy, scaling with Attack and the Couched Lance passive, and applies the Bleed debuff for 2 turns.
* Disarm
    * Type: Damage, Debuff
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Enabler] Deals damage to a single enemy, applies the Enfeeble debuff for 2 turns, and pushes them backward 10% on the turn bar.

###### Alchemist
* Acrid Splash
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Knowledge.
* Catalyst Cloud
    * Type: Turn Bar (Zone)
    * Cooldown: 3 turns
    * Effect: [Enabler] Affected allies gain the Catalyst buff for 2 turns. Holds 4 charges. While Catalyst is held, consuming a non-brew reagent refunds one Alchemist brew-pool reagent into the spent slot.
* Dissolving Agent
    * Type: Damage, Debuff
    * Cooldown: 3 turns
    * Effect: [Channel 1] Deals damage to a single enemy, scaling with Knowledge, and applies the Unravel and Expose Weakness debuffs for 2 turns.

###### Sorcerer
* Arc Lash
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Mysticism. 25% chance to apply Warped for 1 turn.
* Unstable Rift
    * Type: Turn Bar (Zone)
    * Cooldown: 3 turns
    * Effect: [Channel 1 / Enabler] All affected characters, allies and enemies alike, gain the Warped debuff for 2 turns and take damage scaling with the Sorcerer's Mysticism — enemies take 30% of a standard hit, allies 15%. Holds 5 charges.
* Cataclysm
    * Type: Damage (AoE)
    * Cooldown: 4 turns
    * Effect: [Channel 1 + Channel 2 + Channel 3 — Cascade] Deals damage to all enemies, scaling with Mysticism, and Echoes once per Instability held (see Arcane Instability, section 3.1.3). Targets currently affected by the Warped debuff take 30% increased damage.

###### Scholar
* Sharp Rebuttal
    * Type: Damage, Debuff (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Knowledge. If any zone stands on the turn bar, also applies Suppress to the target for 1 turn.
* Refutation
    * Type: Turn Bar
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Enabler] Removes one zone of the Scholar's choice from the turn bar. If the zone was enemy-placed, the enemy who placed it takes damage scaling with Knowledge — 10% of a standard hit per charge remaining on the zone. If it was ally-placed, the placing ally's zone skill has its cooldown reduced by 2.
* Expose Fallacy
    * Type: Debuff, Buff
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Channel 2] Applies the Confound debuff to a single enemy for 2 turns and grants all allies the Opportunist buff for 2 turns.

###### Diviner
* Fateful Glimpse
    * Type: Damage, Heal (basic skill, no cooldown)
    * Effect: [Channel 1] Deals minor damage to a single target enemy and restores a small amount of Health to the most injured ally (the Diviner included), both scaling with Mysticism.
* Premonition
    * Type: Buff
    * Cooldown: 3 turns
    * Effect: [Enabler] Grants an ally the Premonition buff for 1 turn: the next attack against them automatically misses and is answered with their own basic skill.
* Ill Omen
    * Type: Damage, Debuff
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Enabler] Deals damage to a single enemy, scaling with Mysticism, and applies the Hexed debuff for 2 turns and the Slow debuff for 1 turn.

###### Appraiser
* Sizing Cut
    * Type: Damage, Debuff (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Knowledge, and applies the Exposed Facet debuff for 1 turn.
* Flaw Analysis
    * Type: Debuff
    * Cooldown: 2 turns
    * Effect: [Enabler] Applies the Confound and Cracked Facet debuffs to a single enemy for 3 turns.
* Full Appraisal
    * Type: Buff, Debuff
    * Cooldown: 4 turns
    * Effect: [Enabler] Consigns the caster's own Critical Chance and Critical Damage to one ally (not self) for 3 turns as the Keen Edge and Lethal Precision buffs, and applies the Consigned debuff to the caster for the same duration.

###### Tactician
* Signal Strike
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Attack.
* Fatal Flaw
    * Type: Buff
    * Cooldown: 2 turns
    * Effect: [Channel 2] All other allies gain the Daunting Strength buff for 1 turn.
* Battle Orders
    * Type: Buff (Turn Bar)
    * Cooldown: 4 turns
    * Effect: [Enabler] One ally gains the Battle Orders turn bar buff for 2 turns and the Haste buff for 1 turn.

###### Symbiote
* Spore Lash
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Resistance.
* Symbiotic Overdrive
    * Type: Buff
    * Cooldown: 5 turns
    * Effect: [Channel 1] The Symbiote gains the Exhert buff for 4 turns.
* Grafted Flesh
    * Type: Buff, Heal
    * Cooldown: 4 turns
    * Effect: [Enabler] The Symbiote loses 10% of its max Health and gains the Slow debuff for 1 turn; one ally gains the Regeneration buff for 4 turns and moves forward 12% on the turn bar.

###### Jester
* Pratfall Sting
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1 + Channel 2] Deals damage to a single target enemy, scaling with Accuracy. Deals +30% damage if the Jester avoided an attack since their last turn.
* Burning Bolas
    * Type: Damage, Debuff
    * Cooldown: 2 turns
    * Effect: [Channel 1 + Enabler] Throws flaming bolas at a single enemy, dealing damage scaling with Attack, and applies the Burning and Hexed debuffs for 2 turns.
* Center Stage
    * Type: Buff
    * Cooldown: 3 turns
    * Effect: [Enabler] The Jester gains the Spotlight buff for 2 turns and the Luck buff for 1 turn.

###### Cultist
* Desecrated Blade
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1 + Channel 2] Deals damage to a single target enemy, scaling with Attack. +25% damage while the Vessel is alive and below half its own max Health.
* Devour Blessing
    * Type: Damage
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Channel 2] Consumes all buffs from the ally holding the most; deals heavy damage to a single enemy, scaling with Attack, +25% damage per buff consumed.
* Rite of Severance
    * Type: Damage, Debuff
    * Cooldown: 4 turns
    * Effect: [Channel 1 + Enabler] Deals damage to a single enemy, scaled by Mysticism and applies the Severance debuff for 2 turns. The Vessel loses 25% of their max Health in place of Chosen Vessel's usual loss.

###### Bar Brawler
* Heap on
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1 + Channel 2] Deals damage to one enemy, scaling with Health, and grows stronger with every use.
* Liquid Courage
    * Type: Buff, Heal
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Enabler] The Bar Brawler gains the Vigor buff for 2 turns, heals 15% of max Health, and removes one random debuff from himself.
* Bar Fight
    * Type: Debuff, Damage (Turn Bar)
    * Cooldown: 4 turns
    * Effect: [Channel 1 + Enabler] Applies the Dead Weight debuff to one enemy for 2 turns, then every living ally, the Bar Brawler included, uses their basic skill against that enemy at no cost. An ally under crowd control does not join.

###### Bloodmage
* Blood Bolt
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Mysticism. Costs 3% of the Bloodmage's max Health to cast.
* Transfusion
    * Type: Buff
    * Cooldown: 4 turns
    * Effect: [Enabler + Channel 2 (granted)] The Bloodmage sacrifices 15% of max Health; all other allies gain a Barrier absorbing 200% of the Health sacrificed (2 turns) and the Sanguine Pact buff for 2 turns.
* Tithe of Vitality
    * Type: Damage, Debuff
    * Cooldown: 4 turns
    * Effect: [Channel 2] Drains 10% of max Health from each living ally (the Bloodmage excluded). Deals damage to a single enemy, scaling with Mysticism, increased 35% per living ally currently below half Health, and applies the Hemorrhage debuff for 3 turns.

###### Herald of the loom
* Thread Snap
    * Type: Damage, Debuff (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Mysticism, and applies the Suppress debuff for 1 turn.
* Pull the Thread
    * Type: Damage, Debuff, Turn Bar
    * Cooldown: 4 turns
    * Effect: [Enabler] Deals damage to a single enemy, scaling with Mysticism, pushes them backward 12% on the turn bar, and applies the Temporal Leak debuff for 3 turns. Grants the Herald 2 Tension, regardless of the currently held thread (see the Weft and Warp passive).
* Cut the Cloth
    * Type: Damage
    * Cooldown: 4 turns
    * Effect: [Channel 3 — Cascade] Deals damage to a single enemy at 90% of a normal Mysticism-scaled hit, resolved once for the base cast plus once more per Tension held (minimum once, at zero Tension), then consumes all Tension. An enabler: other Channel 3 extenders on the same cast add to its Echo count at its 90% strength.

###### Chronophage
* Zap
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Speed. (Also available as a Universal skill, see section 3.2.4.3.)
* Flicker Zone
    * Type: Turn Bar (Zone)
    * Cooldown: 2 turns
    * Effect: [Enabler] Affected allies move 20% further on the turn bar. Holds 5 charges.
* Temporal Sinkhole
    * Type: Turn Bar (Zone)
    * Cooldown: 4 turns
    * Effect: [Enabler] Affected enemies lose a portion of their turn bar progress. Holds 4 charges.

###### Architect
* Cornerstone
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Knowledge, and generates one Calibration charge.
* Raise the Frame
    * Type: Turn Bar (Zone)
    * Cooldown: 2 turns
    * Effect: [Enabler] Constructs a zone: affected allies gain the Barrier buff for 2 turns, sized by the Architect's Knowledge and boosted by the Calibration charges invested in the construction. Holds 5 charges.
* Final Calculation
    * Type: Damage
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Channel 2 + Enabler] Consumes all held Calibration charges: 1-4 charges deal damage only; 5-8 also apply the Expose Weakness debuff for 2 turns, its Defense reduction deepening with charges spent beyond 5; 9-12 additionally re-erect the Architect's construction zone for free.

###### Tidal Corsair
* Boarding Strike
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Attack, and grants the Tidal Corsair one Steel stack.
* Saltwater Shot
    * Type: Damage (no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Attack, and grants the Tidal Corsair one Sea stack, spent by Corsair's Reckoning to raise or resupply The Gilded Deck.
* Corsair's Reckoning
    * Type: Damage
    * Cooldown: 3 turns
    * Effect: [Channel 1 + Channel 2 + Enabler] Consumes all held Stacks. Steel only: bonus damage per Steel. Sea only: raises or resupplies The Gilded Deck. Mixed: base damage, fewer Deck charges, and Slipstream plus Haste for every other ally. Rates per the Wrangle the Sea passive (section 3.1.3).

###### Plague Doctor
* Septic Lance
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Mysticism.
* Miasma
    * Type: Turn Bar (Zone)
    * Cooldown: 3 turns
    * Effect: [Channel 3] Enemies caught by the trigger have all their active debuffs tick again immediately, without losing a turn of duration, and gain the Blight debuff for 2 turns. Holds 4 charges.
* Outbreak
    * Type: Damage, Debuff
    * Cooldown: 4 turns
    * Effect: [Channel 2] Deals damage to a single enemy, scaling with Mysticism, +8% per distinct debuff type on the target (any source, uncapped), and applies a stack of the Plague debuff for 3 turns.

###### Warlord
* Shield Slam
    * Type: Damage (basic skill, no cooldown)
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Defense.
* Hold the Line
    * Type: Buff
    * Cooldown: 3 turns
    * Effect: [Enabler] The Warlord gains the Slow debuff for 1 turn and Fortify at double strength for 2 turns. All other allies gain the Fortify buff for 2 turns. All allies gain the Aegis buff for 1 turn.
* Brace for Impact
    * Type: Buff
    * Cooldown: 4 turns
    * Effect: [Enabler] The Warlord gains the Rush buff for 1 turn. When Rush expires, the Warlord receives the Stun debuff per the Rush effect. While it holds, all attacks on allies hit the Warlord instead, he takes 50% less damage, and any enemy whose attack lands on him gains the Enfeeble debuff for 2 turns, rolled against the Warlord's Accuracy like any other applied debuff.

##### 3.2.4.3 Unassigned / Generic Skills
Not yet tied to a specific Role, grouped by mechanical type for lookup.

The two entries below are shipped and functional but referenced by no Character Preset, as is
`Power_Tide.tres` (an orphaned all-ally Empower buff) — a roster-assignment gap to close.

**Turn Bar (Zone Effects)**
* Weight of Law
    * Effect: [Enabler] Affected enemies are Stunned for their next turn.

**Universal**
* Pagan Curse
    * Type: Debuff
    * Effect: [cannot be classified — no resource and no code reference exist anywhere in the
      project; recorded as a coverage gap, not a channel verdict] A ticking debuff. After 3 turns,
      the character is hit with a massive burst of damage unless they use a specific Chant to
      cleanse it.
* Zap
    * Type: Damage
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Speed.
* Stab
    * Type: Damage
    * Effect: [Channel 1] Deals damage to a single target enemy, scaling with Attack.

##### 3.2.4.4 Opponent Skills
Skills authored for enemies are cataloged in `Encounter_Design_Document.md` section 1 (Break Guard moved there). Any status effect they reference must exist in the 3.2.3 catalog.

#### 3.2.4. Terms used in combat

* Cascade
A Cascade is a sequence of Echoes (described below).

* Echo
An Echo is a repetition of a cast skill, repeating it.

### 3.3. Items and Resources

#### 3.3.1. Itemization
Each character equips three types of equipment: a weapon, an off-hand (shield, book or something), and boots. These three pieces are the core intended loadout.

The codebase additionally defines seven more equipment slots (Helmet, Chest, Pants, Gloves, Ring, Amulet, Trinket) for future flexibility. These are optional and not currently in scope for itemization design or content — no items or drop tables target them yet. A talent-tree-gated fourth slot is a candidate feature rather than committed scope; see `FeatureIdeas.md`.

Rarity for items:
* Common
* Uncommon
* Rare
* Epic
* Legendary

Every item also carries an **item type**, orthogonal to rarity: **Standard** or **Relic**. The
type decides what a rarity step buys. A Relic occupies one of the same slots and competes with a
standard item for it.

| | Standard | Relic |
|---|---|---|
| Attribute contribution | full | half of a standard item at the same rarity — half the setup roll and half the per-upgrade gain, each rounded up |
| Implicit | one, from its sub-type | none |
| Unique effect | none | one, magnitude scaling with rarity |
| Downside | none | one, magnitude may scale with rarity |

**Sub-types:** every standard item belongs to a sub-type within its slot, which names the item
and grants its **implicit**. Rarity steps and upgrades roll from the slot's attribute pool, and an
implicit may name anything inside or outside that pool. Implicits grow in complexity by Act. Act 1
sub-types carry a flat attribute line [Channel 1]. An implicit's size is set by the item's rarity
and does not grow with upgrades. Each later Act
may introduce one new kind of implicit, designed with that Act's Adventures and tagged in section
1.1.3's vocabulary. Every implicit reads in a few words.

**Gear pools:** each Act has a gear pool of the sub-types obtainable in it, and each Adventure
drops from a subset of its Act's pool, so the player farms a sub-type by choosing the Adventure
that carries it. Every Act's and every Adventure's pool covers Weapon, Off-Hand and Boots. The
sub-type catalog and the pools live in data.

**Gear verdict:** standard gear feeds the scaled attribute sum only. [Channel 1] Each step in
rarity adds one attribute bonus for the equipping character; no affix contributes a factor to
the combined modifier (section 1.1.3's second channel). A Relic trades attribute steps for a
unique effect and a drawback, and its effect may feed any channel: a conditional
combined-modifier factor [Channel 2], a cascade trigger [Channel 3 — Cascade], or a pure
[Enabler]. Every Relic is channel-tagged in section 1.1.3's vocabulary and audited individually
against the 1.1.6 rejection test.

Rarity may scale the drawback alongside the effect, so a higher-rarity copy is a larger swing in
both directions and a sharper decision rather than an automatic upgrade.

Relic effects are written against the same hook vocabulary as character traits, firing across the
range of battle situations rather than through a narrow interface of their own.

**Multi-Relic bound:** the number of equipped Relics is not capped. Each Relic's contribution
must be conditional on a distinct mechanic identity, so section 1.1.3's composition law governs a
multi-Relic loadout the same way it governs multiple champions. The per-Relic audit and the
worst-case three-slot product live in `Relic_Design.md`.

**A Relic's drawback may be compositional** — handicapping the wearer's whole team rather than the
wearer alone, so a teammate's presence changes the result. It is always keyed to a mechanic
(healing, Echoes, reagents), never to a Role or a champion, which is what keeps it inside
section 1.1.3's composition law: the grouping stays by mechanic identity, and a teammate supplying
none of the handicapped mechanic still changes nothing.

**Relic acquisition:** item type is rolled independently of the loot budget. Every gear drop
rolls its rarity from the encounter's reward budget as normal, then a flat 5% roll decides Relic
instead of Standard at that rarity, and the Relic costs the same budget as the standard item
would. Availability therefore does not scale with difficulty — a Common Relic is reachable from
the first encounter. The shop's gear slots roll the same
chance (section 3.6.4). Every Relic in the current catalog is a general drop; boss-specific
Relics are a later addition, once bosses exist to carry them.

Relic catalog (effects, drawbacks and slots in `Relic_Design.md`)

At the ceiling — a fully-geared Legendary loadout (Weapon, Off-Hand, Boots), every item rolled
and then fully upgraded (ten times each) — gear raises a
champion's relevant attribute by about 3.2x, which comes out to a 4.2x-5.3x contrast ratio against
boss-tier Defence once the attribute's own effect on mitigation is included (see
`Scripts/Debug/blowout_calibration.gd`'s `_ReportGearCeiling()` for the calibration and how
that ratio was judged).
Only two of the three slots (Weapon, Off-Hand) can roll the attribute a given caster's skill
scales on — Boots' attribute pool never includes Mysticism, so a maxed Legendary Boots
contributes 0 to a Mysticism-scaled skill's damage regardless of how it rolls, even though
it is still equipped and raises other attributes. That stays below the 10x mini-boss burst
target, but it is a permanent, no-setup multiplier, which is worth knowing when reading
section 1.1.4's "stays tame."
That figure is an upper bound a Relic loadout can only sit below: a Relic displaces a standard
item rather than adding to the loadout, and contributes half its attributes. What a Relic raises
is channels 2 and 3, which the per-Relic audit governs.

Items can exist for general use that most characters can use and Role specific type of items.

Some items may only be acquired from defeating specific bosses at a low rate.

One type of consumable could include some types to alter items, e.g. increase the rarity to add an additional attribute to an item. A type to randomize new attribute affix combinations. A type to remove a random attribute affix and reduce the rarity.

#### 3.3.2. Currencies
- Area unlock currency
- Supplies (section 3.7)
- Tallies
    - The champion sink currency: the only source is Releasing champions in the Armory
      (section 3.6.2) and the only use is the Tally Board (section 3.6.3), so surplus
      and duplicate champions convert into a champion of the player's choosing.
      Releasing a Common champion yields none.
- Fortune’s Favor
    - Used in Adventurer's guild locations in hubs.
    - Comes in three tiers — Bone, Brass, and Parchment — each tracked as a separate
      balance. Higher tiers roll more reward slots (Bone 5, Brass 7, Parchment 9), which
      raises the odds of winning a champion since each slot independently has a chance
      to award one.

#### 3.3.3. Reagents
Reagents are universal consumable items left over from the era of the God of Magic,
looted primarily from that god's ruins and other encounters (rarer reagents drop only
from bosses). They are stored in a persistent player inventory.

A reagent is an object carrying a lingering remnant of that magic — a trinket, tablet,
book, seal, chime, carved idol or statuette, dug out of a ruin or stolen from a wealthy
holding. It is spent when the remnant is drawn out of it. Reagents are never powders,
potions, herbs or spices; name and describe them as objects. The Alchemist is the exception to this rules as she concocts potions and other things that could be of these types.

Rules (designed and implemented — data model, catalog, persistent inventory, loot
acquisition, storage/sell UI, pre-battle loadout selection, and in-battle free-action
consumption; see `Technical_Design_Document.md` sections 6.1, 7.4, 9, and 10.1):
- Before a battle the player selects up to 3 reagents from their inventory to bring along.
- Each brought reagent can be consumed exactly once per battle, by any champion on
  their turn, as a free action (it does not consume the turn). Reagents are usable
  strictly on the consumer's own turn, never reactively.
- A consumed reagent is permanently deleted; reagents brought but not used return to
  the inventory.
- Reagents can be sold for Silver from the Reagents tab of the collection menu. Sell
  value scales with rarity: `60 ^ (1 + rarity * 0.15)`, the same formula shape used
  for equipment sell values (`LootManager.GetReagentSellValue`).
- Reagents are currently loot-only (dropped by bosses and the Escalate adventure node,
  see below); shop purchase is a tracked follow-up (see `FeatureIdeas.md`).
- Reagents come in rarities (Uncommon, Rare, Epic, Legendary). Reagent effects scale
  with rarity only — never with the consumer's attributes.
- Every reagent effect is either scalar or binary:
  - Scalar effects have a magnitude that potency modifiers can raise.
  - Binary effects (marked "(Binary)" in the catalog below) either happen or don't;
    potency modifiers ignore them, and they cannot appear in the Alchemist's brew pool.
- All reagent potency modifiers — the Sorcerer's Arcane Instability amplification, the
  Catalyst buff, and the Alchemist's brew potency — stack additively on one consumption.
  None of them affect binary reagents.
- Any role can use reagents, but the Sorcerer excels at them through the Arcane
  Instability passive (section 3.1.3), which grants extra Instability stacks and
  amplifies the consumed reagent's effect.
- The Alchemist is the reagent producer counterpart: its Fresh Batch passive
  (section 3.1.3) brews a battle-scoped concoction at the start of combat, in a
  slot beyond the three brought reagents. Brews follow normal reagent rules but
  never enter the inventory. They are the one exception to the theme above: genuine
  potions, mixed on the spot, sharing the reagent slot and rules rather than the flavor.
- Enemies never use reagents.

Reagent catalog (designed; magnitudes without listed values are not yet decided):

Families — one entry per rarity tier — tagged using the same bracket vocabulary as section
3.2.3 (see section 3.1.3's lead-in for the definitions):
* Sigils [Channel 1]: one family per primary attribute. A small battle-long +6/9/12/15%
  (by rarity) increase to that attribute. Not a buff: undispellable, unstealable,
  and invisible to buff-counting effects. Deliberately weaker than the equivalent
  30% buff.
* Mending Icon [Channel 1]: heals the user for 15/20/25/30% (by rarity) of max Health.
* Absolving Tablet [Enabler]: removes up to 1/1/2/2 (by rarity) debuffs from the user.
* Thief's Regret [Enabler]: destroys (not steals) up to 1/1/2/2 (by rarity) buffs on one enemy.
* Barrier Stone [Enabler] (not yet implemented, see Technical Design Document 6.1): grants a
  Barrier with a flat absorb amount set by rarity to the user.
* Rewinding Cog [Enabler]: targets one ally and reduces the cooldown of every skill they have
  currently on cooldown by (1/1/1/2) turns, set by rarity.
* Second Wind Chime [Enabler]: after the consumer's current turn ends, their turn bar resets to
  15/20/25/30% (by rarity) instead of 0. Self-only.
* Pilgrim's Waystone [Enabler]: a carved road-marker from a ruined shrine path; moves one ally
  forward 15/18/21/24% (by rarity) on the turn bar. God of Adventure lore family.

Singletons:
* Unbinding Shard (Binary) [Enabler]: clears one targeted zone section (one of the two
  dedicated zone-clearing effects, see section 3.2.4.1).
* Deathward Charm (Binary) [Enabler] (not yet implemented, see Technical Design Document 6.1):
  applies the Deathward buff to the user.
* Chant Fragment (Binary) [Enabler] (not yet implemented, see Technical Design Document 6.1):
  cleanses Pagan Curse from one ally. God of Magic lore family.
* Notarized Seal (Binary) [Enabler] (not yet implemented, see Technical Design Document 6.1):
  applies the Signed Writ debuff to one enemy for 1 turn. God of Rules
  lore family.
* Wayfarer's Compass [Channel 1] (not yet implemented, see Technical Design Document 6.1):
  applies Wanderlust to the consumer, with the random-stat bonus
  percentage set by rarity instead of the buff's standard value. God of Adventure
  lore family.
* Chaotic Blessing [Channel 1]: applies one random buff from a fixed pool (Empower, Fortify,
  Haste, True Aim, Clarity, Attune, Insight, Vigor), with its magnitude overridden to
  15/20/25/30% (by rarity) and its duration set to 3 turns instead of the buff's
  standard values. God of Magic lore family.
* Fractured Idol [Channel 2, sanctioned exception]: a crumbling artifact of the Forgotten God.
  Deals 10/14/18/22% (by rarity) of the consumer's max Health as damage (cannot reduce the
  consumer below 1 Health) and grants a battle-long +10/13/16/20% (by rarity) to damage dealt.
  Potency modifiers raise both the cost and the bonus. God of Magic lore family.

Alchemist brew pool — an Alchemist-exclusive pool of lesser scalar reagents,
self-targeted (the consumer is always the recipient); pool size is 3 at Uncommon and
Rare, 4 at Epic and Legendary:
* Lesser Restorative Brew [Channel 1]: heals the consumer for 10% of their max Health.
* Lesser Tincture [Channel 1]: a small battle-long +5% increase to one random primary attribute
  of the consumer.
* Lesser Barrier Brew [Enabler]: grants the consumer a Barrier absorbing 40% of their max Health.
* Lesser Purging Brew [Enabler] (Epic and Legendary Alchemists only): removes up to 1 debuff
  from the consumer.

### 3.4. Game Modes
TODO

#### 3.4.1. Main Campaign
TODO

#### 3.4.2. Daily/Weekly Challenges
TODO

### 3.5. Events
Maybe a rotating schedule composed of one type of event per god? E.g.
*   **God of Rules**
    *   A numeric “floor” dungeon like raids doom tower
*   **God of Adventure**
    *   A small storyline, quest
    *   Some boss and or mystery
*   **God of Magic**
    *   Chaotic event, involving many elements that change often?

### 3.6. Hub Area
The hub areas will be almost identical but for visual themes, minor differences in NPCs and decorations.
The biggest differences will come along the theme of the hub as it can be either neutral or run by one or more factions. This will affect the recruitment weighting of characters.

#### 3.6.1. Region Map
Reached from the hub. Leads to the Act's adventures (section 5.1), its quest board at least in the case of Act 1 (section 5.2) and the Overworld (section 5.4).

#### 3.6.2. The Armory
Where players can manage their character roster, equip gear, and upgrade skills.
Champions can be Released for Silver, Supplies, and Tallies scaled by rarity; the Silver payout
also scales up with the champion's level. The roster cap can be expanded in fixed batches for a
rising Silver price, up to a hard cap.

#### 3.6.3. The Adventurer's Guild
Where players recruit new characters using Fortune’s Favors.
There is a chance when using a Fortune’s Favor to get a champion, or they could get supplies or currency as a filler.
Each Favor tier tracks its own streak of consecutive duplicate champions. Past 5 duplicates
in a row, every following Favor of that tier gains a cumulative +10 percentage points chance
for its champion reward to be one the player doesn't already own, reaching a guarantee at 15.
The bonus has no effect once the player owns every champion in that tier's pool.
The Tally Board offers three slots of guaranteed champions, priced in Tallies by rarity and
restocking on a one-day timer. A champion bought here still arrives with a randomly rolled
Nature.

#### 3.6.4. The shop
Six stock slots: 3 gear, 1 reagent, 1 Supplies bundle, 1 featured Fortune's Favor offer.
Gear and reagent rarity scale with player progress. Standard gear comes from the current Act's
gear pool (section 3.3.1). Each gear slot rolls its item type on the
same flat 5% chance a drop uses (section 3.3.1), so a Relic can appear in the shop at any
progress level; a Relic is priced at a substantially higher markup than a standard item of its
rarity. The Favor slot always offers a Bone
tier Favor for a fixed Silver price. Stock restocks on a one-hour real-world timer; the
Favor slot instead waits out its own three-day cooldown after purchase. A purchased slot
stays sold out until its next restock (or, for Favor, until its cooldown ends).

### 3.7 Supplies
Supplies are a spendable resource with no cap and no regeneration over time; a new save starts with 0. Encounters and adventure nodes are free to enter. Supplies are spent only where a mechanic asks for them: the Rest Stop and the Prepare / Bait choice before a combat node (section 3.9), and a lost adventure battle (section 5.1).

### 3.8 Reward structure
The idea is to have every encounter hold a "loot table" of possible drops. Some drops may always drop for certain encounters.
Then each drop is given a "reward value", where e.g.
- X silver is Y reward value points
- X experience is Y reward value points
- Gear of rarity Z is Y reward value points equivalent, keyed by rarity alone — a Relic costs
  the same as the standard item of its rarity, since item type is rolled outside the budget
  (section 3.3.1)

Then every encounter will be given a reward value points buffer depending on difficulty.

When a victory is achieved, rewards will be randomly selected from the loot table and subtract that value from the reward value points buffer. Note that some drops may be guaranteed and will be picked out first before random selection. This goes on until the buffer is spent or if the remaining value is too small to equate another reward.

A loot table may also hold a flat gear chance, rolled once per victory outside the buffer: the item's rarity reads the buffer, but the item costs none of it.

A gear drop rolls between the best rarity the remaining buffer affords and a floor two rarities below the best the starting buffer affords. As the buffer drains, later drops never fall below that floor.

### 3.9 Adventure node types
An adventure is a generated graph of nodes the player steps through. Its combat nodes are
**Fight**, **Mini-boss**, **Gauntlet** and **Boss**. A Fight node drops gear only through a flat gear chance of
about 8%. A Mini-boss node has its own loot table with gear as the primary reward: one guaranteed
drop from the adventure's gear pool, in a slot rolled at generation, and a budget weighted toward
more gear. Each Mini-boss takes a random Fight
node, preferring forks. No fork holds the same node type on every branch, so the player can
route around it. A Gauntlet is up to 3 fights in a row, fought by the same team
with only each champion's Health carried from one fight to the next, and a larger loot budget for
each fight than the one before. It counts as one combat for adventure-spanning effects. After each
win the player either leaves with the rewards won so far or fights on, without being told how many
fights remain; a loss pays nothing, takes the lost-battle payment
(section 5.1), and the node cannot be retried. Its team, reagents and Prepare are set before the
first fight and hold for every fight; a knocked-out champion stays down, and danger markers apply
to every fight. The node is spent once its first fight starts; leaving the game mid-gauntlet ends
it with nothing paid out. The following
interactive node types resolve directly in the adventure scene without entering battle:

- **Rest Stop**: each Rest Stop is generated with one fixed buff, drawn from the
  adventure's curated buff pool. The player chooses
  how long to receive it: 0 Supplies for the next combat, 6 Supplies for the next 3
  combats, or 18 Supplies for the rest of the adventure.
- **Gamble**: a 50/50 choice. On a win, the player receives a buff from the same pool lasting 4 combats;
  on a loss, a debuff lasting 2 combats.
- **Escalate**: offers Silver and/or Supplies (15% of the encounter's reward budget) plus a
  guaranteed reagent (Uncommon-Epic; Legendary is boss-exclusive, see section 3.3.3) in
  exchange for a permanent +1 to the adventure's difficulty for its remainder.
- **Quiet** (working name): gives no reward. The player chooses to lie low, lowering Attention,
  or to move on; its text hints at the effect without numbers.
- **Unique**: This nodes intent is mainly to be used for game progression purposes like unlocking future content. This node type is supposed to be instantiated by multiple variants but each variant should be a appear once only if completed, hence "unique".

Before entering a combat node, the player may spend Supplies on at most one of:

- **Prepare** (any combat node): 6 Supplies; the team starts that combat with +40% turn bar.
- **Bait** (Boss and mini-boss nodes): 10 Supplies; that combat runs at +2 difficulty, raising
  both the opponents' level and the loot budget (section 3.8). The Supplies are spent whether
  or not the combat is won.

**Attention** (working name) rises with loud or rewarding actions: a won Fight adds least, then
Rest Stop and Gamble, then Mini-boss, Gauntlet and Bait, and Escalate most. A Quiet node and a lost
battle (section 5.1) lower it. Reaching level N places N danger markers on reachable combat nodes,
picked at random; dropping below it removes N markers from reachable nodes at random, and reaching
it again places N anew. A
bar on the Adventure screen fills outward from its centre in both directions and marks the levels.
Crossing a level notifies the player, and a marked node shows how many markers it holds; its
preview lists their effects. A lost battle clears its node's markers. Each marker rolls one of the
effects that would still add to its node, and stacked effects add up:

- **Ambush**: opponents start ahead on the turn bar.
- **Hardened**: +1 difficulty.
- **Harried**: the team starts the battle with Expose Weakness for the whole battle; each further
  stack, or a debuff the team already carries, moves to the next of Burning and Enfeeble.
- **Watched**: no Prepare or Bait for this node, and the team's adventure-spanning buffs do not
  apply in its battle, though they still count down.

Buffs and debuffs granted by these nodes are **adventure-spanning effects**: they are
tracked on `AdventureState` as combats-remaining (rather than turns) and are applied to
every player champion for the full duration of each subsequent combat until they expire.
They reuse the existing combat `Buff_Type`/`Debuff_Type` set (Empower, Fortify,
Daunting_Strength / Burning, Enfeeble, Expose_Weakness) — no new effect types were added.

The adventure graph is drawn over a generated background rather than a flat color. Each
biome defines zones (e.g. a Reclaimed City forest, clearing, or rubble field); a
low-frequency noise sample assigns a zone to each region of the map so scenery forms
contiguous forests and open gaps instead of an even speckle, and a second, finer noise
pass scatters that zone's decor (trees, grass, rubble, etc.) within it. Generation is
seeded from the adventure's own generation seed, so revisiting the same adventure always
shows the same scenery. Each node also scatters a deterministic ring of node-type-themed
props around it — reusing the same density, scale, rotation, and texture-variant mechanics
as zone decor — so every node's surroundings vary while still reading clearly as their type.

A node might be tagged as Mandatory, many Unique type nodes will need the tag so an Adventure always gets a permanent progress node included per run if available.

### 3.10 Saving

The game saves itself after every lasting change, silently unless a save fails. Quitting never undoes a roll, a purchase, or a resource spent once a battle has started.

The main menu's top button reads Start Game until a save exists, then Continue, which loads the last active slot and enters the unfinished tutorial (section 5.4) if there is one, otherwise the hub of the Act the player was last in. Saving or loading a slot makes it the last active slot; if that slot is gone, Continue uses the most recently saved one. Start Game saves to the lowest empty slot.

The Save/Load menu starts a new game on a selected empty slot. Deleting the active slot resets the game in memory. Each slot keeps its previous version as a backup, restored with a notice when the save cannot be read.

---

## 4. World and Narrative
Also look at World_Building.md for more brainstorm writing.

### 4.1. Religion

In this world there are 3 gods that created it, but through their effort they have little power left to affect it directly. There was the god of adventure, the god of rules and the god of magic. The god of magic was betrayed by the other two and imprisoned somewhere unknown. The only remaining mark of the god of magic is the magic system, which is now heavily restricted and shunned by the other two gods through their doctrines, leaving magic to be a rare and obscure art.

The reason for betrayal is since while initially magic provided many opportunities and options for adventure and structure, it eventually became clear that magic could easily break both adventure and structure if left unchecked. The god of adventure saw magic as a way to create endless possibilities, but the god of rules viewed it as a chaotic force that undermined order and predictability. Fearing the destabilizing potential of magic, the god of rules conspired with the god of adventure to imprison the god of magic, believing that by doing so, they could preserve their own domains.

Believers grant the gods power, but very slowly. Fragments of the god of magic exists in ruins written in obscure languages only used in history.
The god of magics only mark left on the world other than ruins is the magic system, written in old scrolls lost to civilization.
Since the imprisonment the magic system became very restricted in terms of conjuration and effect, often requiring powerful reagents, chants only known in parts or environmental conditions.

These events transpired long before the player enters the game, with gods leaving little direct impact on the world and most people in the world wont even experience anything related to them except for stored or warped doctrines, statues and hard to come by books.

In the present day the gods' doctrines survive mostly as warped institutions: the God of Rules is worshipped as the Divine Auditor of the Iron Ledger's bureaucracy, the God of Adventure's legacy lives on in the Great Caravans and the Khasar Fleet, and the God of Magic — also called the "Forgotten God" — is remembered only through the hazardous ruins that are strip-mined for reagents (World_Building.md sections 1, 2 and 4). Magic itself is treated as a contaminated resource; practicing mages are useful for war but shunned in daily life, and Chants circulate as lost "encryption keys" rather than prayers (World_Building.md 2).

#### God 1, the god of adventure

The God of Adventure is the divine personification of curiosity, risk, and the thrill of the unknown. Unlike the God of Rules, who seeks to categorize the world into letters and numbers, the God of Adventure views the world as a vast, unpredictable playground. This deity is a playful thrill-seeker who lacks the power to manifest physically and instead watches the creatures of the world with a voyeuristic intensity, seeking to live vicariously through their triumphs and tragedies.

The god is indifferent to the survival of their followers; a spectacular, high-stakes failure is considered just as entertaining as a victory. This is reflected in mechanics like the "Frenzy" buff, which grants great power at the cost of "Defense" and "Accuracy," embodying the god's preference for glass-cannon heroics.

#### God 2, the god of Rules (Structure, Regulation & Logic)

Created order and systems in the world, letters and numbers.
The God of Rules is the divine architect of reality, responsible for the creation of order, systems, letters, and numbers. This deity views the world as a complex machine that functions best when every gear turns with mathematical precision. While the God of Adventure thrives on the chaos of the unknown, the God of Rules demands predictability and strategic foresight.

#### God 3, the god of magic

The God of Magic holds immense knowledge of the arcane arts and the mysteries of the universe. This deity is a master of transformation, capable of bending reality to their will through spells and enchantments. However, their power is a double-edged sword; while they can create wonders, they can also unleash chaos if not properly controlled. Holding that much knowledge but in trade naive to the ways of interaction, with only interest in exploring their possibilities of creation.

### 4.2. Factions
The factions below are developed in detail in World_Building.md; the section references point there.

- Humans — split between two dominant power blocs locked in an economic cold war (World_Building.md sections 1 and 4):
  - **The Iron Ledger**: the Holy City's world-spanning auditing bureaucracy, ruled by the Grand Auditors and enforced by the Emissaries (World_Building.md 1.1.1, 4.1).
  - **The Merchant-States of the Spire**: trade guilds and the Scholar Caste who control the Clockwork Spire's Logic-Chains (World_Building.md 1.1.2).
  - **The Pirate Coalition ("The Gilded Wake")**: the free-trade society of the Pirate Coves, governed by the loose Council of Coves (World_Building.md 1.2.2, 4.2).
  - **The Scavenger Economy** of the Reclaimed City, including the shunned Symbiote Slums (World_Building.md 1.2.1).
- Trolls — classified as "Biological Assets" by the Iron Ledger; heavy laborers in the Clockwork Spire and prized shields for the pirates (World_Building.md 4.5.1).
- Harpies — high-altitude couriers caught between the Ledger's compliance fees and the pirates' schemes (World_Building.md 4.5.2).
- Fae — geometric architects of the "harsh growth" reclaiming the Reclaimed City's forest (World_Building.md 4.6.1).
- Centaurs — nomad archivists and information brokers, organized as the Khasar Fleet and its Regimes (World_Building.md 4.6.2, 6.2 and 7).

Notable groups within these factions:
- **House Aethelgard** — the Holy City's publicly devout, privately smuggling "shadow bank" noble house (World_Building.md 6.1).
- **The Khasar Fleet** — the Centaur courier and toll-keeper regime of the open plains (World_Building.md 6.2).
- **The Filter-Folk** — brass-skinned mutated humans of the Under-Spire who worship "Maintenance" (World_Building.md 5.1).

### 4.3. Notable cities and locations

#### 4.3.1. Reclaimed City
A city built on the edge of a vast forest, where originally nobels invested heavily to forage and claim valuable magical resources from the forest. However the strong and harsh growth of the forest eventually proved too much for the city to handle, reaping too few rewards for further investment. The city was eventually abandoned and left to the forest, turning into ruin. Until recently when adventurers and scavengers have started to reclaim parts of the city to gather its resources once more. Today it runs on a scavenger "Gold Rush" economy: the shunned Symbiote Slums, whose workers bond with forest organisms to survive the toxic spores, and the "Green-Market" black market for magical reagents (World_Building.md 1.2.1). The Fae quietly work to regrow the forest into the human outposts (World_Building.md 4.6.1), and the ruin known as the Ossuary of Stolen Hues lies deep within the city (World_Building.md 5.4.1).

Hub music: Far from Home.

#### 4.3.2. The Pirate Coves
A series of hidden coves along a treacherous coastline, serving as a haven for pirates and smugglers. These coves are notorious for their labyrinthine tunnels and secret passages, making them difficult to navigate for outsiders. The Pirate Coves are a hub of illicit trade, where anything from rare magical artifacts to forbidden knowledge can be bought and sold. The area is also known for its lawlessness, with various pirate factions vying for control over the lucrative smuggling routes. Politically the coves operate as the Free-Trade Coalition, "The Gilded Wake" — a functional, if violent, society built on bypassing the Iron Ledger's taxes, governed by the loose Council of Coves (World_Building.md 1.2.2, 4.2).

Hub music (Shanty Town): Hidden Booty.

#### 4.3.3. The Clockwork Spire
A towering structure located in the heart of a sprawling desert, the Clockwork Spire is a marvel of engineering and arcane technology. Built by a long-lost civilization, the spire is filled with intricate gears, pulleys, and mechanisms that power its various functions. Once a research facility for scholars and inventors, the spire now functions as a factory: trade guilds of the Merchant-States fight for control over its "Logic-Chains" (ancient automated assembly lines) to produce high-end gear, while the Scholar Caste hoards knowledge of its mechanics to keep a monopoly on technology (World_Building.md 1.1.2). However, the spire is also home to dangerous traps and guardians, making it a perilous destination for those who dare to explore its depths. Beneath it sprawl the Grease-Pits of the Under-Spire, a slum in the shadow of the Great Gears and home to the Filter-Folk (World_Building.md 5.1).

Hub music (Wall Town): Solara.

#### 4.3.4. The god of rules holy city (The Iron Ledger)
A city dedicated to the worship of the God of Rules, where order and structure are paramount.
The city is a bastion of law and discipline, with strict regulations governing every aspect of daily life. Citizens are expected to adhere to a rigid code of conduct, and any deviation from the norm is met with swift and severe punishment. The city's architecture reflects its devotion to order, with perfectly symmetrical buildings and meticulously maintained streets.

Known as **The Iron Ledger**, the city is not just a place of worship but the world's central bank and legal capital: the God of Rules has been reinterpreted as the Divine Auditor, citizens are taxed on their "predictability", and the ruling council of Grand Auditors interprets the Ancient Statutes (World_Building.md 1.1.1, 4.1). Its Emissaries are not priests but high-ranking lawyers and adjudicators who enforce the god's will as field agents, treating an enemy's existence as a clerical error to be corrected. The city also secretly hosts House Aethelgard, its "shadow bank" (World_Building.md 6.1).

The city's hub area is located in **the Margins**, the slums pressed between the last audited district and the city wall, where the Adventurer's Guild hall stands as neutral ground; the district and its native gang, the Arrears, are detailed in World_Building.md 5.5 and 6.3. Hub music (Slums Encampment): Foggy Shores.

#### 4.3.5. The god of adventures caravan
A nomadic settlement that travels across the land, following the whims of the God of Adventure.
The caravan is a vibrant and eclectic community, filled with adventurers, performers, and thrill-seekers. The Centaurs of the Khasar Fleet are closely tied to the caravan culture, escorting and tolling the Great Caravans along their migration cycles (World_Building.md 6.2 and 7).

#### 4.3.6. The various ruins of the god of magic
Scattered across the world are ancient ruins that were once dedicated to the worship of the God of Magic. These ruins are remnants of a bygone era, when magic was a dominant force in the world. The ruins are often hidden in remote and dangerous locations, protected by powerful enchantments and guardians. Inside the ruins, adventurers can find forgotten knowledge, powerful artifacts, and clues to the god's imprisonment. However, the ruins are also fraught with peril, as many have been corrupted by dark magic or overrun by hostile creatures.

In the present day these ruins are less places of pilgrimage than strip-mines: a "Gold Rush" mentality has formed around their reagents, with the Iron Ledger classifying them as "Hazardous Waste Sites" to seize artifacts as contraband while the pirates hire unlicensed mages to haul out materials (World_Building.md 2, 5.4). Within them, Chants act as physical keys — reciting the correct ancient phrase reshapes the ruins' geometry. Notable named ruins are the Ossuary of Stolen Hues and the Vault of Recursive Seconds (World_Building.md 5.4.1, 5.4.2).

#### 4.3.7. Other notable locations
Developed in World_Building.md section 5; listed here for reference:
- **The Churning Marches and the Glass Weald** — the geographical "scar" of the God of Magic's betrayal, a forest of razor-sharp glass trees where those who linger become "Refracted" (World_Building.md 5.3).
- **The Frozen Ledger (The Glacial Archives)** — northern mountain vaults of "Inert Information" guarded by the Silent Monks of the Abacus (World_Building.md 5.2).
- **The Under-Spire (The Grease-Pits and the Sinking Sluices)** — the slums beneath the Clockwork Spire, home to the Filter-Folk (World_Building.md 5.1).

### 4.4. Story

The player starts with a few characters struggling to make a living through the Reclaimed city, an ancient overgrown ruin in the middle of a dense jungle, they scavenge magical artifacts that are sold elsewhere.
Noticing the value of these artifacts and wanting to break out of this dangerously structured way of life enforced on them to survive they travel to the Clockwork Spire where they find out that the artifacts refer to something beyond the God of Adventure and the God of Structure and that the City of the Iron Ledger secretly imports them.

It seems to be deliberately hidden by the ruling religion of the God of Structure and its massive authority, held in the city of the capital city; The Iron Ledger. However they cannot simply enter the city, so they go out to find the ones transporting and smuggling the artifacts into the city; the pirates (no other name made for them yet so pirates my be a placeholder). And have them make forged papers for entry so that they can enter the city.

When finally entering the Iron Ledger they come in through the slums (called The Margins) where they join up with a revolutionary group to break free from the enforced structure and for the player to reveal the secrets of the artifacts. The revolutionary army betrays the player for a good standing in the city leaving the player to a desperate fight to finally defeat the high priest of the God of Structure to reveal the hidden presence of the God of Magic, whom had been locked away by the God of Structure & God of Adventure, leaving only magical artifacts around the world as their trail and remnant of their old past. In the process also breaking free from the structure placed bringing some amount of chaos into the world.


## 5. Playable content
Forms of encounters shall have difficulty options, this is for several reasons. One is to have more challenging content for players whose account have outgrown certain encounters. Another is to scale the reward given to be able to farm specific gear/experience/currency to manage other difficult content.

### 5.1. Longform
Intended to be adventures aimed to span days to complete.

When a player enters the adventure screen they should be met with 2 options that cover the left and correspondingly the right side of the screen.
In the top right an Exit button.
Centered there should be a difficulty option if the first one has been completed and a start button.
The player should be expected to click on either the left or right side to choose an adventure, then difficulty if available and lastly the start button. If an adventure is already in progress darken the difficulty option and do not allow edits, only to show which was the current difficulty.

An adventures content is a series of connected nodes of various types where the player has to unlock following nodes by completing a currently available one. It will have branching paths of nodes, where completing a node on one path locks the other paths of that fork, and end in a boss battle to complete the Adventure at which point new difficulties will unlock and the player may start a new one.
Silver, gear, reagents and Fortune's Favor won in a run go into its haul, paid out when the boss is beaten or the player retreats; experience and Supplies pay at once. A lost battle does not end the Adventure, but a quest can react to it (section 5.2). It takes 10 Supplies. A player holding fewer pays what they hold, and the haul loses the unpaid share of half its Silver and items, picked at random. It halves Attention (section 3.9). The loss screen shows the Supplies paid and what the haul lost. The Adventure's state persists over sessions.
A Retreat button in the top left of the adventure screen ends the run in progress and pays out the haul, so a new one can be started. Nothing spent in the run is refunded. A backpack button below the header on the left opens the haul: a scrollable window with the Silver on top and the items in a grid below, closed by its Close button or a click outside it. When a run ends, by beating the boss, retreating or finishing the tutorial, the haul pays out and a window shows what it paid and how the run ended; closing it moves on to the next scene. Neither window ever runs out of room.

#### 5.1.1. Adventures

##### 5.1.1.1. Jungle (Reclaimed City)

Fodder encounters
- Sporeback Pack
- Ridge Marksmen
- Clearing Crew

Boss
- Salvage Baron

Music
Veil of the Forgotten Ones

##### 5.1.1.2. Magic Ruins (Reclaimed City)

Music
Labyrinth of Despair

##### 5.1.1.3. Factory (Clockwork Spire)

Music
Undecided

##### 5.1.1.4. Greese-Pits (Clockwork Spire)

Music
Strange Tower

##### 5.1.1.5. Shanty town (Pirate Coves)

Music
Undecided

##### 5.1.1.6. Islands (Pirate Coves)

Music
Tempest Call

##### 5.1.1.7. Slums (Iron Ledger)

Music
The Iron Revenant

##### 5.1.1.8. Inner city (Iron Ledger)

Music
Undecided

### 5.2. Quest Board
Each Act has a quest board of posted quests, pinned as notes scattered at random with space between them. The main quest has the largest note, at the centre, pushing other notes radially outward to make room; then the challenge quest, then side quests. A note cannot be read from the board; its tooltip names the quest type in a few words. Clicking a note shows the full quest and asks the player to accept it. Accepted quests stay on the board, tinted and stamped with a symbol as active, and any number can be active at once. An active quest can be withdrawn until the next run starts.

The next Adventure run started in an Act uses up every quest accepted there before it started, whichever of the Act's Adventures it is. A side or challenge quest left incomplete in that run is lost; a main quest stays posted for a later run. At run start each quest claims its target nodes or area and shows on them. Modifiers from several quests stack on one node; a node is replaced by at most one quest.

A quest pays its reward the moment it completes, inside the run, with a "Quest complete" notification. A battle quest's reward changes that battle's drops (section 3.8), up to a raised gear floor or an extra gear roll. A non-battle node pays when it resolves; a quest can also pay with an effect in the run itself. Experience and Silver are the common rewards; gear, reagents and Supplies are rarer.

* **Side quests** are posted on a real-world timer, up to a maximum on the board. A board's first visit posts one.
* **The challenge quest** has its own slot, one at most. A completed Adventure posts a new one there, replacing the current one unless it is active. It sets a harsh restriction on the boss or on every battle of the run, for a much stronger reward.
* **Main quests** sit outside the timer and maximum, one posted at a time, and point to an objective in the Act: a battle replacing a node on the path to the boss, a Unique node to reach (section 3.9), or the boss itself. Only main quests unlock progression, which applies on completion.

Quest parts and the quest catalog are in `Quest_Design.md`.

### 5.3. Encounter tiers

Every battle encounter belongs to one of three tiers. Expected fight length is a tier parameter, measured in rounds — one round is each fielded champion acting once. The round targets are starting points, to be tuned as content is placed.

* **Fodder** — no dedicated burst; blowout here is overkill on trash. 3–4 rounds.
* **Mini-boss** — one realisation, a partial burst, around 10x the champion's own basic skill. The threat curve peaks before it. 6–10 rounds solved, roughly double unsolved.
* **Boss** — layered realisations, a full burst at 30x carrying 60–80% of total damage dealt. The threat curve peaks before the burst, not after. 10–12 rounds solved; unsolved is a wall, not merely slow.
    * Every boss has two phases. At 50% Health its full kit activates — new skills, or existing skills expanded. The transition does not interrupt or cap incoming damage, and is announced with sound, a visual effect, and combat text.

Every mechanic states its onset — by which enemy turn it becomes relevant — and that onset must fall inside its tier's expected kill window.

Encounter entries, opponent skills, and the production rules (overlap tolerance, answer anchoring, volume targets) live in `Encounter_Design_Document.md` and `Plans/Plan_Encounter_Solution_Design.md`.

### 5.4. Game progression

A new save, in every build mode, starts with the Plague Doctor and 300 Silver and enters the tutorial, a hand-authored mini adventure in the Reclaimed City jungle:

1. **Fight** — the Plague Doctor alone. Its first two turns are scripted, Outbreak then Miasma, to teach zone placement; after that the player chooses freely.
2. **Fork** — a Rest Stop and a Gamble, both granting Fortify. The Gamble always wins.
3. **Fight** — the Bar Brawler joins as a guest for this fight only. Info boxes show the opponents targeting him over the Plague Doctor (section 3.2.1).

Tutorial fights drop loot. In the tutorial the Retreat button reads Skip Tutorial, and skipping ends it as a win does. Ending the tutorial grants 2 Bone Fortune's Favors and enters the Reclaimed City Hub. Until both are spent, everything except the path to the recruitment tent is locked, and the two Favors recruit the Diviner and the Thief.

The overworld shows the 4 different acts in order:
* 1. Reclaimed City
* 2. Clockwork Spire
* 3. Pirate Coves
* 4. The Iron Ledger

Each Act holds:

```
Act
 ├─ Hub            — section 3.6
 ├─ Region Map     — section 3.6.1
 ├─ Quest board    — section 5.2
 ├─ Gear pool      — the sub-types obtainable in the Act (section 3.3.1)
 └─ Adventure ×2   — section 5.1
     ├─ Layout     — length and how often each node type appears
     ├─ Biome      — scenery and battle stages
     ├─ Opponents  — regular enemies, mini-bosses, boss, and their rewards
     ├─ Gear pool  — the subset of the Act's pool it drops
     └─ Difficulty — unlocked per adventure by completing it, chosen at start
```

#### 5.4.1. Roster expectation per Act

A Role's rarity loosely mirrors how late the player is expected to recruit it. Encounters are designed against the roster expected at their Act, and what they may demand of the team (section 1.2's key and lock, section 1.1's Damage Engine) grows stricter with it:

| Act | Expected roster | Encounter demands |
|---|---|---|
| 1 | Most Uncommons, a few Rares | Designed around Uncommons. A key and lock only; any Damage Engine the player builds may win. |
| 2 | Uncommons and Rares; a few Epics, not reliably | Designed around Rares, mostly key and lock. The second boss may pair an easy key and lock with a light Damage Engine requirement. |
| 3 | All Uncommons, most Rares, some Epics | Designed around Rares and some Epics. Both key and lock and Damage Engine requirements, held loosely. |
| 4 | Most of the roster | Tests the player's knowledge: encounters require specific teams for both key and lock and Damage Engine. Legendaries are re-evaluated closer to Act 4. |

#### 5.5. Act 1 Reclaimed City

At first the Adventurers guild & shop is closed. to not diverge the attention of the player too wide yet. And the progression lies in its adventures.

In the Reclaimed City adventures one unlock node should be made mandatory until all unlocks are completed.

Unlocks via nodes in order:
1. Shopkeeper (makes the shop available in the Reclaimed city hub)
2. Magic Ruins adventure
3. Caravan to the overworld unlocks the next Act (Clockwork Spire)

Only one adventure should be available and the other greyed out until unlocked.
When the first adventure is completed they should also be directed to the newly opened Adventurers guild and taught how to get new characters.

Last in the Act is to use the Caravan to navigate the Overworld and move into the next Act of Clockwork Spire.

Associated characters:
- Symbiote
- Plague Doctor
- Alchemist
- Diviner
- Appraiser
- Sorcerer

#### 5.6. Act 2 Clockwork Spire


Associated characters:
- Architect
- Chronophage
- Scholar
- Symbiote
- Herald of the loom

#### 5.7. Act 3 Pirate Coves


Associated characters:
- Tidal Corsair
- Thief
- Bar Brawler
- Jester
- Bloodmage

#### 5.8 Act 4 Iron Ledger


Associated characters:
- Emissary
- Cultist
- Warlord
- Lancer
- Tactician


## 6. Development tools
- Godot Engine version 4.7

## 7. Aesthetics

Style name: **Lit Woodcut**. `Art_Style_Guide.md` is the sole authority on visual
style and owns everything that was previously restated here — the value ramp, the
material slots, the per-Role accent hexes, the face and perspective specifications
and the prompt blocks. This section holds only the places where art and game design
constrain each other, and points at the guide for the rest.

**Art is generated, not drawn.** The pipeline is Leonardo.ai plus a fixed
post-processing pass, and this is a scope assumption the rest of this document
rests on: a Role is cheap to visualise and expensive to make *distinct*, so
roster size is limited by silhouette and color separation rather than by
production hours. `Art_Style_Guide.md` section 18 covers disclosure and
commercial terms.

**Every Role owns one accent color, and it is an identity mechanic rather than a
decoration.** The same color appears on the sprite, the card border, the map
icon, the damage numbers and the skill VFX, which is how a player learns twenty
Roles apart from three-champion teams. Two consequences bind design: no two Roles
may share an accent, and any new color-coded system — gear rarity, factions,
status categories — competes with it for the player's attention and needs an
explicit decision before it ships. The registry is `Art_Style_Guide.md` section 8.9.

**Each area owns a scene light color**, which sets its mood and is tuned live in
the engine rather than baked into art. This ties the locations in section 4.3 to
a visual identity: the Iron Ledger is cold, the ruins are violet, and the
Adventure caravan content is the one warm area in the game, which is a deliberate
contrast with the city work. The area table is `Art_Style_Guide.md` section 10.2.

**Concept precedes prompt.** Every Role needs an occupation, not a power source —
a job comes with clothes, tools and a posture, whereas a magic system does not.
The look is derived from the skill list, which is already a character
description: the Bloodmage's Transfusion and Tithe of Vitality make him a debt
collector, the Cultist's Chosen Vessel makes him a predator on his own team, and
the Jester's dodge tanking makes him the character who wants to be looked at.
When two attempts fail in opposite directions, the concept is undecided and no
rewording will fix it. This is a design obligation on section 3.1.3, and the
practical consequence is that a Role's kit should be settled before art is
commissioned.

**Battle presentation is a shared requirement.** The Echo sequence in 1.1.5 —
each resolution landing one at a time, attributed to its source, escalating
through the cascade — is a VFX and HUD specification as much as a combat one.
`Art_Style_Guide.md` sections 13.3 and 14.4 own the visual side; neither is
written yet.

**Vocal sounds are non-verbal.** Grunts, barks and hurt sounds are sound effects;
no character speaks.

## 8. Localization

The player picks the language in Settings; it applies to all player-facing text.
English is the source language.

- **Tier 1:** English, German, Spanish, French. Swedish is optional.
- **Tier 2 (optional follow-up):** Chinese, Japanese, Korean, Russian.
