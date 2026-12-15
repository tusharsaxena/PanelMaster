# Test and sim mode re-look — 04 Plan (2026-12-14)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. Files 01 to 03 are frozen from this approval on;
only the ledger below moves.

## Approval

**Decision: approve all eleven rows, TS-1 to TS-11.** Given by the run lead under the owner's
instruction for this run (2026-12-14): *"add test mode/sim mode data for all the new features you
added"*. 03's *Owner approval* section records the reading: every row on one of the four features the
2026-12-13 issue batch added (#8 animated fade, #5 live slider preview, #2 text label, #13 attach) is
approved. Every row in 03 is on one of them.

Baseline before any change (re-run at approval, on `feat/2026-12-14-test-sim` at 404dfdb):
`ka0s-bounded luacheck .` 0 warnings / 0 errors in 95 files; `lua tests/run.lua` 1301 passed,
0 failed, 1 skipped (1302); `KA0S_KIT_CLIENT=forever lua tests/run.lua` the same. Standard v2.132.0,
LibKa0s v1.133.0, clients `retail+forever` (roster).

## What "test-mode data" means here

Panel Master's preview is the unlock view of the player's own panels (preview-mode's
player-authored exception). There is no sample data set and no simulator, and the standard rules out
inventing one. So the instruction is carried out by the unlock view drawing each new feature's states
(TS-1), cases that pin what the unlock view and the live slider preview draw (TS-2 to TS-7), smoke
rows for what only the client can show (TS-8 to TS-10) and the docs (TS-11).

## The owner's answers (03, *Claude's calls*)

The run lead made 03's open decisions under the instruction; they stand as written there:

1. **Rows taken:** all eleven.
2. **TS-1's words:** `(attached to <target>)`, `(attached to <target>, which is hidden)` and
   `(waiting for <target>)`, appended to the overlay name, English literals like the drag-refusal
   line beside them.
3. **No scenario names:** no simulator is adopted.
4. **Smoke IDs:** LOOK-33, LABEL-12, ATTACH-14 to ATTACH-16, FOREVER-16.
5. **TS-2's home:** a new case beside the hide-with-target case.
6. **TS-7's approach:** the kit's simulator, an `IsSecret` spy, and the kit's `installSecretType`
   (kit 73, the upstreamed form of the 2026-12-09 `clientType` device).

## Claude's calls during execution

- **TS-1 is the one code change.** `U.OverlayName(f, rec)` in `modules/Unlock.lua` reads
  `f.__attached` (set by `PanelAttach.Prepare` in the same paint, before `Decorate`),
  `NS.PanelAttach.TargetName(rec)` and `NS.PanelAttach.Visible`. A loop or a refused anchor leaves
  `f.__attached` nil, so those panels read `(waiting for <target>)`, as 03 says.
- **TS-2 to TS-7 characterize today's behavior** and pass before any change, so no code moves for
  them. Each case's `-- red under:` comment names the mutation it catches, and each was seen red by
  applying that mutation locally and reverting it before the commit.
- **Commits:** one per fix, `TS-<n>: ...`, each updating this ledger. This file rides with TS-1.
- **TS-11's docs.** `docs/rendering.md` had no attach section, so it gains *Attached panels under
  the unlock view* beside the fade paragraph's fade-down sentence. `docs/ARCHITECTURE.md`'s
  Documentation map already names `docs/test-sim/` (2026-12-09), so it is unchanged. `docs/testing.md`
  has no per-suite rows; its kit-simulator paragraph names the new secret case. The case count moves
  1301 → 1308 (seven new cases), so `docs/test-cases.md` and the README badge are regenerated.
- **Gate at the end:** `ka0s-bounded luacheck .` 0 / 0 in 95 files; `lua tests/run.lua` 1308
  passed, 0 failed, 1 skipped (1309); `KA0S_KIT_CLIENT=forever` the same.

## Left for later

None at approval.

## Ledger

| Fix | Status | Commit |
|---|---|---|
| TS-1 | done | `TS-1: the unlock overlay name says attached, hidden or waiting` |
| TS-2 | done | `TS-2: pin the hide put back on lock over a hidden target` |
| TS-3 | done | `TS-3: pin a waiting panel as draggable, its drop writing the fallback geometry` |
| TS-4 | done | `TS-4: pin the live padding preview of an attached panel` |
| TS-5 | done | `TS-5: pin the outline and drag kept through a live preview of an unlocked panel` |
| TS-6 | done | `TS-6: pin the fade down from full when a faded panel is locked` |
| TS-7 | done | `TS-7: pin the secret guards on the attach visibility and size reads` |
| TS-8 | done | `TS-8: smoke LABEL-12, non-ASCII label text draws and truncates cleanly` |
| TS-9 | done | `TS-9: smoke ATTACH-16, an attached panel's label follows a resized target` |
| TS-10 | done | `TS-10: smoke FOREVER-16, the animated fade and the unlock name on Forever` |
| TS-11 | done | `TS-11: docs for the unlock view of the batch features, index ranges, case list` |
