# Plan: Localization — Layout

Step 4 of `Plan_Localization.md`. Pseudolocalization's expansion stands in for longer
languages; every screen stays readable at the 1280×720 base viewport.

## Status

Waiting on the walkthrough.

## Phases

### A. Walkthrough
Jonas turns on pseudolocalization with `expansion_ratio` 0.3 (Project Settings →
Internationalization → Pseudolocalization) and visits every screen, listing each control
whose text is cut off, overlaps another control or leaves its panel. Text set at runtime
(adventure interaction buttons, confirmation dialogs, the ledger, tooltips) only shows
here.

A headless survey of the text authored in scenes already flagged:
- `Label_Adventure` on the four region maps: expanded text 189 px in a 164 px label.
- `Label_Restock` in `Shop.tscn`: reaches past the bottom edge of the screen.

### B. Fixes
Per control: autowrap inside a container that can grow, a larger rect, or an ellipsis
with the full text in a tooltip.

## Exit criterion

Every screen stays readable with expansion 0.3 on.
