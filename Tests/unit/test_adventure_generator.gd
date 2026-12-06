extends GutTest

var _layout: AdventureLayout
var _adventure: AdventureData

func before_each() -> void:
	_layout = AdventureLayout.new()
	_layout.MIN_DEPTH = 10
	_layout.MAX_DEPTH = 15
	_layout.branching_paths = AdventureLayout.Mechanic_Frequency.LOW
	_layout.rest_stops = AdventureLayout.Mechanic_Frequency.LOW
	_adventure = AdventureData.new()
	_adventure.layout = _layout

func test_last_node_is_boss() -> void:
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var has_boss: bool = false
	for node in nodes:
		if node.node_type == NodeData.Node_Type.BOSS:
			has_boss = true
			break
	assert_true(has_boss, "Generated adventure must contain a BOSS node.")

func test_spine_node_count_in_range() -> void:
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var spine_nodes: int = 0
	for node in nodes:
		if node.node_type != NodeData.Node_Type.BOSS:
			var depth_matches_spine: bool = node.previous_node.size() <= 1 and node.next_node.size() <= 2
			if depth_matches_spine:
				spine_nodes += 1
	# At minimum the spine should be at least MIN_DEPTH long
	assert_gte(nodes.size(), _layout.MIN_DEPTH + 1, "Total nodes must be at least MIN_DEPTH + boss.")

func test_all_nodes_have_unique_indices() -> void:
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var seen: Dictionary = {}
	for node in nodes:
		assert_false(seen.has(node.index), "Node index " + str(node.index) + " is duplicated.")
		seen[node.index] = true

func test_no_branching_when_none() -> void:
	_layout.branching_paths = AdventureLayout.Mechanic_Frequency.NONE
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for node in nodes:
		if node.node_type == NodeData.Node_Type.BOSS:
			continue
		assert_lte(node.next_node.size(), 1, "NONE branching should produce no branch splits.")


func _MakeVariant(p_enemies: Array[CharacterPreset]) -> Context_Battle:
	var variant := Context_Battle.new()
	variant._enemies_wave_1 = p_enemies
	return variant


func _FightContexts(p_nodes: Array[NodeData]) -> Array[Context_Battle]:
	var contexts: Array[Context_Battle]
	for node in p_nodes:
		if node.node_type == NodeData.Node_Type.FIGHT:
			contexts.append(node.scene_context as Context_Battle)
	return contexts


func test_fight_node_fields_exactly_one_variant_composition() -> void:
	var preset_a := CharacterPreset.new()
	var preset_b := CharacterPreset.new()
	var composition_a: Array[CharacterPreset] = [preset_a, preset_a, preset_a]
	var composition_b: Array[CharacterPreset] = [preset_b, preset_b]
	_adventure.battle_variants[_MakeVariant(composition_a)] = 1
	_adventure.battle_variants[_MakeVariant(composition_b)] = 1
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for context in _FightContexts(nodes):
		assert_true(context._enemies_wave_1 == composition_a or context._enemies_wave_1 == composition_b,
			"A FIGHT node's wave should be one variant's whole composition, never a per-slot mix.")


func test_fight_node_uses_adventure_loot_over_variant_loot() -> void:
	var variant := _MakeVariant([CharacterPreset.new()])
	variant._loot_table = LootTable.new()
	_adventure.battle_variants[variant] = 1
	var adventure_loot := _MarkedLootTable(7)
	_adventure.combat_rewards = adventure_loot
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for context in _FightContexts(nodes):
		assert_eq(context._loot_table._primary_loot, adventure_loot._primary_loot,
			"The adventure's loot table should override the variant's.")


func test_mutating_node_context_leaves_variant_untouched() -> void:
	var variant_loot := LootTable.new()
	var variant := _MakeVariant([CharacterPreset.new()])
	variant._loot_table = variant_loot
	_adventure.battle_variants[variant] = 1
	_adventure.combat_rewards = LootTable.new()
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var context: Context_Battle = _FightContexts(nodes)[0]
	assert_ne(context, variant, "A FIGHT node should hold a copy of the variant, not the variant itself.")
	context._enemies_wave_1.append(CharacterPreset.new())
	assert_eq(variant._enemies_wave_1.size(), 1, "Changing a node's wave should not change the variant's wave.")
	assert_eq(variant._loot_table, variant_loot, "Overriding a node's loot table should not change the variant's.")


