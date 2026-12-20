## A danger marker stake on its way from the waystone to its node; placed by its tip.
class_name FlyingStake extends Control

@export var _body: CanvasItem
@export var _shadow: Control
## Where the shadow falls on screen, whichever way the stake is turned.
@export var _shadow_offset: Vector2 = Vector2.ZERO
@export var _dust: CPUParticles2D

func _ready() -> void:
	set_notify_local_transform(true)
	DangerMarkerLook.OffsetGlint(_body, get_instance_id())

func _notification(p_what: int) -> void:
	if p_what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
		_shadow.position = DangerMarkerLook.ShadowPosition(_shadow_offset, rotation)

func Begin(p_tip: Vector2) -> void:
	pivot_offset = Vector2(size.x * 0.5, size.y)
	rotation = 0.0
	_body.show()
	show()
	PlaceTip(p_tip)

func PlaceTip(p_tip: Vector2) -> void:
	global_position = p_tip - pivot_offset

## Turns the tip, the stake's lower short side, toward p_point.
func PointAt(p_point: Vector2) -> void:
	var direction: Vector2 = p_point - global_position - pivot_offset
	if 1.0 < direction.length():
		rotation = direction.angle() - Vector2.DOWN.angle()

func Land() -> void:
	_body.hide()
	_dust.restart()

func DustSeconds() -> float:
	return _dust.lifetime
