# Quest Design

What quests are for is `Concept_Document.md` section 5.2. This document holds the board, how
a run uses quests, the quest parts and the catalog.

## Quest board

Each Act has a quest board of posted quests, pinned as notes scattered at random with space
between them. The main quest has the largest note, at the centre, pushing other notes radially
outward to make room; then the challenge quest, then side quests. A note cannot be read from
the board; its tooltip names the quest type in a few words. Clicking a note shows the full
quest and asks the player to accept it. Accepted quests stay on the board as active,
stamped with the emblem of the God of Adventure, and any number can be active at once. An
active quest can be withdrawn until the next run starts.

The next Adventure run started in an Act uses up every quest accepted there before it started,
whichever of the Act's Adventures it is. A side or challenge quest left incomplete in that run
is lost; a main quest stays posted for a later run. At run start each quest claims its target
nodes or area and shows on them. Modifiers from several quests stack on one node; a node is
replaced by at most one quest.

A quest pays its reward the moment it completes, inside the run, with a "Quest complete"
notification. A battle quest's reward changes that battle's drops (`Concept_Document.md`
section 3.8), up to a raised gear floor or an extra gear roll. A non-battle node pays when it
resolves; a quest can also pay with an effect in the run itself. Experience and Silver are the
common rewards; gear, reagents and Supplies are rarer.

- **Side quests** are posted on a real-world timer, up to a maximum on the board. A board's
  first visit posts one.
- **The challenge quest** has its own slot, one at most. A completed Adventure posts a new
  one there, replacing the current one unless it is active. It sets a harsh restriction on
  the boss or on every battle of the run, for a much stronger reward.
  While active, its restriction stands in one line on both pre-battle screens: under the
  Opponents heading, and to the right of the tabs on the team screen.
- **Main quests** sit outside the timer and maximum, one posted at a time, and point to an
  objective in the Act: a battle replacing a node on the path to the boss, a Unique node to
  reach (`Concept_Document.md` section 3.9), or the boss itself. Only main quests unlock
  progression, which applies on completion.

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
