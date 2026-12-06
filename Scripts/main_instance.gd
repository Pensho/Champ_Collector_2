class_name Main_Instance extends Node

const MUSIC_FADE_SECONDS: float = 1.5
const MAIN_MENU_SCENE: String = "uid://c6c1o3oabj0pf"
const SAVE_LOAD_SCENE: String = "uid://caviahtf8gtm4"
const ADVENTURE_SCENE: String = "uid://mtv6bnpp8kjx"
const SILENT_SCENES: Array[String] = [MAIN_MENU_SCENE, SAVE_LOAD_SCENE]
const LOADING_SCREEN_SCENE: PackedScene = preload("res://Scenes/ui/General_UI/Loading_Screen.tscn")


var _current_scene = null
var _character_collection: CharacterCollection
var _item_collection: ItemCollection
var _reagent_collection: ReagentCollection
var _resources: ResourceHandler
var _progress: ProgressHandler
var _shop: ShopHandler
var _tally_board: TallyBoardHandler
var _quest_board: QuestBoardHandler
var _save_manager: SaveManager
var _adventure_state_handler: AdventureStateHandler
var _asset_cache: AssetCache = AssetCache.new()
var _act_pack_loader: ActPackLoader
var _asset_load_points: AssetLoadPoints
var _loading_screen: LoadingScreen
var _queued_context: ContextContainer = null

func Init() -> void:
	_current_scene = self
	_current_scene.name = "Main"
	print("current scene is: ", _current_scene)

	_character_collection = CharacterCollection.new()
	add_child(_character_collection)
	_item_collection = ItemCollection.new()
	add_child(_item_collection)
	_reagent_collection = ReagentCollection.new()
	add_child(_reagent_collection)
	_resources = ResourceHandler.new()
	add_child(_resources)
	_progress = ProgressHandler.new()
	add_child(_progress)
	_shop = ShopHandler.new()
	add_child(_shop)
	_tally_board = TallyBoardHandler.new()
	add_child(_tally_board)
	_quest_board = QuestBoardHandler.new()
	add_child(_quest_board)
	_save_manager = SaveManager.new()
	add_child(_save_manager)
	_save_manager.PrepareSaveDirectory()
	_adventure_state_handler = AdventureStateHandler.new()
	_adventure_state_handler.name = "AdventureStateHandler"
	add_child(_adventure_state_handler)
	_adventure_state_handler.add_to_group(SaveManager.GROUP_SAVEABLE)

	_shop.stock_changed.connect(_save_manager.RequestAutosave)
	_tally_board.stock_changed.connect(_save_manager.RequestAutosave)
	_quest_board.stock_changed.connect(_save_manager.RequestAutosave)

	_loading_screen = LOADING_SCREEN_SCENE.instantiate()
	add_child(_loading_screen)
	_act_pack_loader = ActPackLoader.new()
	add_child(_act_pack_loader)
	_asset_load_points = AssetLoadPoints.new(_asset_cache, _act_pack_loader)
	_act_pack_loader.act_mounted.connect(_asset_load_points.OnActMounted)

	StartNewGame()
	# Boot load point: the act Continue will enter loads behind the main menu.
	var continue_act_path: String = _save_manager.GetSlotActPath(_save_manager.GetContinueSlot())
	_asset_load_points.PrepareAct(ProgressHandler.ActFromPath(continue_act_path))

	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = MAIN_MENU_SCENE
	change_scene(context_container)

func StartNewGame() -> void:
	_character_collection.Reset()
	_item_collection.Reset()
	_reagent_collection.Reset()
	_resources.Reset()
	_progress.Reset()
	_shop.Reset()
	_tally_board.Reset()
	_quest_board.Reset()
	_adventure_state_handler.Reset()
	_save_manager.ClearSession()

	var content_pool: ContentPool = GameModeRegistry.Active()
	print("build mode: ", content_pool.mode_name)
	for preset: CharacterPreset in content_pool.starting_champions:
		_character_collection.Add(preset.duplicate(true))
	for reagent_key: String in content_pool.RollStartingReagentKeys(StartingReagentCandidates(content_pool)):
		_reagent_collection.Add(reagent_key)
	GrantStartingResources(_resources, content_pool)

## Load point for a loaded or new game: its act's assets.
func EnterGame() -> void:
	_asset_load_points.PrepareAct(_progress.GetCurrentAct())
	if(ProgressHandler.Tutorial_Stage.ADVENTURE == _progress.GetTutorialStage()):
		EnterTutorial()
	else:
		EnterHub()

func EnterTutorial() -> void:
	if(not TutorialFlow.IsTutorial(_adventure_state_handler._state)):
		_adventure_state_handler._state = TutorialFlow.StartAdventure(GameModeRegistry.Active().tutorial_adventure)
		_save_manager.RequestAutosave()
	if(TutorialFlow.IsFinished(_adventure_state_handler._state)):
		FinishTutorial()
		return
	var context_container: ContextContainer = ContextContainer.new()
	context_container._adventure_state = _adventure_state_handler._state
	context_container._previous_scene = ADVENTURE_SCENE
	context_container._arguments["Hub_Scene"] = _progress.GetCurrentAct().hub_scene
	context_container._arguments["Act"] = _progress.GetCurrentAct()
	context_container._scene = ADVENTURE_SCENE
	change_scene(context_container)

