class_name KeyWordColors
extends Node

const MARKUP_PATTERN: String = "\\[keyword(?:=([^\\]]+))?\\](.*?)\\[/keyword\\]"

const KEYWORDS: Dictionary[String, Color] = {
	"Speed": Color(0.929, 0.8, 0.0, 1.0),
	"Attack": Color(1.0, 0.0, 0.0, 1.0),
	"Defence": Color(0.178, 0.515, 1.0, 1.0),
	"Health": Color(0.0, 0.73, 0.253, 1.0),
	"Accuracy": Color(0.808, 0.002, 0.988, 1.0),
	"Resistance": Color(0.582, 0.136, 1.0, 1.0),
	"Mysticism": Color(0.932, 0.0, 0.643, 1.0),
	"Knowledge": Color(0.934, 0.254, 0.0, 1.0),
	
	"Critical": Color(0.476, 0.714, 1.0, 1.0),
	
	"Stack": Color(0.441, 0.777, 0.668, 1.0),
	"Stacks": Color(0.441, 0.777, 0.668, 1.0),
	"Charge": Color(0.441, 0.777, 0.668, 1.0),
	"Charges": Color(0.441, 0.777, 0.668, 1.0),

	"Burn": Color(1.0, 0.0, 0.0, 1.0),
	"Burning": Color(1.0, 0.0, 0.0, 1.0),

	"Bleed": Color(1.0, 0.29, 0.29, 1.0),

	"Barrier": Color(0.6, 0.85, 1.0, 1.0),
}

## Turns [keyword]...[/keyword] markup into colour tags. The keyword is named by "=Name" in the
## opening tag, or else by the enclosed text; an unknown keyword keeps its text uncoloured.
static func Resolve(p_text: String) -> String:
	var resolved: String = p_text
	for found: RegExMatch in RegEx.create_from_string(MARKUP_PATTERN).search_all(p_text):
		var shown: String = found.get_string(2)
		var keyword: String = found.get_string(1) if "" != found.get_string(1) else shown
		var color_code: String = _ColorCode(keyword)
		resolved = resolved.replace(found.get_string(0),
				shown if color_code.is_empty() else "[color=%s]%s[/color]" % [color_code, shown])
	return resolved

## Removes the markup, for text shown in a plain label.
static func Strip(p_text: String) -> String:
	return RegEx.create_from_string(MARKUP_PATTERN).sub(p_text, "$2", true)

## Marks a word that is assembled at runtime rather than written in the source text.
static func Mark(p_keyword: String, p_shown: String) -> String:
	return "[keyword=%s]%s[/keyword]" % [p_keyword, p_shown]

static func _ColorCode(p_keyword: String) -> String:
	for keyword: String in KEYWORDS:
		if 0 == keyword.nocasecmp_to(p_keyword):
			return KEYWORDS[keyword].to_html()
	return ""
