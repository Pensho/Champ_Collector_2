## Attention's tuning: what each action adds, how far apart its levels are, and the marker effects.
class_name AttentionSettings extends Resource

## A resolved node of this type changes Attention by this much; a negative value lowers it.
@export var node_gains: Dictionary[NodeData.Node_Type, int] = {}
@export var bait_gain: int = 0
@export var level_step: int = 0
@export var effects: Array[DangerEffect] = []

func GainFor(p_node_type: NodeData.Node_Type) -> int:
	return node_gains.get(p_node_type, 0)
