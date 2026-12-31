extends GutTest

var _state: AdventureState

func before_each() -> void:
	_state = AdventureState.new()

func test_serialize_roundtrip() -> void:
	_state.current_node_index = 7
	_state.is_active = true
	_state.difficulty = 2
	_state.level_increase = 1
	var data: Dictionary = _state.Serialize()
	var restored: AdventureState = AdventureState.new()
	restored.Deserialize(data)
	# is_active is intentionally not asserted: Deserialize forces it false when
	# no adventure path is resolvable (correct behaviour for a test state).
	assert_eq(restored.current_node_index, 7, "current_node_index must survive serialization.")
	assert_eq(restored.difficulty, 2, "difficulty must survive serialization.")
	assert_eq(restored.level_increase, 1, "Escalate levels must survive serialization.")

func test_serialize_roundtrip_through_json_preserves_completion_and_active_state() -> void:
	_state.adventure = load("res://Data/Adventure_Data/Adventures/adventure_reclaimed_city_jungle.tres")
	_state.difficulty = 1
	_state._generation_seed = 42
	seed(_state._generation_seed)
	_state.nodes = AdventureGenerator.GenerateAdventure(_state.adventure)
	_state.is_active = true
	_state.current_node_index = _state.nodes[0].index
	_state.nodes[0].is_complete = true

	var data: Dictionary = _state.Serialize()
	# Round-trip through JSON, exactly as SaveManager does, so dictionary keys
	# turn into strings the way they do on a real save/load.
	var json_data: Dictionary = JSON.parse_string(JSON.stringify(data))

	var restored: AdventureState = AdventureState.new()
	restored.Deserialize(json_data)

	assert_true(restored.is_active, "is_active must survive a save/load cycle with real resources.")
	assert_eq(restored.adventure, _state.adventure, "The adventure must survive a save/load cycle.")
	assert_eq(restored.nodes.size(), _state.nodes.size(),
		"The graph must regenerate from the adventure and seed to the same size.")
	assert_true(restored.nodes[0].is_complete,
		"Completed nodes must stay completed after a JSON save/load cycle, " +
		"otherwise the adventure graph looks like a fresh start.")


# --- Node completion (guards the victory-marks-node-complete bug fix) ---

func test_victory_marks_only_current_node_complete() -> void:
	_state.current_node_index = 2
	var node_1 := NodeData.new(); node_1.index = 1
	var node_2 := NodeData.new(); node_2.index = 2
	var node_3 := NodeData.new(); node_3.index = 3
	var typed_nodes: Array[NodeData] = []
	typed_nodes.assign([node_1, node_2, node_3])
	_state.nodes = typed_nodes

	_state.MarkCurrentNodeComplete()

	assert_false(node_1.is_complete, "Non-current node must not be marked complete")
	assert_true(node_2.is_complete, "Node matching current_node_index must be marked complete")
	assert_false(node_3.is_complete, "Non-current node must not be marked complete")


func _Link(p_from: NodeData, p_to: NodeData) -> void:
	p_from.next_node.append(p_to)
	p_to.previous_node.append(p_from)

# fork -> left_1 -> left_2 -> merge, fork -> right -> merge
func _BuildFork() -> Dictionary:
	var graph: Dictionary = {}
	for key: String in ["fork", "left_1", "left_2", "right", "merge"]:
		graph[key] = NodeData.new()
	_Link(graph["fork"], graph["left_1"])
	_Link(graph["left_1"], graph["left_2"])
	_Link(graph["left_2"], graph["merge"])
	_Link(graph["fork"], graph["right"])
	_Link(graph["right"], graph["merge"])
	return graph

func test_both_sides_of_fork_eligible_before_choice() -> void:
	var graph: Dictionary = _BuildFork()
	graph["fork"].is_complete = true
	assert_true(graph["left_1"].IsEligible(), "Each side of a fork is open until one is completed.")
	assert_true(graph["right"].IsEligible(), "Each side of a fork is open until one is completed.")
	assert_false(graph["merge"].IsEligible(), "The merge waits for a completed branch.")

