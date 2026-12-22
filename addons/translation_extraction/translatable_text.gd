@tool
class_name TranslatableText extends RefCounted

## The player-facing text that template generation cannot find on its own: resource fields,
## trait titles and templates assigned to _title and _body, combat texts passed to
## EmitTraitText, and tab titles set in scenes.

## Every other string field in a resource is a path, an identity key or a mode name.
const RESOURCE_FIELDS: Array[String] = [
	"name", "_name", "display_name", "description", "_description", "summary",
	"_thematic_hint", "_phase_two_text", "_info_box_text", "_hint_text",
]
## Parsing this marker resource yields the script texts and scene tab titles.
const TRAIT_TEXT_SOURCE: String = "res://Data/Localization/trait_text_source.tres"
const SCRIPT_FOLDERS: Array[String] = ["res://Scripts/Character/character_traits/", "res://Scripts/Battle/"]
const SCENE_FOLDER: String = "res://Scenes/"
const DEBUG_SCENE_FOLDER: String = "res://Scenes/debug/"

const _FIELD_PATTERN: String = "(?m)^(\\w+) = \"((?:[^\"\\\\]|\\\\.)*)\""
const _LITERAL: String = "\"((?:[^\"\\\\\\n]|\\\\.)*)\""

static func FromResourceText(p_text: String) -> PackedStringArray:
	var found: PackedStringArray = []
	for field: RegExMatch in RegEx.create_from_string(_FIELD_PATTERN).search_all(p_text):
		if field.get_string(1) in RESOURCE_FIELDS and not field.get_string(2).is_empty():
			found.append(field.get_string(2).c_unescape())
	return found

## Joins the string literals of each `_title = ...` or `_body = ...` statement, as GDScript would,
## and takes the literal text argument of each EmitTraitText call.
static func FromScriptSource(p_source: String) -> PackedStringArray:
	var statement: RegEx = RegEx.create_from_string(
			"\\b(?:_title|_body)\\s*=\\s*\\(?\\s*(" + _LITERAL + "(?:[\\s\\\\+]*" + _LITERAL + ")*)")
	var literal: RegEx = RegEx.create_from_string(_LITERAL)
	var found: PackedStringArray = []
	for assignment: RegExMatch in statement.search_all(p_source):
		var text: String = ""
		for part: RegExMatch in literal.search_all(assignment.get_string(1)):
			text += part.get_string(1).c_unescape()
		found.append(text)
	var emitted: RegEx = RegEx.create_from_string("\\bEmitTraitText\\([^,()]+,\\s*" + _LITERAL)
	for call: RegExMatch in emitted.search_all(p_source):
		found.append(call.get_string(1).c_unescape())
	return found

## TabBar and TabContainer titles, which the built-in scene parser skips.
static func FromSceneText(p_text: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var title: RegEx = RegEx.create_from_string("(?m)^tab_\\d+/title = " + _LITERAL)
	for match: RegExMatch in title.search_all(p_text):
		if not match.get_string(1).is_empty():
			found.append(match.get_string(1).c_unescape())
	return found

static func FromScripts() -> PackedStringArray:
	var found: PackedStringArray = []
	for folder: String in SCRIPT_FOLDERS:
		for path: String in _FilesUnder(folder, ".gd"):
			found.append_array(FromScriptSource(FileAccess.get_file_as_string(path)))
	for path: String in _FilesUnder(SCENE_FOLDER, ".tscn"):
		if not path.begins_with(DEBUG_SCENE_FOLDER):
			found.append_array(FromSceneText(FileAccess.get_file_as_string(path)))
	return found

static func _FilesUnder(p_folder: String, p_extension: String) -> PackedStringArray:
	var paths: PackedStringArray = []
	for file_name: String in DirAccess.get_files_at(p_folder):
		if file_name.ends_with(p_extension):
			paths.append(p_folder.path_join(file_name))
	for folder_name: String in DirAccess.get_directories_at(p_folder):
		paths.append_array(_FilesUnder(p_folder.path_join(folder_name), p_extension))
	return paths
