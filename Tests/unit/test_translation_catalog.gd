extends GutTest

const SAMPLE: String = """msgid ""
msgstr ""
"Language: fr\\n"
"Plural-Forms: nplurals=2; plural=(n > 1);\\n"

#: Scenes/a.tscn
msgid "Plain \\"quoted\\""
msgstr "Simple"

#: Scripts/b.gd
msgctxt "decimal separator"
msgid "."
msgstr ","

msgid ""
"First line,\\n"
"second line."
msgstr ""

msgid "{count} turn"
msgid_plural "{count} turns"
msgstr[0] "{count} tour"
msgstr[1] "{count} tours"
"""

func test_writing_a_parsed_catalogue_reproduces_it() -> void:
	var entries: Array[Dictionary] = TranslationCatalog.Parse(SAMPLE)
	assert_eq(entries.size(), 5)
	assert_eq(entries[1].id, "Plain \"quoted\"")
	assert_eq(entries[2].context, "decimal separator")
	assert_eq(entries[3].id, "First line,\nsecond line.")
	assert_eq(entries[4].strings, PackedStringArray(["{count} tour", "{count} tours"]))
	assert_eq(TranslationCatalog.Text(entries), SAMPLE)

func test_merge_keeps_translations_and_follows_the_template() -> void:
	var existing: Array[Dictionary] = TranslationCatalog.Parse(SAMPLE)
	var template: Array[Dictionary] = TranslationCatalog.Parse("""msgid ""
msgstr ""

#: Scenes/moved.tscn
msgid "Plain \\"quoted\\""
msgstr ""

msgid "New text"
msgstr ""

msgid "{count} stack"
msgid_plural "{count} stacks"
msgstr[0] ""
msgstr[1] ""
""")
	var merged: Array[Dictionary] = TranslationCatalog.Merge(template, existing)
	assert_eq(merged.size(), 4, "The header and the three template entries")
	assert_eq(merged[0].strings, existing[0].strings, "The language's header stays")
	assert_eq(merged[1].strings, PackedStringArray(["Simple"]))
	assert_eq(merged[1].comments, PackedStringArray(["#: Scenes/moved.tscn"]))
	assert_eq(merged[2].strings, PackedStringArray([""]))
	assert_eq(merged[3].strings, PackedStringArray(["", ""]), "One string per plural form")
