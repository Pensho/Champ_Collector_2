class_name BattleUI extends Control

signal battle_skill_selected(p_skill_ID: int)
signal battle_reagent_selected(p_reagent_index: int)
signal reagent_confirmed(p_reagent_index: int)
signal battle_graft_selected
signal graft_confirmed(p_target_ID: int)
signal thread_switch_selected
signal status_list_requested
signal battle_left

const COMBAT_EFFECT_TEXT_TEMPLATE = preload("uid://caq22aj34qk1f")
const BUTTON_WITH_OPTIONS_SCENE = preload("uid://c7smqpmfvs0ih")
const SKILL_GLOW_POS_HIDDEN: Vector2 = Vector2(-2000.0, 0.0)
const COMBAT_TEXT_SPAWN_POINT: Vector2 = Vector2(100, 70)
const SKILL_HOTKEY_ACTIONS: Array[StringName] = [&"skill_1", &"skill_2", &"skill_3"]

@export var _skill_buttons: Array[SkillButton]
@export var _reagent_buttons: Array[ReagentButton]
@export var _reagent_pouch: ReagentPouch
@export var _graft_button: GraftButton
@export var _thread_switch_button: ThreadSwitchButton
@export var _battle_duration_label: Label
@export var _menu_button: Button
@export var _battle_menu: BattleMenu

var SKILL_GLOW_POS_1: Vector2
var SKILL_GLOW_POS_2: Vector2
var SKILL_GLOW_POS_3: Vector2

var skill_hotkeys_enabled: bool = true

var _damage_number_2d_pool: Array[CombatEffectText] = []
var _allow_new_effects: bool = true
var _spawn_queue: Array[CombatEffectText]
var _spawn_timer: float = 0.0

var _battle_duration := 0.0
var _skill_textures: Dictionary[String, Texture2D]
var _reagent_confirm: ButtonWithOptions
var _pending_reagent_index: int = -1

var _graft_description_window: ButtonWithOptions
var _graft_permanence_confirm: ButtonWithOptions
var _pending_graft_target_ID: int = -1

@warning_ignore_start("unused_private_class_variable")
@onready var skill_focus: TextureRect = $Skill_Focus
@onready var _turn_bar: TurnBar = $PlayerInfoBox
@warning_ignore_restore("unused_private_class_variable")

func Init() -> void:
	SKILL_GLOW_POS_1 = Vector2(_skill_buttons[0].position.x - 15.0, _skill_buttons[0].position.y - 15.0)
	SKILL_GLOW_POS_2 = Vector2(_skill_buttons[1].position.x - 15.0, _skill_buttons[1].position.y - 15.0)
	SKILL_GLOW_POS_3 = Vector2(_skill_buttons[2].position.x - 15.0, _skill_buttons[2].position.y - 15.0)

	# The scene shows every element for editing; battle start hides the turn-dependent ones.
	HideSkillButtons()
	HideReagentUI()
	HideGraftUI()
	HideThreadSwitchUI()

	_reagent_confirm = BUTTON_WITH_OPTIONS_SCENE.instantiate()
	add_child(_reagent_confirm)
	_reagent_confirm.SetLeftButton(tr("Use"), _on_reagent_confirm_use_pressed)
	_reagent_confirm.position = Vector2i(
			(get_viewport_rect().size * 0.5) - (_reagent_confirm.GetSize() * 0.5))
	_reagent_confirm.hide()

	_graft_description_window = BUTTON_WITH_OPTIONS_SCENE.instantiate()
	add_child(_graft_description_window)
	_graft_description_window.SetLeftButton(tr("Graft"), _on_graft_description_confirmed)
	_graft_description_window.position = Vector2i(
			(get_viewport_rect().size * 0.5) - (_graft_description_window.GetSize() * 0.5))
	_graft_description_window.hide()

	_graft_permanence_confirm = BUTTON_WITH_OPTIONS_SCENE.instantiate()
	add_child(_graft_permanence_confirm)
	_graft_permanence_confirm.SetLeftButton(tr("Confirm"), _on_graft_permanence_confirmed)
	_graft_permanence_confirm.position = Vector2i(
			(get_viewport_rect().size * 0.5) - (_graft_permanence_confirm.GetSize() * 0.5))
	_graft_permanence_confirm.hide()

	_thread_switch_button.SetToolTip(tr("Switch Stance"),
			tr("A toggle to change stance in this order:\nSilver -> Golden -> Black -> Silver"))

	# The confirm windows above are added after the scene's nodes; keep the menu last so it
	# takes input before them.
	move_child(_battle_menu, -1)
	_battle_menu.Close()

