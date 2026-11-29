## Builds the tutorial's fixed graph, reusing the base generator's context rolling for
## anything a node leaves unauthored.
class_name TutorialAdventureGenerator extends AdventureGenerator


static func BuildAuthoredAdventure(p_adventure: TutorialAdventureData) -> Array[NodeData]:
	var nodes: Array[NodeData] = []
	for i in p_adventure.authored_nodes.size():
		var authored: TutorialAdventureNode = p_adventure.authored_nodes[i]
		var node: NodeData = NodeData.new()
		node.index = i
		node.node_type = authored.node_type
		node.depth = authored.depth
		nodes.append(node)
	for i in nodes.size():
		for next_index: int in p_adventure.authored_nodes[i].next_node_indices:
			nodes[i].next_node.append(nodes[next_index])
			nodes[next_index].previous_node.append(nodes[i])

	_PopulateNodeContexts(nodes, p_adventure)
	for node in nodes:
		_ApplyAuthoredContext(node, p_adventure.authored_nodes[node.index], p_adventure)
	return nodes


static func _ApplyAuthoredContext(
		p_node: NodeData, p_authored: TutorialAdventureNode, p_adventure: TutorialAdventureData) -> void:
	if p_authored.battle_variant != null:
		var loot: LootTable = p_authored.loot_table if p_authored.loot_table != null else p_adventure.combat_rewards
		p_node.scene_context = _BuildBattleContext(
				p_authored.battle_variant, _WithGearPool(loot, p_adventure), p_adventure.biome)
	if p_node.scene_context is ContextRestStop and p_authored.granted_buff != Types.Buff_Type.Invalid:
		(p_node.scene_context as ContextRestStop).granted_buff = p_authored.granted_buff
	if p_node.scene_context is ContextGamble:
		var gamble: ContextGamble = p_node.scene_context
		if p_authored.gamble_always_wins:
			gamble = TutorialGamble.From(gamble)
			p_node.scene_context = gamble
		if p_authored.granted_buff != Types.Buff_Type.Invalid:
			gamble.win_buff = p_authored.granted_buff
