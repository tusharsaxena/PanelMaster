# Analysis — 20261226-134101

- **Addon:** PanelMaster 2.1.1 → 2.2.0 (release run, [`manifest.json`](manifest.json) `release` `2.2.0`; `addonVersion` reads 2.1.1 because the run gates the tree before the re-version is written)
- **Verdict:** green
- **Commit:** `35b852e` (master)
- **Previous run:** `20261226-112144` (the 2.1.1 release run, earlier today)

## Headline

Green on both client profiles, and the release gate for 2.2.0 passed on all six rows. This run re-versions today's 2.1.1 release to 2.2.0 on the owner's ruling (2026-12-26) that every addon ships as 2.2.0; nothing was tagged at 2.1.1. The only commit since the previous run is `35b852e` (Release 2.1.1: version strings, the Version History row, the release bundle and the pre-release record), so no code moved and every figure matches the 2.1.1 run: lint 0/0 over 98 files, 1353 passed, 1 skipped, 0 failed of 1354 under Retail and again under Forever, 39 of 39 frame-budget checks within, complexity sighted with 0 warnings and max CCN 15. The seven band files carry their dispositions forward unchanged; `tests/test_slash.lua` is now Accepted for a fifth release run and the four `modules/` and `settings/` files that crossed at 2.1.0 reach a third, so all five are owed a fix or a tracked deviation ID.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261226-112144` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 98 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 1353 passed, 1 skipped, 0 failed, 1354 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| tests (Forever profile) | pass | 1353 passed, 1 skipped, 0 failed, 1354 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` writes no bundle, so this row comes from that run's console (same tree, `35b852e`) | unchanged |
| perf | pass | 0 timed scenarios, budgets 39/39 | [`perf.txt`](perf.txt) | unchanged counts; ms timings move run to run and are for orientation only |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged |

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

**perf.** `tests/perf.lua` prints `budget:` lines only (performance-§13) and runs no timed scenario, so `scenarios` is 0 and the 39 checks are the measurement: 39 checked, 0 over ([`perf.txt`](perf.txt)). Each check holds deterministic counts beside its ms, so none passes on ms alone. The release gate's perf row is a measured pass, so the 2.2.0 Version History row carries no perf-skip note.

## What moved

Nothing in the measured code. The range is `1ae634c..35b852e`, one commit (Release 2.1.1), which changed the version strings, the README Version History, the core/Database.lua sample comment, docs/smoke-tests.md version quotes and the record files. Every suite's figures equal the previous run's.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** The same seven files as the 2.1.1 run, at the same LOC; nothing newly crossed. Their dispositions are carried forward in [`../RESULTS.md`](../RESULTS.md). Counting release runs:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Canvas.lua` | 1197 | Accepted at 2.1.0, 2.1.1 and now 2.2.0: the third consecutive release run, so owed the mouseover-fade peel or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/Registry.lua` | 1052 | Accepted for a third release run; owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `settings/PanelEditorTabs.lua` | 1005 | Accepted for a third release run; owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1022 | Accepted for a third release run; owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1046 | Second release run in the band; unchanged. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_panels_page.lua` | 1178 | Second release run in the band; unchanged. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1263 | Unchanged at 1263; Accepted for a fifth release run. Owed the profile-verb peel or a tracked deviation ID (anti-pattern #53). Neither exists yet. |

## Preview and simulation data

- **Answer:** Refreshed (carried from the 2.1.1 release run earlier today; nothing has changed since)
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` for 2.1.1 (the owner delegated the answer to the lead); this 2.2.0 re-version reuses it
- **Files reviewed:** `tests/test_sample_names.lua` and `settings/PanelEditorTabs.lua` (the heuristic's match), plus `modules/Unlock.lua` and `tests/test_unlock.lua` by hand, because Panel Master's preview is the unlock. Dropped: `media/artwork/class/demon-hunter.tga`, `media/artwork/other/demon.tga` and `media/screenshots/showcase/social-preview.png`. No simulator file and no sim suite exist.
- **Commits since `2.1.0-release` touching them:** 1 by the heuristic (`d843548`); none since the 2.1.1 run
- **Note:** refreshed by the 2026-12-26 re-look ([`docs/test-sim/2026-12-26/`](../../test-sim/2026-12-26/)): `cca4947` (TS3-1, the stepped unlock's edit chrome and its mid-run lock, combat and stand-down edges).

## Showcase

Showcase: captured at `89a8c47` (2026-12-12), 24 UI commits since (no UI commit since the 2.1.1 run)

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `tests/test_slash.lua`: Accepted for a fifth consecutive release run (anti-pattern #53). Owed the profile-verb peel or a tracked deviation ID; carried.
2. `modules/Canvas.lua`, `modules/Registry.lua`, `settings/PanelEditorTabs.lua`, `settings/Schema.lua`: Accepted for a third consecutive release run (anti-pattern #53). Each is owed a fix or a tracked deviation ID. New here.
3. The showcase predates 24 UI commits. Re-run `/dev-copilot:wow-screenshot-showcase`. Carried.
