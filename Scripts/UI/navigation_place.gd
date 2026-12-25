## A place in a scene's art that the player can enter: a clickable area over the art and a
## parchment sign naming it. The sign may sit outside the area; it passes its input to this button.
## Pointing at either sends ink flowing out around the place's outline.
class_name NavigationPlace extends TextureButton

## The size of the shader's outline array.
const MAXIMUM_OUTLINE_POINTS: int = 32
## How far the ink's edge can get, as a multiple of the shader's reach.
const INK_MARGIN_SCALE: float = 1.6

@export var _sign: Control
@export var _ink: ColorRect
## Traces the place in the art. Drawn only in the editor.
@export var _outline: Polygon2D
@export var _hover_lift: float = 0.0
@export var _press_drop: float = 0.0
@export var _hover_brightness: float = 1.0
@export var _press_brightness: float = 1.0
@export var _feedback_seconds: float = 0.0
@export var _ink_spread_seconds: float = 0.0
@export var _ink_recede_seconds: float = 0.0
## Seconds after the scene opens before the sign drops into place.
@export var _entrance_delay: float = 0.0
@export var _entrance_drop: float = 0.0
@export var _entrance_seconds: float = 0.0

var _hovered: bool = false
var _tween: Tween
var _ink_tween: Tween
var _ink_progress: float = 0.0

func _ready() -> void:
	_outline.hide()
	_FitInk()
	_SetInkProgress(0.0)
	button_down.connect(_ShowPressed)
	button_up.connect(_ShowReleased)
	# Taps fake mouse movement without a matching exit, which would leave the hover stuck on.
	if not (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")):
		mouse_entered.connect(_on_hover_changed.bind(true))
		mouse_exited.connect(_on_hover_changed.bind(false))
	_PlayEntrance()

func _on_hover_changed(p_hovered: bool) -> void:
	_hovered = p_hovered and not disabled
	if not button_pressed:
		_ShowReleased()

func _ShowPressed() -> void:
	_MoveSign(_press_drop, _press_brightness)
	_FlowInk(true)

func _ShowReleased() -> void:
	if _hovered:
		_MoveSign(-_hover_lift, _hover_brightness)
	else:
		_MoveSign(0.0, 1.0)
	_FlowInk(_hovered)

func _MoveSign(p_offset: float, p_brightness: float) -> void:
	_Restart().set_parallel()
	_tween.tween_property(_sign, "offset_transform_position:y", p_offset, _feedback_seconds)
	_tween.tween_property(_sign, "modulate:a", 1.0, _feedback_seconds)
	_tween.tween_property(
			_sign, "self_modulate", Color(p_brightness, p_brightness, p_brightness), _feedback_seconds)

## Sizes the ink to the outline plus the room it needs to spread, and hands the shader the outline.
func _FitInk() -> void:
	var points: PackedVector2Array = _outline.transform * _outline.polygon
	if points.size() > MAXIMUM_OUTLINE_POINTS:
		push_warning("%s: only the first %d outline points are used" % [name, MAXIMUM_OUTLINE_POINTS])
		points.resize(MAXIMUM_OUTLINE_POINTS)
	var ink_material: ShaderMaterial = _ink.material as ShaderMaterial
	var bounds: Rect2 = Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		bounds = bounds.expand(point)
	bounds = bounds.grow(ink_material.get_shader_parameter("reach") * INK_MARGIN_SCALE)
	_ink.position = bounds.position
	_ink.size = bounds.size
	var outline: PackedVector2Array = Transform2D(0.0, -bounds.position) * points
	ink_material.set_shader_parameter("outline_count", outline.size())
	outline.resize(MAXIMUM_OUTLINE_POINTS)
	ink_material.set_shader_parameter("outline", outline)
	ink_material.set_shader_parameter("rect_size", bounds.size)

func _FlowInk(p_spread: bool) -> void:
	if _ink_tween != null:
		_ink_tween.kill()
	_ink_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_ink_tween.tween_method(_SetInkProgress, _ink_progress, 1.0 if p_spread else 0.0,
			_ink_spread_seconds if p_spread else _ink_recede_seconds)

func _SetInkProgress(p_progress: float) -> void:
	_ink_progress = p_progress
	_ink.visible = p_progress > 0.0
	(_ink.material as ShaderMaterial).set_shader_parameter("progress", p_progress)

func _PlayEntrance() -> void:
	_sign.modulate.a = 0.0
	_sign.offset_transform_position.y = -_entrance_drop
	_Restart().tween_interval(_entrance_delay)
	_tween.tween_property(_sign, "modulate:a", 1.0, _entrance_seconds)
	_tween.parallel().tween_property(_sign, "offset_transform_position:y", 0.0, _entrance_seconds)

func _Restart() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return _tween
