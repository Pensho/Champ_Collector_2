extends Control

@export var _graph_ui: AdventureGraphUi
@export var _preview: AdventureNodePreview
@export var _interaction_panel: AdventureInteractionPanel
@export var _label_effects: Label
@export var _button_finish: Button
@export var _button_abort: Button
@export var _abort_confirm: ButtonWithOptions

var _state: AdventureState
var _hub_scene: String
var _act: ActData

func Init(p_context: ContextContainer) -> void:
	_state = p_context._adventure_state
	_hub_scene = p_context._arguments.get("Hub_Scene", "")
	_act = p_context._arguments.get("Act")
	_UpdateHeader()
	if _state.adventure != null and _state.adventure.biome != null:
		var visual_data: BiomeVisualData = main.GetInstance()._asset_cache.Get(
				_state.adventure.biome.visual_data_path) as BiomeVisualData
		_graph_ui.SetBiomeVisuals(visual_data, _state._generation_seed)
	_graph_ui.Populate(_state.nodes)
	_graph_ui.node_selected.connect(_on_node_selected)
	_preview.engage_confirmed.connect(_on_engage_confirmed)
	_preview.cancelled.connect(func(): _preview.visible = false)
	_interaction_panel.resolved.connect(_on_interaction_resolved)
	if _IsBossComplete():
		_button_finish.show()
	if TutorialFlow.IsTutorial(_state):
		_button_abort.text = "Skip Tutorial"
		_abort_confirm.SetText("Skip Tutorial", "Skip the rest of the tutorial?")
		_abort_confirm.SetLeftButton("Skip", main.GetInstance().FinishTutorial)
	else:
		_abort_confirm.SetText("Abort Adventure", "End this run?")
		_abort_confirm.SetLeftButton("Abort", _on_abort_confirmed)
	_abort_confirm.position = (get_viewport_rect().size - _abort_confirm.GetSize()) * 0.5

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

func _on_node_selected(p_node: NodeData) -> void:
	_preview.Show(p_node)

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
		NodeData.Node_Type.FIGHT, NodeData.Node_Type.MINI_BOSS, NodeData.Node_Type.BOSS:
			context_container._scene = "uid://d3hg8jxy8xj8n"
			var preparation: CombatPreparation.Choice = CombatPreparation.Purchase(
					p_preparation, main.GetInstance()._resources)
			context_container._arguments[CombatPreparation.ARGUMENT_KEY] = preparation
			context_container._arguments["Difficulty"] = difficulty + CombatPreparation.DifficultyIncrease(preparation)
		NodeData.Node_Type.REST_STOP, NodeData.Node_Type.HINT, NodeData.Node_Type.GAMBLE, NodeData.Node_Type.ESCALATE, \
				NodeData.Node_Type.UNIQUE:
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
		NodeData.Node_Type.HINT:
			loot_table = (ctx as ContextHint)._loot_table
			fraction = GameBalance.ADVENTURE_HINT_REWARD_BUDGET_FRACTION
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
	_graph_ui.Populate(_state.nodes)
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
	_EndRun()

func _on_abort_pressed() -> void:
	_abort_confirm.show()

func _on_abort_confirmed() -> void:
	_abort_confirm.hide()
	_EndRun()

## Clears the run and returns to the pre-adventure menu; difficulty progress is kept.
func _EndRun() -> void:
	main.GetInstance()._adventure_state_handler.Reset()
	main.GetInstance()._save_manager.RequestAutosave()
	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = "uid://cwjabuf3kdtft"
	context_container._previous_scene = _hub_scene
	context_container._arguments["Act"] = _act
	main.GetInstance().change_scene(context_container)

func _on_hub_pressed() -> void:
	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = _hub_scene
	main.GetInstance().change_scene(context_container)
