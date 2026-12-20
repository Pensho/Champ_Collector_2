## Picks a zone's nodes by where they lie on the map: a heart, then nodes within reach of the zone,
## strongly favouring those nearest its centre, so zones grow as compact patches, not along roads.
class_name ModifierZonePicker

## The map is laid out at this width to measure distances; screen width only stretches it sideways.
const REFERENCE_WIDTH: float = 1280.0
## How strongly nodes near the zone's centre are favoured; higher grows rounder zones.
const CLOSENESS_POWER: float = 4.0

## Node indices with the heart first, or none when no node can host a zone. The first node, the
## boss and p_taken nodes are never picked.
static func Pick(p_nodes: Array[NodeData], p_definition: ModifierZoneDefinition, p_seed: int,
		p_taken: Array[int] = []) -> Array[int]:
	var centres: Dictionary[int, Vector2] = Centres(p_nodes)
	var open: Array[int] = []
	for node: NodeData in p_nodes:
		if 0 < node.depth and NodeData.Node_Type.BOSS != node.node_type and not p_taken.has(node.index):
			open.append(node.index)
	var picked: Array[int] = []
	if open.is_empty():
		return picked
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = p_seed
	picked.append(open[rng.randi_range(0, open.size() - 1)])
	open.erase(picked[0])
	var size: int = rng.randi_range(p_definition.minimum_nodes, p_definition.maximum_nodes)
	while picked.size() < size:
		var candidates: Array[int] = []
		var weights: PackedFloat32Array = []
		var zone_centre: Vector2 = _ZoneCentre(picked, centres)
		for node_index: int in open:
			if _DistanceToZone(centres[node_index], picked, centres) <= p_definition.reach:
				candidates.append(node_index)
				weights.append(pow(p_definition.reach / maxf(centres[node_index].distance_to(zone_centre), 1.0),
						CLOSENESS_POWER))
		if candidates.is_empty():
			break
		var chosen: int = candidates[rng.rand_weighted(weights)]
		picked.append(chosen)
		open.erase(chosen)
	return picked

## Each node's centre on the reference layout, keyed by node index.
static func Centres(p_nodes: Array[NodeData]) -> Dictionary[int, Vector2]:
	var centres: Dictionary[int, Vector2] = {}
	var positions: Dictionary = AdventureNodePlacement.PlaceNodes(
			p_nodes, REFERENCE_WIDTH, AdventureNodePlacement.DEFAULT_VERTICAL_JITTER)
	for node: NodeData in positions:
		centres[node.index] = positions[node] + Vector2.ONE * AdventureNodePlacement.NODE_SIZE * 0.5
	return centres

static func _ZoneCentre(p_zone: Array[int], p_centres: Dictionary[int, Vector2]) -> Vector2:
	var total: Vector2 = Vector2.ZERO
	for node_index: int in p_zone:
		total += p_centres[node_index]
	return total / p_zone.size()

static func _DistanceToZone(p_point: Vector2, p_zone: Array[int], p_centres: Dictionary[int, Vector2]) -> float:
	var nearest: float = INF
	for node_index: int in p_zone:
		nearest = minf(nearest, p_point.distance_to(p_centres[node_index]))
	return nearest
