class_name AdventureGenerator extends RefCounted


static func GenerateAdventure(p_adventure: AdventureData) -> Array[NodeData]:
	var layout: AdventureLayout = p_adventure.layout
	var target_depth: int = randi_range(layout.MIN_DEPTH, layout.MAX_DEPTH)

	var spine: Array[NodeData] = _BuildSpine(target_depth)
	_InsertSpecialNodes(spine, NodeData.Node_Type.REST_STOP, SetRestNumber(layout.rest_stops))
	_InsertSpecialNodes(spine, NodeData.Node_Type.HINT, SetRestNumber(layout.hint_nodes))
	_InsertSpecialNodes(spine, NodeData.Node_Type.GAMBLE, SetRestNumber(layout.gamble_nodes))
	_InsertSpecialNodes(spine, NodeData.Node_Type.ESCALATE, SetRestNumber(layout.escalate_nodes))

	var boss: NodeData = NodeData.new()
	boss.node_type = NodeData.Node_Type.BOSS
	boss.depth = target_depth
	spine[-1].next_node.append(boss)
	boss.previous_node.append(spine[-1])

	var branch_nodes: Array[NodeData] = _AddBranches(spine, layout.branching_paths)
	var path_nodes: Array[NodeData] = spine + branch_nodes
	_PlaceMiniBosses(path_nodes, _MiniBossCount(p_adventure))

	var all_nodes: Array[NodeData]
	all_nodes.append_array(spine)
	all_nodes.append(boss)
	all_nodes.append_array(branch_nodes)

	for i in all_nodes.size():
		all_nodes[i].index = i

	_PopulateNodeContexts(all_nodes, p_adventure)
	return all_nodes


static func _BuildSpine(p_depth: int) -> Array[NodeData]:
	var spine: Array[NodeData]
	for i in p_depth:
		var node: NodeData = NodeData.new()
		node.node_type = NodeData.Node_Type.FIGHT
		node.depth = i
		if i > 0:
			spine[i - 1].next_node.append(node)
			node.previous_node.append(spine[i - 1])
		spine.append(node)
	return spine


static func _InsertSpecialNodes(p_spine: Array[NodeData], p_node_type: NodeData.Node_Type, p_count: int) -> void:
	if p_count == 0 or p_spine.size() < 2:
		return
	@warning_ignore("integer_division")
	var interval: int = p_spine.size() / (p_count + 1)
	for i in p_count:
		var index: int = interval * (i + 1)
		if index < p_spine.size() - 1 and p_spine[index].node_type == NodeData.Node_Type.FIGHT:
			p_spine[index].node_type = p_node_type


static func _MiniBossCount(p_adventure: AdventureData) -> int:
	if p_adventure.mini_boss_battle_variants.is_empty() or p_adventure.gear_pool.is_empty():
		return 0
	return SetRestNumber(p_adventure.layout.mini_boss_nodes)


## One mini-boss per chosen depth, on a random Fight node. Forked depths are chosen first, so a
## mini-boss is a path the player opts into rather than one every path must pass.
static func _PlaceMiniBosses(p_nodes: Array[NodeData], p_count: int) -> void:
	var fights_by_depth: Dictionary[int, Array] = {}
	var node_count_by_depth: Dictionary[int, int] = {}
	for node in p_nodes:
		node_count_by_depth[node.depth] = node_count_by_depth.get(node.depth, 0) + 1
		if node.node_type == NodeData.Node_Type.FIGHT and node.depth > 0:
			fights_by_depth.get_or_add(node.depth, []).append(node)
	var forked_depths: Array[int] = []
	var unforked_depths: Array[int] = []
	for depth: int in fights_by_depth:
		(forked_depths if node_count_by_depth[depth] > 1 else unforked_depths).append(depth)
	forked_depths.shuffle()
	unforked_depths.shuffle()
	for depth: int in (forked_depths + unforked_depths).slice(0, p_count):
		(fights_by_depth[depth].pick_random() as NodeData).node_type = NodeData.Node_Type.MINI_BOSS


