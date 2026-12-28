## One place in the team: the champion's full figure, or an empty place.
class_name ChosenChampionPanel extends Control

signal pressed(p_panel: ChosenChampionPanel)

@export var _filled: Control
@export var _empty: Control
@export var _figure: TextureRect
@export var _label_name: Label
@export var _label_level: Label
@export var _button: Button

func _ready() -> void:
	_button.pressed.connect(func() -> void: pressed.emit(self))

func ShowChampion(p_character: Character) -> void:
	_figure.texture = TextureCache.Get(p_character._texture)
	_label_name.text = p_character._name
	_label_level.text = str(p_character._level)
	_filled.show()
	_empty.hide()

func Clear() -> void:
	_figure.texture = null
	_filled.hide()
	_empty.show()