func test_regenerating_with_same_seed_rolls_same_variants() -> void:
	for i in 4:
		_adventure.battle_variants[_MakeVariant([CharacterPreset.new()])] = 1
	seed(1234)
	var first_waves: Array = _FightContexts(AdventureGenerator.GenerateAdventure(_adventure)).map(
		func(context: Context_Battle) -> CharacterPreset: return context._enemies_wave_1[0])
	seed(1234)
	var second_waves: Array = _FightContexts(AdventureGenerator.GenerateAdventure(_adventure)).map(
		func(context: Context_Battle) -> CharacterPreset: return context._enemies_wave_1[0])
	assert_eq(second_waves, first_waves, "A regenerated adventure should roll the same variant on every node.")


func test_boss_node_fields_boss_variant_composition() -> void:
	var boss_preset := CharacterPreset.new()
	_adventure.boss_battle_variants.append(_MakeVariant([boss_preset]))
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for node in nodes:
		if node.node_type == NodeData.Node_Type.BOSS:
			assert_not_null(node.scene_context, "BOSS node should have a scene_context.")
			var ctx := node.scene_context as Context_Battle
			assert_eq(ctx._enemies_wave_1.size(), 1, "BOSS node should field the boss variant's composition.")
			assert_eq(ctx._enemies_wave_1[0], boss_preset, "BOSS enemy should come from boss_battle_variants.")


func test_boss_node_uses_boss_rewards_when_set() -> void:
	_adventure.boss_battle_variants.append(_MakeVariant([CharacterPreset.new()]))
	var boss_loot := _MarkedLootTable(3)
	_adventure.combat_rewards = _MarkedLootTable(1)
	_adventure.boss_rewards = boss_loot
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for node in nodes:
		if node.node_type == NodeData.Node_Type.BOSS:
			var ctx := node.scene_context as Context_Battle
			assert_eq(ctx._loot_table._primary_loot, boss_loot._primary_loot, "BOSS node should use boss_rewards when set.")


func test_boss_node_falls_back_to_combat_rewards_when_boss_rewards_null() -> void:
	_adventure.boss_battle_variants.append(_MakeVariant([CharacterPreset.new()]))
	var fallback_loot := _MarkedLootTable(5)
	_adventure.combat_rewards = fallback_loot
	_adventure.boss_rewards = null
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for node in nodes:
		if node.node_type == NodeData.Node_Type.BOSS:
			var ctx := node.scene_context as Context_Battle
			assert_eq(ctx._loot_table._primary_loot, fallback_loot._primary_loot,
				"BOSS node should fall back to combat_rewards when boss_rewards is null.")


func test_no_crash_with_empty_adventure_pools() -> void:
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	assert_gt(nodes.size(), 0, "Should still generate nodes with empty variant pools.")
	for node in nodes:
		if node.node_type == NodeData.Node_Type.FIGHT or node.node_type == NodeData.Node_Type.BOSS:
			assert_null(node.scene_context, "FIGHT/BOSS nodes should have null scene_context when variant pools are empty.")


# --- New interactive node types ---

func test_hint_nodes_are_generated_with_context() -> void:
	_layout.hint_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	_adventure.hint_rewards = LootTable.new()
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var found: bool = false
	for node in nodes:
		if node.node_type == NodeData.Node_Type.HINT:
			found = true
			var ctx := node.scene_context as ContextHint
			assert_true(ctx is ContextHint, "HINT node should have a ContextHint.")
			assert_not_null(ctx._loot_table, "HINT node should have a loot table when the adventure has hint_rewards configured.")
	assert_true(found, "HIGH hint_nodes frequency should generate at least one HINT node.")

func test_hint_nodes_carry_the_boss_hint_text() -> void:
	_layout.hint_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	var boss_variant: Context_Battle = _MakeVariant([CharacterPreset.new()])
	boss_variant._hint_text = "Boss hint"
	_adventure.boss_battle_variants.append(boss_variant)
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var hint_nodes: Array[NodeData] = nodes.filter(
			func(node: NodeData) -> bool: return node.node_type == NodeData.Node_Type.HINT)
	assert_false(hint_nodes.is_empty(), "HIGH hint_nodes frequency should generate at least one HINT node.")
	for node in hint_nodes:
		assert_eq((node.scene_context as ContextHint).hint_text, "Boss hint")

