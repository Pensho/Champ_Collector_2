extends GutTest

const ASSET_PATH: String = "res://Data/Cancel_Shortcut.tres"
const ASSET_UID: String = "uid://o4dnvex7lacs"

var _cache: AssetCache

func before_each() -> void:
	_cache = AssetCache.new()

func test_get_returns_and_keeps_a_requested_asset() -> void:
	_cache.RequestBundle([ASSET_PATH] as Array[String])
	var first: Resource = _cache.Get(ASSET_PATH)

	assert_not_null(first, "Get should return a requested asset")
	assert_same(_cache.Get(ASSET_PATH), first, "A second Get should return the kept asset")

func test_unrequested_get_loads_and_reports_it() -> void:
	assert_not_null(_cache.Get(ASSET_PATH), "Get should still load an unrequested asset")
	assert_push_error("outside a load point", "An asset no load point requested is reported")

func test_uid_and_path_share_one_entry() -> void:
	_cache.RequestBundle([ASSET_PATH] as Array[String])
	assert_same(_cache.Get(ASSET_UID), _cache.Get(ASSET_PATH),
		"A uid:// and a res:// reference to one file should resolve to the same entry")

func test_empty_path_returns_null() -> void:
	assert_null(_cache.Get(""))

func test_requested_bundle_becomes_ready() -> void:
	var bundle: Array[String] = [ASSET_PATH, ""]
	assert_false(_cache.IsBundleReady(bundle), "An unrequested bundle is not ready")

	_cache.RequestBundle(bundle)
	assert_not_null(_cache.Get(ASSET_PATH), "Get should finish a pending request")

	assert_true(_cache.IsBundleReady(bundle), "A bundle whose assets are kept is ready")
	assert_eq(_cache.BundleProgress(bundle), 1.0, "A ready bundle reports full progress")
	assert_true(_cache.Contains(ASSET_UID), "A kept asset is contained under either reference")

func test_released_bundle_is_no_longer_ready() -> void:
	var bundle: Array[String] = [ASSET_UID]
	_cache.RequestBundle(bundle)
	_cache.Get(ASSET_UID)

	_cache.ReleaseBundle(bundle)

	assert_false(_cache.IsBundleReady(bundle), "Releasing a bundle drops its assets")

func test_adventure_bundle_collects_music_biome_and_battle_assets() -> void:
	var adventure: AdventureData = AdventureData.new()
	adventure.music_track_path = "res://adventure.mp3"
	adventure.biome = BiomeData.new()
	adventure.biome.visual_data_path = "res://visuals.tres"
	adventure.biome.stage_scene_paths = ["res://stage_a.tscn", "res://stage_b.tscn"]
	var fight: Context_Battle = Context_Battle.new()
	fight._stage_scene_path = "res://stage_a.tscn"
	fight._environment_effect_paths = ["res://rain.tscn"]
	adventure.battle_variants[fight] = 1
	var boss: Context_Battle = Context_Battle.new()
	boss._stage_scene_path = "res://boss_stage.tscn"
	adventure.boss_battle_variants.append(boss)
	adventure.mini_boss_battle_variants[Context_Battle.new()] = 1

	assert_eq(adventure.CollectBundlePaths(), [
		"res://adventure.mp3", "res://visuals.tres", "res://stage_a.tscn", "res://stage_b.tscn",
		"res://rain.tscn", "res://boss_stage.tscn"] as Array[String],
		"Each asset appears once and empty paths are skipped")

func test_act_bundle_collects_hub_assets_and_selection_art() -> void:
	var act: ActData = ActData.new()
	act.music_track_path = "res://hub.mp3"
	act.hub_scene = "res://hub.tscn"
	var adventure: AdventureData = AdventureData.new()
	adventure.selection_texture_path = "res://selection.png"
	adventure.music_track_path = "res://adventure.mp3"
	act.adventures = [adventure]

	assert_eq(act.CollectBundlePaths(), [
		"res://hub.mp3", "res://hub.tscn", "res://selection.png"] as Array[String],
		"The act bundle holds hub-level assets, not the adventures' own")
