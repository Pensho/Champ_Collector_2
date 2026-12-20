extends GutTest

const PLACEHOLDER: ModifierZoneDefinition = preload("res://Data/Adventure_Data/Modifier_Zones/Placeholder_Modifier_Zone.tres")

func _Nodes(p_seed: int) -> Array[NodeData]:
	var layout: AdventureLayout = AdventureLayout.new()
	layout.branching_paths = AdventureLayout.Mechanic_Frequency.HIGH
	var adventure: AdventureData = AdventureData.new()
	adventure.layout = layout
	seed(p_seed)
	var nodes: Array[NodeData] = AdventureGenerator.GenerateAdventure(adventure)
	randomize()
	return nodes

func test_the_same_seed_picks_the_same_area() -> void:
	var nodes: Array[NodeData] = _Nodes(3)
	assert_eq(ModifierZonePicker.Pick(nodes, PLACEHOLDER, 11), ModifierZonePicker.Pick(nodes, PLACEHOLDER, 11))

func test_an_area_grows_within_reach_and_skips_the_first_node_the_boss_and_taken_nodes() -> void:
	var nodes: Array[NodeData] = _Nodes(5)
	var centres: Dictionary[int, Vector2] = ModifierZonePicker.Centres(nodes)
	var excluded: Array[int] = [nodes[1].index]
	for node: NodeData in nodes:
		if 0 == node.depth or NodeData.Node_Type.BOSS == node.node_type:
			excluded.append(node.index)
	for seed_value: int in 20:
		var picked: Array[int] = ModifierZonePicker.Pick(nodes, PLACEHOLDER, seed_value, [nodes[1].index])
		assert_between(picked.size(), 1, PLACEHOLDER.maximum_nodes)
		for position: int in picked.size():
			assert_false(excluded.has(picked[position]), "Node %d may not be picked" % picked[position])
			if 0 == position:
				continue
			var nearest: float = INF
			for earlier: int in picked.slice(0, position):
				nearest = minf(nearest, centres[picked[position]].distance_to(centres[earlier]))
			assert_lte(nearest, PLACEHOLDER.reach, "Each node joins within reach of the zone so far")
