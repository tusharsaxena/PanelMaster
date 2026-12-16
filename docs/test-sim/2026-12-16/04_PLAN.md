# Test and sim mode re-look — 04 Plan (2026-12-16)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. Files 01 to 03 are frozen from this approval on;
only the ledger below moves.

## Approval

**Decision: approve all five rows, TS-1 to TS-5.** Given by the run lead under the owner's
instruction for this run (2026-12-16): *"update test/sim mode data (we'll be releasing changes soon)
for all addons that support it"*. 03's *Owner approval* section records the reading: every row on a
feature changed since `2.0.0-release` is approved, and every row in 03 is on the show and hide fade
(LibKa0s#98, FF-2) or on the unlock view and attach as the fade changed them.

Baseline before any change (on `feat/2026-12-16-pre-release` at c6e1386):
`ka0s-bounded luacheck .` 0 warnings / 0 errors in 96 files; `lua tests/run.lua` 1321 passed,
0 failed, 1 skipped (1322); `KA0S_KIT_CLIENT=forever lua tests/run.lua` the same. LibKa0s v1.135.0,
clients `retail+forever` (roster).

## What "test-mode data" means here

Panel Master's preview is the unlock view of the player's own panels (preview-mode's
player-authored exception). There is no sample data set and no simulator, and the standard rules out
inventing one. So the instruction is carried out by pinning what the unlock view draws through the
fader (TS-1, TS-2), smoke rows for what only the client can show (TS-3, TS-4) and the docs (TS-5).

## The owner's answers (03, *Claude's calls*)

The run lead made 03's open decisions under the instruction; they stand as written there:

1. **Rows taken:** all five.
2. **No new data, state word or scenario.**
3. **Smoke IDs:** FADE-10, FADE-11, ATTACH-17, FOREVER-18.
4. **TS-2 covers both unlock routes in one case** (global, then per panel).
5. **No smoke row for a re-render mid-fade (F5-10) or the library-absent arm (F5-17).**

## Claude's calls during execution

- **No code moves.** TS-1 and TS-2 characterize today's behavior and pass before any change. Each
  case's `-- red under:` comment names the mutation it catches, and each was seen red by applying
  that mutation in a scratch copy of the repo (never in the tree): TS-1 failed with *the unlock did
  not turn the fade-out round (expected in, got out)* under `U:Decorate`'s plain `f:Show()`, and TS-2
  with *the global unlock left the panel at its faded alpha (expected 1, got 0)* under
  `Canvas.RestingAlpha` without its `IsPanelUnlocked` branch.
- **TS-1 also asserts the outline.** The overlay's edges are shown after the reversal, so the panel
  is drawn as the unlock view draws it, not only shown.
- **Commits:** one per fix, `TS2-<n>: ...`, each updating this ledger. This file rides with TS-1.
  TS-1's and TS-2's smoke rows (FADE-10, FADE-11) land in one commit after their cases,
  `TS2-1 + TS2-2: ...`, so ATTACH-17 and FOREVER-18 (TS-3, TS-4) can name them.
- **TS-5's docs.** `docs/ARCHITECTURE.md`'s Documentation map already names `docs/test-sim/`
  (2026-12-09), so it is unchanged. `docs/testing.md` has no per-suite count; its fade paragraph is
  unchanged. `docs/module-map.md`'s `tests/test_fade.lua` row names the two new cases.

- **Gate at the end:** `ka0s-bounded luacheck .` 0 / 0 in 96 files; `lua tests/run.lua` 1323
  passed, 0 failed, 1 skipped (1324); `KA0S_KIT_CLIENT=forever` the same. The case count moves
  1321 → 1323, so `docs/test-cases.md` and the README badge are regenerated.
- **Side finding: `--jobs auto` on Forever.** Under `KA0S_KIT_CLIENT=forever lua tests/run.lua
  --jobs auto`, *Launcher tooltip: the status values are green for Yes and red for No*
  (`tests/test_launcher.lua:348`) fails (*Enabled: Yes is not green: Enabled: |cFF4DD94DYes|r*) in
  its shard, and passes serially. It fails the same at c6e1386, before this run, so it is not this
  run's; the case reads a skin-dependent color an earlier suite leaves set. Left alone here (no
  approved row) and reported for the run lead. Retail `--jobs auto` and both serial runs are green.

## Left for later

None. 03's side findings (the diagnostics report mid-fade, an attached panel's linger, the showcase
deck) stay reported there, for `/dev-copilot:review`, the standard and
`/dev-copilot:wow-screenshot-showcase`.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | TS2-1 (case), TS2-1 + TS2-2 (smoke FADE-10) |
| TS-2 | Done | TS2-2 (case), TS2-1 + TS2-2 (smoke FADE-11) |
| TS-3 | Done | TS2-3 |
| TS-4 | Done | TS2-4 |
| TS-5 | Done | TS2-5 |
