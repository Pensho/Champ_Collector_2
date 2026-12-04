class_name AssetCache extends RefCounted

## Holds presentation assets (scenes, textures, audio) loaded by path. Keys are resolved to
## res:// paths, so a uid:// and a res:// reference to the same file share one entry.

var _loaded: Dictionary[String, Resource] = {}
var _pending: Dictionary[String, bool] = {}

static func Key(p_path: String) -> String:
	if p_path.is_empty():
		return ""
	return ResourceUID.ensure_path(p_path)

func RequestBundle(p_paths: Array[String]) -> void:
	for path: String in p_paths:
		var key: String = Key(path)
		if key.is_empty() or _loaded.has(key) or _pending.has(key):
			continue
		if ResourceLoader.load_threaded_request(key) == OK:
			_pending[key] = true
		else:
			push_error("AssetCache could not request %s." % key)

func IsBundleReady(p_paths: Array[String]) -> bool:
	var is_ready: bool = true
	for path: String in p_paths:
		var key: String = Key(path)
		if key.is_empty() or _loaded.has(key):
			continue
		if not _pending.has(key):
			is_ready = false
		elif ResourceLoader.load_threaded_get_status(key) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			is_ready = false
		else:
			_Collect(key)
	return is_ready

func Contains(p_path: String) -> bool:
	var key: String = Key(p_path)
	return _loaded.has(key) or _pending.has(key)

## Fraction of the bundle loaded so far, from 0.0 to 1.0.
func BundleProgress(p_paths: Array[String]) -> float:
	var total: float = 0.0
	var counted: int = 0
	for path: String in p_paths:
		var key: String = Key(path)
		if key.is_empty():
			continue
		counted += 1
		if _loaded.has(key):
			total += 1.0
		elif _pending.has(key):
			var progress: Array = []
			ResourceLoader.load_threaded_get_status(key, progress)
			total += float(progress[0]) if not progress.is_empty() else 0.0
	return total / counted if counted > 0 else 1.0

## Returns the asset, finishing a pending request. An asset no load point requested loads now,
## and debug builds report it.
func Get(p_path: String) -> Resource:
	var key: String = Key(p_path)
	if key.is_empty():
		return null
	if _loaded.has(key):
		return _loaded[key]
	if _pending.has(key):
		return _Collect(key)
	if OS.is_debug_build():
		push_error("%s loaded outside a load point." % key)
	var resource: Resource = ResourceLoader.load(key)
	if resource != null:
		_loaded[key] = resource
	return resource

func ReleaseBundle(p_paths: Array[String]) -> void:
	for path: String in p_paths:
		var key: String = Key(path)
		if _pending.has(key):
			_Collect(key)
		_loaded.erase(key)

func _Collect(p_key: String) -> Resource:
	_pending.erase(p_key)
	var resource: Resource = ResourceLoader.load_threaded_get(p_key)
	if resource == null:
		push_error("AssetCache failed to load %s." % p_key)
	else:
		_loaded[p_key] = resource
	return resource
