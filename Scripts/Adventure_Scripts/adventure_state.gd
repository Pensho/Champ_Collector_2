class_name AdventureState extends Resource

var adventure: AdventureData
## The chosen AdventureDifficulty.
var difficulty: int = AdventureDifficulty.EASIEST
## Opponent levels added by Escalate nodes.
var level_increase: int = 0
var is_active: bool = false
var current_node_index: int
var nodes: Array[NodeData]

# Adventure-spanning effects: type -> combats remaining (ADVENTURE_PERMANENT_EFFECT = rest of adventure)
var active_buffs: Dictionary[Types.Buff_Type, int]
var active_debuffs: Dictionary[Types.Debuff_Type, int]

# Generation input, saved with the seed so load rebuilds the same nodes.
var unique_claims: Array[ContextUnique]

var haul: AdventureHaul = AdventureHaul.new()

var attention: int = 0
## Node index -> the DangerEffects stacked on it.
var danger_markers: Dictionary[int, Array] = {}
## Nodes marked since the Adventure screen last showed them; not saved.
var newly_marked_nodes: Array[int] = []
## The Attention the Adventure screen last showed, so it can animate the change; -1 until it
## first shows. Not saved.
var shown_attention: int = -1
## Node index -> the marker stakes the Adventure screen last showed. Not saved.
var shown_marker_counts: Dictionary[int, int] = {}

var modifier_zones: Array[ModifierZone] = []
var _markers_placed: int = 0
var _markers_removed: int = 0

var _generation_seed: int = -1

func OpponentLevelAt(p_depth: int) -> int:
	return AdventureDifficulty.FirstLevel(difficulty) + adventure.LevelRise(p_depth, BossDepth()) + level_increase

func BossDepth() -> int:
	var boss_depth: int = 0
	for node in nodes:
		boss_depth = maxi(boss_depth, node.depth)
	return boss_depth

func MarkCurrentNodeComplete() -> void:
	for node in nodes:
		if node.index == current_node_index:
			node.is_complete = true
			break

func CurrentNode() -> NodeData:
	for node in nodes:
		if node.index == current_node_index:
			return node
	return null

func AttentionSettingsOrNull() -> AttentionSettings:
	return adventure.attention if adventure != null else null

func MarkersOn(p_node_index: int) -> Array[DangerEffect]:
	var markers: Array[DangerEffect] = []
	markers.assign(danger_markers.get(p_node_index, []))
	return markers

## Applies a resolved node's gain; call once the node is complete, so markers skip its locked siblings.
func RaiseAttentionFor(p_node_type: NodeData.Node_Type) -> void:
	var settings: AttentionSettings = AttentionSettingsOrNull()
	if settings != null:
		ChangeAttention(settings.GainFor(p_node_type))

## Reaching level N places N danger markers. Dropping below it removes N and puts Attention at the
## start of the level it lands in; Attention never drops below 0. Markers the player can no longer
## reach are cleared first, so removals only count the ones ahead; a drop with fewer left than it
## removes clears them all.
func ChangeAttention(p_amount: int) -> void:
	_ClearUnreachableMarkers()
	var settings: AttentionSettings = AttentionSettingsOrNull()
	var before: int = attention
	attention = maxi(0, attention + p_amount)
	if settings == null or settings.level_step <= 0:
		return
	var level_before: int = before / settings.level_step
	var level_after: int = attention / settings.level_step
	if level_after < level_before:
		attention = level_after * settings.level_step
	for level: int in range(level_before + 1, level_after + 1):
		for marker: int in level:
			PlaceDangerMarker()
	for level: int in range(level_after + 1, level_before + 1):
		for marker: int in level:
			RemoveDangerMarker()

## The current node's battle: adventure buffs unless a marker suppresses them.
func BattleBuffTypes() -> Array[Types.Buff_Type]:
	var buff_types: Array[Types.Buff_Type] = []
	if not DangerMarkers.SuppressesAdventureBuffs(MarkersOn(current_node_index)):
		buff_types.assign(active_buffs.keys())
	return buff_types

## The current node's battle: adventure debuffs plus those its markers add.
func BattleDebuffTypes() -> Array[Types.Debuff_Type]:
	var debuff_types: Array[Types.Debuff_Type] = []
	debuff_types.assign(active_debuffs.keys())
	debuff_types.append_array(DangerMarkers.TeamDebuffs(MarkersOn(current_node_index), debuff_types))
	return debuff_types