func test_gamble_nodes_are_generated_with_context() -> void:
	_layout.gamble_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var found: bool = false
	for node in nodes:
		if node.node_type == NodeData.Node_Type.GAMBLE:
			found = true
			var ctx := node.scene_context as ContextGamble
			assert_true(ctx is ContextGamble, "GAMBLE node should have a ContextGamble.")
			assert_ne(ctx.win_buff, Types.Buff_Type.Invalid, "Gamble win_buff should not be Invalid.")
			assert_ne(ctx.loss_debuff, Types.Debuff_Type.Invalid, "Gamble loss_debuff should not be Invalid.")
	assert_true(found, "HIGH gamble_nodes frequency should generate at least one GAMBLE node.")

func test_escalate_nodes_are_generated_with_context() -> void:
	_layout.escalate_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	_adventure.escalate_rewards = LootTable.new()
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var found: bool = false
	for node in nodes:
		if node.node_type == NodeData.Node_Type.ESCALATE:
			found = true
			var ctx := node.scene_context as ContextEscalate
			assert_true(ctx is ContextEscalate, "ESCALATE node should have a ContextEscalate.")
			assert_not_null(ctx._loot_table, "ESCALATE node should have a loot table when the adventure has escalate_rewards configured.")
	assert_true(found, "HIGH escalate_nodes frequency should generate at least one ESCALATE node.")

func test_rest_stop_nodes_have_granted_buff() -> void:
	_layout.rest_stops = AdventureLayout.Mechanic_Frequency.HIGH
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var found: bool = false
	for node in nodes:
		if node.node_type == NodeData.Node_Type.REST_STOP:
			found = true
			var ctx := node.scene_context as ContextRestStop
			assert_true(ctx is ContextRestStop, "REST_STOP node should have a ContextRestStop.")
			assert_ne(ctx.granted_buff, Types.Buff_Type.Invalid, "Rest Stop granted_buff should not be Invalid.")
	assert_true(found, "HIGH rest_stops frequency should generate at least one REST_STOP node.")

func test_fight_nodes_draw_stage_from_adventure_biome() -> void:
	var stage: String = "res://biome_stage.tscn"
	_adventure.biome = BiomeData.new()
	_adventure.biome.stage_scene_paths.append(stage)
	_adventure.battle_variants[_MakeVariant([CharacterPreset.new()])] = 1
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for context in _FightContexts(nodes):
		assert_eq(context._stage_scene_path, stage, "FIGHT nodes should use a stage from the adventure's biome.")

func test_variant_stage_wins_over_biome_stage() -> void:
	var variant_stage: String = "res://variant_stage.tscn"
	_adventure.biome = BiomeData.new()
	_adventure.biome.stage_scene_paths.append("res://biome_stage.tscn")
	var variant := _MakeVariant([CharacterPreset.new()])
	variant._stage_scene_path = variant_stage
	_adventure.battle_variants[variant] = 1
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for context in _FightContexts(nodes):
		assert_eq(context._stage_scene_path, variant_stage, "A variant's own stage should be kept over the biome's.")

func test_fight_nodes_have_no_stage_without_biome() -> void:
	_adventure.battle_variants[_MakeVariant([CharacterPreset.new()])] = 1
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	for context in _FightContexts(nodes):
		assert_eq(context._stage_scene_path, "", "FIGHT nodes should fall back to no stage when the adventure has no biome.")

func _PoolBuffs(p_nodes: Array[NodeData], p_node_type: NodeData.Node_Type) -> Array[Types.Buff_Type]:
	var buffs: Array[Types.Buff_Type]
	for node in p_nodes:
		if node.node_type != p_node_type:
			continue
		if node.scene_context is ContextRestStop:
			buffs.append((node.scene_context as ContextRestStop).granted_buff)
		else:
			buffs.append((node.scene_context as ContextGamble).win_buff)
	return buffs

func _AssertBuffsDrawnFromPool(p_node_type: NodeData.Node_Type) -> void:
	var pool := AdventureBuffPool.new()
	pool.buffs = [Types.Buff_Type.Fortify, Types.Buff_Type.Haste]
	_adventure.buff_pool = pool
	for _run in 10:
		var buffs: Array[Types.Buff_Type] = _PoolBuffs(AdventureGenerator.GenerateAdventure(_adventure), p_node_type)
		assert_false(buffs.is_empty(), "HIGH frequency should generate at least one node of type %s." % p_node_type)
		for buff in buffs:
			assert_true(pool.buffs.has(buff), "Buff %s is outside the adventure's buff pool." % buff)

func test_rest_stop_buffs_drawn_from_adventure_pool() -> void:
	_layout.rest_stops = AdventureLayout.Mechanic_Frequency.HIGH
	_AssertBuffsDrawnFromPool(NodeData.Node_Type.REST_STOP)

