extends GutTest

const GEAR_PATH: String = "res://Data/Item_Presets/Briar_Staff.tres"

var _haul: AdventureHaul

func before_each() -> void:
	_haul = AdventureHaul.new()

func _Drop() -> LootTable.DropResult:
	var drop := LootTable.DropResult.new()
	drop._silver = 30
	drop._experience = 50
	drop._supplies = 3
	drop._reagents = ["Sigil_Speed_Uncommon", "Sigil_Speed_Uncommon"]
	drop._fortunes_favor = {FortuneFavorTier.TierType.BONE: 1}
	var gear: EquipmentPreset = (load(GEAR_PATH) as EquipmentPreset).duplicate(true)
	gear._rarity = Types.Rarity.Rare
	gear._attributes[Types.Attribute.Attack] = 7
	drop._equipment = [gear]
	return drop

func test_add_takes_loot_but_not_experience_or_supplies() -> void:
	_haul.Add(_Drop())
	_haul.Add(_Drop())
	assert_eq(_haul.contents._silver, 60)
	assert_eq(_haul.contents._equipment.size(), 2)
	assert_eq(_haul.contents._reagents.size(), 4)
	assert_eq(_haul.contents._fortunes_favor[FortuneFavorTier.TierType.BONE], 2)
	assert_eq(_haul.contents._experience, 0, "Experience pays at once.")
	assert_eq(_haul.contents._supplies, 0, "Supplies pay at once.")
	assert_eq(_haul.ItemCount(), 4, "Two gear, one reagent stack and one Favor stack.")

func test_pay_out_moves_everything_and_empties_the_haul() -> void:
	var resources := ResourceHandler.new()
	var items := ItemCollection.new()
	var reagents := ReagentCollection.new()
	_haul.Add(_Drop())

	var paid: LootTable.DropResult = _haul.PayOut(resources, items, reagents)

	assert_eq(resources._silver, 30)
	assert_eq(resources._fortunes_favor[FortuneFavorTier.TierType.BONE], 1)
	assert_eq(items.Size(), 1)
	assert_eq(reagents.GetCount("Sigil_Speed_Uncommon"), 2)
	assert_eq(paid._silver, 30, "The paid contents are returned for the payout window.")
	assert_eq(_haul.ItemCount(), 0)
	assert_eq(_haul.contents._silver, 0)
	resources.free()
	for equipment: Equipment in items._items.values():
		equipment.free()
	items.free()
	reagents.free()

func test_haul_survives_a_json_save_round_trip_on_the_adventure_state() -> void:
	var state := AdventureState.new()
	state.haul.Add(_Drop())
	var json_data: Dictionary = JSON.parse_string(JSON.stringify(state.Serialize()))

	var restored := AdventureState.new()
	restored.Deserialize(json_data)

	var contents: LootTable.DropResult = restored.haul.contents
	assert_eq(contents._silver, 30)
	assert_eq(contents._reagents.size(), 2)
	assert_eq(contents._fortunes_favor[FortuneFavorTier.TierType.BONE], 1)
	assert_eq(contents._equipment.size(), 1)
	assert_eq(contents._equipment[0]._preset_path, GEAR_PATH)
	assert_eq(contents._equipment[0]._rarity, Types.Rarity.Rare)
	assert_eq(contents._equipment[0]._attributes[Types.Attribute.Attack], 7)
