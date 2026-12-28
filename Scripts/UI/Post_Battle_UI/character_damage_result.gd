class_name CharacterDamageResultUI
extends Control

@export var _name: Label
@export var _label_level: Label
@export var _texture: TextureRect
@export var _frame: TextureRect
@export var _damage_bar: ProgressBar
@export var _damage_label: Label
@export var _experience: Control
@export var _experience_bar: ProgressBar
@export var _level_up_burst: ColorRect
@export var _level_up_color: Color = Color.WHITE
@export_group("Reveal")
@export var _damage_seconds: float = 0.0
## The time a whole bar takes to fill.
@export var _experience_seconds: float = 0.0
@export var _burst_seconds: float = 0.0

var _gain: ExperienceGain
var _damage: int = 0

func SetName(p_name: String) -> void:
	_name.text = p_name

func SetTexture(p_texture: Texture) -> void:
	_texture.texture = p_texture

func SetDamageDealt(p_damage: int, p_highest_damage: int) -> void:
	_damage = p_damage
	_damage_bar.max_value = maxi(1, p_highest_damage)
	_ShowDamage(p_damage)

## p_gain is null for a champion that gained nothing, which hides the experience bar.
func SetExperience(p_level: int, p_gain: ExperienceGain) -> void:
	_gain = p_gain
	_experience.visible = p_gain != null
	_ShowLevel(p_level)
	if p_gain != null:
		_experience_bar.value = p_gain.FillAt(p_gain.to_level).y
		if p_gain.HasLeveledUp():
			_MarkLevelUp()

func PlayReveal() -> void:
	var tween: Tween = create_tween()
	tween.tween_method(_ShowDamage, 0.0, float(_damage), _damage_seconds) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _gain == null:
		return
	_ShowLevel(_gain.from_level)
	_label_level.remove_theme_color_override("font_color")
	_frame.self_modulate = Color.WHITE
	_experience_bar.value = _gain.FillAt(_gain.from_level).x
	for level: int in range(_gain.from_level, _gain.to_level + 1):
		var fill: Vector2 = _gain.FillAt(level)
		tween.tween_property(_experience_bar, "value", fill.y, _experience_seconds * (fill.y - fill.x)).from(fill.x)
		if level < _gain.to_level:
			tween.tween_callback(_CelebrateLevel.bind(level + 1))

func _ShowDamage(p_damage: float) -> void:
	_damage_bar.value = p_damage
	_damage_label.text = str(roundi(p_damage))

func _ShowLevel(p_level: int) -> void:
	_label_level.text = tr("Level: {level}").format({"level": p_level})

func _MarkLevelUp() -> void:
	_label_level.add_theme_color_override("font_color", _level_up_color)
	_frame.self_modulate = _level_up_color

func _CelebrateLevel(p_level: int) -> void:
	_ShowLevel(p_level)
	_MarkLevelUp()
	create_tween().tween_method(_SetBurstProgress, 0.0, 1.0, _burst_seconds)

func _SetBurstProgress(p_progress: float) -> void:
	(_level_up_burst.material as ShaderMaterial).set_shader_parameter("progress", p_progress)