func test_empty_buff_pool_falls_back_to_any_buff() -> void:
	_layout.rest_stops = AdventureLayout.Mechanic_Frequency.HIGH
	_adventure.buff_pool = AdventureBuffPool.new()
	var buffs: Array[Types.Buff_Type] = _PoolBuffs(
			AdventureGenerator.GenerateAdventure(_adventure), NodeData.Node_Type.REST_STOP)
	assert_false(buffs.is_empty(), "HIGH rest_stops frequency should generate at least one REST_STOP node.")
	for buff in buffs:
		assert_ne(buff, Types.Buff_Type.Invalid, "Fallback buff should not be Invalid.")


# --- Gear pools ---

func _MarkedLootTable(p_silver: int) -> LootTable:
	var table := LootTable.new()
	table._primary_loot[LootManager.LootType.Silver] = p_silver
	return table

func _NodeLootTables(p_nodes: Array[NodeData]) -> Array[LootTable]:
	var tables: Array[LootTable] = []
	for node in p_nodes:
		if node.scene_context is Context_Battle:
			tables.append((node.scene_context as Context_Battle)._loot_table)
		elif node.scene_context is ContextHint:
			tables.append((node.scene_context as ContextHint)._loot_table)
		elif node.scene_context is ContextEscalate:
			tables.append((node.scene_context as ContextEscalate)._loot_table)
	return tables

func test_every_loot_node_carries_the_adventure_gear_pool_on_a_copy() -> void:
	_layout.hint_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	_layout.escalate_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	_adventure.battle_variants[_MakeVariant([CharacterPreset.new()])] = 1
	_adventure.boss_battle_variants.append(_MakeVariant([CharacterPreset.new()]))
	_adventure.combat_rewards = LootTable.new()
	_adventure.boss_rewards = LootTable.new()
	_adventure.hint_rewards = LootTable.new()
	_adventure.escalate_rewards = LootTable.new()
	var pool: Array[EquipmentPreset] = [
		EquipmentPresetRegistry.Get("Briar_Staff"), EquipmentPresetRegistry.Get("Seed_Lantern")]
	_adventure.gear_pool = pool

	var tables: Array[LootTable] = _NodeLootTables(AdventureGenerator.GenerateAdventure(_adventure))

	assert_gt(tables.size(), 3, "Fight, boss, hint and escalate nodes should all be generated")
	for table in tables:
		assert_eq(table._gear_pool, pool, "Every loot node should carry the adventure's gear pool")
	for shared in [_adventure.combat_rewards, _adventure.boss_rewards,
			_adventure.hint_rewards, _adventure.escalate_rewards]:
		assert_true((shared as LootTable)._gear_pool.is_empty(), "The shared loot table must stay unchanged")


func _GearPreset(p_slot: Types.Slot) -> EquipmentPreset:
	var preset := EquipmentPreset.new()
	preset._slot = p_slot
	return preset

func _SetUpMiniBosses() -> void:
	_layout.mini_boss_nodes = AdventureLayout.Mechanic_Frequency.HIGH
	_adventure.mini_boss_battle_variants = {_MakeVariant([CharacterPreset.new()]): 1}
	_adventure.gear_pool = [_GearPreset(Types.Slot.Weapon), _GearPreset(Types.Slot.Boots)]

func _MiniBossNodes(p_nodes: Array[NodeData]) -> Array[NodeData]:
	return p_nodes.filter(func(p_node: NodeData) -> bool: return p_node.node_type == NodeData.Node_Type.MINI_BOSS)

func test_mini_boss_nodes_are_placed_with_variants_and_gear() -> void:
	_SetUpMiniBosses()
	var mini_bosses: Array[NodeData] = _MiniBossNodes(AdventureGenerator.GenerateAdventure(_adventure))
	assert_gt(mini_bosses.size(), 0, "HIGH frequency should place mini-boss nodes.")
	for node in mini_bosses:
		assert_true(node.scene_context is Context_Battle, "A mini-boss node needs a battle context.")

func test_no_mini_boss_nodes_without_variants() -> void:
	_SetUpMiniBosses()
	_adventure.mini_boss_battle_variants = {}
	assert_eq(_MiniBossNodes(AdventureGenerator.GenerateAdventure(_adventure)).size(), 0)

func test_no_mini_boss_nodes_without_gear_pool() -> void:
	_SetUpMiniBosses()
	_adventure.gear_pool = []
	assert_eq(_MiniBossNodes(AdventureGenerator.GenerateAdventure(_adventure)).size(), 0)

