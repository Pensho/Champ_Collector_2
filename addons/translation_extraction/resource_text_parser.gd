@tool
extends EditorTranslationParserPlugin

## Each entry is one msgid; the other gettext fields (context, plural, comment) stay empty.
func _parse_file(p_path: String) -> Array[PackedStringArray]:
	var strings: PackedStringArray = (TranslatableText.FromTraitScripts()
			if TranslatableText.TRAIT_TEXT_SOURCE == p_path
			else TranslatableText.FromResourceText(FileAccess.get_file_as_string(p_path)))
	var entries: Array[PackedStringArray] = []
	for text: String in strings:
		entries.append(PackedStringArray([text]))
	return entries

func _get_recognized_extensions() -> PackedStringArray:
	return PackedStringArray(["tres"])
