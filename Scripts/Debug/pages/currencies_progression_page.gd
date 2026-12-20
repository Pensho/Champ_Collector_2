extends DebugPage

const PLACEHOLDER_MODIFIER_ZONE: ModifierZoneDefinition = preload(
		"res://Data/Adventure_Data/Modifier_Zones/Placeholder_Modifier_Zone.tres")

@export var _silver_spin: SpinBox
@export var _supplies_spin: SpinBox
@export var _tallies_spin: SpinBox
@export var _fortunes_favor_bone_spin: SpinBox
@export var _fortunes_favor_brass_spin: SpinBox
@export var _fortunes_favor_parchment_spin: SpinBox
@export var _encounter_id_edit: LineEdit
@export var _difficulty_spin: SpinBox
@export var _encounters_label: Label
@export var _quest_option: OptionButton
@export var _unique_node_option: OptionButton
@export var _haul_items_spin: SpinBox

var _quests: Array[QuestData] = []
var _unique_nodes: Array[ContextUnique] = []

func _ready() -> void:
	page_title = "Currencies & Progression"
	_difficulty_spin.min_value = 1
	_difficulty_spin.max_value = Game_Balance.MAX_DIFFICULTY
	_quests = DebugCatalog.GetQuests()
	for quest: QuestData in _quests:
		_quest_option.add_item("%s (%s)" % [quest.display_name, QuestDetailPanel.KIND_NAMES[quest.kind]])
	_unique_nodes = DebugCatalog.GetUniqueNodes()
	for variant: ContextUnique in _unique_nodes:
		_unique_node_option.add_item(variant.display_name)

func Refresh() -> void:
	var resources: ResourceHandler = main.GetInstance()._resources
	_silver_spin.value = resources._silver
	_supplies_spin.value = resources._supplies
	_tallies_spin.value = resources._tallies
	_fortunes_favor_bone_spin.value = resources.GetFortunesFavor(FortuneFavorTier.TierType.BONE)
	_fortunes_favor_brass_spin.value = resources.GetFortunesFavor(FortuneFavorTier.TierType.BRASS)
	_fortunes_favor_parchment_spin.value = resources.GetFortunesFavor(FortuneFavorTier.TierType.PARCHMENT)
	RefreshEncounterList()

func RefreshEncounterList() -> void:
	var progress: ProgressHandler = main.GetInstance()._progress
	var lines: Array[String] = []
	for encounter_id in progress._stage_difficulty.keys():
		lines.append(encounter_id + ": " + str(progress._stage_difficulty[encounter_id]))
	if(lines.is_empty()):
		_encounters_label.text = "No encounters registered yet."
	else:
		_encounters_label.text = "\n".join(lines)

func _on_apply_currencies_pressed() -> void:
	var resources: ResourceHandler = main.GetInstance()._resources
	resources._silver = int(_silver_spin.value)
	resources._supplies = int(_supplies_spin.value)
	resources._tallies = int(_tallies_spin.value)
	resources._fortunes_favor[FortuneFavorTier.TierType.BONE] = int(_fortunes_favor_bone_spin.value)
	resources._fortunes_favor[FortuneFavorTier.TierType.BRASS] = int(_fortunes_favor_brass_spin.value)
	resources._fortunes_favor[FortuneFavorTier.TierType.PARCHMENT] = int(_fortunes_favor_parchment_spin.value)

func _on_set_difficulty_pressed() -> void:
	var encounter_id: String = _encounter_id_edit.text.strip_edges()
	if(encounter_id.is_empty()):
		return
	var progress: ProgressHandler = main.GetInstance()._progress
	progress.RegisterEncounter(encounter_id)
	progress._stage_difficulty[encounter_id] = int(_difficulty_spin.value)
	RefreshEncounterList()

func _on_skip_tutorial_pressed() -> void:
	var instance: Main_Instance = main.GetInstance()
	TutorialFlow.ApplyDebugSkip(instance._adventure_state_handler, instance._character_collection,
			instance._progress, GameModeRegistry.Active().tutorial_recruits)
	instance._save_manager.RequestAutosave()
	instance.EnterHub()

func _on_post_quest_pressed() -> void:
	if _quest_option.selected < 0:
		return
	var instance: Main_Instance = main.GetInstance()
	var quest: QuestData = _quests[_quest_option.selected]
	if not instance._quest_board.Post(instance._progress.GetCurrentAct(), quest):
		Notification_Handler.Notify("No room for another %s on this board"
				% QuestDetailPanel.KIND_NAMES[quest.kind].to_lower(), Types.Notification_Kind.Info)

func _on_clear_quest_board_pressed() -> void:
	var instance: Main_Instance = main.GetInstance()
	instance._quest_board.ClearBoard(instance._progress.GetCurrentAct())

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

func _on_fill_haul_pressed() -> void:
	var instance: Main_Instance = main.GetInstance()
	var state: AdventureState = instance._adventure_state_handler._state
	if state.adventure == null:
		Notification_Handler.Notify("Start an Adventure run first", Types.Notification_Kind.Info)
		return
	state.haul.Add(DebugActions.build_test_haul(int(_haul_items_spin.value)))
	instance._save_manager.RequestAutosave()
	Notification_Handler.Notify("Test loot added to the haul", Types.Notification_Kind.Info)

func _on_add_modifier_zone_pressed() -> void:
	var instance: Main_Instance = main.GetInstance()
	var state: AdventureState = instance._adventure_state_handler._state
	if state.adventure == null:
		Notification_Handler.Notify("Start an Adventure run first", Types.Notification_Kind.Info)
	elif state.AddModifierZone(PLACEHOLDER_MODIFIER_ZONE) == null:
		Notification_Handler.Notify("No nodes left for another zone", Types.Notification_Kind.Info)
	else:
		instance._save_manager.RequestAutosave()
		Notification_Handler.Notify("Placeholder zone added; it shows when the map is next drawn",
				Types.Notification_Kind.Info)
