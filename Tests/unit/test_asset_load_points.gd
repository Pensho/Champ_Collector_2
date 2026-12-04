extends GutTest

class RecordingCache extends AssetCache:
	var requested: Array[String] = []
	var released: Array[String] = []

	func RequestBundle(p_paths: Array[String]) -> void:
		requested.append_array(p_paths)

	func ReleaseBundle(p_paths: Array[String]) -> void:
		released.append_array(p_paths)

class FakePackLoader extends ActPackLoader:
	var is_mounted: bool = true
	var mount_requests: Array[ActData] = []

	func IsMounted(_p_act: ActData) -> bool:
		return is_mounted

	func EnsureMounted(p_act: ActData) -> void:
		mount_requests.append(p_act)

	func DownloadProgress() -> float:
		return 0.25

var _cache: RecordingCache
var _pack_loader: FakePackLoader
var _load_points: AssetLoadPoints
var _contexts: Array[ContextContainer] = []

func before_each() -> void:
	_cache = RecordingCache.new()
	_pack_loader = autofree(FakePackLoader.new())
	_load_points = AssetLoadPoints.new(_cache, _pack_loader)

func after_each() -> void:
	for context: ContextContainer in _contexts:
		context.free()
	_contexts.clear()

func _MakeAdventure(p_name: String) -> AdventureData:
	var adventure: AdventureData = AdventureData.new()
	adventure.selection_texture_path = "res://%s_selection.png" % p_name
	adventure.music_track_path = "res://%s_music.mp3" % p_name
	return adventure

func _MakeAct(p_name: String) -> ActData:
	var act: ActData = ActData.new()
	act.music_track_path = "res://%s_hub.mp3" % p_name
	act.hub_scene = "res://%s_hub.tscn" % p_name
	act.adventures = [_MakeAdventure(p_name + "_first"), _MakeAdventure(p_name + "_second")]
	return act

func _MakeContext(p_scene: String) -> ContextContainer:
	var context: ContextContainer = ContextContainer.new()
	context._scene = p_scene
	_contexts.append(context)
	return context

func test_preparing_an_act_requests_its_bundle_once() -> void:
	var act: ActData = _MakeAct("city")

	_load_points.PrepareAct(act)
	_load_points.PrepareAct(act)

	assert_eq(_cache.requested, act.CollectBundlePaths(), "The act's bundle is requested once")
	assert_true(_load_points.IsPrepared(act))

func test_hub_requests_every_adventure_bundle_of_the_act() -> void:
	var act: ActData = _MakeAct("city")
	_load_points.PrepareAct(act)

	_load_points.RequestAdventureBundles()

	for adventure: AdventureData in act.adventures:
		for path: String in adventure.CollectBundlePaths():
			assert_has(_cache.requested, path, "Each adventure's bundle is requested in the hub")

func test_changing_act_releases_everything_the_previous_act_requested() -> void:
	var first_act: ActData = _MakeAct("city")
	_load_points.PrepareAct(first_act)
	_load_points.RequestAdventureBundles()
	var first_act_paths: Array[String] = _cache.requested.duplicate()

	_load_points.PrepareAct(_MakeAct("spire"))

	assert_eq(_cache.released, first_act_paths,
		"The act bundle and its adventure bundles are released together")

func test_requests_wait_for_the_act_pack_and_follow_its_mount() -> void:
	var act: ActData = _MakeAct("spire")
	_pack_loader.is_mounted = false

	_load_points.PrepareAct(act)
	assert_eq(_pack_loader.mount_requests, [act] as Array[ActData], "The act's pack is asked for")
	assert_eq(_cache.requested, [] as Array[String], "Nothing loads before the pack is mounted")
	assert_false(_load_points.IsReady([] as Array[String]), "Nothing is ready before the pack is mounted")
	assert_eq(_load_points.LoadProgress(act.CollectBundlePaths()), 0.25,
		"Progress follows the download while the pack is missing")

	_pack_loader.is_mounted = true
	_load_points.OnActMounted(act)
	assert_eq(_cache.requested, act.CollectBundlePaths(), "The waiting bundle loads once mounted")

func test_silent_scene_requires_nothing() -> void:
	var context: ContextContainer = _MakeContext(Main_Instance.MAIN_MENU_SCENE)
	assert_eq(AssetLoadPoints.RequiredPaths(context, _MakeAct("city")), [] as Array[String])

func test_act_scene_requires_the_act_bundle() -> void:
	var act: ActData = _MakeAct("city")
	var context: ContextContainer = _MakeContext(act.hub_scene)
	assert_eq(AssetLoadPoints.RequiredPaths(context, act), act.CollectBundlePaths())

func test_adventure_scene_requires_the_act_and_adventure_bundles() -> void:
	var act: ActData = _MakeAct("city")
	var context: ContextContainer = _MakeContext(Main_Instance.ADVENTURE_SCENE)
	context._adventure_state = AdventureState.new()
	context._adventure_state.adventure = act.adventures[0]

	var expected: Array[String] = act.CollectBundlePaths()
	expected.append_array(act.adventures[0].CollectBundlePaths())
	assert_eq(AssetLoadPoints.RequiredPaths(context, act), expected)

func test_battle_context_requires_its_own_stage() -> void:
	var act: ActData = _MakeAct("city")
	var context: ContextContainer = _MakeContext(act.hub_scene)
	var battle: Context_Battle = Context_Battle.new()
	battle._stage_scene_path = "res://militia_stage.tscn"
	context._static_context = battle

	assert_has(AssetLoadPoints.RequiredPaths(context, act), "res://militia_stage.tscn",
		"A battle outside an adventure still waits on its own stage")

func test_saved_act_path_reads_the_progress_section() -> void:
	var save_data: Dictionary = {"ProgressHandler": {"current_act": "res://act.tres"}}
	assert_eq(ProgressHandler.SavedActPath(save_data), "res://act.tres")
	assert_eq(ProgressHandler.SavedActPath({}), "", "A save without progress data names no act")
