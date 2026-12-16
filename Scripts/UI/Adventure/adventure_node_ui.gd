class_name AdventureNodeUi extends Control

signal node_selected(p_node: NodeData)

const ICON_FIGHT := preload("res://Assets/Champ_Collector/Creatures/Tidal_Corsair/Tidal_Corsair_Stack_Steel.png")
const ICON_BOSS := preload("res://Assets/Adventure/Node_UI/Node_Icon_Boss.png")
const NODE_ICON_GAMBLE = preload("uid://ccshf1gvvumar")
const NODE_ICON_REST = preload("uid://bsn1u4nb0l2el")
const NODE_ICON_ESCALATE = preload("uid://bj0oacuyl1oti")
const NODE_ICON_QUIET := preload("res://Assets/Adventure/Node_UI/Node_Icon_Hint.png")

@export var _icon: TextureRect
@export var _button: Button
@export var _danger_badge: Control
@export var _label_danger_count: Label

var _node_data: NodeData

func Init(p_node: NodeData, p_is_eligible: bool) -> void:
	_node_data = p_node
	# Modulate to indicate state
	if p_node.is_complete:
		modulate = Color(0.5, 0.5, 0.5, 1.0)
	elif p_is_eligible:
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		modulate = Color(0.3, 0.3, 0.3, 0.6)
	_button.disabled = not p_is_eligible and not p_node.is_complete
	match p_node.node_type:
		NodeData.Node_Type.FIGHT:
			_icon.texture = ICON_FIGHT
		NodeData.Node_Type.BOSS, NodeData.Node_Type.MINI_BOSS, NodeData.Node_Type.GAUNTLET:
			_icon.texture = ICON_BOSS
		NodeData.Node_Type.REST_STOP:
			_icon.texture = NODE_ICON_REST
		NodeData.Node_Type.GAMBLE:
			_icon.texture = NODE_ICON_GAMBLE
		NodeData.Node_Type.ESCALATE:
			_icon.texture = NODE_ICON_ESCALATE
		NodeData.Node_Type.QUIET:
			_icon.texture = NODE_ICON_QUIET
		NodeData.Node_Type.UNIQUE:
			_icon.texture = (p_node.scene_context as ContextUnique).icon

## Shows how many danger markers the node holds; a pulse points out a newly marked node.
func SetDanger(p_count: int, p_pulse: bool) -> void:
	_danger_badge.visible = 0 < p_count
	_label_danger_count.text = str(p_count)
	if p_pulse:
		_danger_badge.pivot_offset = _danger_badge.size * 0.5
		var tween: Tween = create_tween().set_loops(3)
		tween.tween_property(_danger_badge, "scale", Vector2(1.6, 1.6), 0.25)
		tween.tween_property(_danger_badge, "scale", Vector2.ONE, 0.25)

func _on_button_pressed() -> void:
	if not _node_data.is_complete:
		node_selected.emit(_node_data)
