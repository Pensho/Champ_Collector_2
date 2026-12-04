class_name AssetLoadPoints extends RefCounted

## Requests presentation assets at the game's load points: an act's bundle when the act is set,
## and its adventures' bundles once the hub is entered. Everything requested under one act is
## released together when the act changes. Requests wait while the act's pack is not mounted.

var _cache: AssetCache
var _pack_loader: ActPackLoader
var _act: ActData = null
var _act_paths: Array[String] = []
var _waiting_paths: Array[String] = []

func _init(p_cache: AssetCache, p_pack_loader: ActPackLoader) -> void:
	_cache = p_cache
	_pack_loader = p_pack_loader

func IsPrepared(p_act: ActData) -> bool:
	return _act == p_act

func PrepareAct(p_act: ActData) -> void:
	if IsPrepared(p_act):
		return
	_cache.ReleaseBundle(_act_paths)
	_act = p_act
	_act_paths = []
	_waiting_paths = []
	if p_act != null:
		Require(p_act.CollectBundlePaths())
		_pack_loader.EnsureMounted(p_act)

func OnActMounted(p_act: ActData) -> void:
	if p_act != _act:
		return
	var waiting: Array[String] = _waiting_paths
	_waiting_paths = []
	_cache.RequestBundle(waiting)

## False while the act's pack is missing: its uid:// paths cannot resolve before it mounts.
func IsReady(p_paths: Array[String]) -> bool:
	return _pack_loader.IsMounted(_act) and _cache.IsBundleReady(p_paths)

## Download progress while the act's pack is missing, then the bundle's load progress.
func LoadProgress(p_paths: Array[String]) -> float:
	if not _pack_loader.IsMounted(_act):
		return _pack_loader.DownloadProgress()
	return _cache.BundleProgress(p_paths)

func RequestAdventureBundles() -> void:
	if _act == null:
		return
	for adventure: AdventureData in _act.adventures:
		if adventure != null:
			Require(adventure.CollectBundlePaths())

## Requests the paths under the current act, so they are released with it.
func Require(p_paths: Array[String]) -> void:
	for path: String in p_paths:
		if not _act_paths.has(path):
			_act_paths.append(path)
	if _pack_loader.IsMounted(_act):
		_cache.RequestBundle(p_paths)
	else:
		_waiting_paths.append_array(p_paths)

## The assets the scene in p_context needs before it shows: the act's bundle outside the silent
## menus, plus the adventure's bundle and the battle's own stage when the context carries them.
static func RequiredPaths(p_context: ContextContainer, p_act: ActData) -> Array[String]:
	var paths: Array[String] = []
	if p_context._adventure_state != null and p_context._adventure_state.adventure != null:
		paths.append_array(p_act.CollectBundlePaths())
		paths.append_array(p_context._adventure_state.adventure.CollectBundlePaths())
	elif not p_context._scene in Main_Instance.SILENT_SCENES:
		paths.append_array(p_act.CollectBundlePaths())
	var battle_context: Context_Battle = p_context._static_context as Context_Battle
	if battle_context != null:
		paths.append_array(battle_context.CollectBundlePaths())
	return AdventureData.UniqueNonEmptyPaths(paths)
