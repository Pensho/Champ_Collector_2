class_name RewardSummaryUI extends Control

const REWARD_ITEM_SLOT_SCENE: PackedScene = preload("res://Scenes/ui/Post_Battle_Menu/Reward_Item_Slot.tscn")
const COUNT_UP_SECONDS: float = 0.8

@export var _label_heading: Label
@export var _label_experience: Label
@export var _label_silver: Label
@export var _label_supplies: Label
@export var _h_box_container_items: HBoxContainer
@export_group("Losses")
@export var _loss_tint: Color = Color.WHITE
@export var _loss_start_delay: float = 0.0
@export var _loss_tint_seconds: float = 0.0
@export var _loss_drop_distance: float = 0.0
@export var _loss_drop_seconds: float = 0.0
@export var _loss_stagger_seconds: float = 0.0
@export var _silver_count_down_seconds: float = 0.0

var _count_up_tween: Tween

func SetRewards(p_drop_result: LootTable.DropResult, p_heading: String = "Rewards") -> void:
	_label_heading.text = p_heading
	if _count_up_tween:
		_count_up_tween.kill()
		_count_up_tween = null
	_SetOptionalLabel(_label_experience, tr("Experience: {amount}"), p_drop_result._experience)
	_SetOptionalLabel(_label_silver, tr("Silver: {amount}"), p_drop_result._silver)
	_SetOptionalLabel(_label_supplies, tr("Supplies: {amount}"), p_drop_result._supplies)

	for child in _h_box_container_items.get_children():
		child.queue_free()

	for equipment in p_drop_result._equipment:
		_AddEquipmentSlot(equipment)
	for tier in p_drop_result._fortunes_favor.keys():
		_AddFortunesFavorSlot(tier, p_drop_result._fortunes_favor[tier])

	var reagent_counts: Dictionary[String, int] = {}
	for reagent_key in p_drop_result._reagents:
		reagent_counts[reagent_key] = reagent_counts.get(reagent_key, 0) + 1
	for reagent_key in reagent_counts.keys():
		_AddReagentSlot(reagent_key, reagent_counts[reagent_key])

	visible = (
			0 < p_drop_result._experience
			or 0 < p_drop_result._silver
			or 0 < p_drop_result._supplies
			or not p_drop_result._equipment.is_empty()
			or not reagent_counts.is_empty()
			or _HasAnyFortunesFavor(p_drop_result))

## What a lost battle took: the Supplies paid show first, then each lost item tints, drops and
## fades, then the haul's Silver counts down to p_haul_silver_left.
func ShowLosses(p_taken: LootTable.DropResult, p_haul_silver_left: int) -> void:
	SetRewards(p_taken, tr("Losses"))
	if _count_up_tween:
		_count_up_tween.kill()
	_label_supplies.text = tr("Supplies: {amount}").format({"amount": p_taken._supplies})
	var silver_before: int = p_haul_silver_left + p_taken._silver
	_SetCountedLabelText(silver_before, _label_silver, tr("Haul Silver: {amount}"))
	var slots: Array[Node] = _h_box_container_items.get_children().filter(
			func(p_slot: Node) -> bool: return not p_slot.is_queued_for_deletion())
	for index: int in slots.size():
		var slot: Control = slots[index] as Control
		var tween: Tween = slot.create_tween()
		tween.tween_interval(_loss_start_delay + index * _loss_stagger_seconds)
		tween.tween_property(slot, "modulate", _loss_tint, _loss_tint_seconds)
		tween.tween_property(slot, "position:y", _loss_drop_distance, _loss_drop_seconds).as_relative() \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(slot, "modulate:a", 0.0, _loss_drop_seconds)
	if 0 >= p_taken._silver:
		return
	_count_up_tween = create_tween()
	_count_up_tween.tween_interval(_loss_start_delay + slots.size() * _loss_stagger_seconds
			+ (_loss_tint_seconds + _loss_drop_seconds if not slots.is_empty() else 0.0))
	_count_up_tween.tween_method(_SetCountedLabelText.bind(_label_silver, tr("Haul Silver: {amount}")),
			float(silver_before), float(p_haul_silver_left), _silver_count_down_seconds)

func _HasAnyFortunesFavor(p_drop_result: LootTable.DropResult) -> bool:
	for tier in p_drop_result._fortunes_favor.keys():
		if(0 < p_drop_result._fortunes_favor[tier]):
			return true
	return false

func _SetOptionalLabel(p_label: Label, p_template: String, p_value: int) -> void:
	p_label.visible = 0 < p_value
	_SetCountedLabelText(0.0, p_label, p_template)
	if(not p_label.visible):
		return
	if(null == _count_up_tween):
		_count_up_tween = create_tween().set_parallel()
	_count_up_tween.tween_method(
			_SetCountedLabelText.bind(p_label, p_template), 0.0, float(p_value), COUNT_UP_SECONDS)

## p_template is translated already, with an {amount} placeholder.
func _SetCountedLabelText(p_value: float, p_label: Label, p_template: String) -> void:
	p_label.text = p_template.format({"amount": roundi(p_value)})

func _AddEquipmentSlot(p_equipment: EquipmentPreset) -> void:
	var slot: RewardItemSlotUI = REWARD_ITEM_SLOT_SCENE.instantiate()
	_h_box_container_items.add_child(slot)
	slot.ShowEquipment(p_equipment)

func _AddReagentSlot(p_reagent_key: String, p_count: int) -> void:
	var slot: RewardItemSlotUI = REWARD_ITEM_SLOT_SCENE.instantiate()
	_h_box_container_items.add_child(slot)
	slot.ShowReagent(p_reagent_key, p_count)

func _AddFortunesFavorSlot(p_tier: FortuneFavorTier.TierType, p_count: int) -> void:
	if(0 >= p_count):
		return
	var slot: RewardItemSlotUI = REWARD_ITEM_SLOT_SCENE.instantiate()
	_h_box_container_items.add_child(slot)
	slot.ShowFortunesFavor(p_tier, p_count)
