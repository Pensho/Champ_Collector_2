# Localization Workflow

The steps for keeping the game's translations current. How the pipeline works is described in
`Technical_Design_Document.md` section 4.2; translation decisions are owned by
`Localization_Glossary.md`.

## Writing English text

1. **Scenes:** type the text into the node's `text` or tab title. A label that only shows numbers
   sets `auto_translate_mode` to disabled.
2. **Scripts:** pass the text to `tr()` as a literal. A sentence with variable parts is one
   template with `{name}` placeholders, filled with `String.format`; counts use `tr_n()`. A word
   the game uses in two senses takes a context for the rarer one: `tr("Silver", "thread")`.
3. **Data resources:** write the text into a field listed in `TranslatableText.RESOURCE_FIELDS`.
4. **Keywords:** mark them as `[keyword]Attack[/keyword]`.
5. **Debug menus:** keep their text in `Scenes/debug/` and `Scripts/Debug/`, out of the template.

## Updating the template and language files

1. Save every changed scene, then reload the project in the editor, so template generation reads
   the files on disk.
2. Run `Tools/refresh_translation_sources.gd` with File → Run whenever a scene, script or resource
   file was added.
3. Generate the template over `res://Data/Localization/messages.pot` (Project Settings →
   Localization → Template Generation).
4. Run `Tools/update_translations.gd` headless. It merges the template into every `.po` file and
   prints each file's untranslated count.

## Translating new strings

1. Translate every untranslated entry in each `.po` file. A term in the glossary is written as
   listed; a new recurring term is added to the glossary first, in all languages, with a Context
   note when the English word has other senses.
2. Keep each `{placeholder}` and each keyword name. A keyword wraps the translated form:
   `[keyword=Attack]Angriffs[/keyword]`.
3. Follow the glossary's Register and Writing rules: address, punctuation, percent spacing and
   gender agreement.
4. Run `./Tests/run_tests.sh -gtest=res://Tests/unit/test_translation_files.gd`.
5. Check the new text on screen in German, the longest language. Text short of room follows the
   layout rule in `Technical_Design_Document.md` section 4.2; a glossary short form covers a label
   that still does not fit.

## Finding text that skips translation

Turn on pseudolocalization (Project Settings → Internationalization → Pseudolocalization) and walk
the changed screens. Text that stays plain English is not reaching the template. Turn it off
afterwards; it slows the game down.

## Adding a language

1. Add the locale and its gettext plural rule to `PLURAL_RULES` in `Tools/update_translations.gd`.
2. Add the language to the dropdown in `Scenes/ui/Settings_Menu.tscn`, named in itself, and its
   locale to `LOCALE_BY_LANGUAGE_ID` in `Scripts/UI/settings_menu.gd`.
3. Add a column for it to every glossary table, and a row of Register entries.
4. Run `Tools/update_translations.gd` to create its `.po` file, then
   `Tools/refresh_translation_sources.gd` in the editor to register it.
5. Translate it as above, in the batches the template's areas suggest: interface, names, statuses,
   skills, passives and relics, items and adventures.
6. Run `test_translation_files.gd`. If its glyph check fails, add a font covering the script to the
   fallbacks of `Default_Font.tres`, and credit it in `Font_Credit.txt`.
7. Measure its longest attribute names on the inspect grid and walk the screens in it.
