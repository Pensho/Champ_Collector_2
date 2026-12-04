class_name RewardSummaryUI extends Control

const REWARD_ITEM_SLOT_SCENE: PackedScene = preload("res://Scenes/ui/Post_Battle_Menu/Reward_Item_Slot.tscn")
const FORTUNES_FAVOR_ICONS: Dictionary[FortuneFavorTier.TierType, Texture2D] = {
	FortuneFavorTier.TierType.BONE: ResourceHandler.FORTUNES_FAVOR_BONE_1,
	FortuneFavorTier.TierType.BRASS: ResourceHandler.FORTUNES_FAVOR_BRASS_1,
	FortuneFavorTier.TierType.PARCHMENT: ResourceHandler.FORTUNES_FAVOR_PARCHMENT_1,
}
const COUNT_UP_SECONDS: float = 0.8

@export var _label_experience: Label
@export var _label_silver: Label
@export var _label_supplies: Label
@export var _h_box_container_items: HBoxContainer

var _count_up_tween: Tween

func SetRewards(p_drop_result: LootTable.DropResult) -> void:
	if _count_up_tween:
		_count_up_tween.kill()
		_count_up_tween = null
	_SetOptionalLabel(_label_experience, "Experience: ", p_drop_result._experience)
	_SetOptionalLabel(_label_silver, "Silver: ", p_drop_result._silver)
	_SetOptionalLabel(_label_supplies, "Supplies: ", p_drop_result._supplies)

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

func _HasAnyFortunesFavor(p_drop_result: LootTable.DropResult) -> bool:
	for tier in p_drop_result._fortunes_favor.keys():
		if(0 < p_drop_result._fortunes_favor[tier]):
			return true
	return false

func _SetOptionalLabel(p_label: Label, p_prefix: String, p_value: int) -> void:
	p_label.visible = 0 < p_value
	_SetCountedLabelText(0.0, p_label, p_prefix)
	if(not p_label.visible):
		return
	if(null == _count_up_tween):
		_count_up_tween = create_tween().set_parallel()
	_count_up_tween.tween_method(
			_SetCountedLabelText.bind(p_label, p_prefix), 0.0, float(p_value), COUNT_UP_SECONDS)

func _SetCountedLabelText(p_value: float, p_label: Label, p_prefix: String) -> void:
	p_label.text = p_prefix + str(roundi(p_value))

func _AddEquipmentSlot(p_equipment: EquipmentPreset) -> void:
	var slot: RewardItemSlotUI = REWARD_ITEM_SLOT_SCENE.instantiate()
	_h_box_container_items.add_child(slot)
	slot.SetTexture(TextureCache.Get(p_equipment._texture_path))
	slot.SetCount("")
	slot.SetItemToolTip(
			p_equipment._name + " (" + Types.RarityName(p_equipment._rarity) + ")",
			ItemText.ForPreset(p_equipment, p_equipment._item_type, p_equipment._rarity, p_equipment._attributes))

func _AddReagentSlot(p_reagent_key: String, p_count: int) -> void:
	var reagent: ReagentData = ReagentRegistry.Get(p_reagent_key)
	var slot: RewardItemSlotUI = REWARD_ITEM_SLOT_SCENE.instantiate()
	_h_box_container_items.add_child(slot)
	slot.SetTexture(reagent.icon)
	slot.SetCount(str(p_count))
	slot.SetToolTip(reagent.display_name, reagent.description)

func _AddFortunesFavorSlot(p_tier: FortuneFavorTier.TierType, p_count: int) -> void:
	if(0 >= p_count):
		return
	var slot: RewardItemSlotUI = REWARD_ITEM_SLOT_SCENE.instantiate()
	_h_box_container_items.add_child(slot)
	slot.SetTexture(FORTUNES_FAVOR_ICONS[p_tier])
	slot.SetCount(str(p_count))
	slot.SetToolTip(FortuneFavorTier.TierType.keys()[p_tier], "Used to recruit new champions.")
