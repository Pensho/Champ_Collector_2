## Keeps at least a number of nodes between this type and another type, or its own, on any
## route the player can walk; nodes on parallel branches never block each other.
class_name DistanceRule extends NodePlacementRule

@export var other_type: NodeData.Node_Type
@export var minimum_nodes_between: int = 0

func Score(p_node: NodeData, p_map: NodePlacementMap) -> float:
	for other: NodeData in p_map.NodesOfType(other_type):
		var steps: int = p_map.StepsBetween(p_node, other)
		if steps >= 0 and steps - 1 < minimum_nodes_between:
			return 0.0
	return 1.0