static func _AddBranches(
		p_spine: Array[NodeData], p_frequency: AdventureLayout.Mechanic_Frequency) -> Array[NodeData]:
	var branch_count: int = SetNumberOfBranchingPaths(p_frequency)
	var all_branch_nodes: Array[NodeData]
	var used_start_indices: Array[int]

	for _i in branch_count:
		var branch_length: int = SetBranchLength(p_frequency)
		# need at least branch_length + 1 gap between start and end, and stay away from the final node
		var min_start: int = 1
		var max_start: int = p_spine.size() - branch_length - 2
		if max_start <= min_start:
			break

		var start_index: int = _PickUnusedIndex(min_start, max_start, used_start_indices)
		if start_index == -1:
			break
		used_start_indices.append(start_index)

		var end_index: int = start_index + branch_length + 1
		var new_nodes: Array[NodeData] = CreateParallelBranch(p_spine[start_index], p_spine[end_index], branch_length)
		all_branch_nodes.append_array(new_nodes)

	return all_branch_nodes


static func _PickUnusedIndex(p_min: int, p_max: int, p_used: Array[int]) -> int:
	var candidates: Array[int]
	for i in range(p_min, p_max + 1):
		if not p_used.has(i):
			candidates.append(i)
	if candidates.is_empty():
		return -1
	return candidates[randi_range(0, candidates.size() - 1)]


static func CreateParallelBranch(p_start: NodeData, p_end: NodeData, p_length: int) -> Array[NodeData]:
	var branch: Array[NodeData]
	for i in p_length:
		var node: NodeData = NodeData.new()
		node.node_type = NodeData.Node_Type.FIGHT
		node.depth = p_start.depth + 1 + i
		branch.append(node)
	for i in branch.size():
		if i == 0:
			p_start.next_node.append(branch[0])
			branch[0].previous_node.append(p_start)
		else:
			branch[i - 1].next_node.append(branch[i])
			branch[i].previous_node.append(branch[i - 1])
	p_end.previous_node.append(branch[-1])
	branch[-1].next_node.append(p_end)
	return branch


static func SetRestNumber(p_frequency: AdventureLayout.Mechanic_Frequency) -> int:
	match p_frequency:
		AdventureLayout.Mechanic_Frequency.LOW:
			return randi_range(0, 1)
		AdventureLayout.Mechanic_Frequency.MEDIUM:
			return randi_range(2, 3)
		AdventureLayout.Mechanic_Frequency.HIGH:
			return randi_range(3, 5)
		AdventureLayout.Mechanic_Frequency.NONE, _:
			return 0


static func SetNumberOfBranchingPaths(p_frequency: AdventureLayout.Mechanic_Frequency) -> int:
	match p_frequency:
		AdventureLayout.Mechanic_Frequency.LOW:
			return randi_range(2, 3)
		AdventureLayout.Mechanic_Frequency.MEDIUM:
			return randi_range(4, 6)
		AdventureLayout.Mechanic_Frequency.HIGH:
			return randi_range(7, 9)
		AdventureLayout.Mechanic_Frequency.NONE, _:
			return 0


static func SetBranchLength(p_frequency: AdventureLayout.Mechanic_Frequency) -> int:
	match p_frequency:
		AdventureLayout.Mechanic_Frequency.LOW:
			return randi_range(3, 5)
		AdventureLayout.Mechanic_Frequency.MEDIUM:
			return randi_range(2, 4)
		AdventureLayout.Mechanic_Frequency.HIGH:
			return randi_range(2, 3)
		AdventureLayout.Mechanic_Frequency.NONE, _:
			return 0


