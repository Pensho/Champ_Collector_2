extends GutTest

const TestFactory = preload("res://Tests/unit/helpers/test_factory.gd")

func test_build_equipment_preset_sets_exact_attributes() -> void:
	var attributes: Dictionary[Types.Attribute, int] = {
		Types.Attribute.Defence: 12,
		Types.Attribute.Speed: 3,
	}
	var base_preset: EquipmentPreset = EquipmentPresetRegistry.Get("Hueless_Slippers")
	var preset: EquipmentPreset = DebugActions.build_equipment_preset(
		"Debug Boots", base_preset, Types.Rarity.Epic, attributes)

	assert_eq(preset._name, "Debug Boots", "Preset should keep the requested name")
	assert_eq(preset._slot, Types.Slot.Boots, "Preset should take its sub-type's slot")
	assert_eq(preset._sub_type, base_preset._sub_type, "Preset should carry the chosen sub-type")
	assert_eq(preset._rarity, Types.Rarity.Epic, "Preset should keep the requested rarity")
	assert_eq(preset._attributes[Types.Attribute.Defence], 12, "Defence should be set exactly")
	assert_eq(preset._attributes[Types.Attribute.Speed], 3, "Speed should be set exactly")
	assert_eq(preset._attributes[Types.Attribute.Health], 0, "Untouched attributes should remain at their default")

func test_build_battle_context_assembles_context_container() -> void:
	var player_characters: Array[Character] = [TestFactory.make_character()]
	var battle_context: Context_Battle = Context_Battle.new()

	var context: ContextContainer = DebugActions.build_battle_context(
		player_characters, battle_context, 5, "uid://previous_scene")

	assert_eq(context._scene, DebugCatalog.BATTLE_SCENE_UID, "Should target the battle scene")
	assert_eq(context._static_context, battle_context, "Should carry the chosen enemy wave")
	assert_eq(context._player_battle_characters, player_characters, "Should carry the chosen player characters")
	assert_eq(context._arguments["Difficulty"], 5, "Should set the requested difficulty")
	assert_eq(context._previous_scene, "uid://previous_scene", "Should carry the previous scene")

func _make_character_with_weights() -> Character:
	var c: Character = TestFactory.make_character()
	var weights: AttributeWeightPreset = AttributeWeightPreset.new()
	for attribute in weights._weights.keys():
		weights._weights[attribute] = 1
	c._attributes_weights = weights
	return c

func test_set_character_level_raises_level_and_attributes() -> void:
	var c: Character = _make_character_with_weights()
	c._level = 1
	var health_before: int = c._attributes[Types.Attribute.Health]
	DebugActions.set_character_level(c, 2)
	assert_eq(c._level, 2, "Level should reach the target")
	assert_gt(c._attributes[Types.Attribute.Health], health_before,
		"Real level-up reward should increase Health, the one attribute every level-up raises")

func test_set_character_level_clamps_above_max_level() -> void:
	var c: Character = _make_character_with_weights()
	c._level = 1
	DebugActions.set_character_level(c, Game_Balance.MAX_LEVEL + 50)
	assert_eq(c._level, Game_Balance.MAX_LEVEL, "Level should clamp at Game_Balance.MAX_LEVEL")

func test_set_character_level_lowering_is_raw_assignment() -> void:
	var c: Character = _make_character_with_weights()
	c._level = 10
	var attack_before: int = c._attributes[Types.Attribute.Attack]
	DebugActions.set_character_level(c, 3)
	assert_eq(c._level, 3, "Lowering should set the level directly")
	assert_eq(c._attributes[Types.Attribute.Attack], attack_before,
		"Lowering should not touch attributes")

func test_set_character_level_same_level_is_noop() -> void:
	var c: Character = _make_character_with_weights()
	c._level = 4
	var attack_before: int = c._attributes[Types.Attribute.Attack]
	DebugActions.set_character_level(c, 4)
	assert_eq(c._level, 4, "Setting the same level should be a no-op")
	assert_eq(c._attributes[Types.Attribute.Attack], attack_before,
		"No-op should not touch attributes")

func test_grant_all_implemented_relics_adds_one_of_each_at_the_requested_rarity() -> void:
	var collection: ItemCollection = ItemCollection.new()

	DebugActions.grant_all_implemented_relics(collection, Types.Rarity.Uncommon)

	var registered_count: int = DebugActions.IMPLEMENTED_RELIC_KEYS.filter(
			func(key: String) -> bool: return EquipmentPresetRegistry.RELIC_PRESETS.has(key)).size()
	assert_eq(collection._items.size(), registered_count,
		"Should add exactly one item per implemented Relic key that is still registered")
	for item: Equipment in collection._items.values():
		assert_eq(item._item_type, Types.Item_Type.Relic, "Every granted item should be a Relic")
		assert_eq(item._rarity, Types.Rarity.Uncommon, "Every granted item should be the requested rarity")
		assert_not_null(item._relic_effect, "Every granted item should carry its effect resource")


func test_grant_reagent_adds_the_quantity_at_the_chosen_rarity() -> void:
	var collection: ReagentCollection = ReagentCollection.new()
	assert_true(DebugActions.grant_reagent(collection, "Sigil_Speed", Types.Rarity.Epic, 3))
	assert_eq(collection.GetCount("Sigil_Speed_Epic"), 3, "The chosen quantity should land on the rarity's key")
	collection.free()

func test_grant_reagent_rejects_a_rarity_the_family_lacks() -> void:
	var collection: ReagentCollection = ReagentCollection.new()
	assert_false(DebugActions.grant_reagent(collection, "Sigil_Speed", Types.Rarity.Common, 3))
	assert_true(collection.GetAllOwned().is_empty(), "An unregistered key should add nothing")
	collection.free()

func test_build_test_haul_holds_the_requested_items() -> void:
	var haul: LootTable.DropResult = DebugActions.build_test_haul(7)
	assert_eq(haul._equipment.size(), 4, "Even-numbered items should be gear")
	assert_eq(haul._reagents.size(), 3, "Odd-numbered items should be reagents")
	assert_gt(haul._silver, 0, "The haul should hold Silver")
