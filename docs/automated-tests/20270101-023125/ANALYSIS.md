# Analysis — 20270101-023125

- **Addon:** PanelMaster 2.2.0 → 2.3.0 (release run, [`manifest.json`](manifest.json) `release` `2.3.0`; `addonVersion` reads 2.2.0 because the run gates the tree before the bump)
- **Verdict:** green
- **Commit:** `436a888` (feat/2026-12-30-pre-release)
- **Previous run:** `20261226-134101` (the 2.2.0 release run)

## Headline

Green on both client profiles, and the release gate for 2.3.0 passed on every row. 74 commits separate the two runs, and the addon grew with them: 43 more test cases, 163 more functions, three more frame-budget checks. Nothing newly crossed a threshold. Two test files have now stood in the size band for three release runs and are owed a split or a tracked id.

**RELEASE GATE PASSED for 2.3.0:**

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 102 files |
| Tests | PASS | 0 failed of 1397 (1396 passed, 1 skipped) |
| Perf | PASS | budgets 42/42 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |
| Forever tests | PASS | 0 failed of 1397 (1396 passed, 1 skipped) |

## Suites

| Suite | Status | Result | Artifact | Moved since `20261226-134101` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 102 files | [`lint.txt`](lint.txt) | 98 → 102 files, still 0/0 |
| tests | pass | 1396 passed, 1 skipped, 0 failed, 1397 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1354 → 1397 cases |
| tests (Forever profile) | pass | 1396 passed, 1 skipped, 0 failed, 1397 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` writes no bundle, so this row comes from that run's console (same code, `436a888`) | 1354 → 1397 cases |
| perf | pass | 0 timed scenarios, budgets 42/42 | [`perf.txt`](perf.txt) | 39 → 42 checks |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | grew; still 0 warnings |

**Complexity is reported in full.** Every value comes from [`manifest.json`](manifest.json) `suites.complexity`:

| Metric | Value | `20261226-134101` |
|---|---|---|
| Total NLOC | 26118 | 24757 |
| Functions | 3318 | 3155 |
| Avg NLOC / function | 7.4 | 7.3 |
| Avg CCN | 2.1 | 2.0 |
| Max CCN | 15 | 15 |
| Avg tokens / function | 59.4 | 59.0 |
| Warnings (CCN > 15) | 0 | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 | 0.00 / 0.00 |
| Files in the 1000–1500 band | 7 | 7 |
| Files over the 1500 cap | 0 | 0 |
| Blind files (parity mismatch) | 0 | 0 |
| Crashed files (lizard raised) | 0 | 0 |

The run is sighted: `blindFiles` and `crashedFiles` are both 0, so every function was measured.

**tests.** One skip, the same as the last run: the diagnostics-contract opt-out case. This addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), so the opt-out branch has nothing to check. It counts in the total and never in `passed`.

**perf.** `tests/perf.lua` prints `budget:` lines only (performance-§13) and runs no timed scenario, so `scenarios` is 0 and the 42 checks are the measurement: 42 checked, 0 over ([`perf.txt`](perf.txt)). The perf row is a measured pass, so the release notes need no sentence about a skipped suite. The run wrote no `perf.json`; the link to it in `RESULTS.md` is the runner's own text and leads nowhere, as it did for the previous bundle.

## What moved

- **lint:** four more files in scope, no findings.
- **tests:** 47 case names are new and 4 are gone, a net 43. The four that went were reworded or replaced with the Panels page and Window tab layouts. The largest new group is the 21 `trace:` cases for the debug lines; the rest cover panel visibility, the two fade lengths, the next-frame starts, the two anchor rows and Tool window scale.
- **perf:** three new checks, `combatEdge40`, `combatEdgeOwn40` and `hoverFade10`, cover the combat repaint and the hover fade. Bytes rose where the Panels page's General tab is built, with 28 widgets where there were 23: `panelsPageFirstFill` 291275 → 344773, `tabGeneral` 342606 → 385208, `profileSwitch40` 326675 → 377505. `tabBackgroundandborder` rose 294710 → 361451. Two tabs fell: `tabAccentbar` 685798 → 478676 and `tabLabel` 848542 → 723596. The figure closest to its byte ceiling is `combatEdgeOwn40`, 40384 of 40600. The ms figures move run to run and are for orientation only.
- **complexity:** NLOC and functions rose with the features. The averages rose by 0.1 each (CCN 2.0 → 2.1, NLOC per function 7.3 → 7.4), which is a small rise in density and not only growth. At CCN 15, on the limit and not over it, `S.InstallWindow` (`settings/Schema.lua:898`) is new and `U.SetUnlocked` (`modules/Unlock.lua`) has left. `R.ApplyArtSize` (`modules/Registry.lua:792`) and one anonymous test function (`tests/test_settings_layout.lua:237`) are still there.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** The same seven files as the 2.2.0 run; nothing newly crossed. The full dispositions are in [`../RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Canvas.lua` | 1138 | Tracked: PM-070. The peel took it from 1197 to 1047; panel visibility, the fade lengths and the debug lines brought it back to 1138, 12 lines short of its re-check trigger of 1150. |
| 1000–1500 (on notice) | `modules/Registry.lua` | 1064 | Tracked: PM-070. 1052 → 1064. Trigger 1150. |
| 1000–1500 (on notice) | `settings/PanelEditorTabs.lua` | 1064 | Tracked: PM-070. 1005 → 1064. Trigger 1100. |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1037 | Tracked: PM-070. 1022 → 1037. Trigger 1100. |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1046 | Unchanged. Third release run in the band, so owed a split or a tracked deviation ID (anti-pattern #53). PM-070 does not cover it. |
| 1000–1500 (on notice) | `tests/test_panels_page.lua` | 1173 | 1178 → 1173. Third release run in the band, so owed a split or a tracked deviation ID (anti-pattern #53). PM-070 does not cover it. |
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1116 | Tracked: PM-070. 1263 → 1116 after the `/pm profile` peel. Trigger 1200. |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The newest bundle is [`docs/test-sim/2026-12-31-3/`](../../test-sim/2026-12-31-3/), made for this release at `0585c8f`; it found nothing to fix, and rests on [`2026-12-31`](../../test-sim/2026-12-31/) and [`2026-12-31-2`](../../test-sim/2026-12-31-2/), the two looks of this release that changed something.
- **Files reviewed:** in the newest bundle, `settings/Schema.lua`, `modules/Unlock.lua`, `tests/test_settings_layout.lua`, `tests/test_unlock.lua` and `tests/perf.lua`. The two earlier bundles list theirs, among them `modules/Canvas.lua`, `modules/CanvasMouseover.lua`, `modules/PanelAttach.lua`, `modules/Registry.lua` and the Panels page's editor files. The addon has no simulator and no sample people; its preview is the unlock view of the player's own panels.
- **Commits since `2.2.0-release` touching them:** 15 for the newest bundle's five files
- **Note:** refreshed by `41fb4db` (the unlock view with a panel's own visibility and its own fade-out) and `b54424b` (a panel made or renamed while unlocked is outlined under its new name). No row was left open.

## Actions

1. `tests/test_libka0s.lua` and `tests/test_panels_page.lua`: third consecutive release run in the size band (anti-pattern #53). Split each at the seam its `RESULTS.md` row names, or give it a tracked deviation ID. New here.
2. `modules/Canvas.lua`: 12 lines short of its re-check trigger. The next change that adds to it should lift out the stepped repaint first. Tracked: PM-070.