func test_mini_boss_loot_holds_only_its_drop_slot_and_guarantees_gear() -> void:
	_SetUpMiniBosses()
	for node in _MiniBossNodes(AdventureGenerator.GenerateAdventure(_adventure)):
		var loot: LootTable = (node.scene_context as Context_Battle)._loot_table
		assert_eq(loot._gear_pool.size(), 1, "Only the drop slot's gear stays in the pool.")
		assert_true(loot._gear_pool[0]._slot in [Types.Slot.Weapon, Types.Slot.Boots], "The slot comes from the gear pool.")
		assert_gte(loot._primary_loot.get(LootManager.LootType.Equipment, 0), 1, "Gear is a guaranteed drop.")

func test_mini_boss_nodes_use_mini_boss_rewards_not_combat_rewards() -> void:
	_SetUpMiniBosses()
	_adventure.combat_rewards = LootTable.new()
	_adventure.combat_rewards._secondary_loot[LootManager.LootType.Silver] = 1
	_adventure.mini_boss_rewards = LootTable.new()
	_adventure.mini_boss_rewards._secondary_loot[LootManager.LootType.Equipment] = 3
	for node in _MiniBossNodes(AdventureGenerator.GenerateAdventure(_adventure)):
		var loot: LootTable = (node.scene_context as Context_Battle)._loot_table
		assert_eq(loot._secondary_loot, _adventure.mini_boss_rewards._secondary_loot)

func test_mini_boss_loot_keeps_a_larger_authored_gear_guarantee() -> void:
	var authored := LootTable.new()
	authored._primary_loot[LootManager.LootType.Equipment] = 2
	var loot: LootTable = AdventureGenerator.MiniBossLoot(authored, [_GearPreset(Types.Slot.Weapon)], Types.Slot.Weapon)
	assert_eq(loot._primary_loot[LootManager.LootType.Equipment], 2)
	assert_eq(authored._gear_pool.size(), 0, "The authored table is left untouched.")

func test_mini_boss_loot_without_a_table_still_guarantees_gear() -> void:
	var loot: LootTable = AdventureGenerator.MiniBossLoot(null, [_GearPreset(Types.Slot.Weapon)], Types.Slot.Weapon)
	assert_eq(loot._primary_loot[LootManager.LootType.Equipment], 1)

func test_mini_boss_drop_lands_in_its_slot() -> void:
	var pool: Array[EquipmentPreset] = [
		load("res://Data/Item_Presets/Briar_Staff.tres"),
		load("res://Data/Item_Presets/Seed_Lantern.tres"),
		load("res://Data/Item_Presets/Scaled_Greaves.tres")]
	var loot: LootTable = AdventureGenerator.MiniBossLoot(null, pool, Types.Slot.OffHand)
	loot._budget = LootManager.CalculateBudget(5)
	LootManager.DistributeRewards(loot, 5)
	assert_gt(loot._drop_result._equipment.size(), 0)
	for item in loot._drop_result._equipment:
		assert_eq(item._slot, Types.Slot.OffHand)

func test_mini_bosses_fall_back_to_unforked_depths_without_branches() -> void:
	_SetUpMiniBosses()
	_layout.branching_paths = AdventureLayout.Mechanic_Frequency.NONE
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	assert_gt(_MiniBossNodes(nodes).size(), 0)

func _Entry(p_type: NodeData.Node_Type, p_rules: Array[NodePlacementRule] = []) -> NodePlacementEntry:
	var entry: NodePlacementEntry = NodePlacementEntry.new()
	entry.node_type = p_type
	entry.rules = p_rules
	return entry

func _Line(p_length: int) -> NodePlacementMap:
	return NodePlacementMap.new(AdventureGenerator._BuildSpine(p_length))

## A line of p_length Fight nodes, with a one-node fork at depth 3.
func _ForkedLine(p_length: int) -> NodePlacementMap:
	var spine: Array[NodeData] = AdventureGenerator._BuildSpine(p_length)
	return NodePlacementMap.new(spine + AdventureGenerator.CreateParallelBranch(spine[2], spine[4], 1))

func test_placement_takes_only_fight_nodes_so_earlier_types_keep_their_spots() -> void:
	var map: NodePlacementMap = _Line(2)
	AdventureGenerator.PlaceOne(_Entry(NodeData.Node_Type.REST_STOP), map)
	AdventureGenerator.PlaceOne(_Entry(NodeData.Node_Type.HINT), map)
	assert_null(AdventureGenerator.PlaceOne(_Entry(NodeData.Node_Type.GAMBLE), map), "No Fight node is left")
	assert_eq(map.NodesOfType(NodeData.Node_Type.REST_STOP).size(), 1, "A later type never overwrites")

