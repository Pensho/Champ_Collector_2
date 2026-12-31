extends Control

const REST_STRETCH_RATIO: float = 1.0
const EXPANDED_STRETCH_RATIO: float = 1.2
const SPLIT_TWEEN_SECONDS: float = 0.5

@export var _panel_left: BiomeSelectionPanel
@export var _panel_right: BiomeSelectionPanel

var _panels: Array[BiomeSelectionPanel] = []
var _act: ActData
var _selected_index: int = 0
var _difficulty: int = AdventureDifficulty.EASIEST
var _self_context: ContextContainer
var _split_tween: Tween

func Init(p_context: ContextContainer) -> void:
	_self_context = p_context
	_act = p_context._arguments.get("Act", null)
	if _act == null:
		_act = main.GetInstance()._progress.GetCurrentAct()
	_panels.assign([_panel_left, _panel_right])
	for i in range(_panels.size()):
		_panels[i].Populate(_act.adventures[i])
		_panels[i].pressed.connect(_on_panel_pressed)
		_panels[i].hover_changed.connect(_on_panel_hover_changed)
		_panels[i].difficulty_pressed.connect(_on_difficulty_pressed)
		_panels[i].start_pressed.connect(_on_start_pressed)

	var handler: AdventureStateHandler = main.GetInstance()._adventure_state_handler
	if handler._state.is_active:
		var active_index: int = _act.FindAdventureIndex(handler._state.adventure)
		_selected_index = active_index if active_index != -1 else 0
		for panel in _panels:
			panel.SetInteractive(false)
	else:
		_selected_index = 0
	_ApplySelection()
	_ChooseDifficulty()

func _ApplySelection() -> void:
	for i in range(_panels.size()):
		_panels[i].SetSelected(i == _selected_index)
	_ApplySplit(_selected_index)

func _ApplySplit(p_expanded_index: int) -> void:
	if _split_tween:
		_split_tween.kill()
	_split_tween = create_tween()
	_split_tween.set_parallel(true)
	for i in range(_panels.size()):
		var target: float = EXPANDED_STRETCH_RATIO if i == p_expanded_index else REST_STRETCH_RATIO
		_split_tween.tween_property(_panels[i], "size_flags_stretch_ratio", target, SPLIT_TWEEN_SECONDS)

## A run under way keeps its difficulty; otherwise the hardest unlocked one is the starting choice.
func _ChooseDifficulty() -> void:
	var state: AdventureState = main.GetInstance()._adventure_state_handler._state
	_difficulty = state.difficulty if state.is_active else _UnlockedDifficulty()
	_ShowDifficulty()

func _UnlockedDifficulty() -> int:
	return main.GetInstance()._progress.GetCurrentEncounterDifficulty(_act.adventures[_selected_index].resource_path)

func _ShowDifficulty() -> void:
	_panels[_selected_index].ShowDifficulty(_difficulty, _UnlockedDifficulty())

func _on_panel_pressed(p_panel: BiomeSelectionPanel) -> void:
	var index: int = _panels.find(p_panel)
	if index == -1 or index == _selected_index:
		return
	_selected_index = index
	_ApplySelection()
	_ChooseDifficulty()

func _on_panel_hover_changed(p_panel: BiomeSelectionPanel, p_is_hovered: bool) -> void:
	var index: int = _panels.find(p_panel)
	if index == -1:
		return
	if p_is_hovered:
		_ApplySplit(index)
	else:
		_ApplySplit(_selected_index)

func _on_difficulty_pressed(p_difficulty: int) -> void:
	if main.GetInstance()._adventure_state_handler._state.is_active:
		if p_difficulty != _difficulty:
			Notification_Handler.Notify(tr("This adventure is already under way"))
		return
	if p_difficulty > _UnlockedDifficulty():
		Notification_Handler.Notify(tr("Complete {adventure} on {difficulty} first").format({
				"adventure": tr(_act.adventures[_selected_index].display_name),
				"difficulty": AdventureDifficulty.DisplayName(p_difficulty - 1)}))
		return
	_difficulty = p_difficulty
	_ShowDifficulty()

func _on_start_pressed() -> void:
	var handler: AdventureStateHandler = main.GetInstance()._adventure_state_handler
	if not handler._state.is_active:
		var state: AdventureState = AdventureState.new()
		state.adventure = _act.adventures[_selected_index]
		state.difficulty = _difficulty
		state.unique_claims = handler.TakePendingUniqueClaims()
		state._generation_seed = randi()
		seed(state._generation_seed)
		state.nodes = state.adventure.BuildNodes(state.unique_claims)
		randomize()
		state.is_active = true
		handler._state = state
		main.GetInstance()._save_manager.RequestAutosave()
	var context_container: ContextContainer = ContextContainer.new()
	context_container._adventure_state = handler._state
	context_container._previous_scene = "uid://mtv6bnpp8kjx"
	context_container._arguments["Hub_Scene"] = _self_context._previous_scene
	context_container._arguments["Act"] = _act
	context_container._scene = "uid://mtv6bnpp8kjx"
	main.GetInstance().change_scene(context_container)

func _on_exit_pressed() -> void:
	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = _self_context._previous_scene
	main.GetInstance().change_scene(context_container)
