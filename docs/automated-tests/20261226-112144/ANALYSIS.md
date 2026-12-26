# Analysis — 20261226-112144

- **Addon:** PanelMaster 2.1.0 → 2.1.1 (release run, [`manifest.json`](manifest.json) `release` `2.1.1`; `addonVersion` reads 2.1.0 because the run gates the tree before the bump is written)
- **Verdict:** green
- **Commit:** `1ae634c` (master)
- **Previous run:** `20261217-221938` (the 2.1.0 release run)

## Headline

Green on both client profiles, and the release gate for 2.1.1 passed on all six rows at the first attempt. Lint is 0/0 over 98 files, the headless suite is 1353 passed, 1 skipped, 0 failed of 1354 under Retail and again under Forever, complexity is sighted with 0 warnings and max CCN 15, and perf now runs: `tests/perf.lua` (new since 2.1.0) holds 39 frame-budget checks, all within. Two test files newly crossed into the 1000–1500 band and are ruled below; `tests/test_slash.lua` has carried Accepted for a fourth release run and is still owed a fix or a tracked deviation ID.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261217-221938` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 98 files | [`lint.txt`](lint.txt) | 96 → 98 files, still 0/0 |
| tests | pass | 1353 passed, 1 skipped, 0 failed, 1354 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +30 passed, +30 total (1323/1/1324 before) |
| tests (Forever profile) | pass | 1353 passed, 1 skipped, 0 failed, 1354 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` writes no bundle, so this row comes from that run's console (same tree, `1ae634c`) | +30 passed, +30 total |
| perf | pass | 0 timed scenarios, budgets 39/39 | [`perf.txt`](perf.txt) | skip → pass: `tests/perf.lua` added by PL-R (38ef614) with frame-budget checks only |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +975 NLOC, +166 functions; averages down a tenth |

**Complexity is reported in full.** Every value comes from [`manifest.json`](manifest.json) `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 24757 |
| Functions | 3155 |
| Avg NLOC / function | 7.3 |
| Avg CCN | 2.0 |
| Max CCN | 15 |
| Avg tokens / function | 59.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 7 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The run is sighted: `blindFiles` and `crashedFiles` are both 0, so every function was measured.

**tests.** One skip, the same as the last run: the diagnostics-contract opt-out case. This addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), so the opt-out branch has nothing to check. It counts in the total and never in `passed`.

**perf.** The suite no longer skips. `tests/perf.lua` prints `budget:` lines only (performance-§13) and runs no timed scenario, so `scenarios` is 0 and the 39 checks are the measurement: 39 checked, 0 over (factor 2) ([`perf.txt`](perf.txt)). Each check holds deterministic counts beside its ms (api, frames, widgets, steps, lines), so none passes on ms alone. The closest to its budget is `reportDiagnostics` at 15.311 of 32 ms (api 53/55, 326 lines queued for the stepped fill), then `profileSwitchSteps40` at 1.678 of 10 ms (5 steps of 6) and `profileSwitch40` at 4.967 of 32 ms. The release gate's perf row is a measured pass, so the 2.1.1 Version History row carries no perf-skip note.

## What moved

- **lint:** 0/0 over 98 files (96 before): `core/StepperSetup.lua` and `tests/perf.lua` are new.
- **tests:** 1324 → 1354 cases, 1323 → 1353 passed, skip unchanged at 1. Since `2.1.0-release`: the PL-R perf-and-loads work (the stepped repaint above 15 panels, the Panels page's partial first show and fill, the kept tab bodies, the sorted artwork list, the idle font preload and picker warm, the [TIMING] lines), IR-R #154 (`/pm diagnostics` a step a frame), TS3-1's stepped unlock edges and the LibKa0s re-vendors to v1.142.0.
- **perf:** skip → pass, as above. No earlier figures to diff against; this run is the baseline for the budgets.
- **complexity:** 23782 → 24757 NLOC and 2989 → 3155 functions; avg NLOC/function 7.4 → 7.3, avg CCN 2.1 → 2.0, avg tokens 60.0 → 59.0, max CCN 15 unchanged, warnings 0. Band files 5 → 7: `tests/test_libka0s.lua` (829 → 1046) and `tests/test_panels_page.lua` (976 → 1178) crossed; `modules/Canvas.lua` grew 1116 → 1197 with the stepped repaint. Over-cap, blind and crashed files 0.
- **Forever profile:** same counts as Retail, +30 on the previous run's Forever figure.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** The two newly crossed files are below, ruled in [`../RESULTS.md`](../RESULTS.md); the other five carry their dispositions there.

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1046 | **Newly crossed.** 829 → 1046 with the PL-R and IR-R cases for the library seams this addon newly opts into. One subject; the timing and report cases are the seam for a third sibling. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_panels_page.lua` | 1178 | **Newly crossed.** 976 → 1178 with PL-R's kept tab bodies and the partial first show and fill. One subject; the first-show and first-fill cases are the seam. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1263 | Unchanged at 1263. Accepted ×3 at the 2.1.0 release run, and again now, the fourth: owed a fix (the profile-verb seam) or a tracked deviation ID (anti-pattern #53). Neither exists yet. |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the lead; recorded from the release table)
- **Files reviewed:** `tests/test_sample_names.lua` (it names `LibKa0s-Sim-1.0` and guards that no sample person is typed outside `tests/`) and `settings/PanelEditorTabs.lua` (a placeholder-table match on `PREVIEW_FIELDS`, the editor's live slider preview). Added by hand, because Panel Master's preview is the unlock: `modules/Unlock.lua` and `tests/test_unlock.lua`. Dropped: `media/artwork/class/demon-hunter.tga` and `media/artwork/other/demon.tga` (`demo` in `demon`) and `media/screenshots/showcase/social-preview.png`. No simulator file and no sim suite exist.
- **Commits since `2.1.0-release` touching them:** 1 by the heuristic (`d843548`, `settings/PanelEditorTabs.lua`), against 15 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-26 re-look ([`docs/test-sim/2026-12-26/`](../../test-sim/2026-12-26/)): `cca4947` (TS3-1, the stepped unlock's edit chrome and its mid-run lock, combat and stand-down edges, in `tests/test_unlock.lua`).

## Showcase

Showcase: captured at `89a8c47` (2026-12-12), 24 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `tests/test_slash.lua`: Accepted for a fourth consecutive release run (anti-pattern #53). It is owed the profile-verb peel or a tracked deviation ID; carried from the 2.1.0 run.
2. The showcase predates 24 UI commits. Re-run `/dev-copilot:wow-screenshot-showcase`. New here.
