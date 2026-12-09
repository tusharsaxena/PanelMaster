# Analysis — 20261209-220142

- **Addon:** PanelMaster 1.3.0
- **Verdict:** green
- **Commit:** `ca0708e` (feat/2026-12-09-addon-polish)
- **Previous run:** `20261209-191631`
- **Label:** `release-gate` ([`manifest.json`](manifest.json) `label`). This is a gate check before the next tag, not a release record: `release` is `null`, because the next version has not been chosen and no bump happens in this run. So the `## Preview and simulation data` section is still omitted (`automated-tests-§5`).

## Headline

Green on both client profiles. Lint is 0/0 over 89 files, and the headless suite is 1241 passed, 1 skipped, 0 failed of 1242 under Retail and again under Forever. The one complexity blocker from the previous run is gone: `U.SetUnlocked` is back to CCN 15 (`ca0708e`), so warnings are 0 and max CCN is 15. One thing still keeps the release gate from passing. Perf is skipped under the ratified `performance-§1` deviation, and at the tag a skip is NOT EVALUATED, never a pass.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261209-191631` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 89 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 1241 passed, 1 skipped, 0 failed, 1242 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| tests (Forever profile) | pass | 1241 passed, 1 skipped, 0 failed, 1242 total | none: `KA0S_KIT_CLIENT=forever ... --suite tests --no-bundle` writes no bundle, so this row comes from that run's console | unchanged |
| perf | skip | 0 scenarios: "no tests/perf.lua — this addon ships no offline scenarios" ([`manifest.json`](manifest.json) `suites.perf.skipReason`) | none | unchanged (skip) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | max CCN 20 → 15, warnings 1 → 0 |

**Complexity is reported in full**, because a single figure cannot be compared across a change in size. Every value comes from [`manifest.json`](manifest.json) `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 21681 |
| Functions | 2764 |
| Avg NLOC / function | 7.3 |
| Avg CCN | 2.0 |
| Max CCN | 15 |
| Avg tokens / function | 58.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 1 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The run is sighted: `blindFiles` and `crashedFiles` are both present and both 0, so every function was measured.

**tests.** All 1242 cases ran, with one skip, the same one as last run: the diagnostics-contract opt-out case ([`tests.txt`](tests.txt):1213). This addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), so the opt-out branch has nothing to check, and the case above it covers the default. It counts in the total and never in `passed`. The suite-level status is `pass`, which is what the release gate reads.

**perf.** Skipped because the addon ships no `tests/perf.lua`. That is the standing state, and the reason is ratified. `docs/ARCHITECTURE.md` → `## Documented deviations` records a deviation from `performance-§1` (the wiring MUST), owner's decision of 2026-08-25. It is explicitly **not** a `performance-§12` exemption. The addon's one in-combat path is a shared 10Hz `OnUpdate` that does two API calls per player-ticked panel. So this run says nothing about runtime cost. At the tag, `perf` is NOT EVALUATED, never a pass. This is pre-existing: perf has been a skip at every recorded run. No ceiling is failing, because there are no scenarios.

**complexity.** Passes, and for the first time since `20261104-042117` it would also pass the release gate's CCN half. `U.SetUnlocked` is at CCN 15 (`modules/Unlock.lua`:419–448, [`complexity.txt`](complexity.txt):294), down from 20. The seven-term empty-profile guard moved into a local predicate, `owesEmptyLine` (CCN 6, `modules/Unlock.lua`:399–403, [`complexity.txt`](complexity.txt):293). The terms are evaluated in the same order, so behavior does not change. The TS-1 cases in `tests/test_unlock.lua` pin the line for an empty unlock, a lock, a held unlock, the quiet picker opening and a profile with a panel, and they are green under both profiles.

## What moved

- **lint:** 0/0 over 89 files, unchanged. `.luacheckrc`'s exclusions are unchanged: `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/`.
- **tests:** 1242 cases, 1241 passed, 1 skipped, 0 failed, unchanged. The refactor added no case, because the existing TS-1 cases already pin the behavior it touched.
- **perf:** skip → skip. Same reason.
- **complexity:** NLOC 21679 → 21681 (+2) and functions 2763 → 2764 (+1, the new predicate). Avg NLOC/function (7.3), avg CCN (2.0) and avg tokens (58.7) are unchanged. Max CCN 20 → 15 and warnings 1 → 0. Band files stay at 1 (`tests/test_slash.lua`, 1263 LOC, unchanged). Over-cap, blind and crashed files 0 → 0.
- **Forever profile:** same counts as Retail, and the same as the previous run's Forever figure.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1263 | **Accepted** (carried, unchanged). Case growth, not tangle. Re-check trigger 1300, 37 lines away. Seam: the profile-verb cases lift out whole into a sibling suite. One release run has carried it. |

## Actions

1. **Release gate, perf half.** The gate still refuses the tag while `suites.perf.status` is `skip`. Fixing that means either wiring the performance harness (`tests/perf.lua` with at least one scenario) or the standard's release gate accepting a ratified `performance-§1` deviation the way it treats a `performance-§12` exemption. Both are the owner's call, not a refactor's. The first reverses the 2026-08-25 deviation, and the second is a change to the standard. It is tracked by the `performance-§1` row in `docs/ARCHITECTURE.md` → `## Documented deviations` ([#31](https://github.com/tusharsaxena/PanelMaster/issues/31), [#44](https://github.com/tusharsaxena/PanelMaster/issues/44)).
2. `tests/test_slash.lua`: 37 lines below its 1300 re-check trigger. The disposition is carried and unchanged.
3. The `## Preview and simulation data` re-look is still owed in the release run's `ANALYSIS.md` at the next version bump (preview-mode, *Kept current at every release*). Per v2.129.0's player-authored-display clause, the answer is Current or Refreshed and never Not applicable.
