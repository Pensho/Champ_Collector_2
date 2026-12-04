extends GutTest

## An act's pack folders ship apart from the base pack on the web, so nothing outside them may
## load their files directly, and the Web preset must leave them out of the base pack.

const ACTS_FOLDER: String = "res://Data/Adventure_Data/Acts"
const SCANNED_FOLDERS: Array[String] = ["res://Data", "res://Scenes", "res://Assets", "res://Scripts"]
const SCANNED_EXTENSIONS: Array[String] = ["tscn", "tres", "gd"]
const WEB_PRESET_NAME: String = "Web"

var _pack_folders: Array[String] = []

func before_all() -> void:
	for file_name: String in DirAccess.get_files_at(ACTS_FOLDER):
		var act: ActData = load(ACTS_FOLDER.path_join(file_name)) as ActData
		if act != null:
			_pack_folders.append_array(act.pack_folders)

func test_pack_folders_exist() -> void:
	for folder: String in _pack_folders:
		assert_true(DirAccess.dir_exists_absolute(folder), "%s is listed as a pack folder" % folder)

func test_web_preset_leaves_pack_folders_out_of_the_base_pack() -> void:
	var exclude_filter: PackedStringArray = _WebExcludeFilter()
	for folder: String in _pack_folders:
		assert_has(exclude_filter, folder + "/*", "The Web preset should exclude %s" % folder)

func test_nothing_outside_a_pack_loads_its_files_directly() -> void:
	var packed_references: Array[String] = []
	for folder: String in _pack_folders:
		_CollectPackedReferences(folder, packed_references)
	for folder: String in SCANNED_FOLDERS:
		_AssertNoDirectReferences(folder, packed_references)
	pass_test("Checked every scene, resource and script outside the pack folders")

func _IsInPack(p_path: String) -> bool:
	return _pack_folders.any(func(p_folder: String) -> bool: return p_path.begins_with(p_folder + "/"))

func _CollectPackedReferences(p_folder: String, p_references: Array[String]) -> void:
	for subfolder: String in DirAccess.get_directories_at(p_folder):
		_CollectPackedReferences(p_folder.path_join(subfolder), p_references)
	for file_name: String in DirAccess.get_files_at(p_folder):
		if file_name.get_extension() in ["import", "uid"]:
			continue
		var path: String = p_folder.path_join(file_name)
		p_references.append('"%s"' % path)
		var id: int = ResourceLoader.get_resource_uid(path)
		if id != ResourceUID.INVALID_ID:
			p_references.append('"%s"' % ResourceUID.id_to_text(id))

## Direct loads are ext_resource entries and preload() calls; path strings in data fields are
## fine, since those load through AssetCache once the pack is mounted.
func _AssertNoDirectReferences(p_folder: String, p_references: Array[String]) -> void:
	for subfolder: String in DirAccess.get_directories_at(p_folder):
		_AssertNoDirectReferences(p_folder.path_join(subfolder), p_references)
	for file_name: String in DirAccess.get_files_at(p_folder):
		var path: String = p_folder.path_join(file_name)
		if not file_name.get_extension() in SCANNED_EXTENSIONS or _IsInPack(path):
			continue
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if not (line.begins_with("[ext_resource") or line.contains("preload(")):
				continue
			for reference: String in p_references:
				if line.contains(reference):
					fail_test("%s loads %s from an act pack directly" % [path, reference])

func _WebExcludeFilter() -> PackedStringArray:
	var presets: ConfigFile = ConfigFile.new()
	presets.load("res://export_presets.cfg")
	for section: String in presets.get_sections():
		if presets.get_value(section, "name", "") == WEB_PRESET_NAME:
			return str(presets.get_value(section, "exclude_filter", "")).split(",", false)
	return PackedStringArray()
