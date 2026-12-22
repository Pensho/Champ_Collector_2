class_name AdventureStatusPanel extends Control

## Adventure-spanning effects beside the map: a column of small icons below the Statuses button,
## and a panel that slides in from the right edge with each effect's combats remaining.

const SLIDE_TIME: float = 0.25
const FADE_TIME: float = 0.2

class Entry:
	var data: StatusEffectData
	var display_name: String
	var combats: int

	func _init(p_data: StatusEffectData, p_display_name: String, p_combats: int) -> void:
		data = p_data
		display_name = p_display_name
		combats = p_combats

@export var _button_statuses: Button
@export var _collapsed_column: Control
@export var _collapsed_icons: Array[TextureRect]
@export var _open_holder: Control
@export var _panel_open: Control
@export var _rows: Array[AdventureStatusRow]

var _is_open: bool = false
var _tween: Tween

## Buffs first, then debuffs.
static func Entries(p_state: AdventureState) -> Array[Entry]:
	var entries: Array[Entry] = []
	for type: Types.Buff_Type in p_state.active_buffs:
		entries.append(Entry.new(StatusEffectRegistry.BuffData(type), Types.BuffName(type),
				p_state.active_buffs[type]))
	for type: Types.Debuff_Type in p_state.active_debuffs:
		entries.append(Entry.new(StatusEffectRegistry.DebuffData(type), Types.DebuffName(type),
				p_state.active_debuffs[type]))
	return entries

static func IsPermanent(p_combats: int) -> bool:
	return p_combats >= GameBalance.ADVENTURE_PERMANENT_EFFECT

func _ready() -> void:
	_button_statuses.pressed.connect(_on_statuses_pressed)
	_SetOpen(false, false)

func Refresh(p_state: AdventureState) -> void:
	var entries: Array[Entry] = Entries(p_state)
	for index: int in _rows.size():
		var has_entry: bool = index < entries.size()
		_rows[index].visible = has_entry
		_collapsed_icons[index].visible = has_entry
		if has_entry:
			_rows[index].SetEntry(entries[index])
			_collapsed_icons[index].texture = entries[index].data.icon
	_panel_open.reset_size()
	visible = not entries.is_empty()
	if entries.is_empty():
		_SetOpen(false, false)
	elif _is_open:
		_panel_open.position.x = _OpenX()

func _OpenX() -> float:
	return _open_holder.size.x - _panel_open.size.x

func _SetOpen(p_open: bool, p_animate: bool) -> void:
	_is_open = p_open
	_button_statuses.text = tr("Statuses >") if p_open else tr("Statuses <")
	if _tween:
		_tween.kill()
	var target_x: float = _OpenX() if p_open else _open_holder.size.x
	var column_alpha: float = 0.0 if p_open else 1.0
	if not p_animate:
		_panel_open.position.x = target_x
		_panel_open.visible = p_open
		_collapsed_column.modulate.a = column_alpha
		return
	_panel_open.show()
	_tween = create_tween().set_parallel()
	_tween.tween_property(_panel_open, "position:x", target_x, SLIDE_TIME) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_collapsed_column, "modulate:a", column_alpha, FADE_TIME)
	if not p_open:
		_tween.chain().tween_callback(_panel_open.hide)

func _on_statuses_pressed() -> void:
	_SetOpen(not _is_open, true)