func _process(delta: float) -> void:
	_battle_duration += delta
	var minutes := _battle_duration / 60
	var seconds := fmod(_battle_duration, 60)
	_battle_duration_label.text = "%02d:%02d" % [minutes, seconds]
	
	_spawn_timer -= delta
	if(_spawn_timer <= 0.0 and not _spawn_queue.is_empty()):
		var text: CombatEffectText = _spawn_queue.pop_front()
		add_child(text, true)
		text.ApplyEscalation(text.escalation_step)
		text.Animate()
		_spawn_timer = BurstPacing.DelayForStep(text.escalation_step)

func CleanUp() -> void:
	_allow_new_effects = false
	for i in _damage_number_2d_pool:
		i.animation_player.stop()
	_damage_number_2d_pool.clear()

func LoadSkillTexture(p_texture_path: String) -> void:
	if(_skill_textures.has(p_texture_path)):
		return
	if("" == p_texture_path):
		return
	_skill_textures[p_texture_path] = TextureCache.Get(p_texture_path)

func SpawnCombatText(
		p_value: String,
		p_position: Vector2,
		p_color: Color = Color(1.0, 1.0, 1.0, 1.0),
		p_escalation_step: int = 0,
		p_size_scale: float = 1.0,
		p_duration_scale: float = 1.0) -> void:
	if (_allow_new_effects):
		var text: CombatEffectText = GetDamageNumber()
		text.SetValue(p_value, p_position, 100.0, 10.0, p_color, p_size_scale, p_duration_scale)
		text.escalation_step = p_escalation_step
		_spawn_queue.append(text)

func IsPresenting() -> bool:
	return not _spawn_queue.is_empty()

func FlushCombatText() -> void:
	while not _spawn_queue.is_empty():
		var text: CombatEffectText = _spawn_queue.pop_front()
		add_child(text, true)
		text.ApplyEscalation(text.escalation_step)
		text.Animate()
	_spawn_timer = 0.0

func GetDamageNumber() -> CombatEffectText:
	if (_allow_new_effects):
		if (_damage_number_2d_pool.size() > 0):
			return _damage_number_2d_pool.pop_front()
		var new_text: CombatEffectText = COMBAT_EFFECT_TEXT_TEMPLATE.instantiate()
		new_text.tree_exiting.connect(
			func():_damage_number_2d_pool.append(new_text))
		return new_text
	return null

func SetSkill(p_texture_path: String, p_title: String, p_description: String, p_slot: int) -> void:
	if(p_slot < 0 or p_slot >= _skill_buttons.size()):
		print("attempting to set a skill out of bounds: ", p_slot)
		return
	
	_skill_buttons[p_slot].icon = _skill_textures[p_texture_path]
	_skill_buttons[p_slot].SetToolTip(p_title, p_description)

func SetReagent(p_icon: Texture2D, p_rarity: Types.Rarity, p_title: String, p_description: String,
		p_slot: int) -> void:
	if(p_slot < 0 or p_slot >= _reagent_buttons.size()):
		print("attempting to set a reagent out of bounds: ", p_slot)
		return

	_reagent_buttons[p_slot].SetReagentIcon(p_icon, p_rarity)
	_reagent_buttons[p_slot].SetToolTip(p_title, p_description)

func ShowReagentConfirm(p_reagent_index: int, p_title: String, p_description: String) -> void:
	_pending_reagent_index = p_reagent_index
	_reagent_confirm.SetText(p_title, p_description)
	_reagent_confirm.show()

func _on_reagent_confirm_use_pressed() -> void:
	_reagent_confirm.hide()
	reagent_confirmed.emit(_pending_reagent_index)

func ShowGraftDescription(p_target_ID: int, p_title: String, p_body: String) -> void:
	_pending_graft_target_ID = p_target_ID
	_graft_description_window.SetText(p_title, p_body)
	_graft_description_window.show()

func _on_graft_description_confirmed() -> void:
	_graft_description_window.hide()
	_graft_permanence_confirm.SetText(tr("Graft"), tr("Are you sure? This is permanent."))
	_graft_permanence_confirm.show()

