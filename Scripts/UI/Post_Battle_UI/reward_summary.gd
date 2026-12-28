class_name RewardSummaryUI extends Control

@export var _label_heading: Label
@export var _silver: Control
@export var _label_silver: Label
@export var _supplies: Control
@export var _label_supplies: Label
@export var _items: RewardItemRow
@export var _count_up_seconds: float = 0.0

func SetRewards(p_drop_result: LootTable.DropResult, p_heading: String = "") -> void:
	_label_heading.text = p_heading
	_label_heading.visible = not p_heading.is_empty()
	_silver.visible = 0 < p_drop_result._silver
	_label_silver.text = str(p_drop_result._silver)
	_supplies.visible = 0 < p_drop_result._supplies
	_label_supplies.text = str(p_drop_result._supplies)
	_items.SetItems(p_drop_result)

func PlayReveal() -> void:
	for label: Label in [_label_silver, _label_supplies]:
		create_tween().tween_method(
				func(p_amount: float) -> void: label.text = str(roundi(p_amount)),
				0.0, float(label.text), _count_up_seconds)
	_items.PlayReveal()