static func _PopulateNodeContexts(p_nodes: Array[NodeData], p_adventure: AdventureData) -> void:
	var boss_variant: Context_Battle = (
		null if p_adventure.boss_battle_variants.is_empty() else p_adventure.boss_battle_variants.pick_random())
	for node in p_nodes:
		match node.node_type:
			NodeData.Node_Type.FIGHT:
				if p_adventure.battle_variants.is_empty():
					continue
				node.scene_context = _BuildBattleContext(
					_WeightedRandomPick(p_adventure.battle_variants),
					_WithGearPool(p_adventure.combat_rewards, p_adventure), p_adventure.biome)
			NodeData.Node_Type.MINI_BOSS:
				if p_adventure.mini_boss_battle_variants.is_empty() or p_adventure.gear_pool.is_empty():
					continue
				var drop_slot: Types.Slot = _RollDropSlot(p_adventure.gear_pool)
				node.scene_context = _BuildBattleContext(
					_WeightedRandomPick(p_adventure.mini_boss_battle_variants),
					MiniBossLoot(p_adventure.mini_boss_rewards,p_adventure.gear_pool, drop_slot), p_adventure.biome)
			NodeData.Node_Type.BOSS:
				if boss_variant == null:
					continue
				var boss_loot: LootTable = (
					p_adventure.boss_rewards if p_adventure.boss_rewards != null else p_adventure.combat_rewards)
				node.scene_context = _BuildBattleContext(
					boss_variant, _WithGearPool(boss_loot, p_adventure), p_adventure.biome)
			NodeData.Node_Type.REST_STOP:
				var rest_ctx := ContextRestStop.new()
				rest_ctx.granted_buff = _PoolBuffType(p_adventure.buff_pool)
				node.scene_context = rest_ctx
			NodeData.Node_Type.HINT:
				var hint_ctx := ContextHint.new()
				if boss_variant != null:
					hint_ctx.hint_text = boss_variant._hint_text
				if p_adventure.hint_rewards != null:
					hint_ctx._loot_table = _WithGearPool(p_adventure.hint_rewards, p_adventure)
				node.scene_context = hint_ctx
			NodeData.Node_Type.GAMBLE:
				var gamble_ctx := ContextGamble.new()
				gamble_ctx.win_buff = _PoolBuffType(p_adventure.buff_pool)
				gamble_ctx.loss_debuff = _RandomDebuffType()
				node.scene_context = gamble_ctx
			NodeData.Node_Type.ESCALATE:
				var escalate_ctx := ContextEscalate.new()
				if p_adventure.escalate_rewards != null:
					escalate_ctx._loot_table = _WithGearPool(p_adventure.escalate_rewards, p_adventure)
				node.scene_context = escalate_ctx

static func _WithGearPool(p_loot_table: LootTable, p_adventure: AdventureData) -> LootTable:
	if(null == p_loot_table):
		return null
	var copy: LootTable = p_loot_table.duplicate(true)
	copy._gear_pool = p_adventure.gear_pool.duplicate()
	return copy

## A copy of p_loot_table whose gear comes only from p_slot, with at least one guaranteed gear drop.
static func MiniBossLoot(p_loot_table: LootTable, p_gear_pool: Array[EquipmentPreset], p_slot: Types.Slot) -> LootTable:
	var copy: LootTable = p_loot_table.duplicate(true) if p_loot_table != null else LootTable.new()
	copy._gear_pool = p_gear_pool.filter(
			func(p_preset: EquipmentPreset) -> bool: return p_preset._slot == p_slot)
	copy._primary_loot[LootManager.LootType.Equipment] = maxi(
			copy._primary_loot.get(LootManager.LootType.Equipment, 0), 1)
	return copy

static func _RollDropSlot(p_gear_pool: Array[EquipmentPreset]) -> Types.Slot:
	var slots: Array[Types.Slot] = []
	for preset in p_gear_pool:
		if not slots.has(preset._slot):
			slots.append(preset._slot)
	return slots.pick_random()

static func _RandomBuffType() -> Types.Buff_Type:
	var values: Array = Types.Buff_Type.values()
	values.erase(Types.Buff_Type.Invalid)
	return values.pick_random()


static func _PoolBuffType(p_pool: AdventureBuffPool) -> Types.Buff_Type:
	if p_pool == null or p_pool.buffs.is_empty():
		return _RandomBuffType()
	return p_pool.buffs.pick_random()


static func _RandomDebuffType() -> Types.Debuff_Type:
	var values: Array = Types.Debuff_Type.values()
	values.erase(Types.Debuff_Type.Invalid)
	return values.pick_random()

static func _PickStageScenePath(p_biome: BiomeData) -> String:
	if p_biome == null or p_biome.stage_scene_paths.is_empty():
		return ""
	return p_biome.stage_scene_paths.pick_random()

# The node gets its own copy, wave arrays included, so per-node changes never write back into the
# shared variant resource. Presets stay shared.
static func _BuildBattleContext(
		p_variant: Context_Battle, p_loot_table: LootTable, p_biome: BiomeData) -> Context_Battle:
	var context: Context_Battle = p_variant.duplicate_deep(Resource.DEEP_DUPLICATE_NONE)
	context._loot_table = p_loot_table
	if context._stage_scene_path.is_empty():
		context._stage_scene_path = _PickStageScenePath(p_biome)
	return context

static func _WeightedRandomPick(p_pool: Dictionary[Context_Battle, int]) -> Context_Battle:
	var total: int = 0
	for w in p_pool.values():
		total += w
	var roll: int = randi_range(0, total - 1)
	var cumulative: int = 0
	for key: Context_Battle in p_pool.keys():
		cumulative += p_pool[key]
		if roll < cumulative:
			return key
	return p_pool.keys()[-1]
