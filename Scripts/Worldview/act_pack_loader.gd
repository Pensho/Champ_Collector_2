class_name ActPackLoader extends Node

## On the web, an act listing pack folders ships as its own resource pack. This downloads the
## pack next to the page into user://, mounts it and registers its UIDs. Elsewhere every act is
## in the base pack and counts as mounted.

signal act_mounted(p_act: ActData)

const PACK_FOLDER: String = "user://act_packs"
const RETRY_SECONDS: float = 3.0

var _mounted: Array[String] = []
var _download: HTTPRequest = null
var _downloading_act: ActData = null
var _download_path: String = ""

static func UsesPacks() -> bool:
	return OS.has_feature("web") and not OS.has_feature("editor")

static func Version() -> String:
	return str(ProjectSettings.get_setting("application/config/version", ""))

static func PackFileName(p_act: ActData, p_version: String) -> String:
	return "%s_%s.pck" % [p_act.PackName(), p_version]

## Where a pack keeps its UID list, inside the pack.
static func ManifestPath(p_pack_name: String) -> String:
	return "res://Act_Packs/%s_uids.json" % p_pack_name

static func IsStale(p_file_name: String, p_version: String) -> bool:
	return not p_file_name.ends_with("_%s.pck" % p_version)

## Adds every uid:// to path pair in p_json_text to ResourceUID. Returns how many it registered.
static func RegisterUids(p_json_text: String) -> int:
	var pairs: Variant = JSON.parse_string(p_json_text)
	if not (pairs is Dictionary):
		return 0
	for uid_text: String in pairs.keys():
		var id: int = ResourceUID.text_to_id(uid_text)
		if ResourceUID.has_id(id):
			ResourceUID.set_id(id, pairs[uid_text])
		else:
			ResourceUID.add_id(id, pairs[uid_text])
	return pairs.size()

func _ready() -> void:
	if UsesPacks():
		_DeleteStalePacks()

func IsMounted(p_act: ActData) -> bool:
	return (p_act == null or p_act.pack_folders.is_empty() or not UsesPacks()
			or _mounted.has(p_act.PackName()))

func EnsureMounted(p_act: ActData) -> void:
	if IsMounted(p_act) or _downloading_act == p_act:
		return
	var local_path: String = PACK_FOLDER.path_join(PackFileName(p_act, Version()))
	if FileAccess.file_exists(local_path) and _Mount(p_act, local_path):
		return
	_StartDownload(p_act, local_path)

## Fraction of the current download received, 1.0 when nothing is downloading.
func DownloadProgress() -> float:
	if _download == null or _downloading_act == null:
		return 1.0
	var body_size: int = _download.get_body_size()
	if body_size <= 0:
		return 0.0
	return float(_download.get_downloaded_bytes()) / body_size

func _StartDownload(p_act: ActData, p_local_path: String) -> void:
	# The boot load point runs before Main_Instance joins the tree, and HTTPRequest needs it.
	if not is_inside_tree():
		_downloading_act = p_act
		await ready
	if _download == null:
		_download = HTTPRequest.new()
		add_child(_download)
		_download.request_completed.connect(_on_download_completed)
	else:
		_download.cancel_request()
	DirAccess.make_dir_recursive_absolute(PACK_FOLDER)
	_downloading_act = p_act
	_download_path = p_local_path
	var page_folder: String = str(JavaScriptBridge.eval("new URL('.', window.location.href).href", true))
	var url: String = page_folder + p_local_path.get_file()
	var error: Error = _download.request(url)
	if error != OK:
		push_warning("Could not request %s: %s" % [url, error_string(error)])
		_RetryDownload()

## The pack is written only once complete, so an interrupted download never leaves a file behind.
func _on_download_completed(p_result: int, p_response_code: int, _p_headers: PackedStringArray,
		p_body: PackedByteArray) -> void:
	var act: ActData = _downloading_act
	if p_result != HTTPRequest.RESULT_SUCCESS or p_response_code != 200:
		push_warning("Downloading %s failed: result %d, response code %d." % [
				_download_path.get_file(), p_result, p_response_code])
		_RetryDownload()
		return
	var pack_file: FileAccess = FileAccess.open(_download_path, FileAccess.WRITE)
	if pack_file == null or not pack_file.store_buffer(p_body):
		push_warning("Could not save %s: %s" % [_download_path, error_string(FileAccess.get_open_error())])
		_RetryDownload()
		return
	pack_file.close()
	_downloading_act = null
	if not _Mount(act, _download_path):
		_downloading_act = act
		_RetryDownload()

func _RetryDownload() -> void:
	var act: ActData = _downloading_act
	Notification_Handler.Notify(tr("Could not download {act}, trying again").format({"act": tr(act.display_name)}),
			Types.Notification_Kind.Failure)
	await get_tree().create_timer(RETRY_SECONDS).timeout
	if _downloading_act == act:
		_StartDownload(act, PACK_FOLDER.path_join(PackFileName(act, Version())))

func _Mount(p_act: ActData, p_local_path: String) -> bool:
	if not ProjectSettings.load_resource_pack(p_local_path):
		var saved: PackedByteArray = FileAccess.get_file_as_bytes(p_local_path)
		push_error("Could not mount the resource pack %s (%d bytes, starting %s)." % [
				p_local_path, saved.size(), saved.slice(0, 8).hex_encode()])
		DirAccess.remove_absolute(p_local_path)
		return false
	RegisterUids(FileAccess.get_file_as_string(ManifestPath(p_act.PackName())))
	_mounted.append(p_act.PackName())
	act_mounted.emit(p_act)
	return true

func _DeleteStalePacks() -> void:
	if not DirAccess.dir_exists_absolute(PACK_FOLDER):
		return
	for file_name: String in DirAccess.get_files_at(PACK_FOLDER):
		if IsStale(file_name, Version()):
			DirAccess.remove_absolute(PACK_FOLDER.path_join(file_name))
