class_name AdventureUi extends Control

@export var _graph_ui: AdventureGraphUi
@export var _preview: AdventureNodePreview
@export var _interaction_panel: AdventureInteractionPanel
@export var _label_effects: Label
@export var _waystone: AttentionWaystone
@export var _stake_layer: StakeFlightLayer
@export var _button_finish: Button
@export var _button_retreat: Button
@export var _retreat_confirm: ButtonWithOptions
@export var _haul_window: HaulWindow
@export var _payout_window: HaulWindow

var _state: AdventureState
var _hub_scene: String
var _act: ActData
var _refresh_count: int = 0

func Init(p_context: ContextContainer) -> void:
	_state = p_context._adventure_state
	_hub_scene = p_context._arguments.get("Hub_Scene", "")
	_act = p_context._arguments.get("Act")
	_UpdateHeader()
	if _state.adventure != null and _state.adventure.biome != null:
		var visual_data: BiomeVisualData = main.GetInstance()._asset_cache.Get(
				_state.adventure.biome.visual_data_path) as BiomeVisualData
		_graph_ui.SetBiomeVisuals(visual_data, _state._generation_seed)
	_RefreshGraph()
	_graph_ui.node_selected.connect(_on_node_selected)
	_preview.engage_confirmed.connect(_on_engage_confirmed)
	_preview.cancelled.connect(func(): _preview.visible = false)
	_interaction_panel.resolved.connect(_on_interaction_resolved)
	if _IsBossComplete():
		_button_finish.show()
		_button_retreat.hide()
	if TutorialFlow.IsTutorial(_state):
		_button_retreat.text = "Skip Tutorial"
		_retreat_confirm.SetText("Skip Tutorial", "Skip the rest of the tutorial?")
		_retreat_confirm.SetLeftButton("Skip", _on_retreat_confirmed)
	else:
		_retreat_confirm.SetText("Retreat", "End this run and take your haul home?")
		_retreat_confirm.SetLeftButton("Retreat", _on_retreat_confirmed)
	_retreat_confirm.position = (get_viewport_rect().size - _retreat_confirm.GetSize()) * 0.5
	if TutorialFlow.IsFinished(_state):
		_EndRun("Victorious")

## Shows state changed from outside the screen's own flow, such as a debug tool's.
func Redraw() -> void:
	_UpdateHeader()
	_RefreshGraph()

func _UpdateHeader() -> void:
	var effect_parts: Array[String] = []
	for type: Types.Buff_Type in _state.active_buffs:
		var combats: int = _state.active_buffs[type]
		var remaining: String = "rest of adventure" if combats >= GameBalance.ADVENTURE_PERMANENT_EFFECT else str(combats)
		effect_parts.append("%s (%s)" % [Types.Buff_Type.keys()[type], remaining])
	for type: Types.Debuff_Type in _state.active_debuffs:
		var combats: int = _state.active_debuffs[type]
		var remaining: String = "rest of adventure" if combats >= GameBalance.ADVENTURE_PERMANENT_EFFECT else str(combats)
		effect_parts.append("%s (%s)" % [Types.Debuff_Type.keys()[type], remaining])
	_label_effects.text = "Active effects: " + ", ".join(effect_parts) if not effect_parts.is_empty() else ""

## Marker stakes on the map, then the waystone's change. Stakes lost since the screen last showed
## the map crumble; at the last level gained, each newly placed marker still held flies from the
## waystone and is planted by its node as it lands. A new refresh cancels the previous one's
## animation and flights; its map draws their markers already planted.
func _RefreshGraph() -> void:
	var counts: Dictionary[int, int] = {}
	for node_index: int in _state.danger_markers:
		counts[node_index] = _state.danger_markers[node_index].size()
	var arrivals: Array[int] = AttentionGauge.PendingArrivals(_state.newly_marked_nodes, counts)
	_state.newly_marked_nodes.clear()
	var removed: Dictionary[int, int] = MarkerStakeRing.Removed(_state.shown_marker_counts, counts)
	_state.shown_marker_counts = counts.duplicate()
	var drawn: Dictionary[int, int] = counts.duplicate()
	for node_index: int in arrivals:
		drawn[node_index] -= 1
	for node_index: int in removed:
		drawn[node_index] = drawn.get(node_index, 0) + removed[node_index]
	_waystone.Stop()
	_stake_layer.Cancel()
	_refresh_count += 1
	var refresh: int = _refresh_count
	await _graph_ui.Populate(_state.nodes, drawn)
	if refresh != _refresh_count:
		return
	_graph_ui.ShowModifierZones(_state.modifier_zones)
	for node_index: int in removed:
		_graph_ui.NodeUi(node_index).CrumbleStakes(removed[node_index])
	var settings: AttentionSettings = _state.AttentionSettingsOrNull()
	var from: int = _state.attention if 0 > _state.shown_attention else _state.shown_attention
	_state.shown_attention = _state.attention
	_waystone.Animate(from, _state.attention, settings.level_step if settings != null else 0,
			_LaunchStakes.bind(arrivals))

func _LaunchStakes(p_arrivals: Array[int]) -> void:
	if p_arrivals.is_empty():
		return
	Notification_Handler.Notify("Danger gathers ahead.")
	var targets: Array[Control] = []
	for node_index: int in p_arrivals:
		targets.append(_graph_ui.NodeUi(node_index))
	_stake_layer.Launch(_waystone.StakeOrigins(p_arrivals.size()), targets, func(p_index: int) -> void:
		var node_ui: AdventureNodeUi = targets[p_index] as AdventureNodeUi
		if is_instance_valid(node_ui):
			node_ui.AddStake())

