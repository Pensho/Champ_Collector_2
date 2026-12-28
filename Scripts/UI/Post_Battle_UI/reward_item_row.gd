## The items of a drop, one slot each; equal reagents share a slot.
class_name RewardItemRow extends HBoxContainer

const REWARD_ITEM_SLOT_SCENE: PackedScene = preload("res://Scenes/ui/Post_Battle_Menu/Reward_Item_Slot.tscn")

@export var _reveal_stagger_seconds: float = 0.0
@export var _reveal_seconds: float = 0.0

func SetItems(p_drop_result: LootTable.DropResult) -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	for equipment: EquipmentPreset in p_drop_result._equipment:
		_AddSlot().ShowEquipment(equipment)
	for tier: FortuneFavorTier.TierType in p_drop_result._fortunes_favor:
		if 0 < p_drop_result._fortunes_favor[tier]:
			_AddSlot().ShowFortunesFavor(tier, p_drop_result._fortunes_favor[tier])
	var reagent_counts: Dictionary[String, int] = {}
	for reagent_key: String in p_drop_result._reagents:
		reagent_counts[reagent_key] = reagent_counts.get(reagent_key, 0) + 1
	for reagent_key: String in reagent_counts:
		_AddSlot().ShowReagent(reagent_key, reagent_counts[reagent_key])

func PlayReveal() -> void:
	for index: int in get_child_count():
		var slot: Control = get_child(index) as Control
		slot.modulate.a = 0.0
		var tween: Tween = slot.create_tween()
		tween.tween_interval(index * _reveal_stagger_seconds)
		tween.tween_property(slot, "modulate:a", 1.0, _reveal_seconds)

func _AddSlot() -> RewardItemSlotUI:
	var slot: RewardItemSlotUI = REWARD_ITEM_SLOT_SCENE.instantiate()
	add_child(slot)
	return slot
