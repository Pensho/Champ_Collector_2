extends GutTest

var _adventure: TutorialAdventureData


func _AuthoredNode(p_type: NodeData.Node_Type, p_depth: int, p_next: Array[int]) -> TutorialAdventureNode:
	var authored := TutorialAdventureNode.new()
	authored.node_type = p_type
	authored.depth = p_depth
	authored.next_node_indices = p_next
	return authored


## Fight -> Rest Stop | Gamble -> Fight
func before_each() -> void:
	_adventure = TutorialAdventureData.new()
	_adventure.authored_nodes = [
		_AuthoredNode(NodeData.Node_Type.FIGHT, 0, [1, 2]),
		_AuthoredNode(NodeData.Node_Type.REST_STOP, 1, [3]),
		_AuthoredNode(NodeData.Node_Type.GAMBLE, 1, [3]),
		_AuthoredNode(NodeData.Node_Type.FIGHT, 2, []),
	]


func test_start_adventure_builds_an_active_seeded_run() -> void:
	var state: AdventureState = TutorialFlow.StartAdventure(_adventure)
	assert_true(state.is_active)
	assert_eq(state.adventure, _adventure)
	assert_eq(state.nodes.size(), 4)
	assert_true(state._generation_seed >= 0)
	assert_true(TutorialFlow.IsTutorial(state))


func test_an_ordinary_adventure_is_not_the_tutorial() -> void:
	var state := AdventureState.new()
	state.adventure = AdventureData.new()
	state.is_active = true
	assert_false(TutorialFlow.IsTutorial(state))
	assert_false(TutorialFlow.IsFinished(state))
	assert_false(TutorialFlow.IsFinished(null))


func test_finished_once_the_final_fight_is_complete() -> void:
	var state: AdventureState = TutorialFlow.StartAdventure(_adventure)
	state.nodes[0].is_complete = true
	state.nodes[1].is_complete = true
	assert_false(TutorialFlow.IsFinished(state), "Only the final fight finishes the tutorial.")
	state.nodes[3].is_complete = true
	assert_true(TutorialFlow.IsFinished(state))


func test_apply_finish_grants_bone_favors_and_moves_to_recruitment() -> void:
	var handler: AdventureStateHandler = autofree(AdventureStateHandler.new())
	handler._state = TutorialFlow.StartAdventure(_adventure)
	var resources: ResourceHandler = autofree(ResourceHandler.new())
	var progress: ProgressHandler = autofree(ProgressHandler.new())

	TutorialFlow.ApplyFinish(handler, resources, progress, 2)

	assert_false(handler._state.is_active)
	assert_eq(resources.GetFortunesFavor(FortuneFavorTier.TierType.BONE), 2)
	assert_eq(progress.GetTutorialStage(), ProgressHandler.Tutorial_Stage.RECRUITMENT)


func _Recruits() -> Array[CharacterPreset]:
	var recruits: Array[CharacterPreset] = []
	for recruit_name: String in ["First Recruit", "Second Recruit"]:
		var preset := CharacterPreset.new()
		preset._name = recruit_name
		recruits.append(preset)
	return recruits


func test_bone_favors_recruit_the_tutorial_recruits_in_list_order() -> void:
	var recruits: Array[CharacterPreset] = _Recruits()
	var recruitment: ProgressHandler.Tutorial_Stage = ProgressHandler.Tutorial_Stage.RECRUITMENT
	var bone: FortuneFavorTier.TierType = FortuneFavorTier.TierType.BONE
	assert_eq(TutorialFlow.ForcedRecruit(bone, recruitment, recruits, {}), recruits[0])
	assert_eq(TutorialFlow.ForcedRecruit(bone, recruitment, recruits, {"First Recruit": true}), recruits[1])
	assert_null(TutorialFlow.ForcedRecruit(bone, recruitment, recruits,
			{"First Recruit": true, "Second Recruit": true}))


func test_no_forced_recruit_outside_the_recruitment_stage_or_for_other_tiers() -> void:
	var recruits: Array[CharacterPreset] = _Recruits()
	assert_null(TutorialFlow.ForcedRecruit(FortuneFavorTier.TierType.BRASS,
			ProgressHandler.Tutorial_Stage.RECRUITMENT, recruits, {}))
	assert_null(TutorialFlow.ForcedRecruit(FortuneFavorTier.TierType.BONE,
			ProgressHandler.Tutorial_Stage.COMPLETE, recruits, {}))


func test_recruitment_stage_completes_once_the_last_recruit_is_owned() -> void:
	var recruits: Array[CharacterPreset] = _Recruits()
	var progress: ProgressHandler = autofree(ProgressHandler.new())
	progress.SetTutorialStage(ProgressHandler.Tutorial_Stage.RECRUITMENT)

	TutorialFlow.UpdateRecruitmentStage(progress, recruits, {"First Recruit": true})
	assert_eq(progress.GetTutorialStage(), ProgressHandler.Tutorial_Stage.RECRUITMENT)

	TutorialFlow.UpdateRecruitmentStage(progress, recruits, {"First Recruit": true, "Second Recruit": true})
	assert_eq(progress.GetTutorialStage(), ProgressHandler.Tutorial_Stage.COMPLETE)


func test_debug_skip_ends_the_tutorial_with_the_unowned_recruits() -> void:
	var diviner: CharacterPreset = load("res://Data/Character_Player_Variants/Diviner.tres")
	var thief: CharacterPreset = load("res://Data/Character_Player_Variants/Thief.tres")
	var handler: AdventureStateHandler = autofree(AdventureStateHandler.new())
	handler._state = TutorialFlow.StartAdventure(_adventure)
	var collection: CharacterCollection = autofree(CharacterCollection.new())
	collection.Reset()
	collection.Add(diviner)
	var progress: ProgressHandler = autofree(ProgressHandler.new())

	TutorialFlow.ApplyDebugSkip(handler, collection, progress, [diviner, thief] as Array[CharacterPreset])

	assert_false(handler._state.is_active)
	assert_eq(collection.Size(), 2, "Only the recruit not yet owned is added.")
	assert_true(collection.GetOwnedChampionNames().has(thief._name))
	assert_eq(progress.GetTutorialStage(), ProgressHandler.Tutorial_Stage.COMPLETE)


func test_debug_skip_keeps_an_ordinary_adventure_run() -> void:
	var handler: AdventureStateHandler = autofree(AdventureStateHandler.new())
	handler._state.adventure = AdventureData.new()
	handler._state.is_active = true
	var collection: CharacterCollection = autofree(CharacterCollection.new())
	collection.Reset()

	TutorialFlow.ApplyDebugSkip(handler, collection, autofree(ProgressHandler.new()), [] as Array[CharacterPreset])

	assert_true(handler._state.is_active)
