class_name ToolTip extends Control

const KEYWORD_COLORS = preload("uid://bgywi0cu4mkig")
const TOOLTIP_SCENE = preload("uid://cne3qgmdo3t1u")
## How long the pointer must rest on the control before the tooltip appears.
const HOVER_DELAY: float = 0.5
const FADE_IN_TIME: float = 0.3
const FADE_OUT_TIME: float = 0.1
## Gap between the pointer and the panel, so the panel never sits under the pointer.
const CURSOR_OFFSET: Vector2 = Vector2(16, 16)

@export var title_text: String = "Item Title"
@export var description_text: String = "This is a detailed description that will wrap automatically."

## Item tooltips add a type line under the title and an implicit between two dividers, all centered.
var subtitle_text: String = ""
var implicit_text: String = ""
var center_text: bool = false

var active_tooltip: CanvasLayer
var _frame: PanelContainer
var _fade_tween: Tween
var _is_shown: bool = false

func SetItemText(p_title: String, p_item_text: ItemText) -> void:
	title_text = p_title
	subtitle_text = p_item_text.subtitle
	implicit_text = p_item_text.implicit
	description_text = p_item_text.body
	center_text = true

func ClearItemText() -> void:
	subtitle_text = ""
	implicit_text = ""
	center_text = false

## Top-left corner for a panel of p_panel_size shown beside the pointer: below-right of it,
## flipped to the other side of the pointer on an axis where it would leave the viewport.
static func PanelPosition(p_mouse: Vector2, p_panel_size: Vector2, p_viewport_size: Vector2) -> Vector2:
	var position_x: float = p_mouse.x + CURSOR_OFFSET.x
	if position_x + p_panel_size.x > p_viewport_size.x:
		position_x = p_mouse.x - CURSOR_OFFSET.x - p_panel_size.x
	var position_y: float = p_mouse.y + CURSOR_OFFSET.y
	if position_y + p_panel_size.y > p_viewport_size.y:
		position_y = p_mouse.y - CURSOR_OFFSET.y - p_panel_size.y
	return Vector2(maxf(position_x, 0.0), maxf(position_y, 0.0))

func _notification(p_what: int) -> void:
	if NOTIFICATION_VISIBILITY_CHANGED == p_what and not is_visible_in_tree():
		_HideImmediately()

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseMotion) or not is_visible_in_tree():
		return
	var is_over_me: bool = get_global_rect().has_point(get_global_mouse_position())
	if is_over_me and not _is_shown:
		_ShowToolTip()
	elif not is_over_me and _is_shown:
		_HideToolTip()

func _ShowToolTip() -> void:
	_is_shown = true
	if not active_tooltip:
		active_tooltip = TOOLTIP_SCENE.instantiate()
		active_tooltip.visible = false
		add_child(active_tooltip)
		_frame = active_tooltip.get_node("Frame")
		_frame.modulate.a = 0.0

	var box: String = "Frame/MainVisuals/MarginContainer/VBoxContainer/"
	var label_title: Label = active_tooltip.get_node(box + "Label_Title")
	label_title.text = title_text
	label_title.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_CENTER if center_text else HORIZONTAL_ALIGNMENT_LEFT)
	var label_subtitle: Label = active_tooltip.get_node(box + "Label_Subtitle")
	label_subtitle.text = subtitle_text
	label_subtitle.visible = not subtitle_text.is_empty()
	var label_implicit: RichTextLabel = active_tooltip.get_node(box + "RichTextLabel_Implicit")
	label_implicit.text = _Centered(KEYWORD_COLORS.ApplyKeywordColors(tr(implicit_text)))
	label_implicit.visible = not implicit_text.is_empty()
	var label_description: RichTextLabel = active_tooltip.get_node(box + "Label_Description")
	label_description.text = _Centered(KEYWORD_COLORS.ApplyKeywordColors(tr(description_text)))
	label_description.visible = not description_text.is_empty()
	active_tooltip.get_node(box + "ColorRect_Implicit_Divider").visible = (
			label_implicit.visible and label_description.visible)

	_KillFade()
	_fade_tween = create_tween()
	# Re-entering while the panel is still fading out brings it straight back.
	if not active_tooltip.visible:
		_fade_tween.tween_interval(HOVER_DELAY)
		_fade_tween.tween_callback(_PlaceAndReveal)
	_fade_tween.tween_property(_frame, "modulate:a", 1.0, FADE_IN_TIME).set_trans(
			Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

func _PlaceAndReveal() -> void:
	# Shrink to the new text before measuring, so a shorter tooltip doesn't keep the last size.
	_frame.reset_size()
	_frame.position = PanelPosition(
			get_viewport().get_mouse_position(), _frame.size, get_viewport().get_visible_rect().size)
	active_tooltip.visible = true

func _HideToolTip() -> void:
	_is_shown = false
	if not active_tooltip:
		return
	_KillFade()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_frame, "modulate:a", 0.0, FADE_OUT_TIME).set_trans(
			Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	_fade_tween.tween_callback(active_tooltip.hide)

func _HideImmediately() -> void:
	_is_shown = false
	_KillFade()
	if active_tooltip:
		_frame.modulate.a = 0.0
		active_tooltip.hide()

func _KillFade() -> void:
	if _fade_tween:
		_fade_tween.kill()

func _Centered(p_text: String) -> String:
	return "[center]" + p_text + "[/center]" if center_text else p_text
