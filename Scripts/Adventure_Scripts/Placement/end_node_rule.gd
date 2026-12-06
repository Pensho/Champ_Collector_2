## Only the node the run ends on.
class_name EndNodeRule extends NodePlacementRule

func Score(p_node: NodeData, _p_map: NodePlacementMap) -> float:
	return 1.0 if p_node.next_node.is_empty() else 0.0
