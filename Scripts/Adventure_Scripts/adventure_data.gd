class_name AdventureData extends Resource

@export var display_name: String
@export_file("*.png", "*.jpg", "*.webp") var selection_texture_path: String

@export var layout: AdventureLayout
@export var biome: BiomeData
@export_file("*.mp3", "*.ogg", "*.wav") var music_track_path: String

# Each battle variant is assigned a weight for how likely it is to appear on a FIGHT node
@export var battle_variants: Dictionary[Context_Battle, int]
@export var boss_battle_variants: Array[Context_Battle]
@export var mini_boss_battle_variants: Dictionary[Context_Battle, int]

@export var combat_rewards: LootTable
@export var mini_boss_rewards: LootTable
@export var boss_rewards: LootTable
@export var escalate_rewards: LootTable
@export var gear_pool: Array[EquipmentPreset] = []

@export var buff_pool: AdventureBuffPool
@export var lost_battle_payment: LostBattlePayment
@export var attention: AttentionSettings
@export var gauntlet: GauntletSettings


func BuildNodes(p_unique_claims: Array[ContextUnique] = []) -> Array[NodeData]:
	return AdventureGenerator.GenerateAdventure(self, p_unique_claims)

## The levels opponents have gained at this depth.
func LevelRise(p_depth: int, p_boss_depth: int) -> int:
	if p_boss_depth <= 0:
		return 0
	return p_depth * GameBalance.DIFFICULTY_LEVEL_RISE / p_boss_depth

## Every presentation asset this adventure needs, battle stages and environment effects included.
func CollectBundlePaths() -> Array[String]:
	var paths: Array[String] = [music_track_path]
	if biome != null:
		paths.append(biome.visual_data_path)
		paths.append_array(biome.stage_scene_paths)
	var variants: Array[Context_Battle] = []
	variants.assign(battle_variants.keys())
	variants.append_array(boss_battle_variants)
	variants.append_array(mini_boss_battle_variants.keys())
	for variant: Context_Battle in variants:
		paths.append_array(variant.CollectBundlePaths())
	return UniqueNonEmptyPaths(paths)

static func UniqueNonEmptyPaths(p_paths: Array[String]) -> Array[String]:
	var result: Array[String] = []
	for path: String in p_paths:
		if not path.is_empty() and not result.has(path):
			result.append(path)
	return result
