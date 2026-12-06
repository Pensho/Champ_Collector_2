## Narrows or weights where one node type may replace a Fight node.
class_name NodePlacementRule extends Resource

## The candidates this rule allows; by default those with a score above zero.
func Filter(p_candidates: Array[NodeData], p_map: NodePlacementMap) -> Array[NodeData]:
	return p_candidates.filter(func(p_node: NodeData) -> bool: return Score(p_node, p_map) > 0.0)

## A candidate's pick weight factor; zero rules it out.
func Score(_p_node: NodeData, _p_map: NodePlacementMap) -> float:
	return 1.0
