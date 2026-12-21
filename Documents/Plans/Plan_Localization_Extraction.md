# Plan: Localization — Extraction

Step 3 of `Plan_Localization.md`. Godot's template generation (Project Settings →
Localization → Template Generation) produces the complete template of player-facing text.

## Status

Phases A to D are done. Open: the exit check, which needs the editor.

## Phases

### A. Resource text — done
An editor plugin in `addons/translation_extraction/` registers an
`EditorTranslationParserPlugin` for `.tres` files. It extracts the player-facing fields
(`name`, `_name`, `display_name`, `description`, `_description`, `summary`,
`_thematic_hint`, `_phase_two_text`, `_info_box_text`, `_hint_text`) from the file text,
sub-resources included. Paths, identity keys and mode names are never extracted.

### B. Trait templates — done
`Data/Localization/trait_text_source.tres` is a marker resource: parsing it yields the
`_body` templates of every script under `Scripts/Character/character_traits/`, read from
their string literals.

### C. Source list — done
`Tools/refresh_translation_sources.gd`, an editor script, enables the plugin and sets the
template generation list to every `.gd`, `.tscn` and `.tres` file except those under
`Scripts/Debug/`, `Scenes/debug/`, `Tests/`, `Tools/` and `addons/`. It is re-run when
files are added. The template is written to `Data/Localization/messages.pot`.

### D. Tests — done
Logic tests for the field and template extraction on sample text.

## Exit criterion

Jonas runs the editor script and generates the template. It contains a status name, a
trait template, a scene tooltip text, a script `tr()` template and a plural pair, and no
text from the debug menu.

## Documentation

`Technical_Design_Document.md` section 4.2 states how the template is produced.
