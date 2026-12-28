extends GutTest

# Every language file holds exactly the template's text, and each translation keeps the
# placeholders and keywords of its English source and can be drawn by the game font.

const FOLDER: String = "res://Data/Localization/"
const TEMPLATE: String = "res://Data/Localization/messages.pot"
const FONT: String = "res://Assets/Champ_Collector/Fonts/Default_Font.tres"

func test_every_language_file_matches_the_template() -> void:
	var template_keys: Array[String] = _Keys(_Catalog(TEMPLATE))
	var paths: Array[String] = _LanguageFiles()
	assert_gt(paths.size(), 0, "The scan should find the language files")
	for path: String in paths:
		assert_eq(_Keys(_Catalog(path)), template_keys,
				path + " is out of date: run Tools/update_translations.gd")

func test_every_text_is_translated() -> void:
	var untranslated: Array[String] = []
	for path: String in _LanguageFiles():
		for entry: Dictionary in _Catalog(path).slice(1):
			if "" in entry.strings:
				untranslated.append("%s: %s" % [path.get_file(), entry.id.left(60)])
	assert_eq(untranslated, [] as Array[String])

func test_translations_keep_their_placeholders_and_keywords() -> void:
	var problems: Array[String] = []
	for path: String in _LanguageFiles():
		for entry: Dictionary in _Catalog(path).slice(1):
			for translation: String in entry.strings:
				if not translation.is_empty() and not _Faithful(entry, translation):
					problems.append("%s: %s" % [path.get_file(), entry.id.left(60)])
	assert_eq(problems, [] as Array[String])

func test_translations_are_drawn_by_the_game_font() -> void:
	var missing: Dictionary[String, Array] = {}
	var font: Font = load(FONT)
	for path: String in _LanguageFiles():
		for entry: Dictionary in _Catalog(path).slice(1):
			for translation: String in entry.strings:
				for index: int in translation.length():
					var character: int = translation.unicode_at(index)
					if character >= 32 and not font.has_char(character):
						var key: String = path.get_file()
						if not String.chr(character) in missing.get(key, []):
							missing.get_or_add(key, []).append(String.chr(character))
	assert_eq(missing, {} as Dictionary[String, Array], "Add a fallback font that draws these")

## A plural form may drop the count, so it only has to match one of the two English forms.
func _Faithful(p_entry: Dictionary, p_translation: String) -> bool:
	var placeholders: Array[String] = _Placeholders(p_translation)
	var either_form: Array[String] = _Placeholders(p_entry.id + p_entry.plural)
	for source: String in [p_entry.id, p_entry.plural]:
		if source.is_empty():
			continue
		var placeholders_kept: bool = placeholders == _Placeholders(source) or (
				not p_entry.plural.is_empty() and placeholders.all(either_form.has))
		if placeholders_kept and _Keywords(p_translation) == _Keywords(source):
			return true
	return false

func _Placeholders(p_text: String) -> Array[String]:
	var found: Array[String] = []
	for match_result: RegExMatch in RegEx.create_from_string("\\{\\w+\\}").search_all(p_text):
		if not match_result.get_string(0) in found:
			found.append(match_result.get_string(0))
	found.sort()
	return found

func _Keywords(p_text: String) -> Array[String]:
	var names: Array[String] = []
	for found: RegExMatch in RegEx.create_from_string(KeyWordColors.MARKUP_PATTERN).search_all(p_text):
		var keyword: String = found.get_string(1) if "" != found.get_string(1) else found.get_string(2)
		names.append(keyword.to_lower())
	names.sort()
	return names

func _Catalog(p_path: String) -> Array[Dictionary]:
	return TranslationCatalog.Parse(FileAccess.get_file_as_string(p_path))

func _Keys(p_entries: Array[Dictionary]) -> Array[String]:
	var keys: Array[String] = []
	for entry: Dictionary in p_entries.slice(1):
		keys.append(TranslationCatalog.Key(entry))
	return keys

func _LanguageFiles() -> Array[String]:
	var paths: Array[String] = []
	for file_name: String in DirAccess.get_files_at(FOLDER):
		if file_name.ends_with(".po"):
			paths.append(FOLDER + file_name)
	return paths
