class_name TranslationCatalog
extends RefCounted

## Reads, merges and writes gettext catalogues (.pot and .po files). An entry is a Dictionary:
## context, id, plural, strings (one per plural form, or one) and comments (whole "#" lines).

const _QUOTED: String = "^\"((?:[^\"\\\\]|\\\\.)*)\"$"

static func Parse(p_text: String) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var entry: Dictionary = _NewEntry()
	var field: String = ""
	var quoted: RegEx = RegEx.create_from_string(_QUOTED)
	for raw_line: String in p_text.split("\n"):
		var line: String = raw_line.strip_edges()
		if line.is_empty():
			continue
		if line.begins_with("#"):
			if not field.is_empty():
				entries.append(entry)
				entry = _NewEntry()
				field = ""
			if not line.begins_with("#~"):
				entry.comments.append(line)
			continue
		if line.begins_with("\""):
			_Append(entry, field, quoted.search(line).get_string(1).c_unescape())
			continue
		var keyword: String = line.get_slice(" ", 0)
		if ("msgctxt" == keyword or "msgid" == keyword) and field.begins_with("msgstr"):
			entries.append(entry)
			entry = _NewEntry()
		field = keyword
		if field.begins_with("msgstr"):
			entry.strings.append("")
		_Append(entry, field, quoted.search(line.substr(keyword.length() + 1)).get_string(1).c_unescape())
	if not field.is_empty():
		entries.append(entry)
	return entries

## The template's entries carrying the existing translations of the same text and context. Text
## no longer in the template is dropped; new text gets one empty string per plural form.
static func Merge(p_template: Array[Dictionary], p_existing: Array[Dictionary]) -> Array[Dictionary]:
	var header: Dictionary = p_existing[0]
	var plural_forms: int = PluralFormCount(header.strings[0])
	var translated: Dictionary[String, Dictionary] = {}
	for entry: Dictionary in p_existing.slice(1):
		translated[Key(entry)] = entry
	var merged: Array[Dictionary] = [header]
	for entry: Dictionary in p_template:
		if entry.id.is_empty():
			continue
		var result: Dictionary = entry.duplicate(true)
		var previous: Dictionary = translated.get(Key(entry), {})
		if not previous.is_empty() and previous.plural == entry.plural:
			result.strings = previous.strings.duplicate()
		else:
			result.strings = PackedStringArray()
			result.strings.resize(1 if entry.plural.is_empty() else plural_forms)
		merged.append(result)
	return merged

static func Header(p_locale: String, p_plural_rule: String) -> Dictionary:
	var header: Dictionary = _NewEntry()
	header.strings.append("Language: %s\nMIME-Version: 1.0\nContent-Type: text/plain; charset=UTF-8\n"
			% p_locale + "Content-Transfer-Encoding: 8-bit\nPlural-Forms: %s\n" % p_plural_rule)
	return header

static func PluralFormCount(p_header_text: String) -> int:
	var found: RegExMatch = RegEx.create_from_string("nplurals\\s*=\\s*(\\d+)").search(p_header_text)
	return 1 if null == found else found.get_string(1).to_int()

static func Key(p_entry: Dictionary) -> String:
	return p_entry.context + "\u0004" + p_entry.id

static func Text(p_entries: Array[Dictionary]) -> String:
	var lines: PackedStringArray = []
	for entry: Dictionary in p_entries:
		lines.append_array(entry.comments)
		if not entry.context.is_empty():
			lines.append(_Field("msgctxt", entry.context))
		lines.append(_Field("msgid", entry.id))
		if entry.plural.is_empty():
			lines.append(_Field("msgstr", entry.strings[0]))
		else:
			lines.append(_Field("msgid_plural", entry.plural))
			for index: int in entry.strings.size():
				lines.append(_Field("msgstr[%d]" % index, entry.strings[index]))
		lines.append("")
	return "\n".join(lines)

static func _NewEntry() -> Dictionary:
	return {"context": "", "id": "", "plural": "", "strings": PackedStringArray(), "comments": PackedStringArray()}

static func _Append(p_entry: Dictionary, p_field: String, p_text: String) -> void:
	match p_field:
		"msgctxt":
			p_entry.context += p_text
		"msgid":
			p_entry.id += p_text
		"msgid_plural":
			p_entry.plural += p_text
		_:
			p_entry.strings[p_entry.strings.size() - 1] += p_text

## Text with line breaks is written one line per quoted string, as gettext tools do.
static func _Field(p_keyword: String, p_text: String) -> String:
	if not p_text.contains("\n") or p_text.count("\n") == 1 and p_text.ends_with("\n"):
		return "%s \"%s\"" % [p_keyword, _Escape(p_text)]
	var parts: PackedStringArray = ["%s \"\"" % p_keyword]
	var remaining: String = p_text
	while not remaining.is_empty():
		var end: int = remaining.find("\n")
		var piece: String = remaining if -1 == end else remaining.substr(0, end + 1)
		parts.append("\"%s\"" % _Escape(piece))
		remaining = remaining.substr(piece.length())
	return "\n".join(parts)

static func _Escape(p_text: String) -> String:
	return p_text.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\t", "\\t")
