class_name RarityFrame extends Control

## An item's picture, framed in its rarity's color once it has one.

@export var _background: ColorRect
@export var _backdrop: ColorRect
@export var _picture: TextureRect
@export var _frame: TextureRect

func SetPicture(p_texture: Texture2D) -> void:
	_picture.texture = p_texture

func SetRarity(p_rarity: Types.Rarity) -> void:
	_backdrop.material.set_shader_parameter("rarity_color", RarityColors.GetFill(p_rarity))
	_frame.self_modulate = RarityColors.GetFrame(p_rarity)
	_ShowFrame(true)

func ClearRarity() -> void:
	_ShowFrame(false)

func _ShowFrame(p_shown: bool) -> void:
	_background.visible = p_shown
	_backdrop.visible = p_shown
	_frame.visible = p_shown
