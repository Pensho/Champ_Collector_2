class_name DebugCatalog extends Node

## Scene UID for the battle scene, used by the battle launcher debug page.
const BATTLE_SCENE_UID: String = "uid://cc883blynrgq2"

## Scene UID returned to from the post-battle screen after a debug-launched battle.
const MAIN_MENU_SCENE_UID: String = "uid://c6c1o3oabj0pf"
const QUESTS_FOLDER: String = "res://Data/Adventure_Data/Quests"

const ENEMY_CHARACTER_PRESETS: Dictionary[String, CharacterPreset] = {
	"Militia": preload("res://Data/Character_Enemy_Variants/Militia.tres"),
	"Statue Weapon": preload("res://Data/Character_Enemy_Variants/Statue_Weapon.tres"),
	"Statue Shield": preload("res://Data/Character_Enemy_Variants/Statue_Shield.tres"),
	"Statue Boots": preload("res://Data/Character_Enemy_Variants/Statue_Boots.tres"),
	"Spore Hound": preload("res://Data/Character_Enemy_Variants/Spore_Hound.tres"),
	"Sporeback Matron": preload("res://Data/Character_Enemy_Variants/Sporeback_Matron.tres"),
	"Scavenger Skirmisher": preload("res://Data/Character_Enemy_Variants/Scavenger_Skirmisher.tres"),
	"Ridge Marksman": preload("res://Data/Character_Enemy_Variants/Ridge_Marksman.tres"),
	"Hue-Eater": preload("res://Data/Character_Enemy_Variants/Hue_Eater.tres"),
	"Lotling": preload("res://Data/Character_Enemy_Variants/Lotling.tres"),
	"Vesper": preload("res://Data/Character_Enemy_Variants/Vesper.tres"),
	"Almsbearer": preload("res://Data/Character_Enemy_Variants/Almsbearer.tres"),
	"Molten Glass Hound": preload("res://Data/Character_Enemy_Variants/Molten_Glass_Hound.tres"),
	"Ossuary Keeper": preload("res://Data/Character_Enemy_Variants/Ossuary_Keeper.tres"),
}

## Pre-made enemy wave layouts the battle launcher debug page can pick from.
const BATTLE_CONTEXTS: Dictionary[String, Context_Battle] = {
	"Militia": preload("res://Data/Battle_Variants/Battle_Militia.tres"),
	"Statue Weapon": preload("res://Data/Battle_Variants/Battle_Statue_Weapon.tres"),
	"Statue Shield": preload("res://Data/Battle_Variants/Battle_Statue_Shield.tres"),
	"Statue Boots": preload("res://Data/Battle_Variants/Battle_Statue_Boots.tres"),
	"Sporeback Pack": preload("res://Data/Battle_Variants/Battle_Sporeback_Pack.tres"),
	"Ridge Marksmen": preload("res://Data/Battle_Variants/Battle_Ridge_Marksmen.tres"),
	"Clearing Crew": preload("res://Data/Battle_Variants/Battle_Clearing_Crew.tres"),
	"Salvage Baron": preload("res://Data/Battle_Variants/Battle_Salvage_Baron.tres"),
	"Hue-Eater": preload("res://Data/Battle_Variants/Battle_Hue_Eater.tres"),
	"Lotlings": preload("res://Data/Battle_Variants/Battle_Lotlings.tres"),
	"Chanter and Gatherers": preload("res://Data/Battle_Variants/Battle_Chanter_and_Gatherers.tres"),
	"Burning Glass": preload("res://Data/Battle_Variants/Battle_Burning_Glass.tres"),
}

## The player champions the debug pages may add, keyed by name: every champion the running
## game mode starts with or can recruit, so debug rosters cannot build what the mode omits.
static func GetPlayerCharacterPresets() -> Dictionary[String, CharacterPreset]:
	var presets: Dictionary[String, CharacterPreset] = {}
	var pool: ContentPool = GameModeRegistry.Active()
	for source: Array in [pool.starting_champions, pool.recruitable_champions]:
		for preset: CharacterPreset in source:
			if(null != preset):
				presets[preset._name] = preset
	return presets

## Every reagent family in the full registry, keys stripped of their rarity suffix. Brew-only
## reagents are left out, since they exist only inside a battle's brew pool.
static func GetReagentFamilies() -> Array[String]:
	var families: Array[String] = []
	for reagent_key in ReagentRegistry.REAGENTS.keys():
		var reagent: ReagentData = ReagentRegistry.REAGENTS[reagent_key]
		if(reagent.brew_only):
			continue
		var family: String = reagent_key.trim_suffix("_" + Types.Rarity.find_key(reagent.rarity))
		if(not families.has(family)):
			families.append(family)
	families.sort()
	return families

static func GetReagentRarities(p_family: String) -> Array[Types.Rarity]:
	var rarities: Array[Types.Rarity] = []
	for rarity in Types.Rarity.values():
		if(ReagentRegistry.REAGENTS.has(GetReagentKey(p_family, rarity))):
			rarities.append(rarity)
	return rarities

static func GetReagentKey(p_family: String, p_rarity: Types.Rarity) -> String:
	return p_family + "_" + Types.Rarity.find_key(p_rarity)

## Every quest in the quest folder, by name; boards are skipped.
static func GetQuests() -> Array[QuestData]:
	var quests: Array[QuestData] = []
	for file_name: String in ResourceLoader.list_directory(QUESTS_FOLDER):
		var quest: QuestData = load(QUESTS_FOLDER.path_join(file_name)) as QuestData
		if quest != null:
			quests.append(quest)
	quests.sort_custom(func(p_a: QuestData, p_b: QuestData) -> bool: return p_a.display_name < p_b.display_name)
	return quests
