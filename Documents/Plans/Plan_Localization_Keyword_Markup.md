# Plan: Localization — Keyword Markup

Step 2 of `Plan_Localization.md`. Keyword colouring reads explicit markup in the source
text instead of matching English words, so it works in every language.

## Status

All phases are done. Open: the visual check in the exit criterion.

## Markup

`[keyword]Attack[/keyword]` marks a keyword in English source text; the enclosed word
names the keyword. A translation names it explicitly and wraps the inflected form:
`[keyword=Attack]Angriffs[/keyword]`. Names match the `KeyWordColors.KEYWORDS` entries,
ignoring case.

## Phases

### A. Resolution at display — done
`KeyWordColors` gains `Resolve(text)`, which turns the markup into `[color]` tags, and
`Strip(text)`, which removes it. Both run after translation.
- `tooltip.gd` and `ButtonWithOptions` call `Resolve` in place of the word matching.
  `ButtonWithOptions` drops its copy of the matching and keeps its number colouring.
- Plain labels showing marked text call `Strip`: `status_row.gd` and the glossary
  description in `hollow_ledger_window.gd`.
- `ItemText.AttributeLine` marks the attribute name, keyed by `Types.AttributeKeyword`;
  a Critical attribute line colours both words.

### B. Migrating the source text — done
A one-off script wraps every word the current matching colours, so the game looks the
same after the change. Scope: `description` and `_description` in `Data/` resources,
`description_text` in scenes, and the trait, relic and graft templates (`_body` and the
live-state `tr()` templates). Placeholder names (`{health}`) and item and status names
stay unmarked.

### C. Tests — done
Logic tests for `Resolve` and `Strip`: an English marker, a translated marker naming its
keyword, an unknown keyword (text kept, no colour).

## Exit criterion

Keyword colours in tooltips match the current game, and a test translation colours a
translated keyword. The suite and `gdlint Scripts/` are green.

## Documentation

`Technical_Design_Document.md` section 4.2 states the markup rule.
