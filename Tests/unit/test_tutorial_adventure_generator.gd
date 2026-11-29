extends GutTest

var _adventure: TutorialAdventureData


func _AuthoredNode(p_type: NodeData.Node_Type, p_depth: int, p_next: Array[int]) -> TutorialAdventureNode:
	var authored := TutorialAdventureNode.new()
	authored.node_type = p_type
	authored.depth = p_depth
	authored.next_node_indices = p_next
	return authored


func _MarkedLootTable(p_silver: int) -> LootTable:
	var table := LootTable.new()
	table._primary_loot[LootManager.LootType.Silver] = p_silver
	return table


## Fight -> Rest Stop | Gamble -> Fight
func before_each() -> void:
	_adventure = TutorialAdventureData.new()
	_adventure.authored_nodes = [
		_AuthoredNode(NodeData.Node_Type.FIGHT, 0, [1, 2]),
		_AuthoredNode(NodeData.Node_Type.REST_STOP, 1, [3]),
		_AuthoredNode(NodeData.Node_Type.GAMBLE, 1, [3]),
		_AuthoredNode(NodeData.Node_Type.FIGHT, 2, []),
	]


func test_build_nodes_builds_the_authored_graph() -> void:
	var nodes: Array[NodeData] = _adventure.BuildNodes()
	assert_eq(nodes.size(), 4)
	for i in nodes.size():
		assert_eq(nodes[i].index, i)
		assert_eq(nodes[i].node_type, _adventure.authored_nodes[i].node_type)
		assert_eq(nodes[i].depth, _adventure.authored_nodes[i].depth)
	assert_eq(nodes[0].next_node, [nodes[1], nodes[2]] as Array[NodeData])
	assert_eq(nodes[3].previous_node, [nodes[1], nodes[2]] as Array[NodeData])
	assert_true(nodes[3].next_node.is_empty(), "The authored graph should end where its author ends it.")


func test_authored_fight_uses_its_variant_and_the_adventure_loot() -> void:
	var variant := Context_Battle.new()
	variant._enemies_wave_1 = [CharacterPreset.new()]
	_adventure.authored_nodes[0].battle_variant = variant
	_adventure.combat_rewards = _MarkedLootTable(3)
	var authored_loot := _MarkedLootTable(9)
	_adventure.authored_nodes[3].battle_variant = variant
	_adventure.authored_nodes[3].loot_table = authored_loot
	var nodes: Array[NodeData] = _adventure.BuildNodes()
	var first: Context_Battle = nodes[0].scene_context
	var last: Context_Battle = nodes[3].scene_context
	assert_eq(first._enemies_wave_1, variant._enemies_wave_1)
	assert_ne(first, variant, "An authored fight should hold a copy of its variant.")
	assert_eq(first._loot_table._primary_loot, _adventure.combat_rewards._primary_loot)
	assert_eq(last._loot_table._primary_loot, authored_loot._primary_loot,
		"An authored loot table should win over the adventure's combat rewards.")


func test_authored_buff_and_rigged_gamble() -> void:
	for index in [1, 2]:
		_adventure.authored_nodes[index].granted_buff = Types.Buff_Type.Fortify
	_adventure.authored_nodes[2].gamble_always_wins = true
	var nodes: Array[NodeData] = _adventure.BuildNodes()
	assert_eq((nodes[1].scene_context as ContextRestStop).granted_buff, Types.Buff_Type.Fortify)
	var gamble: ContextGamble = nodes[2].scene_context
	assert_eq(gamble.win_buff, Types.Buff_Type.Fortify)
	assert_true(gamble is TutorialGamble)
	for i in 20:
		assert_true(gamble.RollWin(), "A rigged Gamble should always win.")


func test_an_unrigged_gamble_stays_a_normal_gamble() -> void:
	assert_false(_adventure.BuildNodes()[2].scene_context is TutorialGamble)
