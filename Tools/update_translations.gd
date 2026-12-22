extends SceneTree

## Merges the translation template into every language's .po file, creating missing ones. Run
## from the project root after regenerating the template:
## godot --headless -s Tools/update_translations.gd

const TEMPLATE: String = "res://Data/Localization/messages.pot"
const PLURAL_RULES: Dictionary[String, String] = {
	"sv": "nplurals=2; plural=(n != 1);",
	"de": "nplurals=2; plural=(n != 1);",
	"es": "nplurals=2; plural=(n != 1);",
	"fr": "nplurals=2; plural=(n > 1);",
	"zh_CN": "nplurals=1; plural=0;",
	"ko": "nplurals=1; plural=0;",
	"ru": "nplurals=3; plural=(n%10==1 && n%100!=11 ? 0 : n%10>=2 && n%10<=4 && (n%100<10 || n%100>=20) ? 1 : 2);",
}

func _initialize() -> void:
	var template: Array[Dictionary] = TranslationCatalog.Parse(FileAccess.get_file_as_string(TEMPLATE))
	for locale: String in PLURAL_RULES:
		var path: String = TEMPLATE.get_base_dir().path_join(locale + ".po")
		var existing: Array[Dictionary] = [TranslationCatalog.Header(locale, PLURAL_RULES[locale])]
		if FileAccess.file_exists(path):
			existing = TranslationCatalog.Parse(FileAccess.get_file_as_string(path))
		var merged: Array[Dictionary] = TranslationCatalog.Merge(template, existing)
		FileAccess.open(path, FileAccess.WRITE).store_string(TranslationCatalog.Text(merged))
		var missing: int = merged.slice(1).filter(func(p_entry: Dictionary) -> bool:
				return "" in p_entry.strings).size()
		print("%s: %d entries, %d untranslated." % [path, merged.size() - 1, missing])
	quit()
