# Analysis — 20261209-191631

- **Addon:** PanelMaster 1.3.0
- **Verdict:** green
- **Commit:** `9e9ddd4` (feat/2026-12-09-addon-polish)
- **Previous run:** `20261104-042117`

## Headline

Green on both client profiles. Lint is 0/0 over 89 files, and the headless suite is 1241 passed, 1 skipped, 0 failed of 1242 under Retail and again under Forever. Perf is skipped as it always has been, under the ratified `performance-§1` deviation. One thing needs action: `U.SetUnlocked` (`modules/Unlock.lua`) newly crossed CCN 15 at 20. That does not fail this run, but it blocks the next tag until it is peeled.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261104-042117` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 89 files | [`lint.txt`](lint.txt) | files 86 → 89; still 0/0 |
| tests | pass | 1241 passed, 1 skipped, 0 failed, 1242 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 1195 → 1242 (+47); skipped 1 → 1 |
| tests (Forever profile) | pass | 1241 passed, 1 skipped, 0 failed, 1242 total | none: `KA0S_KIT_CLIENT=forever ... --suite tests --no-bundle` writes no bundle, so this row comes from that run's console | first Forever figure recorded in an `ANALYSIS.md` here |
| perf | skip | 0 scenarios: "no tests/perf.lua — this addon ships no offline scenarios" ([`manifest.json`](manifest.json) `suites.perf.skipReason`) | none | unchanged (skip) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | max CCN 15 → 20, warnings 0 → 1 |

**Complexity is reported in full**, because a single figure cannot be compared across a change in size. Every value comes from [`manifest.json`](manifest.json) `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 21679 |
| Functions | 2763 |
| Avg NLOC / function | 7.3 |
| Avg CCN | 2.0 |
| Max CCN | 20 |
| Avg tokens / function | 58.7 |
| Warnings (CCN > 15) | 1 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 1 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The run is sighted: `blindFiles` and `crashedFiles` are both present and both 0, so every function was measured.

**tests.** All 1242 cases ran, with one skip. That skip is the diagnostics-contract opt-out case ([`tests.txt`](tests.txt):1213). This addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), so the opt-out branch has nothing to check, and the case above it covers the default. The skip is pre-existing (1 at the previous run too). It counts in the total and never in `passed`, and at the release gate it is NOT EVALUATED.

**perf.** Skipped because the addon ships no `tests/perf.lua`. That is the standing state, and the reason is ratified. `docs/ARCHITECTURE.md` → `## Documented deviations` records a deviation from `performance-§1` (the wiring MUST). It is explicitly **not** a `performance-§12` exemption. The addon's one in-combat path is a shared 10Hz `OnUpdate` that does two API calls per player-ticked panel. So this run says nothing about runtime cost, and `performance-§9`'s zero-overhead evidence does not exist for PanelMaster. At the tag, `perf` is NOT EVALUATED, never a pass.

**complexity.** Passes for this run and does not gate it. One function is above CCN 15: `U.SetUnlocked` at 20, `modules/Unlock.lua`:410–442 ([`complexity.txt`](complexity.txt):293). This is a regression. The previous run was sighted, its max CCN was 15, and nothing was warned. See the watch list for the cause and the disposition.

## What moved

- **lint:** in-scope files 86 → 89. Still 0 warnings / 0 errors. `.luacheckrc`'s exclusions have not changed: `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/`.
- **tests:** 1195 → 1242 cases (+47). Passed 1194 → 1241, skipped 1 → 1, failed 0 → 0. The suite grew alongside the 110 commits since `43855eb`.
- **perf:** skip → skip. Same reason.
- **complexity:** NLOC 20733 → 21679 (+946) and functions 2635 → 2763 (+128). Avg NLOC/function (7.3), avg CCN (2.0) and avg tokens (58.7) are all unchanged. The addon grew without getting denser. Max CCN 15 → 20 and warnings 0 → 1, both from the one function above. Band files stay at 1: `tests/test_slash.lua` went 1167 → 1263 LOC. Over-cap files 0 → 0. Blind and crashed files 0 → 0.
- **Forever profile:** passed under the same counts as Retail. The previous run's write-up records no Forever figure to diff against.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `U.SetUnlocked` | 20 | `modules/Unlock.lua` | **Newly crossed; Peel next, before the next tag.** It was not warned at `20261104-042117`. The empty-profile line added in `1a363b8` (TS-1) brought one `if` with six `and` terms, seven decisions, and that took the function over 15. This is dense guarding, not tangled flow: the terms are state flags and `NS.X and NS.X.Y` presence guards. Fix: hoist the empty-profile test into a local predicate beside `addonDown` (behavior-neutral, `performance-§11`). |

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1263 | **Accepted** (carried). The file grew from cases, not tangle: `/pm panels` and `/pm panel <name>` through `D:Report` (`67608bf`, `17cbe86`) and the per-panel id (`2e889c0`) since the previous run. Re-check trigger 1300, now 37 lines away. One release run has carried it, so it is not yet near the three-release shelf life. |

## Actions

1. `modules/Unlock.lua` `U:SetUnlocked`: move the empty-profile condition (`on and quiet == 0 and not addonDown() and NS.Slash ... #NS.Registry:All() == 0`) into a local predicate so the function drops back to CCN 15 or below. Add a characterization case first; `tests/test_unlock.lua` already pins the line. This must land before the next tag, because the release gate wants zero functions above CCN 15 (`automated-tests-§3`). It has no tracking ID yet and is new here. It is recorded as side-finding S-3 for the 2026-12-09 polish run.
2. `tests/test_slash.lua`: 37 lines below its own 1300 re-check trigger. The next case batch on the slash surface should take the seam the disposition names (the profile-verb cases into a sibling suite) rather than pushing past the trigger. This is tracked only by the watch-list disposition.
3. The `## Preview and simulation data` re-look is not recorded here. This is a non-release run, and `automated-tests-§5` says a non-release run omits that section. The re-look is owed in the release run's `ANALYSIS.md` at the next version bump (preview-mode, *Kept current at every release*). That re-look should apply v2.129.0's player-authored-display clause, which says such an addon answers Current or Refreshed and never Not applicable.
