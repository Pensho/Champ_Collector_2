class_name DebugActions extends Node

## The Relic presets whose effect script has real hook overrides rather than the title/
## body/magnitude-only stub every catalog entry starts as (Plan_Relic_Implementation.md
## Phase 4's batches 1 through 5, the full catalog). Kept as an explicit list rather than
## a "does it override anything" runtime check, since a stub is a valid, inspectable
## RelicEffect too.
const IMPLEMENTED_RELIC_KEYS: Array[String] = [
	"The_Quiet_Mass", "Flintbrace", "The_Answering_Boss", "Kiln_Brand",
	"Sunderplate_Nail", "The_Ossuary_Ledger",
	"The_Even_Tread", "The_Frayed_Hour", "The_Solvent_Mark", "Signatorys_Seal",
	"Quorum_Bell", "Prism_of_Small_Favors",
	"The_Long_Furrow", "Remnant_Fed_Edge", "Threefold_Bite", "Lantern_of_the_Standing_Ward",
	"The_Closed_Wound", "The_Sealed_Docket", "The_Long_Second", "The_Unguarded_Glass",
	"Ceded_Ground", "Mercy_Stitch", "Understudys_Coat", "Laden_Coffer",
]

## Adds one copy of every implemented Relic to the collection at the given rarity,
## following the same duplicate-set_rarity-Setup sequence LootManager and ShopHandler
## use when they roll a Relic drop.
static func grant_all_implemented_relics(p_item_collection: ItemCollection, p_rarity: Types.Rarity) -> void:
	for key in IMPLEMENTED_RELIC_KEYS:
		var registered_preset: EquipmentPreset = EquipmentPresetRegistry.GetRelic(key)
		if(null == registered_preset):
			continue
		var preset: EquipmentPreset = registered_preset.duplicate(true)
		preset._rarity = p_rarity
		preset.Setup()
		p_item_collection.AddPreset(preset)

## Returns false, adding nothing, when the family has no reagent at that rarity.
static func grant_reagent(p_reagent_collection: ReagentCollection, p_family: String,
		p_rarity: Types.Rarity, p_quantity: int) -> bool:
	var reagent_key: String = DebugCatalog.GetReagentKey(p_family, p_rarity)
	if(not ReagentRegistry.REAGENTS.has(reagent_key) or p_quantity <= 0):
		return false
	p_reagent_collection.Add(reagent_key, p_quantity)
	return true

## A haul with p_item_count items, gear and reagent stacks in turn, rolled the way loot rolls
## them, plus one Bone Fortune's Favor and some Silver, to try the haul views quickly.
static func build_test_haul(p_item_count: int) -> LootTable.DropResult:
	var haul: LootTable.DropResult = LootTable.DropResult.new()
	var gear: Array[EquipmentPreset] = EquipmentPresetRegistry.PRESETS.values()
	var reagent_keys: Array[String] = ReagentRegistry.REAGENTS.keys()
	reagent_keys.shuffle()
	for index: int in p_item_count:
		if 0 == index % 2:
			var preset: EquipmentPreset = gear.pick_random().duplicate(true)
			preset._rarity = randi_range(Types.Rarity.Common, Types.Rarity.Legendary) as Types.Rarity
			preset.Setup()
			haul._equipment.append(preset)
		else:
			haul._reagents.append(reagent_keys[(index / 2) % reagent_keys.size()])
	haul._fortunes_favor[FortuneFavorTier.TierType.BONE] = 1
	haul._silver = 25 * maxi(p_item_count, 1)
	return haul

## Builds a standard equipment preset of p_base_preset's sub-type with exact attribute values,
## bypassing the random rolls in EquipmentPreset.Setup(), so the debug item construction
## page can hand the collection an item with precisely chosen stats.
static func build_equipment_preset(
		p_name: String,
		p_base_preset: EquipmentPreset,
		p_rarity: Types.Rarity,
		p_attributes: Dictionary[Types.Attribute, int]) -> EquipmentPreset:
	var preset: EquipmentPreset = EquipmentPreset.new()
	preset._name = p_name
	preset._slot = p_base_preset._slot
	preset._sub_type = p_base_preset._sub_type
	preset._texture_path = p_base_preset._texture_path
	preset._preset_path = p_base_preset._preset_path
	preset._rarity = p_rarity
	for attribute in p_attributes.keys():
		preset._attributes[attribute] = p_attributes[attribute]
	return preset

## Assembles a battle ContextContainer the same way Pre_Battle_Menu does, so
## launching a battle from the debug overlay follows the normal setup path.
static func build_battle_context(
		p_player_characters: Array[Character],
		p_battle_context: Context_Battle,
		p_difficulty: int,
		p_previous_scene: String,
		p_battle_reagents: Array[String] = []) -> ContextContainer:
	var context: ContextContainer = ContextContainer.new()
	context._scene = DebugCatalog.BATTLE_SCENE_UID
	context._static_context = p_battle_context
	context._player_battle_characters = p_player_characters
	context._battle_reagents = p_battle_reagents
	context._arguments["Difficulty"] = p_difficulty
	context._previous_scene = p_previous_scene
	return context

## Raises a character to the target level by repeatedly applying the real
## level-up reward (LevelSystem.LevelUpReward), the same procedure a battle-won
## experience gain triggers, so debug level-ups grant the same attribute growth.
## Lowering the level is a plain assignment: there's no inverse of a level-up.
static func set_character_level(p_character: Character, p_target_level: int) -> void:
	var clamped_target: int = clampi(p_target_level, 1, Game_Balance.MAX_LEVEL)
	if(clamped_target > p_character._level):
		while(p_character._level < clamped_target):
			LevelSystem.LevelUpReward(p_character)
	else:
		p_character._level = clamped_target
