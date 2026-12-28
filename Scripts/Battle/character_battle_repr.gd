class_name CharacterRepresentation extends Node2D

signal battle_target_selected(p_target_ID: int)

const TRAIT_UI_ELEMENT_BLANK = preload("uid://cdwqpx4sgt42a")

## Size of the character sprite in this scene. The node's own position is the sprite's
## top-left, so the ground contact sits a full sprite height below it.
const SPRITE_SIZE: Vector2 = Vector2(250.0, 250.0)

@export var _button_target: Button
@export var _trait_icons: Array[TextureRect]
@export var _trait_tooltips: Array[ToolTip]
@export var _target_ID: int = -1
@export var _status_effect_textures: Array[TextureRect]
@export var _status_effect_tooltips: Array[ToolTip]
@export var _status_effect_stack_labels: Array[Label]

var _status_effect: Dictionary[int, int]
var _status_effect_counter: int = 0

@warning_ignore_start("unused_private_class_variable")
@onready var _character_texture: TextureRect = $Sprite_Pivot/TextureRect
@onready var _lifebar: ProgressBar = $ProgressBar
@onready var _damage_trail_bar: DamageTrailBar = $DamageTrailBar
@onready var _lifebar_text: Label = $Label
@onready var _barrier_bar: ProgressBar = $BarrierBar
@onready var _level: Label = $ColorRect/Label
@onready var _visual_effects: CharacterVisualEffects = $VisualEffects
@onready var _sprite_animator: CharacterSpriteAnimator = $SpriteAnimator
@warning_ignore_restore("unused_private_class_variable")

func TargetButton() -> Button:
	return _button_target

func _on_button_target_pressed() -> void:
	battle_target_selected.emit(_target_ID)

## Where this character meets the ground, in global space — the point floor clutter keeps
## clear of. Scale matters here because bosses are scaled up.
func FootPosition() -> Vector2:
	return global_position + Vector2(SPRITE_SIZE.x * 0.5, SPRITE_SIZE.y) * scale

func CenterPosition() -> Vector2:
	return global_position + SPRITE_SIZE * 0.5 * scale

func TopPosition() -> Vector2:
	return global_position + Vector2(SPRITE_SIZE.x * 0.5, 0.0) * scale

## Where an effect scene anchored on this character as the target starts.
func TargetAnchorPosition(p_anchor: SkillEffectScene.Anchor) -> Vector2:
	match p_anchor:
		SkillEffectScene.Anchor.Target_Feet:
			return FootPosition()
		SkillEffectScene.Anchor.Target_Top:
			return TopPosition()
	return CenterPosition()

func AddStatusEffect(
		p_effect_texture: Texture,
		p_duration: int,
		p_stacks: int,
		p_title: String,
		p_description: String) -> int:
	for slot in _status_effect_textures.size():
		if (not _status_effect_textures[slot].is_visible_in_tree()):
			_status_effect_textures[slot].texture = p_effect_texture
			_status_effect[_status_effect_counter] = slot
			_status_effect_counter += 1
			_status_effect_textures[slot].show()
			SetStatusEffectDuration(_status_effect_counter - 1, p_duration)
			_SetStatusEffectStacks(slot, p_stacks)
			_status_effect_tooltips[slot].title_text = p_title
			_status_effect_tooltips[slot].description_text = p_description
			return _status_effect_counter - 1
	print("character_battle_repr.gd/AddStatusEffect: Failed to add status effect!")
	return -1

func SetStatusEffectDuration(p_effect_ID: int, p_duration: int) -> void:
	if(_status_effect.has(p_effect_ID)):
		var duration_label: Label = _status_effect_textures[_status_effect[p_effect_ID]].get_child(0)
		duration_label.text = str(p_duration) if p_duration > 0 else ""
	else:
		print("No status effect found at ID: ", p_effect_ID)

func UpdateStatusEffect(
		p_effect_ID: int, p_duration: int, p_stacks: int, p_title: String, p_description: String) -> void:
	if(not _status_effect.has(p_effect_ID)):
		print("No status effect found at ID: ", p_effect_ID)
		return
	var slot: int = _status_effect[p_effect_ID]
	SetStatusEffectDuration(p_effect_ID, p_duration)
	_SetStatusEffectStacks(slot, p_stacks)
	_status_effect_tooltips[slot].title_text = p_title
	_status_effect_tooltips[slot].description_text = p_description

func _SetStatusEffectStacks(p_slot: int, p_stacks: int) -> void:
	_status_effect_stack_labels[p_slot].text = str(p_stacks) if p_stacks > 0 else ""

func RemoveStatusEffects(p_effect_IDs: Array[int]) -> void:
	for effect_ID in p_effect_IDs:
		_status_effect_textures[_status_effect[effect_ID]].hide()

func ClearAllStatusEffects() -> void:
	for text_rect in _status_effect_textures:
		if(null != text_rect.texture):
			text_rect.texture = null
			text_rect.hide()

func SetTraitElement(p_texture: Texture, p_slot: int) -> void:
	if(p_slot < 0 or p_slot >= _trait_icons.size()):
		print("Trying to draw character_repr trait elements out of range; ", p_slot)
	_trait_icons[p_slot].texture = p_texture
	_trait_icons[p_slot].show()

func RemoveTraitElement(p_slot: int) -> void:
	if(p_slot < 0 or p_slot >= _trait_icons.size()):
		print("Trying to draw character_repr trait elements out of range; ", p_slot)
	_trait_icons[p_slot].hide()

func SetBlankTraitElement(p_slot: int) -> void:
	if(p_slot < 0 or p_slot >= _trait_icons.size()):
		print("Trying to draw character_repr trait elements out of range; ", p_slot)
	_trait_icons[p_slot].texture = TRAIT_UI_ELEMENT_BLANK
	_trait_icons[p_slot].show()

func SetTraitElementToolTip(p_title: String, p_body: String, p_slot: int) -> void:
	if(p_slot < 0 or p_slot >= _trait_icons.size()):
		print("Trying to draw character_repr trait elements out of range; ", p_slot)
	_trait_tooltips[p_slot].title_text = p_title
	_trait_tooltips[p_slot].description_text = p_body

func GetVisualEffects() -> CharacterVisualEffects:
	return _visual_effects

func GetSpriteAnimator() -> CharacterSpriteAnimator:
	return _sprite_animator

## Leaves only the character itself and its visual effects.
func HideInterface() -> void:
	for child: Node in get_children():
		if child is Control:
			child.hide()

# Reads the bars rather than live state, so it shows what has been presented so far.
func RefreshHealthText() -> void:
	var has_barrier: bool = _barrier_bar.visible and _barrier_bar.value > 0
	var shown_bar: ProgressBar = _barrier_bar if has_barrier else _lifebar
	_lifebar_text.text = str(int(shown_bar.value))

func ScaleArt(p_scale: Vector2) -> void:
	_sprite_animator.SetBaseScale(p_scale)
	_visual_effects.SetEchoScale(p_scale)
	_visual_effects.SetPhasePulseScale(p_scale)
	_visual_effects.SetArtScale(p_scale)
