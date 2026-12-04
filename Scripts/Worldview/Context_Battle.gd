class_name Context_Battle extends Static_Context

@warning_ignore_start("unused_private_class_variable")

@export var _enemies_wave_1: Array[CharacterPreset]
@export var _guest_champions: Array[CharacterPreset]
@export var _scripted_opening: Array[int]
## Shown once, when the first opponent turn starts.
@export_multiline var _info_box_text: String = ""
@export_file("*.tscn") var _stage_scene_path: String
@export_file("*.tscn") var _environment_effect_paths: Array[String] = []
@export var _global_scene_light: Color = Color(1.0, 1.0, 1.0)
@export var _global_scene_darkness: Color = Color(0.0, 0.0, 0.0)
## Fraction of the frame the darkness gradient covers, 0.0 to 1.0.
@export var _scene_darkness_height: float = 0.3

@export var _loot_table: LootTable
## A boss battle's teaching text, shown on its adventure's Hint nodes.
@export_multiline var _hint_text: String = ""

@warning_ignore_restore("unused_private_class_variable")

## The battle's own presentation assets: its stage and environment effects.
func CollectBundlePaths() -> Array[String]:
	var paths: Array[String] = [_stage_scene_path]
	paths.append_array(_environment_effect_paths)
	return AdventureData.UniqueNonEmptyPaths(paths)
