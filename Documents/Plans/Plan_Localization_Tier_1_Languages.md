# Plan: Localization — Tier 1 Languages

Step 6 of `Plan_Localization.md`. Ships Swedish, German, Spanish and French as selectable
languages, translated against `Documents/Localization_Glossary.md`.

## Status

Phases A and B done. Phase C: Swedish has the interface, names, statuses and skills; passives,
items and adventures remain. Jonas reviews Swedish by playing once all batches are in.

## Phases

### A. Source cleanup
- Scene placeholder texts (`Character Name`, `Skill Name`, `Status Name`, `TEST`,
  `Test Heading`, `Title`) leave the template: empty the editor-only text, or turn off
  auto-translation where a script always replaces it.
- Decimal numbers (`{percent_decimal}`, formatted with `%.1f` in `status_effect_data.gd` and
  `hollow_ledger_window.gd`) use the current locale's decimal separator, through one helper.
- *Crit Chance* and *Critical Strike Chance* become *Critical Chance*, and likewise for
  Critical Damage, in all player-facing text.
- Jonas regenerates the template.

*Exit:* the template holds only player-facing text.

### B. Language plumbing
- One `.po` per language under `Data/Localization/` (`sv.po`, `de.po`, `es.po`, `fr.po`), its
  header naming the language and its plural rule, registered in Project Settings → Localization.
- `Tools/update_translations.gd`, a headless script that merges the template into every `.po`:
  keeps existing translations, adds new strings untranslated, drops removed ones.
- `LOCALE_BY_LANGUAGE_ID` entries and dropdown items in `Settings_Menu.tscn`, each language
  named in itself (*Svenska*, *Deutsch*, *Español*, *Français*), with auto-translation off.
- A sweep test over every `.po`: each translated string keeps its source's `{placeholders}`, and
  its keyword markup is balanced and names a keyword.

*Exit:* each language is selectable and shows English for every untranslated string.

### C. Translation
One language at a time, Swedish first, so Jonas's review settles glossary and process problems
before the other three. Each language goes in batches by template area: interface and
screens; statuses, attributes and keywords; skills; passives, grafts and relics; items and
reagents; adventures and quests. Terms the glossary lacks are added to it when first translated.

*Exit:* every string in each `.po` is translated, and Jonas approves the Swedish batches.

### D. Layout in real languages
Jonas walks through the screens in German, the longest of the four, and reports text that
overflows; fixes follow the layout rule in `Technical_Design_Document.md` section 4.2.

*Exit:* every screen stays readable in all four languages.

### E. Working instructions
`Documents/Localization_Workflow.md`: the steps for changing English text, adding a glossary
term, and adding a language, linking the Technical Design Document for how the pipeline works.

*Exit:* Jonas approves the document.

## Watch for

- French plurals use `n > 1`; the other three use `n != 1`.
- `Types.Slot` still lists the cut slots (Helmet, Chest, Pants, Gloves, Ring, Amulet, Trinket);
  their names reach the template and are translated freely.
- The `Placeholder … Quest` and `Placeholder Unique Node` names are data, not scene text; they
  stay until their content replaces them.
- More scene placeholders stay untranslated until cleared: `This is my Description`, `Left`,
  `Middle`, `Description text.`, `What this status does.`, `2`, `2 turns`, `Name`, `Type`, `Band`,
  `FPS: 0`, `Save slot X`, `Experience: 0`, `Supplies: 0`.
- The ledger's first tab shows its node name, `Champion_Odds`, as its title; the Pity text reads
  *Fortunes Favor* without its apostrophe.
- The Centaur Archivist's female replacement gets a glossary Champions row when it exists.
- A native-speaker review of German, Spanish and French, required by step 6's exit, happens
  outside these phases.
