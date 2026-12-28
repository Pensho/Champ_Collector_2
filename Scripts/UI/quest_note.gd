class_name QuestNote extends Control

signal pressed(p_posted: QuestBoardHandler.PostedQuest)

const MAX_TILT_DEGREES: float = 4.0
const ACTIVE_TOOLTIP: String = "Accepted: your next Adventure in this Act takes it along."

@export var _paper: TextureRect
@export var _shadow: TextureRect
@export var _side_paper: Texture2D
@export var _challenge_paper: Texture2D
@export var _main_paper: Texture2D
@export var _stamp: TextureRect
@export var _tooltip: ToolTip
@export var _button_select: Button
## Where the nail is on the side note's paper.
@export var _side_nail_point: Vector2 = Vector2.ZERO
## Where the dagger goes into the challenge paper.
@export var _challenge_blade_point: Vector2 = Vector2.ZERO
## The middle of the main quest's top edge, between its two nails.
@export var _main_hang_point: Vector2 = Vector2.ZERO
## How far the dagger rises above the challenge paper, outside the part that can be pressed.
@export var _challenge_dagger_rise: float = 0.0
@export_group("Hover")
@export var _hover_brightness: float = 1.0
@export var _hover_shadow_offset: Vector2 = Vector2.ZERO
@export var _press_shadow_offset: Vector2 = Vector2.ZERO
@export var _lift_seconds: float = 0.0
@export var _side_sway_degrees: float = 0.0
@export var _challenge_sway_degrees: float = 0.0
@export var _main_sway_degrees: float = 0.0
## Seconds a sway takes to settle back to hanging still.
@export var _sway_seconds: float = 0.0

var _posted: QuestBoardHandler.PostedQuest
var _tilt_degrees: float = 0.0
var _rest_shadow_offset: Vector2
var _rise: float = 0.0
var _lift_tween: Tween
var _sway_tween: Tween

static func TiltDegrees(p_seed: int) -> float:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = p_seed
	return rng.randf_range(-MAX_TILT_DEGREES, MAX_TILT_DEGREES)

## Where a note must sit to look the same turning around p_pivot as around its centre.
static func PinnedPosition(p_rect: Rect2, p_pivot: Vector2, p_rotation: float) -> Vector2:
	var to_centre: Vector2 = p_rect.size * 0.5 - p_pivot
	return p_rect.position + to_centre - to_centre.rotated(p_rotation)

func _ready() -> void:
	_rest_shadow_offset = _shadow.position
	_button_select.button_down.connect(_Lift.bind(_press_shadow_offset, 1.0))
	_button_select.button_up.connect(_on_button_up)
	# Taps fake mouse movement without a matching exit, which would leave the hover stuck on.
	if not (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")):
		_button_select.mouse_entered.connect(_on_mouse_entered)
		_button_select.mouse_exited.connect(_on_mouse_exited)

## Tooltips ignore what covers them, so the board turns them off behind an open quest.
func SetToolTipEnabled(p_is_enabled: bool) -> void:
	_tooltip.visible = p_is_enabled

func ShowQuest(p_posted: QuestBoardHandler.PostedQuest, p_rect: Rect2) -> void:
	_posted = p_posted
	var kind: QuestData.Kind = p_posted.quest.kind
	if _sway_tween != null:
		_sway_tween.kill()
	size = p_rect.size
	_tilt_degrees = TiltDegrees(p_posted.note_seed)
	pivot_offset = _PinPoint(kind)
	position = PinnedPosition(p_rect, pivot_offset, deg_to_rad(_tilt_degrees))
	_SetSway(0.0)
	_paper.texture = _PaperFor(kind)
	_shadow.texture = _paper.texture
	_rise = _challenge_dagger_rise if kind == QuestData.Kind.CHALLENGE else 0.0
	_paper.offset_top = -_rise
	_shadow.offset_top = _rest_shadow_offset.y - _rise
	_stamp.visible = p_posted.is_active
	_tooltip.title_text = p_posted.quest.summary
	_tooltip.description_text = ACTIVE_TOOLTIP if p_posted.is_active else ""
	show()

func _PaperFor(p_kind: QuestData.Kind) -> Texture2D:
	match p_kind:
		QuestData.Kind.CHALLENGE:
			return _challenge_paper
		QuestData.Kind.MAIN:
			return _main_paper
		_:
			return _side_paper

func _PinPoint(p_kind: QuestData.Kind) -> Vector2:
	match p_kind:
		QuestData.Kind.CHALLENGE:
			return _challenge_blade_point
		QuestData.Kind.MAIN:
			return _main_hang_point
		_:
			return _side_nail_point

func _SwayDegrees(p_kind: QuestData.Kind) -> float:
	match p_kind:
		QuestData.Kind.CHALLENGE:
			return _challenge_sway_degrees
		QuestData.Kind.MAIN:
			return _main_sway_degrees
		_:
			return _side_sway_degrees

func _SetSway(p_degrees: float) -> void:
	rotation_degrees = _tilt_degrees + p_degrees

## Swings the way the pointer passed, each swing half the last.
func _Sway() -> void:
	if _sway_tween != null:
		_sway_tween.kill()
	_sway_tween = create_tween().set_trans(Tween.TRANS_SINE)
	var from: float = rotation_degrees - _tilt_degrees
	var swing: float = _SwayDegrees(_posted.quest.kind)
	if Input.get_last_mouse_velocity().x > 0.0:
		swing = -swing
	for amplitude: float in [swing, -swing * 0.5, swing * 0.25, 0.0]:
		_sway_tween.tween_method(_SetSway, from, amplitude, _sway_seconds * 0.25)
		from = amplitude

func _Lift(p_shadow_offset: Vector2, p_brightness: float) -> void:
	if _lift_tween != null:
		_lift_tween.kill()
	_lift_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_lift_tween.tween_property(_shadow, "position", p_shadow_offset - Vector2(0.0, _rise), _lift_seconds)
	_lift_tween.tween_property(
			_paper, "self_modulate", Color(p_brightness, p_brightness, p_brightness), _lift_seconds)

func _on_mouse_entered() -> void:
	_Lift(_hover_shadow_offset, _hover_brightness)
	_Sway()

func _on_mouse_exited() -> void:
	_Lift(_rest_shadow_offset, 1.0)

func _on_button_up() -> void:
	if _button_select.is_hovered():
		_Lift(_hover_shadow_offset, _hover_brightness)
	else:
		_Lift(_rest_shadow_offset, 1.0)

func _on_button_select_pressed() -> void:
	pressed.emit(_posted)
