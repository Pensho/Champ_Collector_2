## The tutorial's flow: its adventure run, what finishing it grants, and the fixed recruits after it.
class_name TutorialFlow extends RefCounted

const ADVENTURE_DIFFICULTY: int = 1


static func StartAdventure(p_adventure: AdventureData) -> AdventureState:
	var state: AdventureState = AdventureState.new()
	state.adventure = p_adventure
	state.difficulty = ADVENTURE_DIFFICULTY
	state._generation_seed = randi()
	seed(state._generation_seed)
	state.nodes = p_adventure.BuildNodes()
	randomize()
	state.is_active = true
	return state


static func IsTutorial(p_state: AdventureState) -> bool:
	return null != p_state and p_state.is_active and p_state.adventure is TutorialAdventureData


## Finished once every node at the deepest depth is complete.
static func IsFinished(p_state: AdventureState) -> bool:
	if(not IsTutorial(p_state)):
		return false
	var final_depth: int = p_state.BossDepth()
	for node: NodeData in p_state.nodes:
		if(final_depth == node.depth and not node.is_complete):
			return false
	return true


static func ApplyFinish(p_adventure_state_handler: AdventureStateHandler, p_resources: ResourceHandler,
		p_progress: ProgressHandler, p_fortunes_favor_bone: int) -> void:
	p_adventure_state_handler.Reset()
	p_resources.AddFortunesFavor(FortuneFavorTier.TierType.BONE, p_fortunes_favor_bone)
	p_progress.SetTutorialStage(ProgressHandler.Tutorial_Stage.RECRUITMENT)


## The champion a Bone Favor recruits during the recruitment stage: the first unowned recruit.
## Null outside that stage, for other tiers, or once every recruit is owned.
static func ForcedRecruit(p_tier_type: FortuneFavorTier.TierType, p_stage: ProgressHandler.Tutorial_Stage,
		p_recruits: Array[CharacterPreset], p_owned_names: Dictionary) -> CharacterPreset:
	if(ProgressHandler.Tutorial_Stage.RECRUITMENT != p_stage or FortuneFavorTier.TierType.BONE != p_tier_type):
		return null
	var unowned: Array[CharacterPreset] = RecruitmentManager.UnownedPresets(p_recruits, p_owned_names)
	return null if unowned.is_empty() else unowned[0]


## Completes the tutorial once every recruit is owned.
static func UpdateRecruitmentStage(p_progress: ProgressHandler, p_recruits: Array[CharacterPreset],
		p_owned_names: Dictionary) -> void:
	if(ProgressHandler.Tutorial_Stage.RECRUITMENT != p_progress.GetTutorialStage()):
		return
	if(RecruitmentManager.UnownedPresets(p_recruits, p_owned_names).is_empty()):
		p_progress.SetTutorialStage(ProgressHandler.Tutorial_Stage.COMPLETE)


## The debug shortcut past the whole tutorial: ends a tutorial run, adds the recruits not yet owned,
## and grants no Favors.
static func ApplyDebugSkip(p_adventure_state_handler: AdventureStateHandler, p_collection: CharacterCollection,
		p_progress: ProgressHandler, p_recruits: Array[CharacterPreset]) -> void:
	if(IsTutorial(p_adventure_state_handler._state)):
		p_adventure_state_handler.Reset()
	for recruit: CharacterPreset in RecruitmentManager.UnownedPresets(p_recruits, p_collection.GetOwnedChampionNames()):
		p_collection.Add(recruit)
	p_progress.SetTutorialStage(ProgressHandler.Tutorial_Stage.COMPLETE)
