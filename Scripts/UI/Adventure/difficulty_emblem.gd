class_name DifficultyEmblem extends TextureButton

enum State
{
	AVAILABLE,
	CHOSEN,
	LOCKED,
}

@export var _glyph: TextureRect
@export var _state_textures: Dictionary[State, Texture2D]
## How bright the glyph is in each state.
@export var _glyph_brightness: Dictionary[State, float]
@export var glyph_color: Color = Color.WHITE
@export var _locked_color: Color = Color.WHITE
@export var _hover_brightness: float = 1.0

func SetState(p_state: State) -> void:
	texture_normal = _state_textures[p_state]
	var color: Color = _locked_color if State.LOCKED == p_state else glyph_color
	var brightness: float = _glyph_brightness[p_state]
	_glyph.self_modulate = Color(color.r * brightness, color.g * brightness, color.b * brightness)

func _on_mouse_entered() -> void:
	modulate = Color(_hover_brightness, _hover_brightness, _hover_brightness)

func _on_mouse_exited() -> void:
	modulate = Color.WHITE
