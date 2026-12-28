## What a lost battle took: Supplies and, when those ran short, a part of the Haul.
class_name LossSummaryUI extends Control

@export var _label_supplies_total: Label
@export var _label_supplies_lost: Label
@export var _haul: Control
@export var _silver: Control
@export var _label_silver_lost: Label
@export var _items: RewardItemRow
@export var _none_left_color: Color = Color.WHITE

func SetLosses(p_taken: LootTable.DropResult, p_supplies_left: int) -> void:
	_label_supplies_lost.text = "-%d" % p_taken._supplies
	_label_supplies_lost.visible = 0 < p_taken._supplies
	_label_supplies_total.text = str(p_supplies_left)
	if 0 >= p_supplies_left:
		_label_supplies_total.add_theme_color_override("font_color", _none_left_color)
	_items.SetItems(p_taken)
	_silver.visible = 0 < p_taken._silver
	_label_silver_lost.text = "-%d" % p_taken._silver
	_haul.visible = _silver.visible or 0 < _items.get_child_count()

func PlayReveal() -> void:
	_items.PlayReveal()
