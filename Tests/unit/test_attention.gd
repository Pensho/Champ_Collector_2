extends GutTest

var _state: AdventureState
var _settings: AttentionSettings
var _hardened: DangerEffect
var _watched: DangerEffect
var _harried: DangerEffect

func before_each() -> void:
	_hardened = DangerEffect.new()
	_hardened.difficulty_increase = 1
	_watched = DangerEffect.new()
	_watched.max_stacks = 1
	_watched.blocks_preparation = true
	_watched.suppresses_adventure_buffs = true
	_harried = DangerEffect.new()
	_harried.max_stacks = 3
	_harried.team_debuffs.assign([Types.Debuff_Type.Expose_Weakness, Types.Debuff_Type.Burning, Types.Debuff_Type.Enfeeble])
	_settings = AttentionSettings.new()
	_settings.node_gains = {NodeData.Node_Type.FIGHT: 10, NodeData.Node_Type.ESCALATE: 40}
	_settings.level_step = 50
	_settings.effects.assign([_hardened])
	_state = AdventureState.new()
	_state.adventure = AdventureData.new()
	_state.adventure.attention = _settings
	_state._generation_seed = 7
	_state.nodes = _Line([NodeData.Node_Type.FIGHT, NodeData.Node_Type.REST_STOP, NodeData.Node_Type.FIGHT])

## A straight line of nodes, the first open.
func _Line(p_types: Array) -> Array[NodeData]:
	var line: Array[NodeData] = []
	for index: int in p_types.size():
		var node := NodeData.new()
		node.index = index
		node.node_type = p_types[index]
		if not line.is_empty():
			node.previous_node.append(line[-1])
			line[-1].next_node.append(node)
		line.append(node)
	return line

func _MarkerCount() -> int:
	var count: int = 0
	for node_index: int in _state.danger_markers:
		count += _state.danger_markers[node_index].size()
	return count

func test_reaching_level_n_places_n_markers() -> void:
	_state.RaiseAttentionFor(NodeData.Node_Type.ESCALATE)
	assert_eq(_state.attention, 40)
	assert_eq(_MarkerCount(), 0)
	_state.RaiseAttentionFor(NodeData.Node_Type.FIGHT)
	assert_eq(_MarkerCount(), 1, "Level 1 places one marker.")
	_state.ChangeAttention(100)
	assert_eq(_MarkerCount(), 6, "Levels 2 and 3 place two and three more.")
	_state.RaiseAttentionFor(NodeData.Node_Type.REST_STOP)
	assert_eq(_state.attention, 150, "A type without a gain changes nothing.")

func test_dropping_below_level_n_removes_n_markers_and_rising_again_places_them() -> void:
	_state.ChangeAttention(100)
	assert_eq(_MarkerCount(), 3)
	_state.ChangeAttention(-10)
	assert_eq(_MarkerCount(), 1, "Dropping below level 2 removes two markers.")
	assert_eq(_state.attention, 50, "The drop lands at the start of level 1.")
	_state.ChangeAttention(49)
	assert_eq(_MarkerCount(), 1)
	_state.ChangeAttention(1)
	assert_eq(_MarkerCount(), 3)

func test_an_attention_change_clears_markers_the_player_can_no_longer_reach() -> void:
	_state.nodes[0].is_complete = true
	_state.danger_markers = {0: [_hardened, _hardened], 2: [_hardened]}
	_state.ChangeAttention(10)
	assert_eq(_state.danger_markers, {2: [_hardened]}, "The completed node's markers are cleared.")

func test_a_drop_removing_more_markers_than_remain_ahead_clears_them_all() -> void:
	_state.nodes[0].is_complete = true
	_state.danger_markers = {0: [_hardened, _hardened], 2: [_hardened]}
	_state.attention = 100
	_state.ChangeAttention(-100)
	assert_eq(_state.danger_markers, {}, "Three removals find one marker ahead.")
	_state.ChangeAttention(50)
	assert_eq(_MarkerCount(), 1, "Reaching level 1 again places one anew.")

func test_a_loss_removes_the_markers_of_the_levels_its_halving_drops_below() -> void:
	_state.danger_markers = {2: [_hardened, _hardened, _hardened]}
	_state.current_node_index = 0
	_state.attention = 100
	_state.ResolveLostBattle()
	assert_eq(_state.attention, 50)
	assert_eq(_MarkerCount(), 1, "Falling from level 2 to 1 removes two.")

