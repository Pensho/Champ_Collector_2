class_name QuestBoardData extends Resource

## Real-world seconds between side quest postings while the board has room.
@export var restock_interval_seconds: int = 0
@export var side_quest_maximum: int = 0
## Side quests posted when the board is first opened; the timer posts the rest.
@export var first_visit_side_quests: int = 0
@export var side_quests: Array[QuestData] = []
@export var challenge_quests: Array[QuestData] = []