func test_completing_one_side_of_fork_locks_the_other() -> void:
	var graph: Dictionary = _BuildFork()
	graph["fork"].is_complete = true
	graph["left_1"].is_complete = true
	assert_false(graph["right"].IsEligible(), "Completing one side of a fork must lock the other side.")
	assert_true(graph["left_2"].IsEligible(), "The chosen branch continues.")

func test_merge_eligible_after_chosen_branch_completes() -> void:
	var graph: Dictionary = _BuildFork()
	graph["fork"].is_complete = true
	graph["right"].is_complete = true
	assert_false(graph["left_1"].IsEligible(), "The abandoned branch stays locked.")
	assert_true(graph["merge"].IsEligible(), "Completing the chosen branch opens the merge node.")

func test_root_node_is_eligible() -> void:
	assert_true(NodeData.new().IsEligible(), "A node with no previous node is the adventure's start.")


func test_nodes_start_incomplete() -> void:
	var node := NodeData.new()
	node.index = 1
	assert_false(node.is_complete, "Nodes must start as incomplete so a loss does not count as a win")


# --- Opponent levels ---

func _StateWithBossAt(p_boss_depth: int, p_adventure: AdventureData) -> AdventureState:
	var boss := NodeData.new()
	boss.depth = p_boss_depth
	_state.nodes = [boss]
	_state.adventure = p_adventure
	return _state

func test_opponents_climb_from_the_difficultys_first_level_to_the_boss() -> void:
	_StateWithBossAt(10, AdventureData.new())
	# Each row: [difficulty, first node, halfway, just before the boss, boss]
	for case: Array in [[1, 1, 3, 4, 5], [2, 4, 6, 7, 8], [5, 13, 15, 16, 17]]:
		_state.difficulty = case[0]
		assert_eq([0, 5, 9, 10].map(_state.OpponentLevelAt), case.slice(1), "Difficulty %d" % case[0])

func test_escalate_levels_come_on_top() -> void:
	_StateWithBossAt(10, AdventureData.new()).level_increase = 2
	assert_eq(_state.OpponentLevelAt(10), 7)

func test_the_tutorial_climbs_a_single_level() -> void:
	_StateWithBossAt(6, TutorialAdventureData.new())
	assert_eq([0, 2, 3, 6].map(_state.OpponentLevelAt), [1, 1, 2, 2])

func test_a_run_saved_with_a_level_loads_as_the_named_difficulty() -> void:
	_state.Deserialize({"difficulty": 8})
	assert_eq(_state.difficulty, 3)

func test_boss_depth_is_deepest_node() -> void:
	for depth: int in [0, 5, 3]:
		var node := NodeData.new()
		node.depth = depth
		_state.nodes.append(node)
	assert_eq(_state.BossDepth(), 5, "Boss depth is the deepest node's depth.")


# --- Adventure-spanning effects ---

func test_add_adventure_buff_keeps_longer_duration() -> void:
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, 5)
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, 1)
	assert_eq(_state.active_buffs[Types.Buff_Type.Fortify], 5,
		"Re-applying a shorter buff must not replace a longer remaining duration.")

func test_add_adventure_buff_upgrades_to_longer_duration() -> void:
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, 1)
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, 5)
	assert_eq(_state.active_buffs[Types.Buff_Type.Fortify], 5,
		"Re-applying a longer buff must upgrade the stored duration.")

func test_add_adventure_permanent_effect_wins_over_finite() -> void:
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, 3)
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, GameBalance.ADVENTURE_PERMANENT_EFFECT)
	assert_eq(_state.active_buffs[Types.Buff_Type.Fortify], GameBalance.ADVENTURE_PERMANENT_EFFECT,
		"A permanent-sentinel buff must win over a finite duration regardless of order.")

	_state.active_buffs.clear()
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, GameBalance.ADVENTURE_PERMANENT_EFFECT)
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, 3)
	assert_eq(_state.active_buffs[Types.Buff_Type.Fortify], GameBalance.ADVENTURE_PERMANENT_EFFECT,
		"A finite duration must not override an existing permanent-sentinel buff.")