func test_attention_never_drops_below_zero() -> void:
	_state.ChangeAttention(20)
	_state.ChangeAttention(-30)
	assert_eq(_state.attention, 0)

func test_markers_land_only_on_reachable_incomplete_combat_nodes() -> void:
	_state.nodes[0].is_complete = true
	_state.ChangeAttention(150)
	assert_eq(_state.danger_markers.keys(), [2], "The rest stop and the completed fight take none.")
	assert_eq(_state.newly_marked_nodes.size(), 6)

func test_markers_on_a_locked_branch_are_unreachable() -> void:
	var start := NodeData.new()
	start.index = 10
	start.is_complete = true
	var taken := NodeData.new()
	taken.index = 11
	taken.is_complete = true
	var locked := NodeData.new()
	locked.index = 12
	for branch: NodeData in [taken, locked]:
		branch.previous_node.append(start)
		start.next_node.append(branch)
	_state.nodes.assign([start, taken, locked])
	assert_eq(_state.ReachableCombatNodes().size(), 0)

func test_an_effect_that_adds_nothing_more_is_not_rolled() -> void:
	_settings.effects.assign([_watched])
	_state.nodes = _Line([NodeData.Node_Type.FIGHT])
	_state.ChangeAttention(100)
	assert_eq(_MarkerCount(), 1, "A second Watched would add nothing, so no node can take it.")

func test_placement_is_seeded() -> void:
	_settings.effects.assign([_hardened, _watched, _harried])
	_state.ChangeAttention(150)
	var first: Dictionary = _state.danger_markers.duplicate(true)
	_state.danger_markers.clear()
	_state._markers_placed = 0
	_state.attention = 0
	_state.ChangeAttention(150)
	assert_eq(_state.danger_markers, first)

func test_a_loss_halves_attention_and_clears_its_nodes_markers() -> void:
	_state.danger_markers = {0: [_hardened], 2: [_hardened]}
	_state.current_node_index = 0
	_state.attention = 45
	_state.ResolveLostBattle()
	assert_eq(_state.attention, 22)
	assert_false(_state.danger_markers.has(0))
	assert_true(_state.danger_markers.has(2))

func test_battle_reads_the_current_nodes_markers() -> void:
	_state.current_node_index = 0
	_state.active_buffs = {Types.Buff_Type.Empower: 2}
	_state.active_debuffs = {Types.Debuff_Type.Expose_Weakness: 2}
	_state.danger_markers = {0: [_hardened, _hardened, _harried, _harried]}
	assert_eq(DangerMarkers.DifficultyIncrease(_state.MarkersOn(0)), 2, "Hardened stacks add up.")
	var ambush := DangerEffect.new()
	ambush.opponent_head_start_percent = 30
	_state.danger_markers[2] = [ambush, ambush]
	_state.current_node_index = 2
	assert_almost_eq(_state.OpponentHeadStart(), 0.6, 0.0001, "Ambush stacks add up.")
	_state.current_node_index = 0
	assert_eq(_state.BattleDebuffTypes(), [Types.Debuff_Type.Expose_Weakness, Types.Debuff_Type.Burning,
			Types.Debuff_Type.Enfeeble], "Harried skips a carried debuff and each stack takes the next.")
	assert_eq(_state.BattleBuffTypes(), [Types.Buff_Type.Empower])
	_state.danger_markers[0].append(_watched)
	assert_eq(_state.BattleBuffTypes(), [], "Watched suppresses adventure buffs.")
	assert_true(DangerMarkers.BlocksPreparation(_state.MarkersOn(0)))

func test_attention_and_markers_survive_a_json_save_round_trip() -> void:
	var hardened: DangerEffect = load("res://Data/Adventure_Data/Danger_Effects/Hardened.tres")
	_state.attention = 65
	_state._markers_placed = 1
	_state._markers_removed = 2
	_state.danger_markers = {2: [hardened]}
	var json_data: Dictionary = JSON.parse_string(JSON.stringify(_state.Serialize()))
	var restored := AdventureState.new()
	restored.Deserialize(json_data)
	assert_eq(restored.attention, 65)
	assert_eq(restored._markers_placed, 1)
	assert_eq(restored._markers_removed, 2)
	assert_eq(restored.MarkersOn(2), [hardened])
