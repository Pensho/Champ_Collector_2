class_name BiomeSelectionPanel extends Control

signal pressed(p_panel: BiomeSelectionPanel)
signal hover_changed(p_panel: BiomeSelectionPanel, p_is_hovered: bool)
signal difficulty_pressed(p_difficulty: int)
signal start_pressed

const GRAYSCALE_SHADER = preload("res://Assets/Champ_Collector/Shaders/UI_Shaders/grayscale.gdshader")
const SELECTION_TWEEN_SECONDS: float = 0.2

@export var _texture_button: TextureButton
@export var _label_name: Label
@export var _choice: Control
@export var _difficulty_board: DifficultyBoard

var _panel_material: ShaderMaterial
var _grayscale_tween: Tween
var _grayscale_amount: float = 1.0

func _ready() -> void:
	_panel_material = ShaderMaterial.new()
	_panel_material.shader = GRAYSCALE_SHADER
	_panel_material.set_shader_parameter("grayscale_amount", _grayscale_amount)
	_texture_button.material = _panel_material

func Populate(p_adventure: AdventureData) -> void:
	_texture_button.texture_normal = main.GetInstance()._asset_cache.Get(
			p_adventure.selection_texture_path) as Texture2D
	_label_name.text = p_adventure.display_name

func ShowDifficulty(p_chosen: int, p_unlocked: int) -> void:
	_difficulty_board.Show(p_chosen, p_unlocked)

## Only the selected panel offers a difficulty and Start.
func SetSelected(p_is_selected: bool) -> void:
	_choice.visible = p_is_selected
	var target: float = 0.0 if p_is_selected else 1.0
	if _grayscale_tween:
		_grayscale_tween.kill()
	_grayscale_tween = create_tween()
	_grayscale_tween.tween_method(_SetGrayscaleAmount, _grayscale_amount, target, SELECTION_TWEEN_SECONDS)

func _SetGrayscaleAmount(p_amount: float) -> void:
	_grayscale_amount = p_amount
	_panel_material.set_shader_parameter("grayscale_amount", p_amount)

func SetInteractive(p_is_interactive: bool) -> void:
	_texture_button.disabled = not p_is_interactive

func _on_texture_button_mouse_entered() -> void:
	hover_changed.emit(self, true)

func _on_texture_button_mouse_exited() -> void:
	hover_changed.emit(self, false)

func _on_texture_button_pressed() -> void:
	pressed.emit(self)

func _on_difficulty_board_pressed(p_difficulty: int) -> void:
	difficulty_pressed.emit(p_difficulty)

func _on_button_start_pressed() -> void:
	start_pressed.emit()
