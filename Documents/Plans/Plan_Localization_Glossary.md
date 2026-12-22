# Plan: Localization — Glossary

Step 5 of `Plan_Localization.md`. Builds `Documents/Localization_Glossary.md` with columns for
German, Spanish, French and Swedish.

## Status

Phase A drafted, waiting on review.

## Phases

### A. Register and core vocabulary
Each language's register and writing rules; attributes, mechanic terms, rarities, slots,
currencies, natures, places and screens, and every status.
*Exit:* Jonas approves phase A.

### B. Proper names
Champions, opponents, skills, passives, items, relics and reagents. A pun or idiom gets a new
name in each language that keeps its effect, not a literal translation.
*Exit:* Jonas approves phase B.

## Watch for

- English names the critical attributes three ways: *Crit Chance* (inspect screen),
  *Critical Chance* (items) and *Critical Strike Chance* (tooltip titles). The glossary maps all
  three to one term per language; unifying the English is a source cleanup for Jonas to decide.
- Scene placeholder texts (`Character Name`, `Skill Name`, `Status Name`, `TEST`,
  `Test Heading`) and the `Placeholder … Quest` data names are in the template. They stay out of
  the glossary and are cleared before step 6.
- Decimal values (`{percent_decimal}`) are formatted with a decimal point by code; step 6
  decides locale number formatting.
- The Swedish column stays only if Swedish is pursued at step 6.