func FinishTutorial() -> void:
	TutorialFlow.ApplyFinish(_adventure_state_handler, _resources, _progress,
			GameModeRegistry.Active().tutorial_fortunes_favor_bone)
	_save_manager.RequestAutosave()
	EnterHub()

## Load point for an act picked on the Overworld.
func EnterAct(p_act: ActData) -> void:
	_progress.SetCurrentAct(p_act)
	_asset_load_points.PrepareAct(p_act)
	_save_manager.RequestAutosave()
	EnterHub()

func EnterHub() -> void:
	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = _progress.GetCurrentAct().hub_scene
	change_scene(context_container)

func EnterRegionMap() -> void:
	var context_container: ContextContainer = ContextContainer.new()
	context_container._scene = _progress.GetCurrentAct().region_map_scene
	change_scene(context_container)

## The reagents a new game may start with under p_content_pool: everything the pool allows
## that is not brew-only.
static func StartingReagentCandidates(p_content_pool: ContentPool) -> Array[String]:
	var candidate_keys: Array[String] = []
	for reagent_key: String in ReagentRegistry.REAGENTS.keys():
		var reagent: ReagentData = ReagentRegistry.REAGENTS[reagent_key]
		if(reagent.brew_only or not p_content_pool.AllowsReagent(reagent_key, reagent.rarity)):
			continue
		candidate_keys.append(reagent_key)
	return candidate_keys

static func GrantStartingResources(p_resources: ResourceHandler, p_content_pool: ContentPool) -> void:
	p_resources.AddSilver(p_content_pool.starting_silver)
	p_resources.AddSupplies(p_content_pool.starting_supplies)
	p_resources.AddFortunesFavor(FortuneFavorTier.TierType.BONE, p_content_pool.starting_fortunes_favor_bone)
	p_resources.AddFortunesFavor(FortuneFavorTier.TierType.BRASS, p_content_pool.starting_fortunes_favor_brass)
	p_resources.AddFortunesFavor(
			FortuneFavorTier.TierType.PARCHMENT, p_content_pool.starting_fortunes_favor_parchment)

## Shows the scene at once when its assets are ready; otherwise behind the loading screen.
func change_scene(p_context: ContextContainer) -> void:
	var act: ActData = _progress.GetCurrentAct()
	if not _asset_load_points.IsPrepared(act):
		push_error("The act changed to %s without passing a load point." % act.resource_path)
		_asset_load_points.PrepareAct(act)
	var required: Array[String] = AssetLoadPoints.RequiredPaths(p_context, act)
	_asset_load_points.Require(required)
	var is_waiting: bool = _queued_context != null
	if not is_waiting and _asset_load_points.IsReady(required):
		_deferred_change_scene(p_context)
		return
	_queued_context = p_context
	if not is_waiting:
		_WaitForQueuedScene()

func _WaitForQueuedScene() -> void:
	while true:
		var required: Array[String] = AssetLoadPoints.RequiredPaths(_queued_context, _progress.GetCurrentAct())
		if _asset_load_points.IsReady(required):
			break
		_loading_screen.ShowProgress(_asset_load_points.LoadProgress(required))
		await get_tree().process_frame
	_loading_screen.Close()
	var context: ContextContainer = _queued_context
	_queued_context = null
	_deferred_change_scene(context)

func _deferred_change_scene(p_context: ContextContainer) -> void:
	if(_current_scene.name != "Main" and _current_scene.name != "RunFromEditor"):
		self.remove_child(_current_scene)
		_current_scene.call_deferred("free")

	var scene: PackedScene = (_asset_cache.Get(p_context._scene) if _asset_cache.Contains(p_context._scene)
			else ResourceLoader.load(p_context._scene)) as PackedScene
	_current_scene = scene.instantiate()
	add_child(_current_scene)
	print("current scene is: ", _current_scene)
	_current_scene.Init(p_context)
	var track_path: String = MusicTrackPathFor(p_context, _progress.GetCurrentAct())
	Audio_Handler.PlayMusic(_asset_cache.Get(track_path) as AudioStream, MUSIC_FADE_SECONDS)
	# Hub load point: the act's adventures load in the background while the player is here.
	if p_context._scene == _progress.GetCurrentAct().hub_scene:
		_asset_load_points.RequestAdventureBundles()

static func MusicTrackPathFor(p_context: ContextContainer, p_hub_act: ActData) -> String:
	if p_context._adventure_state != null and p_context._adventure_state.adventure != null:
		return p_context._adventure_state.adventure.music_track_path
	if p_context._scene in SILENT_SCENES:
		return ""
	return p_hub_act.music_track_path
