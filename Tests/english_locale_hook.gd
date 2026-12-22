extends GutHookScript

## Tests assert English text, whatever language the saved settings or the editor's
## pseudolocalization would otherwise show.
func run() -> void:
	TranslationServer.pseudolocalization_enabled = false
	TranslationServer.set_locale("en")
