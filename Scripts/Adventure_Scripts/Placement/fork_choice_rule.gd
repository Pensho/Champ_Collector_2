## Keeps every fork a choice: some route through it still avoids the type being placed.
class_name ForkChoiceRule extends NodePlacementRule

func Score(p_node: NodeData, p_map: NodePlacementMap) -> float:
	var forks: Dictionary[NodeData, NodeData] = p_map.Forks()
	for split: NodeData in forks:
		var merge: NodeData = forks[split]
		if merge == null or merge == p_node:
			continue
		if p_map.RouteSteps(split, p_node) <= 0 or p_map.RouteSteps(p_node, merge) < 0:
			continue
		if not NodePlacementMap.HasRouteAvoiding(split, merge, p_map.placing_type, p_node):
			return 0.0
	return 1.0
