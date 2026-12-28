class_name RecruitmentMenu extends Control

const BUTTON_WITH_OPTIONS_SCENE: PackedScene = preload("uid://c7smqpmfvs0ih")

@export var _favors: Array[CasketFavor]
@export var _yard: RecruitmentYard
@export var _recruit_button: Button
## Stops every click while a Favor is being spent.
@export var _input_blocker: Control
@export var _reveal: FortunesFavorReveal
@export var _guide: RecruitmentGuide
## Edges of the silhouettes while no Favor is selected.
@export var _resting_edge_color: Color

var _info_option: ButtonWithOptions
var _selected: CasketFavor

func Init(_p_context_container: ContextContainer) -> void:
	_info_option = BUTTON_WITH_OPTIONS_SCENE.instantiate()
	add_child(_info_option)
	_info_option.position = Vector2i((get_viewport_rect().size * 0.5) - (_info_option.GetSize() * 0.5))
	_info_option.hide()


func _ready() -> void:
	for favor: CasketFavor in _favors:
		favor.pressed.connect(_on_favor_pressed.bind(favor))
	_recruit_button.pressed.connect(_on_recruit_pressed)
	_reveal.finished.connect(_on_reveal_finished)
	_guide.FollowRecruitment(_recruit_button, _reveal)
	Refresh()
	main.GetInstance()._resources.resources_changed.connect(Refresh)
	_Select(null)

func Refresh() -> void:
	var resources: ResourceHandler = main.GetInstance()._resources
	for favor: CasketFavor in _favors:
		favor.SetCount(resources.GetFortunesFavor(favor.tier.tier_type))

func _on_back_pressed() -> void:
	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = "uid://bx1wl65s4cu0j"
	main.GetInstance().change_scene(context_container)

func _on_favor_pressed(p_favor: CasketFavor) -> void:
	if(p_favor == _selected):
		return

	if(main.GetInstance()._character_collection.IsTheCollectionFull()):
		_info_option.SetText(tr("Roster Full"), tr("Your roster is full. Make room before recruiting."))
		_info_option.show()
		return

	if(main.GetInstance()._resources.GetFortunesFavor(p_favor.tier.tier_type) < 1):
		_info_option.SetText(tr("No Fortune's Favor"), tr("You don't have any Fortune's Favors of this tier."))
		_info_option.show()
		return

	_reveal.DismissChampion()
	_Select(p_favor)

## Null puts every Favor back and shows champions of all tiers.
func _Select(p_favor: CasketFavor) -> void:
	_selected = p_favor
	for favor: CasketFavor in _favors:
		favor.SetRaised(favor == p_favor)
	_recruit_button.visible = null != p_favor
	_yard.ShowPool(_AvailableChampions(), p_favor.tier.glow_color if null != p_favor else _resting_edge_color)

## From the selected Favor's pool, or from every pool while none is selected.
func _AvailableChampions() -> Array[CharacterPreset]:
	var champions: Array[CharacterPreset] = []
	for favor: CasketFavor in _favors:
		if(null != _selected and favor != _selected):
			continue
		for champion: CharacterPreset in favor.tier.RecruitableChampions():
			if(not champions.has(champion)):
				champions.append(champion)
	return champions

func _on_recruit_pressed() -> void:
	var favor: CasketFavor = _selected
	_input_blocker.show()
	_recruit_button.hide()
	await favor.Burn()
	_input_blocker.hide()
	_Spend(favor.tier)
	_yard.Clear()
	favor.ReturnToRest()
	_selected = null

func _Spend(p_tier: FortuneFavorTier) -> void:
	if(not main.GetInstance()._resources.SpendFortunesFavor(p_tier.tier_type, 1)):
		return

	var progress: ProgressHandler = main.GetInstance()._progress
	var collection: CharacterCollection = main.GetInstance()._character_collection
	var recruits: Array[CharacterPreset] = GameModeRegistry.Active().tutorial_recruits
	var forced_champion: CharacterPreset = TutorialFlow.ForcedRecruit(
			p_tier.tier_type, progress.GetTutorialStage(), recruits, collection.GetOwnedChampionNames())
	var rewards: Array[Dictionary] = RecruitmentManager.ResolveUse(p_tier, forced_champion)
	TutorialFlow.UpdateRecruitmentStage(progress, recruits, collection.GetOwnedChampionNames())
	main.GetInstance()._save_manager.RequestAutosave()
	_reveal.Play(p_tier, rewards)

## A won champion has the yard to themself until the next Favor is selected.
func _on_reveal_finished() -> void:
	if(not _reveal.IsChampionStanding()):
		_Select(null)
