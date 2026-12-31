extends GutTest

const PIRATE_COVES_ACT_PATH: String = "res://Data/Adventure_Data/Acts/act_pirate_coves.tres"

var _progress: ProgressHandler

func before_each() -> void:
	_progress = ProgressHandler.new()

func after_each() -> void:
	_progress.free()

func test_new_progress_starts_in_the_starting_act() -> void:
	assert_eq(_progress.GetCurrentAct(), ProgressHandler.STARTING_ACT)

func test_current_act_survives_a_save_round_trip() -> void:
	_progress.SetCurrentAct(load(PIRATE_COVES_ACT_PATH))
	var restored: ProgressHandler = ProgressHandler.new()
	restored.Deserialize(_progress.Serialize())
	assert_eq(restored.GetCurrentAct().resource_path, PIRATE_COVES_ACT_PATH)
	restored.free()

func test_save_without_a_current_act_falls_back_to_the_starting_act() -> void:
	_progress.SetCurrentAct(load(PIRATE_COVES_ACT_PATH))
	_progress.Deserialize({"stage_difficulty": {}})
	assert_eq(_progress.GetCurrentAct(), ProgressHandler.STARTING_ACT,
		"A save from before acts were tracked should resume in the starting act.")

func test_missing_act_path_falls_back_to_the_starting_act() -> void:
	assert_eq(ProgressHandler.ActFromPath("res://Data/Adventure_Data/Acts/act_removed.tres"),
		ProgressHandler.STARTING_ACT)

func test_path_to_a_non_act_resource_falls_back_to_the_starting_act() -> void:
	assert_eq(ProgressHandler.ActFromPath("res://Data/Sound_Cues/Sound_Cue_Profiles/button_standard.tres"),
		ProgressHandler.STARTING_ACT)

func test_reset_returns_to_the_starting_act() -> void:
	_progress.SetCurrentAct(load(PIRATE_COVES_ACT_PATH))
	_progress.Reset()
	assert_eq(_progress.GetCurrentAct(), ProgressHandler.STARTING_ACT)

func test_tutorial_stage_survives_a_save_round_trip() -> void:
	_progress.SetTutorialStage(ProgressHandler.Tutorial_Stage.RECRUITMENT)
	var restored: ProgressHandler = ProgressHandler.new()
	restored.Deserialize(_progress.Serialize())
	assert_eq(restored.GetTutorialStage(), ProgressHandler.Tutorial_Stage.RECRUITMENT)
	restored.free()

func test_save_without_a_tutorial_stage_loads_as_complete() -> void:
	_progress.Deserialize({"stage_difficulty": {}})
	assert_eq(_progress.GetTutorialStage(), ProgressHandler.Tutorial_Stage.COMPLETE,
		"A save from before the tutorial existed must not enter it.")

func test_reset_starts_the_tutorial() -> void:
	_progress.SetTutorialStage(ProgressHandler.Tutorial_Stage.COMPLETE)
	_progress.Reset()
	assert_eq(_progress.GetTutorialStage(), ProgressHandler.Tutorial_Stage.ADVENTURE)

func test_unique_node_completion_is_recorded_once_and_saved() -> void:
	var variant: ContextUnique = load("res://Data/Adventure_Data/Unique_Nodes/Placeholder_Unique_Node.tres")
	watch_signals(_progress)

	_progress.RecordUniqueNodeCompleted(variant)
	_progress.RecordUniqueNodeCompleted(variant)
	var restored: ProgressHandler = autofree(ProgressHandler.new())
	restored.Deserialize(JSON.parse_string(JSON.stringify(_progress.Serialize())))

	assert_signal_emit_count(_progress, "unique_node_completed", 1)
	assert_eq(restored.GetCompletedUniqueNodes(), [variant.resource_path] as Array[String])
	_progress.Reset()
	assert_true(_progress.GetCompletedUniqueNodes().is_empty(), "A new game forgets completed Unique nodes")

func test_completing_a_difficulty_unlocks_only_the_next_one() -> void:
	# Each row: [unlocked, completed, unlocked after]
	for case: Array in [[1, 1, 2], [3, 1, 3], [5, 5, 5]]:
		_progress._stage_difficulty["adventure"] = case[0]
		_progress.MarkDifficultyCompleted("adventure", case[1])
		assert_eq(_progress.GetCurrentEncounterDifficulty("adventure"), case[2], str(case))

func test_unlocked_difficulties_survive_a_json_save() -> void:
	_progress.MarkDifficultyCompleted("adventure", 3)
	var restored: ProgressHandler = autofree(ProgressHandler.new())
	restored.Deserialize(JSON.parse_string(JSON.stringify(_progress.Serialize())))
	assert_eq(restored.GetCurrentEncounterDifficulty("adventure"), 4)

func test_levels_unlocked_in_an_older_save_become_named_difficulties() -> void:
	_progress.Deserialize({"stage_difficulty": {"new": 1, "middle": 9.0, "done": 20}})
	assert_eq(["new", "middle", "done"].map(_progress.GetCurrentEncounterDifficulty), [1, 3, 5])
