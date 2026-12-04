extends SceneTree

## Builds one resource pack per act that lists pack folders, named and laid out the way
## ActPackLoader downloads them. Packs are unencrypted, as the base pack is with the official
## web template, which cannot decrypt a custom key.
## Run from the project root:
##   godot --headless --path . --script res://Tools/build_act_packs.gd -- <output folder>
## Project classes load at run time: this script compiles before the autoloads they use exist.

const ACTS_FOLDER: String = "res://Data/Adventure_Data/Acts"
const PACK_LOADER_SCRIPT_PATH: String = "res://Scripts/Worldview/act_pack_loader.gd"

var _pack_loader_script: GDScript

func _initialize() -> void:
	_pack_loader_script = load(PACK_LOADER_SCRIPT_PATH)
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments.is_empty():
		push_error("Pass the output folder after --")
		quit(1)
		return
	for file_name: String in DirAccess.get_files_at(ACTS_FOLDER):
		if file_name.get_extension() != "tres":
			continue
		var act: Resource = load(ACTS_FOLDER.path_join(file_name))
		var pack_folders: Array = act.get("pack_folders") if act != null else []
		if not pack_folders.is_empty():
			_BuildPack(act, pack_folders, arguments[0])
	quit()

func _BuildPack(p_act: Resource, p_pack_folders: Array, p_output_folder: String) -> void:
	var pack_name: String = p_act.call("PackName")
	var pack_path: String = p_output_folder.path_join(
			_pack_loader_script.PackFileName(p_act, _pack_loader_script.Version()))
	var packer: PCKPacker = PCKPacker.new()
	packer.pck_start(pack_path)
	var uids: Dictionary[String, String] = {}
	for folder: String in p_pack_folders:
		_AddFolder(packer, folder, uids)

	var manifest_path: String = p_output_folder.path_join(pack_name + "_uids.json")
	var manifest: FileAccess = FileAccess.open(manifest_path, FileAccess.WRITE)
	manifest.store_string(JSON.stringify(uids))
	manifest.close()
	packer.add_file(_pack_loader_script.ManifestPath(pack_name), manifest_path)
	packer.flush(true)
	DirAccess.remove_absolute(manifest_path)
	print("Built %s with %d resources." % [pack_path, uids.size()])

func _AddFolder(p_packer: PCKPacker, p_folder: String, p_uids: Dictionary[String, String]) -> void:
	for subfolder: String in DirAccess.get_directories_at(p_folder):
		_AddFolder(p_packer, p_folder.path_join(subfolder), p_uids)
	for file_name: String in DirAccess.get_files_at(p_folder):
		var path: String = p_folder.path_join(file_name)
		if file_name.get_extension() in ["uid", "import"]:
			continue
		if FileAccess.file_exists(path + ".import"):
			var import_config: ConfigFile = ConfigFile.new()
			import_config.load(path + ".import")
			p_packer.add_file(path + ".import", ProjectSettings.globalize_path(path + ".import"))
			for imported_path: String in import_config.get_value("deps", "dest_files", []):
				p_packer.add_file(imported_path, ProjectSettings.globalize_path(imported_path))
		else:
			p_packer.add_file(path, ProjectSettings.globalize_path(path))
		var id: int = ResourceLoader.get_resource_uid(path)
		if id != ResourceUID.INVALID_ID:
			p_uids[ResourceUID.id_to_text(id)] = path
