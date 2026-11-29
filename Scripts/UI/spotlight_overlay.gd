## Darkens the screen except for a soft-edged clear circle over the next thing to click.
## Only clicks on that target get through; the circle itself is only visual.
class_name SpotlightOverlay extends ColorRect

@export var _fade_duration: float = 0.0
## The circle's radius as a fraction of the target's diagonal.
@export var _radius_scale: float = 0.0

var _target_rect: Rect2
var _tween: Tween


func _ready() -> void:
	modulate.a = 0.0
	hide()


func ShowAt(p_target_rect: Rect2) -> void:
	_target_rect = p_target_rect
	var shader_material: ShaderMaterial = material as ShaderMaterial
	shader_material.set_shader_parameter("center", p_target_rect.get_center())
	shader_material.set_shader_parameter("radius", p_target_rect.size.length() * _radius_scale)
	shader_material.set_shader_parameter("overlay_size", size)
	show()
	_Fade(1.0)


func HideSpotlight() -> void:
	if(not visible):
		return
	_Fade(0.0).finished.connect(hide)


func _has_point(p_point: Vector2) -> bool:
	return not _target_rect.has_point(p_point)


## p_control's rectangle in viewport coordinates, whether it sits in the world or on a
## CanvasLayer.
static func ScreenRectOf(p_control: Control) -> Rect2:
	var canvas_transform: Transform2D = p_control.get_global_transform_with_canvas()
	return Rect2(canvas_transform.origin, p_control.size * canvas_transform.get_scale())


func _Fade(p_alpha: float) -> Tween:
	if(null != _tween):
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", p_alpha, _fade_duration)
	return _tween
