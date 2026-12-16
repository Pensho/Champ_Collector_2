class_name NodeData extends Resource

# Resources store these values, so a removed type leaves its number unused.
enum Node_Type
{
	FIGHT = 0,
	REST_STOP = 1,
	BOSS = 2,
	GAMBLE = 4,
	ESCALATE = 5,
	MINI_BOSS = 6,
	UNIQUE = 7,
	QUIET = 8,
	GAUNTLET = 9,
}

var scene_context: Static_Context
var next_node: Array[NodeData]
var previous_node: Array[NodeData]
var index: int
var node_type: Node_Type
var is_complete: bool = false
var depth: int

# set by the generator that gets it from the biomes list
var modifier

func IsCombat() -> bool:
	return node_type in [Node_Type.FIGHT, Node_Type.MINI_BOSS, Node_Type.BOSS]

func IsEligible() -> bool:
	if previous_node.is_empty():
		return true
	for previous in previous_node:
		if previous.is_complete and not previous.next_node.any(
				func(p_next: NodeData) -> bool: return p_next.is_complete):
			return true
	return false
