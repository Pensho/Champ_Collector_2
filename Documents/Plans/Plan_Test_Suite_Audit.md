# Plan: Test Suite Audit

## Context

The GUT suite has grown to 2018 tests in 221 files (`Tests/unit/`), and much of it no
longer earns its run time or maintenance. The rule it is measured against is in
`Documents/Test_Design_Document.md` "What we test": a feature is tested once, where its
mechanism lives, never per use; a test that fails only on an intentional edit, or
restates the one function it calls, is not written. The tier rules (Tier 1 mechanism,
Tier 2 contract sweeps, Tier 3 novel behavior, regression tests outrank the tiers) in the
same section still apply.

Goal: cut or merge every test that fails that rule, leaving a smaller suite that still
catches every plausible bug the current one does.

## Cut criteria

A test is cut (or merged into a sibling) when it:

1. **Restates the function it calls**: formatting helpers, one-line predicates
   (`return not x.is_empty()`), label text assembly.
2. **Tests one use of a shared mechanism**: a screen's tooltip or wiring, one content
   item's rarity scaling or neutral-when-dead behavior that a Tier 2 sweep
   (`test_trait_contract.gd` and friends) already covers.
3. **Fails only on an intentional edit**: copied table values, colors, wording, static
   content (also already banned by the sweep rules).
4. **Repeats one rule over variations**: keep the boundary pair or one parameterized
   test, merge the rest.
5. **Covers scene/UI wiring**: show/hide, labels filled, count-up animations. Pure logic
   living in a `Scripts/UI/` file with a real failure mode stays.

Always kept: regression tests (marked with a regression comment, kept verbatim per the
document), computed behavior (a formula that generates a number or text), registry
completeness and structural invariants, the non-zero-count guard of each sweep, and the
only test of any mechanism.

## Phases

### 1. Inventory
- Record the baseline: `./Tests/run_tests.sh` totals, and per file the test count
  (`grep -c '^func test_'`).
- Group files into the batches below. Note any file that matches none of the tiers.

### 2. Review, one batch at a time
For each batch, read the test bodies (not just names) and produce a cut list: a table per
file with test name, criterion number, action (cut / merge into X / keep), and a reason
of at most one line. Present the batch's list to the user and **wait for approval**
before changing anything.

Batches, in order:
- **A. UI-class tests.** Files that test `Scripts/UI/` classes. Candidates from a
  name-only first pass, still to be verified against the bodies:
  - `test_skill_list_row.gd`
  - `test_inspect_collection_selection.gd`
  - `test_profile_details_panel.gd`
  - `test_frames_per_second_overlay.gd`
  - `test_reward_summary.gd` (probably keep only the merging of duplicate reagents)
  - `test_drop_preview.gd` (the `ShouldShowReagentStep` pair)
  - `test_hollow_ledger_window.gd` (the weight-threshold tests)
- **B. Trait and graft files** (`test_*_trait.gd`, `test_*_graft.gd`, 27 files, plus
  per-champion files such as `test_hue_eater.gd`). Look first for rarity-table
  restatements, for example `test_starting_tension_by_rarity` and
  `test_devotion_bonus_scales_by_rarity`, then for variation runs of one rule.
- **C. Skill, status, relic and reagent effect files**
  (`test_skill_effects.gd`, `test_relic_effects_*.gd`, `test_reagent_*.gd`,
  status files).
- **D. Generators and adventure** (`test_adventure_*`, `test_structure_layout_generator.gd`).
- **E. Everything else** (handlers, save, settings, loot, collection).

### 3. Apply each approved batch
- Delete the approved tests. Delete any file left with no tests, together with its
  `.uid`, using plain `rm` (never `git rm`). Delete helper functions inside test files
  that no remaining test uses.
- Do not touch production code. If a `Scripts/` function is left with no caller outside
  tests, list it in the batch report instead of removing it.
- Run `./Tests/run_tests.sh` and `./Tests/run_tests.sh --mode playtest`. Both must be
  green before the batch is done.
- Report the batch's before/after test count, leave the changes unstaged, and wait for
  the user's commit approval. Commit one batch per commit.

### 4. Documentation sweep
- `Test_Design_Document.md`: replace any exemplar file names that were deleted.
- Flag (do not rewrite unasked) that "What we deliberately do NOT unit-test" lists all
  of `Scripts/UI/`, while pure-logic tests of UI helpers remain.
- Report the net word delta per edited document.

## Watch for

- A test whose name looks trivial may be a regression test. Check for a regression
  comment, and if in doubt run `git log -S '<test name>' --oneline` before cutting.
- Merging into a parameterized test lowers the reported test count without lowering
  coverage. The goal is coverage per test, not the lowest number.
- Never cut the last test of a mechanism, even when it is weak; flag it for a rewrite
  instead.
- No `git stash` for baseline checks; the user stages work concurrently.

## Verification

- After every batch, both suite modes are green (`./Tests/run_tests.sh`, plus
  `--mode playtest`), and no test script fails to load.
- At the end, report totals before and after (2018 tests, 221 files at the start) and
  the list of files deleted.
