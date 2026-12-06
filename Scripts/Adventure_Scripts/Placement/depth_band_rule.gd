## Only depths within a band, as fractions of the run's end depth.
class_name DepthBandRule extends NodePlacementRule

@export_range(0.0, 1.0) var minimum_fraction: float = 0.0
@export_range(0.0, 1.0) var maximum_fraction: float = 0.0

func Score(p_node: NodeData, p_map: NodePlacementMap) -> float:
	if p_map.end_depth <= 0:
		return 0.0
	var fraction: float = float(p_node.depth) / p_map.end_depth
	return 1.0 if fraction >= minimum_fraction and fraction <= maximum_fraction else 0.0
