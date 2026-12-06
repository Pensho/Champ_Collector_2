class_name QuestData extends Resource

enum Kind
{
	SIDE,
	CHALLENGE,
	MAIN,
}

@export var display_name: String
@export var kind: Kind = Kind.SIDE
## A few words naming the quest type, shown in the board note's tooltip.
@export var summary: String
@export_multiline var description: String
## The entry's weight in its Act's quest pool.
@export var frequency: int = 0