func test_generated_boss_is_the_single_end_node() -> void:
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure)
	var bosses: Array[NodeData] = nodes.filter(
			func(p_node: NodeData) -> bool: return p_node.node_type == NodeData.Node_Type.BOSS)
	assert_eq(bosses.size(), 1)
	assert_true(bosses[0].next_node.is_empty(), "The boss ends the run")

func test_end_node_rule_allows_only_the_end_node() -> void:
	var map: NodePlacementMap = _ForkedLine(8)
	var placed: NodeData = AdventureGenerator.PlaceOne(_Entry(NodeData.Node_Type.BOSS, [EndNodeRule.new()]), map)
	assert_eq(placed.depth, 7)

func test_depth_band_rule_keeps_placements_inside_the_band() -> void:
	var band: DepthBandRule = DepthBandRule.new()
	band.minimum_fraction = 0.5
	band.maximum_fraction = 0.55
	var map: NodePlacementMap = _ForkedLine(11)
	assert_eq(AdventureGenerator.PlaceOne(_Entry(NodeData.Node_Type.HINT, [band]), map).depth, 5)

func test_path_preference_picks_the_fork_and_falls_back_to_the_line() -> void:
	var fork: PathRule = PathRule.new()
	fork.path = PathRule.Path.FORK
	fork.is_preference = true
	var map: NodePlacementMap = _ForkedLine(8)
	var entry: NodePlacementEntry = _Entry(NodeData.Node_Type.MINI_BOSS, [ForkChoiceRule.new(), fork])
	assert_eq(AdventureGenerator.PlaceOne(entry, map).depth, 3, "Depth 3 is the only forked depth")
	assert_ne(AdventureGenerator.PlaceOne(entry, map).depth, 3,
			"The fork's other branch must stay free, so it falls back to the line")

func test_fork_choice_rule_leaves_one_branch_free_of_the_type() -> void:
	var map: NodePlacementMap = _ForkedLine(8)
	var spine_branch: NodeData = map.nodes[3]
	var side_branch: NodeData = map.nodes[8]
	map.placing_type = NodeData.Node_Type.REST_STOP
	var rule: ForkChoiceRule = ForkChoiceRule.new()
	assert_eq(rule.Score(spine_branch, map), 1.0)
	side_branch.node_type = NodeData.Node_Type.REST_STOP
	assert_eq(rule.Score(spine_branch, map), 0.0, "Both branches holding it would leave no choice")

func test_distance_rule_counts_nodes_between_along_a_route() -> void:
	var map: NodePlacementMap = _ForkedLine(8)
	map.nodes[8].node_type = NodeData.Node_Type.REST_STOP
	var distance: DistanceRule = DistanceRule.new()
	distance.other_type = NodeData.Node_Type.REST_STOP
	distance.minimum_nodes_between = 1
	assert_eq(distance.Score(map.nodes[3], map), 1.0, "A parallel branch shares no route")
	assert_eq(distance.Score(map.nodes[4], map), 0.0, "Directly after it, with no node between")
	assert_eq(distance.Score(map.nodes[5], map), 1.0, "One node between")

func test_proximity_weight_rule_scores_nodes_behind_the_other_type() -> void:
	var map: NodePlacementMap = _ForkedLine(8)
	map.nodes[5].node_type = NodeData.Node_Type.MINI_BOSS
	var proximity: ProximityWeightRule = ProximityWeightRule.new()
	proximity.other_type = NodeData.Node_Type.MINI_BOSS
	proximity.within_steps = 1
	proximity.weight = 5.0
	proximity.behind_only = true
	assert_eq(proximity.Score(map.nodes[6], map), 5.0, "One step behind the mini-boss")
	assert_eq(proximity.Score(map.nodes[4], map), 1.0, "Ahead of it is unweighted")

func test_unique_claims_are_placed_carrying_their_variant() -> void:
	var variant: ContextUnique = ContextUnique.new()
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(_adventure, [variant] as Array[ContextUnique])
	var placed: Array[NodeData] = nodes.filter(
			func(p_node: NodeData) -> bool: return p_node.node_type == NodeData.Node_Type.UNIQUE)
	assert_eq(placed.size(), 1)
	assert_eq(placed[0].scene_context, variant)