func _on_node_selected(p_node: NodeData) -> void:
	_preview.Show(p_node, _state.MarkersOn(p_node.index))

func _on_engage_confirmed(p_node: NodeData, p_preparation: CombatPreparation.Choice) -> void:
	_state.current_node_index = p_node.index
	_UpdateHeader()
	var context_container: ContextContainer = ContextContainer.new()
	context_container._static_context = p_node.scene_context
	context_container._previous_scene = "uid://mtv6bnpp8kjx"
	context_container._arguments["Hub_Scene"] = _hub_scene
	context_container._adventure_state = _state
	context_container._arguments["Difficulty"] = AdventureState.CalculateScaledDifficulty(
			_state.difficulty, p_node.depth, _state.BossDepth())
	context_container._arguments["Adventure_Path"] = _state.adventure.resource_path if _state.adventure else ""
	context_container._arguments["Is_Boss"] = p_node.node_type == NodeData.Node_Type.BOSS
	var difficulty: int = context_container._arguments["Difficulty"]
	match p_node.node_type:
		NodeData.Node_Type.FIGHT, NodeData.Node_Type.MINI_BOSS, NodeData.Node_Type.BOSS, \
				NodeData.Node_Type.GAUNTLET:
			context_container._scene = "uid://d3hg8jxy8xj8n"
			if p_node.node_type == NodeData.Node_Type.GAUNTLET:
				var gauntlet_run := GauntletRun.new(p_node.scene_context as ContextGauntlet)
				context_container._arguments[GauntletRun.ARGUMENT_KEY] = gauntlet_run
				context_container._static_context = gauntlet_run.CurrentFight()
			var markers: Array[DangerEffect] = _state.MarkersOn(p_node.index)
			var preparation: CombatPreparation.Choice = CombatPreparation.Purchase(
					CombatPreparation.Choice.NONE if DangerMarkers.BlocksPreparation(markers) else p_preparation,
					main.GetInstance()._resources)
			context_container._arguments[CombatPreparation.ARGUMENT_KEY] = preparation
			context_container._arguments["Difficulty"] = (difficulty + CombatPreparation.DifficultyIncrease(preparation)
					+ DangerMarkers.DifficultyIncrease(markers))
		NodeData.Node_Type.REST_STOP, NodeData.Node_Type.GAMBLE, NodeData.Node_Type.ESCALATE, \
				NodeData.Node_Type.UNIQUE, NodeData.Node_Type.QUIET:
			_preview.visible = false
			_GrantNodeLoot(p_node, difficulty)
			_interaction_panel.Show(p_node, _state)
			return
	main.GetInstance().change_scene(context_container)

func _GrantNodeLoot(p_node: NodeData, p_difficulty: int) -> void:
	var ctx: Static_Context = p_node.scene_context
	var loot_table: LootTable
	var fraction: float
	match p_node.node_type:
		NodeData.Node_Type.ESCALATE:
			loot_table = (ctx as ContextEscalate)._loot_table
			fraction = GameBalance.ADVENTURE_ESCALATE_REWARD_BUDGET_FRACTION
		_:
			return
	if loot_table == null:
		return
	loot_table._budget = int(LootManager.CalculateBudget(p_difficulty) * fraction)
	_state.DistributeNodeRewards(p_node, loot_table, p_difficulty)

func _on_interaction_resolved() -> void:
	_state.MarkCurrentNodeComplete()
	_RefreshGraph()
	_UpdateHeader()
	main.GetInstance()._save_manager.RequestAutosave()

func _IsBossComplete() -> bool:
	for node in _state.nodes:
		if node.node_type == NodeData.Node_Type.BOSS and node.is_complete:
			return true
	return false

func _on_finish_adventure_pressed() -> void:
	if _act != null:
		main.GetInstance()._quest_board.PostChallenge(_act)
	_EndRun("Victorious")

func _on_retreat_pressed() -> void:
	_retreat_confirm.show()

func _on_retreat_confirmed() -> void:
	_retreat_confirm.hide()
	_EndRun("Victorious" if TutorialFlow.IsTutorial(_state) else "Retreated")

func _on_haul_pressed() -> void:
	_haul_window.Show(_state.haul.contents, "Haul", "Close")

## Pays the haul out and saves before the payout window opens, so quitting there loses nothing.
func _EndRun(p_title: String) -> void:
	var instance: Main_Instance = main.GetInstance()
	var paid: LootTable.DropResult = _state.haul.PayOut(
			instance._resources, instance._item_collection, instance._reagent_collection)
	var is_tutorial: bool = TutorialFlow.IsTutorial(_state)
	if not is_tutorial:
		instance._adventure_state_handler.Reset()
	instance._save_manager.RequestAutosave()
	_payout_window.closed.connect(_LeaveRun.bind(is_tutorial), CONNECT_ONE_SHOT)
	_payout_window.ShowPayout(paid, p_title, "Continue")

## Returns to the pre-adventure menu, or finishes the tutorial; difficulty progress is kept.
func _LeaveRun(p_is_tutorial: bool) -> void:
	if p_is_tutorial:
		main.GetInstance().FinishTutorial()
		return
	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = "uid://cwjabuf3kdtft"
	context_container._previous_scene = _hub_scene
	context_container._arguments["Act"] = _act
	main.GetInstance().change_scene(context_container)

func _on_hub_pressed() -> void:
	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = _hub_scene
	main.GetInstance().change_scene(context_container)
