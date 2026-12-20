extends DebugPage

const PLACEHOLDER_MODIFIER_ZONE: ModifierZoneDefinition = preload(
		"res://Data/Adventure_Data/Modifier_Zones/Placeholder_Modifier_Zone.tres")

@export var _unique_node_option: OptionButton
@export var _attention_label: Label
@export var _attention_spin: SpinBox
@export var _haul_items_spin: SpinBox

var _unique_nodes: Array[ContextUnique] = []

func _ready() -> void:
	page_title = "Adventure"
	_unique_nodes = DebugCatalog.GetUniqueNodes()
	for variant: ContextUnique in _unique_nodes:
		_unique_node_option.add_item(variant.display_name)

func Refresh() -> void:
	var state: AdventureState = main.GetInstance()._adventure_state_handler._state
	var settings: AttentionSettings = state.AttentionSettingsOrNull() if state != null else null
	if settings == null or settings.level_step <= 0:
		_attention_label.text = "Attention: no run"
	else:
		_attention_label.text = "Attention: %d (level %d, a level every %d)" % [
				state.attention, state.attention / settings.level_step, settings.level_step]

func _on_place_unique_node_pressed() -> void:
	if _unique_node_option.selected < 0:
		return
	var instance: Main_Instance = main.GetInstance()
	var variant: ContextUnique = _unique_nodes[_unique_node_option.selected]
	var pending: Array[ContextUnique] = instance._adventure_state_handler.pending_unique_claims
	if instance._progress.GetCompletedUniqueNodes().has(variant.resource_path):
		Notification_Handler.Notify("%s is already completed" % variant.display_name, Types.Notification_Kind.Info)
	elif pending.has(variant):
		Notification_Handler.Notify("%s is already queued" % variant.display_name, Types.Notification_Kind.Info)
	else:
		pending.append(variant)
		Notification_Handler.Notify("%s joins the next Adventure run" % variant.display_name,
				Types.Notification_Kind.Info)

func _on_add_attention_pressed() -> void:
	_ChangeAttention(int(_attention_spin.value))

func _on_remove_attention_pressed() -> void:
	_ChangeAttention(-int(_attention_spin.value))

func _ChangeAttention(p_amount: int) -> void:
	var state: AdventureState = _RunState()
	if state == null:
		return
	state.ChangeAttention(p_amount)
	_RunChanged()

func _on_fill_haul_pressed() -> void:
	var state: AdventureState = _RunState()
	if state == null:
		return
	state.haul.Add(DebugActions.build_test_haul(int(_haul_items_spin.value)))
	main.GetInstance()._save_manager.RequestAutosave()
	Notification_Handler.Notify("Test loot added to the haul", Types.Notification_Kind.Info)

func _on_add_modifier_zone_pressed() -> void:
	var state: AdventureState = _RunState()
	if state == null:
		return
	if state.AddModifierZone(PLACEHOLDER_MODIFIER_ZONE) == null:
		Notification_Handler.Notify("No nodes left for another zone", Types.Notification_Kind.Info)
		return
	_RunChanged()

## The active run's state, or null after telling the developer to start one.
func _RunState() -> AdventureState:
	var state: AdventureState = main.GetInstance()._adventure_state_handler._state
	if state == null or state.adventure == null:
		Notification_Handler.Notify("Start an Adventure run first", Types.Notification_Kind.Info)
		return null
	return state

## Saves, and redraws the Adventure screen when it is open so the change shows at once.
func _RunChanged() -> void:
	var instance: Main_Instance = main.GetInstance()
	instance._save_manager.RequestAutosave()
	var adventure_screen: AdventureUi = instance._current_scene as AdventureUi
	if adventure_screen != null:
		adventure_screen.Redraw()
	Refresh()
