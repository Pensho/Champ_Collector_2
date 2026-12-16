class_name AdventureLayout extends Resource

enum Mechanic_Frequency
{
	NONE,
	LOW,
	MEDIUM,
	HIGH,
}

@export var MIN_DEPTH: int = 18
@export var MAX_DEPTH: int = 36

@export var branching_paths: Mechanic_Frequency
@export var rest_stops: Mechanic_Frequency
@export var gamble_nodes: Mechanic_Frequency
@export var escalate_nodes: Mechanic_Frequency
@export var mini_boss_nodes: Mechanic_Frequency
@export var quiet_nodes: Mechanic_Frequency
@export var gauntlet_nodes: Mechanic_Frequency
## Empty uses the shared default order.
@export var placement_order: NodePlacementOrder
