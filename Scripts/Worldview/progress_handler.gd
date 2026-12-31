class_name ProgressHandler extends Node

signal unique_node_completed(p_variant: ContextUnique)

enum Tutorial_Stage
{
	ADVENTURE,
	RECRUITMENT,
	COMPLETE,
}

const STARTING_ACT: ActData = preload("res://Data/Adventure_Data/Acts/act_reclaimed_city.tres")

## Adventure path -> the hardest AdventureDifficulty unlocked there.
var _stage_difficulty: Dictionary[String, int]
var _current_act: ActData = STARTING_ACT
var _tutorial_stage: Tutorial_Stage = Tutorial_Stage.ADVENTURE
var _completed_unique_nodes: Array[String]
## Instance IDs of the player's own champions in the last battle, in their battle order.
var _last_team: Array[int]

func _ready() -> void:
	self.name = self.get_script().get_global_name()
	add_to_group(SaveManager.GROUP_SAVEABLE)

func Serialize() -> Dictionary:
	return {
		"unlocked_difficulties": _stage_difficulty.duplicate(true),
		"current_act": _current_act.resource_path,
		"tutorial_stage": _tutorial_stage,
		"completed_unique_nodes": _completed_unique_nodes.duplicate(),
		"last_team": _last_team.duplicate(),
	}

func Deserialize(p_data: Dictionary) -> void:
	_current_act = ActFromPath(p_data.get("current_act", ""))
	# Saves from before the tutorial existed never enter it.
	_tutorial_stage = int(p_data.get("tutorial_stage", Tutorial_Stage.COMPLETE)) as Tutorial_Stage
	_completed_unique_nodes.assign(p_data.get("completed_unique_nodes", []))
	_last_team.clear()
	for instance_ID in p_data.get("last_team", []):
		_last_team.append(int(instance_ID))

	_stage_difficulty.clear()
	var unlocked: Dictionary = p_data.get("unlocked_difficulties", {})
	for path: String in unlocked:
		_stage_difficulty[path] = int(unlocked[path])
	# Saves from before the named difficulties.
	var unlocked_levels: Dictionary = p_data.get("stage_difficulty", {})
	for path: String in unlocked_levels:
		_stage_difficulty[path] = AdventureDifficulty.FromLevel(int(unlocked_levels[path]))

func Reset() -> void:
	_stage_difficulty.clear()
	_current_act = STARTING_ACT
	_tutorial_stage = Tutorial_Stage.ADVENTURE
	_completed_unique_nodes.clear()
	_last_team.clear()

## The act path stored in a whole save's data, read without deserializing it.
static func SavedActPath(p_save_data: Dictionary) -> String:
	var progress_data: Variant = p_save_data.get("ProgressHandler", {})
	if not (progress_data is Dictionary):
		return ""
	return str(progress_data.get("current_act", ""))

## A missing or unreadable path (an older save, a removed act) falls back to the starting act.
static func ActFromPath(p_path: String) -> ActData:
	if(p_path.is_empty() or not ResourceLoader.exists(p_path)):
		return STARTING_ACT
	var act: ActData = load(p_path) as ActData
	return act if act != null else STARTING_ACT

func GetCurrentAct() -> ActData:
	return _current_act

func SetCurrentAct(p_act: ActData) -> void:
	_current_act = p_act

func GetLastTeam() -> Array[int]:
	return _last_team

## Guests are not the player's own and are left out.
func SetLastTeam(p_team: Array[Character]) -> void:
	_last_team.clear()
	for character: Character in p_team:
		if character.IsInRoster():
			_last_team.append(character._instance_ID)

func GetTutorialStage() -> Tutorial_Stage:
	return _tutorial_stage

func SetTutorialStage(p_stage: Tutorial_Stage) -> void:
	_tutorial_stage = p_stage

func GetCompletedUniqueNodes() -> Array[String]:
	return _completed_unique_nodes

func RecordUniqueNodeCompleted(p_variant: ContextUnique) -> void:
	if _completed_unique_nodes.has(p_variant.resource_path):
		return
	_completed_unique_nodes.append(p_variant.resource_path)
	unique_node_completed.emit(p_variant)

func RegisterEncounter(p_encounter_ID: String) -> void:
	print("RegisterEncounter for: ", p_encounter_ID)
	if (_stage_difficulty.has(p_encounter_ID)):
		return
	_stage_difficulty[p_encounter_ID] = AdventureDifficulty.EASIEST

func GetCurrentEncounterDifficulty(p_encounter_ID: String) -> int:
	if (!_stage_difficulty.has(p_encounter_ID)):
		RegisterEncounter(p_encounter_ID)
	print("GetCurrentEncounterDifficulty for: ", p_encounter_ID, " has difficulty: ", _stage_difficulty[p_encounter_ID])
	return _stage_difficulty[p_encounter_ID]

func GetHighestDifficulty() -> int:
	if (_stage_difficulty.is_empty()):
		return AdventureDifficulty.EASIEST
	return _stage_difficulty.values().max()

func MarkDifficultyCompleted(p_encounter_ID: String, p_difficulty: int) -> void:
	RegisterEncounter(p_encounter_ID)
	var next: int = mini(p_difficulty + 1, AdventureDifficulty.Hardest())
	_stage_difficulty[p_encounter_ID] = maxi(_stage_difficulty[p_encounter_ID], next)
