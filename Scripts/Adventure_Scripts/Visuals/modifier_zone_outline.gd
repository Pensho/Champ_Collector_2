## The outline drawn around a modifier zone: the hull around a circle at each node, so forks are
## filled in rather than traced, with soft bulges along its edge so it reads as a natural patch.
class_name ModifierZoneOutline

const CIRCLE_POINTS: int = 16
## Spacing of the outline's points along its edge.
const POINT_SPACING: float = 24.0
## Edge length per bulge of the wobble.
const BULGE_LENGTH: float = 140.0
const SMOOTHING_PASSES: int = 2

## p_wobble pushes the edge out by up to that fraction of p_padding, never in, so every centre
## stays at least p_padding inside.
static func Build(p_centres: Array[Vector2], p_padding: float, p_wobble: float, p_seed: int) -> PackedVector2Array:
	if p_centres.is_empty():
		return PackedVector2Array()
	var circle_points: PackedVector2Array = []
	var middle: Vector2 = Vector2.ZERO
	for centre: Vector2 in p_centres:
		middle += centre / p_centres.size()
		for index: int in CIRCLE_POINTS:
			circle_points.append(centre + Vector2.from_angle(TAU * index / CIRCLE_POINTS) * p_padding)
	var hull: PackedVector2Array = Geometry2D.convex_hull(circle_points)
	hull.remove_at(hull.size() - 1)
	var outline: PackedVector2Array = _Bulge(_Resample(hull), middle, p_padding * p_wobble, p_seed)
	for _pass: int in SMOOTHING_PASSES:
		outline = _Smooth(outline)
	return outline

## Up to p_count points inside p_outline, for particles that should stay within the zone.
static func ScatterInside(p_outline: PackedVector2Array, p_count: int, p_seed: int) -> PackedVector2Array:
	var points: PackedVector2Array = []
	if p_outline.size() < 3:
		return points
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = p_seed
	var bounds: Rect2 = Rect2(p_outline[0], Vector2.ZERO)
	for point: Vector2 in p_outline:
		bounds = bounds.expand(point)
	for _attempt: int in p_count * 20:
		if points.size() >= p_count:
			break
		var point: Vector2 = bounds.position + Vector2(rng.randf(), rng.randf()) * bounds.size
		if Geometry2D.is_point_in_polygon(point, p_outline):
			points.append(point)
	return points

static func _Resample(p_polygon: PackedVector2Array) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for index: int in p_polygon.size():
		var from: Vector2 = p_polygon[index]
		var to: Vector2 = p_polygon[(index + 1) % p_polygon.size()]
		var steps: int = maxi(1, ceili(from.distance_to(to) / POINT_SPACING))
		for step: int in steps:
			points.append(from.lerp(to, float(step) / steps))
	return points

## Pushes each point away from p_middle by a smooth random amount along the edge. The hull is
## convex, so away from its middle is always outward.
static func _Bulge(p_points: PackedVector2Array, p_middle: Vector2, p_depth: float, p_seed: int) -> PackedVector2Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = p_seed
	var bulge_count: int = maxi(3, roundi(p_points.size() * POINT_SPACING / BULGE_LENGTH))
	var heights: PackedFloat32Array = []
	for _bulge: int in bulge_count:
		heights.append(rng.randf())
	var bulged: PackedVector2Array = []
	for index: int in p_points.size():
		var along: float = float(index) / p_points.size() * bulge_count
		var before: int = floori(along)
		var blend: float = (1.0 - cos((along - before) * PI)) * 0.5
		var height: float = lerpf(heights[before % bulge_count], heights[(before + 1) % bulge_count], blend)
		var outward: Vector2 = (p_points[index] - p_middle).normalized()
		bulged.append(p_points[index] + outward * height * p_depth)
	return bulged

## Rounds each corner by cutting it a quarter of the way along both its edges.
static func _Smooth(p_polygon: PackedVector2Array) -> PackedVector2Array:
	var smoothed: PackedVector2Array = []
	for index: int in p_polygon.size():
		var from: Vector2 = p_polygon[index]
		var to: Vector2 = p_polygon[(index + 1) % p_polygon.size()]
		smoothed.append(from.lerp(to, 0.25))
		smoothed.append(from.lerp(to, 0.75))
	return smoothed
