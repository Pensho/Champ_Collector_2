# Plan: Localization — Tier 2 Languages

Step 7 of `Plan_Localization.md`. Ships Simplified Chinese, Korean and Russian as selectable
languages, translated against `Documents/Localization_Glossary.md`, following
`Documents/Localization_Workflow.md`.

## Status

Phase A done.

## Phases

### A. Fonts
- `Assets/Champ_Collector/Fonts/` gains one font resource per game font (IM Fell for the theme,
  Alagard for `Button_With_Options`), each falling back to Old Standard TT for Cyrillic, then
  Noto Serif SC, then Noto Serif KR. The theme and `Button_With_Options` use these resources.
- Project Settings → Internationalization → Locale → Include Text Server Data is on, so exports
  break Chinese lines without spaces; `Tools/refresh_translation_sources.gd` sets it.
- `Font_Credit.txt` credits the three new fonts, and IM Fell, and their licence.
- A sweep test over every `.po`: each character of each translation is drawn by the font chain.

*Exit:* the sweep passes for the four Tier 1 languages, and a Chinese, Korean and Russian
sample string renders and wraps in a headless check.

### B. Language plumbing
- `PLURAL_RULES` gains `zh_CN` and `ko` (`nplurals=1; plural=0;`) and `ru` (three forms).
- The dropdown and `LOCALE_BY_LANGUAGE_ID` gain *简体中文*, *한국어* and *Русский*.
- The glossary gains a column per language and Register rows: address, punctuation, percent and
  decimal format.
- Jonas runs `Tools/refresh_translation_sources.gd` to register the new `.po` files.

*Exit:* each language is selectable and shows English for every untranslated string.

### C. Translation
One language at a time: Chinese, Russian, Korean. Each goes in the Tier 1 batches: interface
and names; statuses; skills; passives, grafts and relics; items and reagents; adventures and
quests. Glossary terms for a language are filled before its batches.

*Exit:* every string in each `.po` is translated and the glyph sweep passes.

### D. Layout
Jonas walks the screens in Russian, the longest of the three, and in Chinese, whose fallback
font has taller lines. Fixes follow the layout rule in `Technical_Design_Document.md`
section 4.2; the inspect grid gets measured headless as in Tier 1.

*Exit:* every screen stays readable in all three languages.

### E. Documentation
`Localization_Workflow.md` "Adding a language" gains the font step: check the glyph sweep, and
add a fallback font when it fails. `Technical_Design_Document.md` section 4.2 states the font
chain.

*Exit:* Jonas approves the edits.

## Watch for

- Russian plurals use three forms (`n%10==1 && n%100!=11 ? 0 : …`); Chinese and Korean use one.
- Russian nouns decline: a template that places a translated name inside a sentence
  (`{tier} Fortune's Favor`, `{champion} joins …`) is worded so the name stays in the nominative.
- Chinese uses full-width punctuation and no spaces between words; keyword markup wraps the
  characters directly.
- Japanese waits for a Japanese font; the Chinese font draws shared characters in Chinese forms.
- Jonas arranges native-speaker reviews outside this plan.
