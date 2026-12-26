class_name QuestNote extends Control

signal pressed(p_posted: QuestBoardHandler.PostedQuest)

const MAX_TILT_DEGREES: float = 4.0
const ACTIVE_TOOLTIP: String = "Accepted: your next Adventure in this Act takes it along."

@export var _paper: TextureRect
@export var _shadow: TextureRect
@export var _side_paper: Texture2D
@export var _challenge_paper: Texture2D
@export var _main_paper: Texture2D
@export var _pin: Control
@export var _seal: Control
@export var _dagger: Control
@export var _stamp: TextureRect
@export var _tooltip: ToolTip

var _posted: QuestBoardHandler.PostedQuest

static func TiltDegrees(p_seed: int) -> float:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = p_seed
	return rng.randf_range(-MAX_TILT_DEGREES, MAX_TILT_DEGREES)

func ShowQuest(p_posted: QuestBoardHandler.PostedQuest, p_rect: Rect2) -> void:
	_posted = p_posted
	var kind: QuestData.Kind = p_posted.quest.kind
	position = p_rect.position
	size = p_rect.size
	pivot_offset = size * 0.5
	rotation_degrees = TiltDegrees(p_posted.note_seed)
	_paper.texture = _PaperFor(kind)
	_shadow.texture = _paper.texture
	_pin.visible = kind == QuestData.Kind.SIDE
	_seal.visible = kind == QuestData.Kind.MAIN
	_dagger.visible = kind == QuestData.Kind.CHALLENGE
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

func _on_button_select_pressed() -> void:
	pressed.emit(_posted)
