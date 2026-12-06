## Weights candidates within a number of steps of another type along a route; with behind_only,
## only those the player reaches after it.
class_name ProximityWeightRule extends NodePlacementRule

@export var other_type: NodeData.Node_Type
@export var within_steps: int = 0
@export var weight: float = 1.0
@export var behind_only: bool = false

func Score(p_node: NodeData, p_map: NodePlacementMap) -> float:
	for other: NodeData in p_map.NodesOfType(other_type):
		var steps: int = (p_map.RouteSteps(other, p_node) if behind_only
				else p_map.StepsBetween(p_node, other))
		if steps > 0 and steps <= within_steps:
			return weight
	return 1.0
