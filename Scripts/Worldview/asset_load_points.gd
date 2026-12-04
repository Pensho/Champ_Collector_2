class_name AssetLoadPoints extends RefCounted

## Requests presentation assets at the game's load points: an act's bundle when the act is set,
## and its adventures' bundles once the hub is entered. Everything requested under one act is
## released together when the act changes.

var _cache: AssetCache
var _act: ActData = null
var _act_paths: Array[String] = []

func _init(p_cache: AssetCache) -> void:
	_cache = p_cache

func IsPrepared(p_act: ActData) -> bool:
	return _act == p_act

func PrepareAct(p_act: ActData) -> void:
	if IsPrepared(p_act):
		return
	_cache.ReleaseBundle(_act_paths)
	_act = p_act
	_act_paths = []
	if p_act != null:
		Require(p_act.CollectBundlePaths())

func RequestAdventureBundles() -> void:
	if _act == null:
		return
	for adventure: AdventureData in _act.adventures:
		if adventure != null:
			Require(adventure.CollectBundlePaths())

## Requests the paths under the current act, so they are released with it.
func Require(p_paths: Array[String]) -> void:
	_cache.RequestBundle(p_paths)
	for path: String in p_paths:
		if not _act_paths.has(path):
			_act_paths.append(path)

## The assets the scene in p_context needs before it shows: none for the silent menus, the act's
## bundle elsewhere, plus the adventure's own bundle for adventure and battle scenes.
static func RequiredPaths(p_context: ContextContainer, p_act: ActData) -> Array[String]:
	var paths: Array[String] = []
	if p_context._adventure_state != null and p_context._adventure_state.adventure != null:
		paths.append_array(p_act.CollectBundlePaths())
		paths.append_array(p_context._adventure_state.adventure.CollectBundlePaths())
	elif not p_context._scene in Main_Instance.SILENT_SCENES:
		paths.append_array(p_act.CollectBundlePaths())
	return paths
