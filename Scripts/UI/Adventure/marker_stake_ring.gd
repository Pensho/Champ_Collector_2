## Where a node's danger marker stakes stand, and which of them a refresh takes away.
class_name MarkerStakeRing extends RefCounted

## Stake p_index of p_count, spaced evenly on an ellipse of p_radius around the node centre,
## the first at the top; an offset from the centre.
static func Offset(p_index: int, p_count: int, p_radius: Vector2) -> Vector2:
	var angle: float = -PI * 0.5 + TAU * p_index / maxi(1, p_count)
	return Vector2(cos(angle) * p_radius.x, sin(angle) * p_radius.y)

## How many stakes each node has lost between two sets of marker counts.
static func Removed(p_before: Dictionary[int, int], p_after: Dictionary[int, int]) -> Dictionary[int, int]:
	var removed: Dictionary[int, int] = {}
	for node_index: int in p_before:
		var lost: int = p_before[node_index] - p_after.get(node_index, 0)
		if 0 < lost:
			removed[node_index] = lost
	return removed
