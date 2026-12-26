class_name ThreadSwitchButton extends Button

## One spool per thread, standing in a ring that turns to bring the current thread to the
## front. Each thread also has its own particle shape and motion, so the threads can be
## told apart without seeing color.

const FRONT_DEPTH: float = 1.0
const BACK_DEPTH: float = -0.5
const NO_THREAD: int = -1

## These hold one node per Thread_Type, in its order.
@export var _spools: Array[Sprite2D]
@export var _thread_particles: Array[CPUParticles2D]
@export var _switch_bursts: Array[CPUParticles2D]
@export var _front_position: Vector2
@export var _ring_half_width: float = 0.0
@export var _back_rise: float = 0.0
@export var _front_scale: float = 1.0
@export var _back_scale: float = 1.0
@export var _back_light: float = 1.0
@export var _turn_seconds: float = 0.0
@export var _hover_lift: float = 0.0
@export var _hover_seconds: float = 0.0

var _current_thread: int = NO_THREAD
## How far the ring has turned, in spools.
var _turned: float = 0.0
var _hover: float = 0.0
var _turn_tween: Tween
var _hover_tween: Tween

@onready var _stance_label: Label = $Stance_Label
@onready var _tooltip: ToolTip = $Control

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	mouse_entered.connect(_SetPointedAt.bind(true))
	mouse_exited.connect(_SetPointedAt.bind(false))
	_Arrange()

func RefreshVisual(p_thread: WeftAndWarpTrait.Thread_Type) -> void:
	_stance_label.text = WeftAndWarpTrait.ThreadName(p_thread)
	var is_switch: bool = is_visible_in_tree() and p_thread != _current_thread
	_current_thread = p_thread
	if (null != _turn_tween):
		_turn_tween.kill()
	if (not is_switch):
		_turned = p_thread
		_Arrange()
		_ShowParticles()
		return
	var next_stop: int = ceili(_turned)
	var target: float = next_stop + posmod(p_thread - next_stop, _spools.size())
	_StopParticles()
	_turn_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_turn_tween.tween_method(_TurnTo, _turned, target, _turn_seconds)
	_turn_tween.tween_callback(_on_turn_finished)

func SetToolTip(p_title: String, p_description: String) -> void:
	_tooltip.title_text = p_title
	_tooltip.description_text = p_description

func _on_turn_finished() -> void:
	_ShowParticles()
	_switch_bursts[_current_thread].restart()

func _on_visibility_changed() -> void:
	if (is_visible_in_tree()):
		return
	if (null != _hover_tween):
		_hover_tween.kill()
	_SetHover(0.0)

func _SetPointedAt(p_is_pointed_at: bool) -> void:
	if (null != _hover_tween):
		_hover_tween.kill()
	_hover_tween = create_tween().set_trans(Tween.TRANS_SINE)
	_hover_tween.tween_method(_SetHover, _hover, 1.0 if p_is_pointed_at else 0.0, _hover_seconds)

func _SetHover(p_hover: float) -> void:
	_hover = p_hover
	_Arrange()

func _TurnTo(p_turned: float) -> void:
	_turned = p_turned
	_Arrange()

func _Arrange() -> void:
	for i in _spools.size():
		var angle: float = (i - _turned) * TAU / _spools.size()
		var closeness: float = clampf(inverse_lerp(BACK_DEPTH, FRONT_DEPTH, cos(angle)), 0.0, 1.0)
		var spool: Sprite2D = _spools[i]
		spool.position = _front_position + Vector2(
				sin(angle) * _ring_half_width,
				-_back_rise * (1.0 - closeness) - _hover_lift * _hover * closeness)
		spool.scale = Vector2.ONE * lerpf(_back_scale, _front_scale, closeness)
		spool.material.set_shader_parameter("light", lerpf(_back_light, 1.0, closeness))
		spool.material.set_shader_parameter("sway", _hover * closeness)
	var front: Sprite2D = _spools[posmod(roundi(_turned), _spools.size())]
	if (front.get_index() != front.get_parent().get_child_count() - 1):
		front.get_parent().move_child(front, -1)

func _ShowParticles() -> void:
	for i in _thread_particles.size():
		_thread_particles[i].emitting = i == _current_thread
		_thread_particles[i].visible = i == _current_thread

func _StopParticles() -> void:
	for particles: CPUParticles2D in _thread_particles:
		particles.emitting = false
