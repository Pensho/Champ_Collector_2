class_name ActData extends Resource

## The adventure selection screen offers exactly this many adventures side by side.
const ADVENTURE_COUNT: int = 2

@export var display_name: String
@export var adventures: Array[AdventureData]
@export var gear_pool: Array[EquipmentPreset] = []
## Plays in the act's hub and every scene outside an Adventure.
@export_file("*.mp3", "*.ogg", "*.wav") var music_track_path: String
@export_file("*.tscn") var hub_scene: String
@export_file("*.tscn") var region_map_scene: String

func FindAdventureIndex(p_adventure: AdventureData) -> int:
	return adventures.find(p_adventure)

## The act's hub-level assets: its scenes, music and each adventure's selection art.
func CollectBundlePaths() -> Array[String]:
	var paths: Array[String] = [music_track_path, hub_scene, region_map_scene]
	for adventure: AdventureData in adventures:
		if adventure != null:
			paths.append(adventure.selection_texture_path)
	return AdventureData.UniqueNonEmptyPaths(paths)

func HasAdventures() -> bool:
	return adventures.size() >= ADVENTURE_COUNT
