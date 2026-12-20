class_name AdventureNodeUi extends Control

signal node_selected(p_node: NodeData)

const ICON_FIGHT := preload("res://Assets/Champ_Collector/Creatures/Tidal_Corsair/Tidal_Corsair_Stack_Steel.png")
const ICON_BOSS := preload("res://Assets/Adventure/Node_UI/Node_Icon_Boss.png")
const NODE_ICON_GAMBLE = preload("uid://ccshf1gvvumar")
const NODE_ICON_REST = preload("uid://bsn1u4nb0l2el")
const NODE_ICON_ESCALATE = preload("uid://bj0oacuyl1oti")
const NODE_ICON_QUIET := preload("res://Assets/Adventure/Node_UI/Node_Icon_Quiet.png")
const NODE_ICON_MINI_BOSS := preload("res://Assets/Adventure/Node_UI/Node_Icon_Mini_Boss.png")
const NODE_ICON_GAUNTLET := preload("res://Assets/Adventure/Node_UI/Node_Icon_Gauntlet.png")

@export var _icon: TextureRect
@export var _button: Button
## A preallocated ring; markers beyond it are not drawn.
@export var _stakes: Array[MarkerStake] = []
@export var _ring_radius: Vector2 = Vector2.ZERO
## Moves the ring's centre away from the node's centre.
@export var _ring_offset: Vector2 = Vector2.ZERO
@export var _drop_height: float = 0.0
@export var _drop_seconds: float = 0.0
@export var _shift_seconds: float = 0.0
@export var _crumble_cue: SoundCue

var _node_data: NodeData
var _stake_count: int = 0

func Init(p_node: NodeData, p_is_eligible: bool) -> void:
	_node_data = p_node
	# The state tint sits on the button, so the marker stakes keep their own colour.
	if p_node.is_complete:
		_button.modulate = Color(0.5, 0.5, 0.5, 1.0)
	elif p_is_eligible:
		_button.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		_button.modulate = Color(0.3, 0.3, 0.3, 0.6)
	_button.disabled = not p_is_eligible and not p_node.is_complete
	match p_node.node_type:
		NodeData.Node_Type.FIGHT:
			_icon.texture = ICON_FIGHT
		NodeData.Node_Type.BOSS:
			_icon.texture = ICON_BOSS
		NodeData.Node_Type.MINI_BOSS:
			_icon.texture = NODE_ICON_MINI_BOSS
		NodeData.Node_Type.GAUNTLET:
			_icon.texture = NODE_ICON_GAUNTLET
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

## One stake per danger marker, spaced evenly around the node.
func SetStakes(p_count: int) -> void:
	_stake_count = mini(p_count, _stakes.size())
	for index: int in _stakes.size():
		if index < _stake_count:
			_stakes[index].Place(_StakeTip(index, _stake_count), _StakeRotation(index, _stake_count))
		else:
			_stakes[index].hide()

## A new stake drops into its spot while the others shift to make room.
func AddStake() -> void:
	if _stake_count >= _stakes.size():
		return
	_stake_count += 1
	_ShiftStakes(_stake_count - 1)
	var newest: int = _stake_count - 1
	_stakes[newest].DropIn(_StakeTip(newest, _stake_count), _StakeRotation(newest, _stake_count),
			_drop_height, _drop_seconds)

## The newest p_count stakes crumble and the rest close the gap.
func CrumbleStakes(p_count: int) -> void:
	var kept: int = maxi(0, _stake_count - p_count)
	for index: int in range(kept, _stake_count):
		_stakes[index].Crumble()
	if kept < _stake_count:
		Audio_Handler.Play(_crumble_cue)
	_stake_count = kept
	_ShiftStakes(kept)

func _ShiftStakes(p_moved: int) -> void:
	for index: int in p_moved:
		_stakes[index].MoveTo(_StakeTip(index, _stake_count), _StakeRotation(index, _stake_count),
				_shift_seconds)

## Where a stake's tip goes so its body is centred on its spot on the ring, tip toward the node.
func _StakeTip(p_index: int, p_count: int) -> Vector2:
	var offset: Vector2 = MarkerStakeRing.Offset(p_index, p_count, _ring_radius)
	return _RingCenter() + offset - offset.normalized() * _stakes[p_index].size.y * 0.5

## Turns the stake, which points down unrotated, so its tip faces the ring's centre.
func _StakeRotation(p_index: int, p_count: int) -> float:
	var offset: Vector2 = MarkerStakeRing.Offset(p_index, p_count, _ring_radius)
	return (-offset).angle() - Vector2.DOWN.angle()

func _RingCenter() -> Vector2:
	return custom_minimum_size.max(size) * 0.5 + _ring_offset

func _on_button_pressed() -> void:
	if not _node_data.is_complete:
		node_selected.emit(_node_data)
