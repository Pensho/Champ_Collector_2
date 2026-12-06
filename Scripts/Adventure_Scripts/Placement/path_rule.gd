## Only nodes on the single line, or only nodes beside a fork. As a preference, it falls back
## to every candidate when none match.
class_name PathRule extends NodePlacementRule

enum Path
{
	LINE,
	FORK,
}

@export var path: Path
@export var is_preference: bool = false

func Filter(p_candidates: Array[NodeData], p_map: NodePlacementMap) -> Array[NodeData]:
	var matches: Array[NodeData] = super(p_candidates, p_map)
	return p_candidates if matches.is_empty() and is_preference else matches

func Score(p_node: NodeData, p_map: NodePlacementMap) -> float:
	return 1.0 if p_map.IsForked(p_node) == (path == Path.FORK) else 0.0
