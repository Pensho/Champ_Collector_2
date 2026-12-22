@tool
extends EditorScript

## Enables the translation extraction plugin, registers the language files, bundles the line
## breaking data that Chinese needs in exports, and lists every source of player-facing text for
## template generation. Run from the script editor
## (File > Run) whenever files are added, then generate the template from
## Project Settings > Localization > Template Generation.

const SOURCES_SETTING: String = "internationalization/locale/translations_pot_files"
const TRANSLATIONS_SETTING: String = "internationalization/locale/translations"
const TEXT_SERVER_DATA_SETTING: String = "internationalization/locale/include_text_server_data"
const LANGUAGE_FOLDER: String = "res://Data/Localization"
const EXTENSIONS: Array[String] = ["gd", "tscn", "tres"]
const EXCLUDED_FOLDERS: Array[String] = [
	"res://.godot", "res://addons", "res://Scenes/debug", "res://Scripts/Debug", "res://Tests", "res://Tools",
]

func _run() -> void:
	EditorInterface.set_plugin_enabled("translation_extraction", true)
	var sources: PackedStringArray = _SourcesUnder("res://")
	sources.sort()
	ProjectSettings.set_setting(SOURCES_SETTING, sources)
	var languages: PackedStringArray = []
	for file_name: String in DirAccess.get_files_at(LANGUAGE_FOLDER):
		if file_name.ends_with(".po"):
			languages.append(LANGUAGE_FOLDER.path_join(file_name))
	ProjectSettings.set_setting(TRANSLATIONS_SETTING, languages)
	ProjectSettings.set_setting(TEXT_SERVER_DATA_SETTING, true)
	ProjectSettings.save()
	print("Template generation lists %d files; %d language files registered." % [sources.size(), languages.size()])

func _SourcesUnder(p_folder: String) -> PackedStringArray:
	var sources: PackedStringArray = []
	if p_folder.trim_suffix("/") in EXCLUDED_FOLDERS:
		return sources
	for file_name: String in DirAccess.get_files_at(p_folder):
		if file_name.get_extension() in EXTENSIONS:
			sources.append(p_folder.path_join(file_name))
	for folder_name: String in DirAccess.get_directories_at(p_folder):
		sources.append_array(_SourcesUnder(p_folder.path_join(folder_name)))
	return sources
