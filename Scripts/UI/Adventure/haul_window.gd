## Lists a haul: Silver on top, then gear, Fortune's Favor and reagents in a scrollable grid.
## Serves both the backpack view during a run and the payout when the run ends.
class_name HaulWindow extends Control

signal closed

const SLOT_SCENE: PackedScene = preload("res://Scenes/ui/Post_Battle_Menu/Reward_Item_Slot.tscn")

@export var _label_title: Label
@export var _label_silver: Label
@export var _label_empty: Label
@export var _grid: GridContainer
@export var _button_close: Button
@export var _close_on_outside_click: bool = false

func _ready() -> void:
	_button_close.pressed.connect(Close)

func Show(p_contents: LootTable.DropResult, p_title: String, p_close_text: String) -> void:
	_label_title.text = p_title
	_button_close.text = p_close_text
	_label_silver.text = "Silver: %d" % p_contents._silver
	var slot_index: int = 0
	for equipment: EquipmentPreset in p_contents._equipment:
		_Slot(slot_index).ShowEquipment(equipment)
		slot_index += 1
	for tier: FortuneFavorTier.TierType in p_contents._fortunes_favor:
		if 0 < p_contents._fortunes_favor[tier]:
			_Slot(slot_index).ShowFortunesFavor(tier, p_contents._fortunes_favor[tier])
			slot_index += 1
	var reagent_counts: Dictionary[String, int] = {}
	for reagent_key: String in p_contents._reagents:
		reagent_counts[reagent_key] = reagent_counts.get(reagent_key, 0) + 1
	for reagent_key: String in reagent_counts:
		_Slot(slot_index).ShowReagent(reagent_key, reagent_counts[reagent_key])
		slot_index += 1
	for index: int in range(_grid.get_child_count()):
		(_grid.get_child(index) as Control).visible = index < slot_index
	_label_empty.visible = 0 == slot_index and 0 == p_contents._silver
	show()

func Close() -> void:
	hide()
	closed.emit()

## The grid holds a preallocated pool; a haul larger than the pool grows it, since a haul has no cap.
func _Slot(p_index: int) -> RewardItemSlotUI:
	while _grid.get_child_count() <= p_index:
		_grid.add_child(SLOT_SCENE.instantiate())
	return _grid.get_child(p_index) as RewardItemSlotUI

func _on_backdrop_gui_input(p_event: InputEvent) -> void:
	var click: InputEventMouseButton = p_event as InputEventMouseButton
	if _close_on_outside_click and click != null and click.pressed:
		Close()
