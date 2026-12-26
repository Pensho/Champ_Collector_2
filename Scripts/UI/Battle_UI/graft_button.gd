class_name GraftButton extends Button

## Roots around a seed. They breathe while the button is shown, the seed lights up when
## pointed at, and the roots close around it while pressed or while a target is chosen.

const GLOW: NodePath = ^"material:shader_parameter/glow"
const GRIP: NodePath = ^"material:shader_parameter/grip"

@export var _roots: TextureRect
@export var _state_change_seconds: float = 0.0

var _state_tween: Tween
var _is_pointed_at: bool = false
var _is_pressed_down: bool = false
var _is_choosing_target: bool = false

@onready var _tooltip: ToolTip = $Control

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	mouse_entered.connect(_on_pointed_at_changed.bind(true))
	mouse_exited.connect(_on_pointed_at_changed.bind(false))
	button_down.connect(_on_pressed_down_changed.bind(true))
	button_up.connect(_on_pressed_down_changed.bind(false))

func SetToolTip(p_title: String, p_description: String) -> void:
	_tooltip.title_text = p_title
	_tooltip.description_text = p_description

func SetChoosingTarget(p_is_choosing_target: bool) -> void:
	_is_choosing_target = p_is_choosing_target
	_RefreshState()

func _on_pointed_at_changed(p_is_pointed_at: bool) -> void:
	_is_pointed_at = p_is_pointed_at
	_RefreshState()

func _on_pressed_down_changed(p_is_pressed_down: bool) -> void:
	_is_pressed_down = p_is_pressed_down
	_RefreshState()

func _on_visibility_changed() -> void:
	if (not is_visible_in_tree()):
		_is_pointed_at = false
		_is_pressed_down = false
	_RefreshState()

func _RefreshState() -> void:
	var is_held: bool = _is_pressed_down or _is_choosing_target
	if (null != _state_tween):
		_state_tween.kill()
	if (not is_inside_tree()):
		return
	_state_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_state_tween.tween_property(
			_roots, GLOW, 1.0 if is_held or _is_pointed_at else 0.0, _state_change_seconds)
	_state_tween.tween_property(_roots, GRIP, 1.0 if is_held else 0.0, _state_change_seconds)
