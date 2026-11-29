## A message shown once in a battle. The battle waits on dismissed before it continues.
class_name InfoBox extends Control

signal dismissed

@export var _label: Label

var _text: String = ""


func Init(p_text: String) -> void:
	_text = p_text
	hide()


## Shows the text unless it is empty or was already shown. Returns whether it is showing.
func ShowOnce() -> bool:
	if(_text.is_empty()):
		return false
	_label.text = _text
	_text = ""
	show()
	return true


func _on_dismiss_pressed() -> void:
	hide()
	dismissed.emit()
