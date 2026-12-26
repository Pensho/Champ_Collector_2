extends GutTest

func test_gear_bonus_uses_the_same_units_as_the_total() -> void:
	assert_eq(InspectCollectionMenu.GearBonusText(Types.Attribute.Attack, 34), "+34")
	assert_eq(InspectCollectionMenu.GearBonusText(Types.Attribute.Health, 3),
			"+" + InspectCollectionMenu.AttributeText(Types.Attribute.Health, 3))
	assert_eq(InspectCollectionMenu.GearBonusText(Types.Attribute.CritChance, 5), "+5%")
	assert_eq(InspectCollectionMenu.GearBonusText(Types.Attribute.Speed, -4), "-4")

func test_an_attribute_without_gear_bonus_shows_nothing() -> void:
	assert_eq(InspectCollectionMenu.GearBonusText(Types.Attribute.Attack, 0), "")