func test_decrement_adventure_effects() -> void:
	_state.AddAdventureBuff(Types.Buff_Type.Empower, 2)
	_state.AddAdventureDebuff(Types.Debuff_Type.Burning, 2)

	_state.DecrementAdventureEffects()
	assert_eq(_state.active_buffs[Types.Buff_Type.Empower], 1, "Buff should decrement by 1.")
	assert_eq(_state.active_debuffs[Types.Debuff_Type.Burning], 1, "Debuff should decrement by 1.")

	_state.DecrementAdventureEffects()
	assert_false(_state.active_buffs.has(Types.Buff_Type.Empower), "Buff should be erased once it reaches 0.")
	assert_false(_state.active_debuffs.has(Types.Debuff_Type.Burning), "Debuff should be erased once it reaches 0.")

func test_permanent_adventure_buff_never_decrements() -> void:
	_state.AddAdventureBuff(Types.Buff_Type.Fortify, GameBalance.ADVENTURE_PERMANENT_EFFECT)
	for i in 5:
		_state.DecrementAdventureEffects()
	assert_eq(_state.active_buffs[Types.Buff_Type.Fortify], GameBalance.ADVENTURE_PERMANENT_EFFECT,
		"A permanent-sentinel buff must never decrement.")

func test_adventure_effects_serialize_roundtrip() -> void:
	_state.AddAdventureBuff(Types.Buff_Type.Empower, 3)
	_state.AddAdventureDebuff(Types.Debuff_Type.Burning, 2)
	var data: Dictionary = _state.Serialize()
	var restored: AdventureState = AdventureState.new()
	restored.Deserialize(data)
	assert_eq(restored.active_buffs[Types.Buff_Type.Empower], 3, "active_buffs must survive serialization.")
	assert_eq(restored.active_debuffs[Types.Debuff_Type.Burning], 2, "active_debuffs must survive serialization.")


const PLACEHOLDER_UNIQUE_NODE_PATH: String = "res://Data/Adventure_Data/Unique_Nodes/Placeholder_Unique_Node.tres"

func test_unique_claims_survive_a_save_round_trip() -> void:
	_state.adventure = load("res://Data/Adventure_Data/Adventures/adventure_reclaimed_city_jungle.tres")
	_state._generation_seed = 42
	_state.unique_claims.append(load(PLACEHOLDER_UNIQUE_NODE_PATH))
	seed(_state._generation_seed)
	_state.nodes = _state.adventure.BuildNodes(_state.unique_claims)
	_state.is_active = true

	var restored: AdventureState = AdventureState.new()
	restored.Deserialize(JSON.parse_string(JSON.stringify(_state.Serialize())))

	var placed: Array[NodeData] = _state.nodes.filter(
			func(p_node: NodeData) -> bool: return p_node.node_type == NodeData.Node_Type.UNIQUE)
	var restored_node: NodeData = restored.nodes[placed[0].index]
	assert_eq(restored_node.node_type, NodeData.Node_Type.UNIQUE, "The rebuilt run keeps the Unique node")
	assert_eq(restored_node.scene_context, _state.unique_claims[0])

func test_modifier_zones_survive_a_save_round_trip() -> void:
	var zone: ModifierZone = ModifierZone.new()
	zone.definition = preload("res://Data/Adventure_Data/Modifier_Zones/Placeholder_Modifier_Zone.tres")
	zone.node_indices = [4, 2, 7]
	_state.modifier_zones.append(zone)
	var restored: AdventureState = AdventureState.new()
	restored.Deserialize(JSON.parse_string(JSON.stringify(_state.Serialize())))
	assert_eq(restored.modifier_zones.size(), 1)
	assert_eq(restored.modifier_zones[0].definition, zone.definition)
	assert_eq(restored.modifier_zones[0].node_indices, zone.node_indices)
