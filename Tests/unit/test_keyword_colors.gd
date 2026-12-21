extends GutTest

func test_english_markup_is_coloured_by_its_enclosed_word() -> void:
	var expected: String = "[color=%s]stack[/color]s" % KeyWordColors.KEYWORDS["Stack"].to_html()
	assert_eq(KeyWordColors.Resolve("[keyword]stack[/keyword]s"), expected)

func test_translated_markup_is_coloured_by_the_keyword_it_names() -> void:
	var expected: String = "Mehr [color=%s]Angriffs[/color]" % KeyWordColors.KEYWORDS["Attack"].to_html()
	assert_eq(KeyWordColors.Resolve("Mehr [keyword=Attack]Angriffs[/keyword]"), expected)

func test_unknown_keyword_keeps_its_text_uncoloured() -> void:
	assert_eq(KeyWordColors.Resolve("a [keyword=Nonsense]word[/keyword]"), "a word")

func test_strip_leaves_only_the_shown_text() -> void:
	assert_eq(KeyWordColors.Strip("[keyword]Health[/keyword] and [keyword=Speed]Tempo[/keyword]"),
			"Health and Tempo")