func OpponentHeadStart() -> float:
	return DangerMarkers.OpponentHeadStart(MarkersOn(current_node_index))

## A lost battle halves Attention and clears its node's markers.
func ResolveLostBattle() -> void:
	danger_markers.erase(current_node_index)
	ChangeAttention(attention / 2 - attention)

## Seeded from the run and the markers placed so far, so a reload places the same next marker.
func PlaceDangerMarker() -> void:
	var settings: AttentionSettings = AttentionSettingsOrNull()
	seed(hash([_generation_seed, "danger_marker", _markers_placed]))
	_markers_placed += 1
	var candidates: Array[NodeData] = ReachableCombatNodes().filter(func(p_node: NodeData) -> bool:
		return not _AddableEffects(settings, p_node.index).is_empty())
	if not candidates.is_empty():
		var node: NodeData = candidates.pick_random()
		var markers: Array = danger_markers.get(node.index, [])
		markers.append(_AddableEffects(settings, node.index).pick_random())
		danger_markers[node.index] = markers
		newly_marked_nodes.append(node.index)
	randomize()

## Seeded like placement; only markers on reachable nodes are taken.
func RemoveDangerMarker() -> void:
	seed(hash([_generation_seed, "danger_marker_removal", _markers_removed]))
	_markers_removed += 1
	var marked: Array[int] = []
	for node: NodeData in ReachableCombatNodes():
		for marker: int in MarkersOn(node.index).size():
			marked.append(node.index)
	if not marked.is_empty():
		var node_index: int = marked.pick_random()
		var markers: Array = danger_markers[node_index]
		markers.remove_at(randi() % markers.size())
		if markers.is_empty():
			danger_markers.erase(node_index)
	randomize()

## Incomplete combat nodes the player can still step onto, from the open nodes forward.
func ReachableCombatNodes() -> Array[NodeData]:
	var reachable: Array[NodeData] = []
	var frontier: Array[NodeData] = nodes.filter(func(p_node: NodeData) -> bool:
		return p_node.IsEligible() and not p_node.is_complete)
	while not frontier.is_empty():
		var node: NodeData = frontier.pop_back()
		if node in reachable:
			continue
		reachable.append(node)
		frontier.append_array(node.next_node)
	return reachable.filter(func(p_node: NodeData) -> bool: return p_node.IsCombat())

func _ClearUnreachableMarkers() -> void:
	var reachable: Array[int] = []
	for node: NodeData in ReachableCombatNodes():
		reachable.append(node.index)
	for node_index: int in danger_markers.keys():
		if node_index not in reachable:
			danger_markers.erase(node_index)

func _AddableEffects(p_settings: AttentionSettings, p_node_index: int) -> Array[DangerEffect]:
	var markers: Array[DangerEffect] = MarkersOn(p_node_index)
	return p_settings.effects.filter(func(p_effect: DangerEffect) -> bool:
		return DangerMarkers.AddsTo(markers, p_effect))

func DistributeNodeRewards(p_node: NodeData, p_loot_table: LootTable, p_difficulty: int) -> void:
	seed(hash([_generation_seed, p_node.index]))
	LootManager.DistributeRewards(p_loot_table, p_difficulty)
	randomize()

func AddAdventureBuff(p_type: Types.Buff_Type, p_combats: int) -> void:
	active_buffs[p_type] = maxi(active_buffs.get(p_type, 0), p_combats)

func AddAdventureDebuff(p_type: Types.Debuff_Type, p_combats: int) -> void:
	active_debuffs[p_type] = maxi(active_debuffs.get(p_type, 0), p_combats)

func DecrementAdventureEffects() -> void:
	for type: Types.Buff_Type in active_buffs.keys().duplicate():
		if active_buffs[type] >= GameBalance.ADVENTURE_PERMANENT_EFFECT:
			continue
		active_buffs[type] -= 1
		if active_buffs[type] <= 0:
			active_buffs.erase(type)
	for type: Types.Debuff_Type in active_debuffs.keys().duplicate():
		if active_debuffs[type] >= GameBalance.ADVENTURE_PERMANENT_EFFECT:
			continue
		active_debuffs[type] -= 1
		if active_debuffs[type] <= 0:
			active_debuffs.erase(type)

