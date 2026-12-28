extends GutTest

func _MakeRow() -> RewardItemRow:
	return add_child_autoqfree(RewardItemRow.new())


func test_duplicate_reagent_keys_collapse_but_distinct_rewards_keep_their_own_slots() -> void:
	var duplicates_row: RewardItemRow = _MakeRow()
	var duplicates: LootTable.DropResult = LootTable.DropResult.new()
	duplicates._reagents = ["Lesser_Tincture", "Lesser_Tincture"]
	duplicates_row.SetItems(duplicates)

	assert_eq(duplicates_row.get_child_count(), 1)
	var slot: RewardItemSlotUI = duplicates_row.get_child(0)
	assert_eq(slot._label_count.text, "2")

	var distinct_row: RewardItemRow = _MakeRow()
	var distinct: LootTable.DropResult = LootTable.DropResult.new()
	distinct._equipment.append(EquipmentPresetRegistry.Get("Scaled_Greaves").duplicate(true))
	distinct._reagents = ["Lesser_Tincture"]
	distinct._fortunes_favor[FortuneFavorTier.TierType.BONE] = 1
	distinct_row.SetItems(distinct)

	assert_eq(distinct_row.get_child_count(), 3)


func test_a_loss_mentions_the_haul_only_when_something_was_taken_from_it() -> void:
	var summary: LossSummaryUI = load("res://Scenes/ui/Post_Battle_Menu/Loss_Summary.tscn").instantiate()
	add_child_autoqfree(summary)
	var taken: LootTable.DropResult = LootTable.DropResult.new()
	taken._supplies = 10
	summary.SetLosses(taken, 14)
	assert_false(summary._haul.visible, "Paying in full leaves the Haul alone.")
	assert_eq(summary._label_supplies_lost.text, "-10")
	assert_eq(summary._label_supplies_total.text, "14")

	taken._reagents = ["Lesser_Tincture"]
	summary.SetLosses(taken, 0)
	assert_true(summary._haul.visible)


func test_a_loss_without_supplies_to_take_shows_only_what_is_left() -> void:
	var summary: LossSummaryUI = load("res://Scenes/ui/Post_Battle_Menu/Loss_Summary.tscn").instantiate()
	add_child_autoqfree(summary)
	summary.SetLosses(LootTable.DropResult.new(), 0)

	assert_false(summary._label_supplies_lost.visible)
	assert_eq(summary._label_supplies_total.text, "0")
