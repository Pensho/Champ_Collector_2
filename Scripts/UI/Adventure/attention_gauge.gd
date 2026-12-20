## Maps Attention onto the waystone: the groove fills outward toward the next level and resets
## when that level is reached.
class_name AttentionGauge extends RefCounted

## The share of the groove that glows, 0 to 1, toward the next level.
static func GlowFraction(p_attention: int, p_level_step: int) -> float:
	if 0 >= p_level_step:
		return 0.0
	return float(p_attention % p_level_step) / p_level_step

## The groove's fill moves, as (from, to) fractions, taking Attention from p_from to p_to: each
## level gained fills to the end and restarts empty, each level lost drains and restarts full.
static func FillSegments(p_from: int, p_to: int, p_level_step: int) -> Array[Vector2]:
	var segments: Array[Vector2] = []
	if 0 >= p_level_step:
		return segments
	var level: int = p_from / p_level_step
	var target_level: int = p_to / p_level_step
	var start: float = GlowFraction(p_from, p_level_step)
	while level < target_level:
		segments.append(Vector2(start, 1.0))
		start = 0.0
		level += 1
	while level > target_level:
		segments.append(Vector2(start, 0.0))
		start = 1.0
		level -= 1
	segments.append(Vector2(start, GlowFraction(p_to, p_level_step)))
	return segments

## The newly marked nodes whose markers are still held, one entry per marker; a marker removed
## before it was shown does not fly.
static func PendingArrivals(p_newly_marked: Array[int], p_counts: Dictionary[int, int]) -> Array[int]:
	var remaining: Dictionary[int, int] = p_counts.duplicate()
	var arrivals: Array[int] = []
	for node_index: int in p_newly_marked:
		if 0 < remaining.get(node_index, 0):
			remaining[node_index] -= 1
			arrivals.append(node_index)
	return arrivals