func _on_graft_permanence_confirmed() -> void:
	_graft_permanence_confirm.hide()
	graft_confirmed.emit(_pending_graft_target_ID)

func ShowBattleStatuses(p_sections: Array[BattleStatusList.Section]) -> void:
	_battle_menu.ShowStatuses(p_sections)

func DisableBattleMenu() -> void:
	_menu_button.disabled = true
	_battle_menu.Close()

func _on_menu_button_pressed() -> void:
	_battle_menu.Open()

func _on_battle_menu_status_list_requested() -> void:
	status_list_requested.emit()

func _on_battle_menu_leave_confirmed() -> void:
	battle_left.emit()

func HideGraftUI() -> void:
	_graft_button.hide()
	_graft_button.SetChoosingTarget(false)

func HideThreadSwitchUI() -> void:
	_thread_switch_button.hide()

func _on_thread_switch_button_pressed() -> void:
	thread_switch_selected.emit()

## A click on a character or on the graft button is answered by that button itself.
func IsClickAwayFromGraft(p_event: InputEvent) -> bool:
	var click := p_event as InputEventMouseButton
	if(null == click or not click.pressed or MOUSE_BUTTON_LEFT != click.button_index):
		return false
	var hovered: Control = get_viewport().gui_get_hovered_control()
	if(null == hovered):
		return true
	var is_on_character: bool = hovered is Button and hovered.get_parent() is CharacterRepresentation
	return not is_on_character and hovered != _graft_button and not _graft_button.is_ancestor_of(hovered)

func HideSkillFocus() -> void:
	skill_focus.position = SKILL_GLOW_POS_HIDDEN

func HideSkillButtons() -> void:
	for button in _skill_buttons:
		button.hide()

func ShowSkillButtons() -> void:
	for button in _skill_buttons:
		button.show()

func ActiveSkillGlow(p_skill_ID: int) -> void:
	match p_skill_ID:
		
		0:
			skill_focus.position = SKILL_GLOW_POS_1
		1:
			skill_focus.position = SKILL_GLOW_POS_2
		2:
			skill_focus.position = SKILL_GLOW_POS_3
		_:
			print("Invalid option to show skill glow for.")

func HideSkillUI() -> void:
	for button in _skill_buttons:
		button.hide()
	skill_focus.position = SKILL_GLOW_POS_HIDDEN
	_turn_bar.DisableZones(true)

func ShowReagentUI() -> void:
	_reagent_pouch.show()

func HideReagentUI() -> void:
	for button in _reagent_buttons:
		button.hide()
	_reagent_pouch.CloseInstantly()
	_reagent_pouch.hide()

func _unhandled_key_input(p_event: InputEvent) -> void:
	var slot: int = SkillHotkeySlot(p_event)
	if(slot < 0 or not CanUseSkillHotkey(slot)):
		return
	get_viewport().set_input_as_handled()
	_SelectSkill(slot)

static func SkillHotkeySlot(p_event: InputEvent) -> int:
	for slot in SKILL_HOTKEY_ACTIONS.size():
		if(p_event.is_action_pressed(SKILL_HOTKEY_ACTIONS[slot])):
			return slot
	return -1

## A hotkey reaches only what a click could: a shown, enabled skill button with no window over it.
func CanUseSkillHotkey(p_slot: int) -> bool:
	var button: SkillButton = _skill_buttons[p_slot]
	if(not skill_hotkeys_enabled or button.disabled or not button.is_visible_in_tree()):
		return false
	for window: Control in [_battle_menu, _reagent_confirm, _graft_description_window,
			_graft_permanence_confirm]:
		if(null != window and window.visible):
			return false
	return true

func _SelectSkill(p_slot: int) -> void:
	ActiveSkillGlow(p_slot)
	battle_skill_selected.emit(p_slot)

func _on_skill_1_pressed() -> void:
	_SelectSkill(0)

func _on_skill_2_pressed() -> void:
	_SelectSkill(1)

func _on_skill_3_pressed() -> void:
	_SelectSkill(2)

func _on_reagent_1_pressed() -> void:
	battle_reagent_selected.emit(0)

func _on_reagent_2_pressed() -> void:
	battle_reagent_selected.emit(1)

func _on_reagent_3_pressed() -> void:
	battle_reagent_selected.emit(2)

func _on_reagent_4_pressed() -> void:
	battle_reagent_selected.emit(3)

func _on_graft_button_pressed() -> void:
	battle_graft_selected.emit()
