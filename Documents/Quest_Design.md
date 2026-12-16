# Quest Design

The quest board rules (posting, accepting, how a run uses quests, rewards) are
`Concept_Document.md` section 5.2. This document holds the quest parts and the catalog.

## Entry format

A quest combines one part from each of four columns.

- **Kind:** side, challenge or main; and goal (its change holds until its condition is met)
  or permanent (its change holds the whole run).
- **Target:** the node, area or run it covers, claimed at run start.
- **Change:** a modifier on the target, or a replacement of it.
- **Condition:** what completes the quest, or fails it.
- **Reward:** a change to the target battles' drops, or an effect in the run itself; for main
  quests, a progression unlock.
- **Frequency:** the entry's weight in the Act's quest pool, set in its `.tres`.
- **Presentation:** how the claimed node or area looks on the Adventure map.
- **Needs:** parts the entry uses that are not built yet.

Values are left to tuning. A new quest either recombines existing parts or adds a part to
the lists below.

## Parts

**Targets:** a random Fight node · a node on the path to the boss · the boss · every battle
of the run · an area.

An area starts at one node and takes in a few nodes near it, picked at random by map
distance. An irregular outline encircles them; its colour and the particles inside it show
the quest's theme.

**Changes:**
- Modifiers: +1 difficulty per battle won, until the first loss · challenge restrictions:
  which champions may be fielded, a time limit, a difficulty spike, a harsh modifier on every
  battle · an adventure-spanning debuff until the condition is met · opponents start ahead on
  the turn bar, up to a free first turn · per-type effects on every node of an area · Rest
  Stops closed · node types hidden until adjacent · the run starts at an Attention level ·
  the boss starts in its last phase · a lost battle ends the run as a retreat.
- Replacements: an authored battle · a Unique node.

**Conditions:** win the battle · use a Gamble node · reach any Rest Stop · win an area's
heart, a combat node in it marked by the quest · win while fielding a champion of a random
Role the player owns · win consecutive battles until the first loss · reach the node.

**Rewards:** loot budget increase · a raised gear floor · a lucky gear rarity (the gear's
rarity is rolled twice and the better kept) · a flat amount of experience · reagents · a
haul Silver bonus · an extra gear drop (challenge quests only; its rarity reads the
battle's full budget and it costs none of it) · an adventure-spanning buff · Supplies · a
loot budget increase that grows with the streak · a progression unlock (main quests only).

## Catalog

Names are placeholders.

### Unfamiliar Role
**Side, goal.** Target: a random Fight node. Condition: win while fielding a champion of a
random Role the player owns. Reward: loot budget increase.

### Hubris
**Side, permanent.** Target: every battle of the run. Change: +1 difficulty per battle won.
Condition: ends at the first loss. Reward: a loot budget increase on each battle, growing
with every battle won in the streak.

### Roadblock
**Main.** Target: a node on the path to the boss. Change: replaced by an authored battle.
Condition: win.

### Retrieval
**Main.** Target: a node on the path to the boss. Change: replaced by a Unique node.
Condition: reach the node.

### Boss Hunt
**Main.** Target: the boss. Condition: win.

### Cursed Dice
**Side, goal.** Target: the run. Change: Confound for the rest of the adventure. Condition:
use a Gamble node. Reward: the Confound is removed and Luck is granted for the rest of the
adventure.

### Swamp
**Side, permanent.** Target: an area. Change: opponents start ahead on the turn bar; Rest
Stops are closed. Reward: loot budget increase on its battles.

### Fogbound
**Side, permanent.** Target: an area. Change: node types are hidden until the player is
adjacent. Reward: loot budget increase on its battles.

### Hunted
**Challenge, permanent.** Target: the run. Change: the run starts at Attention level 2.
Reward: a raised gear floor on the boss.

### Wrath Awakened
**Challenge, goal.** Target: the boss. Change: the boss starts in its last phase.
Condition: win. Reward: loot budget increase.

### Unbroken
**Challenge, goal.** Target: the run. Change: a lost battle ends the run as a retreat, after
the lost-battle payment. Condition: beat the boss. Reward: loot budget increase and an extra
gear drop on the boss.

### Marked Trail
**Side, goal.** Target: the run. Change: Attention rises faster. Condition: win a battle on
a node holding 2 or more markers. Reward: loot budget increase and a lucky gear rarity on
that battle.
**Needs:** Attention levels.

### Bounty
**Side, goal.** Target: a Mini-boss node. Change: every node completed raises Attention by
more than its usual gain. Condition: win the Mini-boss battle. Reward: loot budget increase
and a lucky gear rarity on that battle.
**Presentation:** a wanted-poster badge on the Mini-boss node.

### Scout Camp
**Side, goal.** Target: the run. Change: opponents start every battle with a free first
turn (Ambush at full strength). Condition: reach any Rest Stop. Reward: Supplies.

### Blight
**Side, goal.** Target: an area. Change, by node type: in Fight, Mini-boss and Gauntlet
battles opponents start Empowered; Rest Stop prices double; a Gamble loss's debuff lasts
twice as long; Escalate adds +2 difficulty; lying low at a Quiet node lowers Attention by
half as much. Condition: win the area's heart. Reward: loot budget increase on the heart
battle.
**Presentation:** the area outline fades when the heart is won.
**Needs:** an opponent buff applied to battles.
