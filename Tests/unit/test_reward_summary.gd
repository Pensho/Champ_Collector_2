extends GutTest

func _MakeSummary() -> RewardSummaryUI:
	var summary: RewardSummaryUI = RewardSummaryUI.new()
	summary._label_heading = Label.new()
	summary.add_child(summary._label_heading)
	summary._label_experience = Label.new()
	summary._label_silver = Label.new()
	summary._label_supplies = Label.new()
	summary._h_box_container_items = HBoxContainer.new()
	summary.add_child(summary._label_experience)
	summary.add_child(summary._label_silver)
	summary.add_child(summary._label_supplies)
	summary.add_child(summary._h_box_container_items)
	add_child_autoqfree(summary)
	return summary


func test_duplicate_reagent_keys_collapse_but_distinct_rewards_keep_their_own_slots() -> void:
	var duplicates_summary: RewardSummaryUI = _MakeSummary()
	var duplicates: LootTable.DropResult = LootTable.DropResult.new()
	duplicates._reagents = ["Lesser_Tincture", "Lesser_Tincture"]
	duplicates_summary.SetRewards(duplicates)

	assert_eq(duplicates_summary._h_box_container_items.get_child_count(), 1)
	var slot: RewardItemSlotUI = duplicates_summary._h_box_container_items.get_child(0)
	assert_eq(slot._label_count.text, "2")

	var distinct_summary: RewardSummaryUI = _MakeSummary()
	var distinct: LootTable.DropResult = LootTable.DropResult.new()
	distinct._equipment.append(EquipmentPresetRegistry.Get("Scaled_Greaves").duplicate(true))
	distinct._reagents = ["Lesser_Tincture"]
	distinct._fortunes_favor[FortuneFavorTier.TierType.BONE] = 1
	distinct_summary.SetRewards(distinct)

	assert_eq(distinct_summary._h_box_container_items.get_child_count(), 3)
