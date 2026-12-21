## The Haul button hanging from the map border by its chains. The plaque, satchel and chains move as
## one piece around the top of the chains; only the plaque is tinted.
class_name HaulButton extends Control

signal pressed

@export var _button: TextureButton
@export var _hover_angle_degrees: float = 0.0
@export var _hover_brightness: float = 1.0
@export var _press_drop: float = 0.0
@export var _press_brightness: float = 1.0
@export var _press_seconds: float = 0.0
@export var _release_overshoot: float = 0.0
@export var _release_swing_degrees: float = 0.0
## Seconds a swing takes to settle back to hanging still.
@export var _swing_seconds: float = 0.0

var _rest_position: Vector2
var _hovered: bool = false
var _tween: Tween

func _ready() -> void:
	_rest_position = position
	_button.pressed.connect(pressed.emit)
	_button.button_down.connect(_on_button_down)
	_button.button_up.connect(_on_button_up)
	# Taps fake mouse movement without a matching exit, which would leave the hover stuck on.
	if not (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")):
		_button.mouse_entered.connect(_on_mouse_entered)
		_button.mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered() -> void:
	_hovered = true
	if _button.button_pressed:
		return
	_Restart()
	_tween.tween_property(_button, "self_modulate", _Tint(_hover_brightness), _press_seconds)
	_TweenSwing(_hover_angle_degrees)

func _on_mouse_exited() -> void:
	_hovered = false
	if _button.button_pressed:
		return
	_Restart()
	_tween.tween_property(_button, "self_modulate", _Tint(1.0), _press_seconds)
	_tween.parallel().tween_property(self, "rotation", 0.0, _swing_seconds * 0.5)

func _on_button_down() -> void:
	_Restart()
	_tween.tween_property(self, "position", _rest_position + Vector2(0.0, _press_drop), _press_seconds)
	_tween.parallel().tween_property(self, "rotation", 0.0, _press_seconds)
	_tween.parallel().tween_property(_button, "self_modulate", _Tint(_press_brightness), _press_seconds)

func _on_button_up() -> void:
	_Restart()
	var brightness: float = _hover_brightness if _hovered else 1.0
	_tween.set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "position", _rest_position - Vector2(0.0, _release_overshoot),
			_press_seconds)
	_tween.parallel().tween_property(_button, "self_modulate", _Tint(brightness), _press_seconds)
	_tween.tween_property(self, "position", _rest_position, _press_seconds)
	_TweenSwing(_release_swing_degrees)

func _Restart() -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_SINE)

## Swings out to p_degrees, then back and forth with each swing half the last, settling still.
## The first swing starts alongside the tween's last step.
func _TweenSwing(p_degrees: float) -> void:
	var amplitudes: Array[float] = [p_degrees, -p_degrees * 0.5, p_degrees * 0.25, 0.0]
	var step_seconds: float = _swing_seconds / amplitudes.size()
	_tween.parallel().tween_property(self, "rotation", deg_to_rad(amplitudes[0]), step_seconds)
	for amplitude: float in amplitudes.slice(1):
		_tween.tween_property(self, "rotation", deg_to_rad(amplitude), step_seconds)

func _Tint(p_brightness: float) -> Color:
	return Color(p_brightness, p_brightness, p_brightness, 1.0)
