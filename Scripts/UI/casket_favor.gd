## One tier's Fortune's Favor standing in its compartment of the casket. Selecting it lets it
## rise out and float; spending it spins the needle and burns it away.
class_name CasketFavor extends TextureButton

@export var tier: FortuneFavorTier
@export var _count_label: Label
## Red: where the tablet glows. Green: the light that casts around it.
@export var _light_map: Texture2D
## Not a Control: those snap to whole pixels, which makes the slow floating jerk.
@export var _body: Node2D
@export var _tablet: TextureRect
@export var _needle: TextureRect
@export var _glow: ColorRect
@export var _motes: CPUParticles2D
@export var _burn_sparks: CPUParticles2D

@export_group("Rise")
@export var _rest_scale: float
## How far up the body moves from where it stands in the casket.
@export var _rise_height: float
@export var _rise_duration: float
@export var _float_distance: float
@export var _float_speed: float
@export var _rest_glow: float
@export var _raised_glow: float
## Strength of the light inside the tablet, where 1 is its strength when raised.
@export var _rest_power: float

@export_group("Needle")
@export var _rest_tremble_degrees: float
@export var _raised_tremble_degrees: float
@export var _tremble_speed: float

@export_group("Spending")
@export var _spin_turns: float
@export var _spin_duration: float
@export var _surge: float
@export var _burn_duration: float

@export_group("Empty")
@export var _empty_brightness: float

var _rest_position: Vector2
var _rest_angle: float
var _rise: float = 0.0
var _spin: float = 0.0
var _burned: float = 0.0
var _time: float = 0.0
var _is_empty: bool = false
var _rise_tween: Tween


func _ready() -> void:
	_rest_position = _body.position
	_rest_angle = _needle.rotation
	_time = randf() * TAU
	_tablet.material = _tablet.material.duplicate()
	_needle.material = _needle.material.duplicate()
	_glow.material = _glow.material.duplicate()
	(_tablet.material as ShaderMaterial).set_shader_parameter("light_map", _light_map)
	(_glow.material as ShaderMaterial).set_shader_parameter("size", _glow.size)
	_motes.color = tier.glow_color
	_burn_sparks.color = tier.glow_color
	_SetShaderParameter("glow_color", tier.glow_color)
	tooltip_text = tr("{tier} Fortune's Favor").format({"tier": FortuneFavorTier.TierName(tier.tier_type)})
	_Pose()


func _process(p_delta: float) -> void:
	_time += p_delta
	_Pose()


func SetCount(p_count: int) -> void:
	_is_empty = p_count < 1
	_count_label.text = str(p_count)
	_SetShaderParameter("brightness", _empty_brightness if _is_empty else 1.0)
	_motes.emitting = not _is_empty


func SetRaised(p_is_raised: bool) -> void:
	if(null != _rise_tween):
		_rise_tween.kill()
	_rise_tween = create_tween()
	_rise_tween.tween_property(self, "_rise", 1.0 if p_is_raised else 0.0, _rise_duration) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Finishes when the Favor is gone; ReturnToRest puts the next one in its place.
func Burn() -> void:
	var spin: Tween = create_tween().set_parallel()
	spin.tween_property(self, "_spin", _spin_turns * TAU, _spin_duration) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	spin.tween_method(_SetSurge, 0.0, _surge, _spin_duration)
	await spin.finished
	_burn_sparks.restart()
	_motes.emitting = false
	var burn: Tween = create_tween()
	burn.tween_method(_SetBurned, 0.0, 1.0, _burn_duration)
	await burn.finished


func ReturnToRest() -> void:
	if(null != _rise_tween):
		_rise_tween.kill()
	_rise = 0.0
	_spin = 0.0
	_SetSurge(0.0)
	_SetBurned(0.0)
	_motes.emitting = not _is_empty
	_Pose()


func _Pose() -> void:
	var bob: float = sin(_time * _float_speed) * _float_distance
	_body.position.y = _rest_position.y + (bob - _rise_height) * _rise
	_body.scale = Vector2.ONE * lerpf(_rest_scale, 1.0, _rise)
	var tremble_degrees: float = lerpf(_rest_tremble_degrees, _raised_tremble_degrees, _rise)
	var tremble: float = deg_to_rad(tremble_degrees) * sin(_time * _tremble_speed) * sin(_time * _tremble_speed * 0.37)
	_needle.rotation = _rest_angle + _spin + tremble
	_SetShaderParameter("power", 0.0 if _is_empty else lerpf(_rest_power, 1.0, _rise))
	var glow: float = 0.0 if _is_empty else lerpf(_rest_glow, _raised_glow, _rise)
	_glow.modulate = Color(tier.glow_color, glow * (1.0 - _burned))


func _SetSurge(p_surge: float) -> void:
	_SetShaderParameter("surge", p_surge)


func _SetBurned(p_burned: float) -> void:
	_burned = p_burned
	_SetShaderParameter("burned", p_burned)


func _SetShaderParameter(p_name: StringName, p_value: Variant) -> void:
	(_tablet.material as ShaderMaterial).set_shader_parameter(p_name, p_value)
	(_needle.material as ShaderMaterial).set_shader_parameter(p_name, p_value)
