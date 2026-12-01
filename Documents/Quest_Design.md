# Quest Design

The quest board rules (posting, accepting, how a run uses quests, rewards) are
`Concept_Document.md` section 5.2. This document holds the quest parts and the catalog.

## Entry format

A quest combines one part from each of four columns.

- **Kind:** side, challenge or main.
- **Target:** the node or nodes it claims at run start.
- **Change:** a modifier on the target, or a replacement of it.
- **Condition:** what completes the quest, or fails it.
- **Reward:** a change to the target battles' drops; for main quests, a progression unlock.
- **Frequency:** the entry's weight in the Act's quest pool, set in its `.tres`.
- **Presentation:** how the claimed node looks on the Adventure map.
- **Needs:** parts the entry uses that are not built yet.

Values are left to tuning. A new quest either recombines existing parts or adds a part to
the lists below.

## Parts

**Targets:** a random Fight node · a node on the path to the boss · the boss · every battle
of the run.

**Changes:**
- Modifiers: team Speed reduced · +1 difficulty per battle won, until the first loss ·
  challenge restrictions: which champions may be fielded, a time limit, a difficulty spike,
  a harsh modifier on every battle.
- Replacements: an authored battle · a Unique node.

**Conditions:** win the battle · win while fielding a champion of a Role the player rarely
fields (needs per-Role usage tracking) · win consecutive battles until the first loss ·
reach the node.

**Rewards:** loot budget increase · experience increase · guaranteed gear or reagent of a set
rarity · Supplies · a bonus that grows with the streak · a progression unlock (main quests
only).

## Catalog

Names are placeholders.

### Swamp Battle
**Side.** Target: a random Fight node. Change: team Speed reduced. Condition: win.
Reward: loot budget or experience increase.
**Presentation:** swamp rendered under the node.

### Unfamiliar Role
**Side.** Target: a random Fight node. Condition: win while fielding a champion of a Role
the player rarely fields. Reward: loot budget increase.
**Needs:** per-Role usage tracking.

### Winning Streak
**Side.** Target: every battle of the run. Change: +1 difficulty per battle won.
Condition: ends at the first loss. Reward: a drop bonus that grows with the streak.

### Roadblock
**Main.** Target: a node on the path to the boss. Change: replaced by an authored battle.
Condition: win.

### Retrieval
**Main.** Target: a node on the path to the boss. Change: replaced by a Unique node.
Condition: reach the node.

### Boss Hunt
**Main.** Target: the boss. Condition: win.
