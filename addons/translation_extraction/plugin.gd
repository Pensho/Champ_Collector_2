@tool
extends EditorPlugin

var _parser: EditorTranslationParserPlugin = null

func _enter_tree() -> void:
	_parser = preload("res://addons/translation_extraction/resource_text_parser.gd").new()
	add_translation_parser_plugin(_parser)

func _exit_tree() -> void:
	remove_translation_parser_plugin(_parser)
	_parser = null
