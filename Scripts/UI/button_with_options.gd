class_name ButtonWithOptions extends Control

const KEYWORD_COLORS = preload("uid://bgywi0cu4mkig")
const DESTRUCTIVE_COLOR: Color = Color(1.0, 0.4, 0.4)

## Shown only for an item: its type line, and its implicit between two separators.
@export var _label_subtitle: Label
@export var _rich_text_label_implicit: RichTextLabel
@export var _separator_implicit: HSeparator

@onready var base_rect: ColorRect = $ColorRect

@onready var button_left: Button = $ColorRect/MarginContainer/VBoxContainer/HBoxContainer_Buttons/Button_Left
@onready var button_middle: Button = $ColorRect/MarginContainer/VBoxContainer/HBoxContainer_Buttons/Button_Middle
@onready var button_upgrade: Button = $ColorRect/MarginContainer/VBoxContainer/HBoxContainer_Buttons/Button_Upgrade

@onready var label_title: Label = $ColorRect/MarginContainer/VBoxContainer/Label_Title
@onready var rich_text_label_info: RichTextLabel = $ColorRect/MarginContainer/VBoxContainer/RichTextLabel_Info

func SetText(p_title: String, p_body: String) -> void:
	label_title.text = p_title
	rich_text_label_info.text = _apply_keyword_colors(tr(p_body))
	_label_subtitle.visible = false
	_rich_text_label_implicit.visible = false
	_separator_implicit.visible = false

func SetItemText(p_title: String, p_item_text: ItemText) -> void:
	label_title.text = p_title
	_label_subtitle.text = p_item_text.subtitle
	_label_subtitle.visible = not p_item_text.subtitle.is_empty()
	_rich_text_label_implicit.text = "[center]" + _apply_keyword_colors(p_item_text.implicit) + "[/center]"
	_rich_text_label_implicit.visible = not p_item_text.implicit.is_empty()
	_separator_implicit.visible = _rich_text_label_implicit.visible
	rich_text_label_info.text = "[center]" + _apply_keyword_colors(p_item_text.body) + "[/center]"

func SetLeftButton(p_name: String, p_func_ptr: Callable, p_color: Color = Color.TRANSPARENT) -> void:
	_disconnect_all(button_left, "pressed")
	button_left.text = p_name
	if(!p_func_ptr.is_null()):
		button_left.connect("pressed", p_func_ptr)
	_ApplyFontColor(button_left, p_color)
	button_left.show()

func SetMiddleButton(p_name: String, p_func_ptr: Callable, p_color: Color = Color.TRANSPARENT) -> void:
	_disconnect_all(button_middle, "pressed")
	button_middle.text = p_name
	if(!p_func_ptr.is_null()):
		button_middle.connect("pressed", p_func_ptr)
	_ApplyFontColor(button_middle, p_color)
	button_middle.show()

func SetUpgradeButton(p_name: String, p_func_ptr: Callable, p_color: Color = Color.TRANSPARENT) -> void:
	_disconnect_all(button_upgrade, "pressed")
	button_upgrade.text = p_name
	if(!p_func_ptr.is_null()):
		button_upgrade.connect("pressed", p_func_ptr)
	_ApplyFontColor(button_upgrade, p_color)
	button_upgrade.show()

## Transparent keeps the theme's color.
func _ApplyFontColor(p_button: Button, p_color: Color) -> void:
	if p_color == Color.TRANSPARENT:
		p_button.remove_theme_color_override("font_color")
	else:
		p_button.add_theme_color_override("font_color", p_color)

func HideLeftButton() -> void:
	_disconnect_all(button_left, "pressed")
	button_left.hide()

func HideMiddleButton() -> void:
	_disconnect_all(button_middle, "pressed")
	button_middle.hide()

func _disconnect_all(p_button: Button, p_signal_name: String) -> void:
	for connection in p_button.get_signal_connection_list(p_signal_name):
		p_button.disconnect(p_signal_name, connection["callable"])

func _on_cancel_pressed() -> void:
	self.hide()

func GetSize() -> Vector2:
	return Vector2(base_rect.get_rect().size.x, base_rect.get_rect().size.y)

func SetSize(p_width: int, p_height: int) -> void:
	base_rect.size.x = p_width
	base_rect.size.y = p_height

func _apply_keyword_colors(original_text: String) -> String:
	var regex: RegEx = RegEx.new()
	var processed_text: String = KEYWORD_COLORS.Resolve(original_text)

	regex.compile("\\+(\\d+(?:[.,]\\d+)?)")
	processed_text = regex.sub(processed_text, "+[color=#44FF44]$1[/color]", true)

	regex.compile("-(\\d+(?:[.,]\\d+)?)")
	processed_text = regex.sub(processed_text, "-[color=#FF4444]$1[/color]", true)

	# The lookbehind skips numbers already inside a color tag, and the decimals of those numbers
	regex.compile("(?<![\\]\\d.,])\\b(\\d+(?:[.,]\\d+)?)\\b")
	processed_text = regex.sub(processed_text, "[color=#FFD700]$1[/color]", true)

	return processed_text
