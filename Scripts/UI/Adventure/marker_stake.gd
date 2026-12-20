## One danger marker stake planted by a node; placed by its tip, turned by its rotation.
class_name MarkerStake extends Control

@export var _body: CanvasItem
@export var _shadow: Control
## Where the shadow falls on screen, whichever way the stake is turned.
@export var _shadow_offset: Vector2 = Vector2.ZERO
@export var _chips: CPUParticles2D

var _tween: Tween

func _ready() -> void:
	set_notify_local_transform(true)
	DangerMarkerLook.OffsetGlint(_body, get_instance_id())

func _notification(p_what: int) -> void:
	if p_what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
		_shadow.position = DangerMarkerLook.ShadowPosition(_shadow_offset, rotation)

func Place(p_tip: Vector2, p_rotation: float) -> void:
	_Stop()
	pivot_offset = Vector2(size.x * 0.5, size.y)
	position = p_tip - pivot_offset
	rotation = p_rotation
	modulate.a = 1.0
	_body.show()
	show()

## Falls from p_height above its spot and lands with an ease-in.
func DropIn(p_tip: Vector2, p_rotation: float, p_height: float, p_seconds: float) -> void:
	Place(p_tip + Vector2.UP * p_height, p_rotation)
	modulate.a = 0.0
	_tween = create_tween().set_parallel()
	_tween.tween_property(self, "position", p_tip - pivot_offset, p_seconds) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(self, "modulate:a", 1.0, p_seconds * 0.5)

func MoveTo(p_tip: Vector2, p_rotation: float, p_seconds: float) -> void:
	_Stop()
	_tween = create_tween().set_parallel()
	_tween.tween_property(self, "position", p_tip - pivot_offset, p_seconds)
	var start_rotation: float = rotation
	_tween.tween_method(func(p_weight: float) -> void:
		rotation = lerp_angle(start_rotation, p_rotation, p_weight), 0.0, 1.0, p_seconds)

func Crumble() -> void:
	_Stop()
	_body.hide()
	_chips.restart()
	_tween = create_tween()
	_tween.tween_interval(_chips.lifetime)
	_tween.tween_callback(hide)

func _Stop() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