## Claims a zone for p_definition clear of the zones already claimed; null when no node can host one.
func AddModifierZone(p_definition: ModifierZoneDefinition) -> ModifierZone:
	var taken: Array[int] = []
	for zone: ModifierZone in modifier_zones:
		taken.append_array(zone.node_indices)
	var zone: ModifierZone = ModifierZone.new()
	zone.definition = p_definition
	zone.node_indices = ModifierZonePicker.Pick(
			nodes, p_definition, hash([_generation_seed, "modifier_zone", modifier_zones.size()]), taken)
	if zone.node_indices.is_empty():
		return null
	modifier_zones.append(zone)
	return zone

func Serialize() -> Dictionary:
	var completion_map: Dictionary[int, bool]
	for node in nodes:
		if node.is_complete:
			completion_map[node.index] = true
	var claim_paths: Array[String] = []
	for claim: ContextUnique in unique_claims:
		claim_paths.append(claim.resource_path)
	return {
		"current_node_index": current_node_index,
		"completed_nodes": completion_map,
		"is_active": is_active,
		"difficulty": difficulty,
		"level_increase": level_increase,
		"adventure_path": adventure.resource_path if adventure else "",
		"generation_seed": _generation_seed,
		"active_buffs": active_buffs,
		"active_debuffs": active_debuffs,
		"unique_claims": claim_paths,
		"haul": haul.Serialize(),
		"attention": attention,
		"markers_placed": _markers_placed,
		"markers_removed": _markers_removed,
		"danger_markers": _SerializeMarkers(),
		"modifier_zones": modifier_zones.map(func(p_zone: ModifierZone) -> Dictionary: return p_zone.Serialize()),
	}

func _SerializeMarkers() -> Dictionary:
	var data: Dictionary = {}
	for node_index: int in danger_markers:
		var paths: Array[String] = []
		for effect: DangerEffect in danger_markers[node_index]:
			paths.append(effect.resource_path)
		data[node_index] = paths
	return data

func Deserialize(p_data: Dictionary) -> void:
	current_node_index = p_data.get("current_node_index", 0)
	is_active = p_data.get("is_active", false)
	difficulty = int(p_data.get("difficulty", AdventureDifficulty.EASIEST))
	if not p_data.has("level_increase"):
		difficulty = AdventureDifficulty.FromLevel(difficulty)
	level_increase = int(p_data.get("level_increase", 0))

	var adventure_path: String = p_data.get("adventure_path", "")
	if not adventure_path.is_empty() and ResourceLoader.exists(adventure_path):
		adventure = load(adventure_path)

	unique_claims.clear()
	for path: String in p_data.get("unique_claims", []):
		var claim: ContextUnique = load(path) as ContextUnique if ResourceLoader.exists(path) else null
		if claim != null:
			unique_claims.append(claim)

	_generation_seed = p_data.get("generation_seed", -1)
	if adventure != null and _generation_seed >= 0:
		seed(_generation_seed)
		nodes = adventure.BuildNodes(unique_claims)
		randomize()
	else:
		is_active = false

	var completion_map: Dictionary = {}
	for key in p_data.get("completed_nodes", {}):
		completion_map[int(key)] = true
	for node in nodes:
		node.is_complete = completion_map.get(node.index, false)

	haul.Deserialize(p_data.get("haul", {}))
	attention = p_data.get("attention", 0)
	_markers_placed = p_data.get("markers_placed", 0)
	_markers_removed = p_data.get("markers_removed", 0)
	danger_markers.clear()
	var marker_data: Dictionary = p_data.get("danger_markers", {})
	for key in marker_data:
		var markers: Array = []
		for path: String in marker_data[key]:
			var effect: DangerEffect = load(path) as DangerEffect if ResourceLoader.exists(path) else null
			if effect != null:
				markers.append(effect)
		danger_markers[int(key)] = markers

	modifier_zones.clear()
	for zone_data: Dictionary in p_data.get("modifier_zones", []):
		var zone: ModifierZone = ModifierZone.FromData(zone_data)
		if zone != null:
			modifier_zones.append(zone)

	active_buffs.clear()
	for key in p_data.get("active_buffs", {}):
		active_buffs[int(key) as Types.Buff_Type] = p_data["active_buffs"][key]
	active_debuffs.clear()
	for key in p_data.get("active_debuffs", {}):
		active_debuffs[int(key) as Types.Debuff_Type] = p_data["active_debuffs"][key]
