class_name AdventureState extends Resource

var adventure: AdventureData
var difficulty: int = 0
var is_active: bool = false
var current_node_index: int
var nodes: Array[NodeData]

# Adventure-spanning effects: type -> combats remaining (ADVENTURE_PERMANENT_EFFECT = rest of adventure)
var active_buffs: Dictionary[Types.Buff_Type, int]
var active_debuffs: Dictionary[Types.Debuff_Type, int]

# Generation input, saved with the seed so load rebuilds the same nodes.
var unique_claims: Array[ContextUnique]

var _generation_seed: int = -1

static func CalculateScaledDifficulty(p_base: int, p_depth: int, p_boss_depth: int) -> int:
	if p_boss_depth <= 0:
		return p_base
	return p_base + (1 if p_depth * 2 >= p_boss_depth else 0)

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
		"adventure_path": adventure.resource_path if adventure else "",
		"generation_seed": _generation_seed,
		"active_buffs": active_buffs,
		"active_debuffs": active_debuffs,
		"unique_claims": claim_paths,
	}

func Deserialize(p_data: Dictionary) -> void:
	current_node_index = p_data.get("current_node_index", 0)
	is_active = p_data.get("is_active", false)
	difficulty = p_data.get("difficulty", 0)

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

	active_buffs.clear()
	for key in p_data.get("active_buffs", {}):
		active_buffs[int(key) as Types.Buff_Type] = p_data["active_buffs"][key]
	active_debuffs.clear()
	for key in p_data.get("active_debuffs", {}):
		active_debuffs[int(key) as Types.Debuff_Type] = p_data["active_debuffs"][key]
