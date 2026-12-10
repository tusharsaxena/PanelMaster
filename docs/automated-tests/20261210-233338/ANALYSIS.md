# Analysis — 20261210-233338

- **Addon:** PanelMaster 1.3.0 → 2.0.0 (release run, [`manifest.json`](manifest.json) `release` `2.0.0`; `addonVersion` reads 1.3.0 because the run gates the tree before the bump is written)
- **Verdict:** green
- **Commit:** `6c2035f` (feat/2026-12-10-release-2.0.0)
- **Previous run:** `20261209-220142`

## Headline

Green on both client profiles, and the release gate for 2.0.0 passed on all six rows. Lint is 0/0 over 89 files, the headless suite is 1241 passed, 1 skipped, 0 failed of 1242 under Retail and again under Forever, and complexity is sighted with 0 warnings and max CCN 15. Perf is skipped because the addon ships no `tests/perf.lua`, which is the one skip the release gate accepts (`automated-tests-§3`), so it was not measured and the release notes say so. Nothing moved since the previous run.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261209-220142` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 89 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 1241 passed, 1 skipped, 0 failed, 1242 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| tests (Forever profile) | pass | 1241 passed, 1 skipped, 0 failed, 1242 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` writes no bundle, so this row comes from that run's console | unchanged |
| perf | skip | 0 scenarios: "no tests/perf.lua — this addon ships no offline scenarios" ([`manifest.json`](manifest.json) `suites.perf.skipReason`) | none | unchanged (skip) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged |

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

**tests.** All 1242 cases ran, with one skip, the same one as the last run: the diagnostics-contract opt-out case ([`tests.txt`](tests.txt):1213). This addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), so the opt-out branch has nothing to check, and the case above it covers the default. It counts in the total and never in `passed`. The suite-level status is `pass`, which is what the release gate reads.

**perf.** Skipped because the addon ships no `tests/perf.lua`. That is the standing state: `docs/ARCHITECTURE.md` → `## Documented deviations` records a deviation from `performance-§1` (owner's decision of 2026-08-25), and it is not a `performance-§12` exemption. So this run says nothing about runtime cost. At the tag this skip passes the gate under `automated-tests-§3`'s narrow exception (the addon ships no `tests/perf.lua`, so nothing was there to run), and that exception MUSTs a sentence in the release notes; the README's 2.0.0 Version History row carries it. The previous run's analysis read this skip as NOT EVALUATED at the tag (its Action 1). That reading was wrong: the exception is written against the `skipReason` this run records, and the 1.3.0 release passed on the same exception.

**complexity.** Passes the release gate's CCN half: 0 functions above CCN 15. The function at the limit is still `U.SetUnlocked` at CCN 15 (`modules/Unlock.lua`:419–448, [`complexity.txt`](complexity.txt):294).

## What moved

- **lint:** 0/0 over 89 files, unchanged. `.luacheckrc`'s exclusions are unchanged: `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/`.
- **tests:** 1242 cases, 1241 passed, 1 skipped, 0 failed, unchanged. The 11 commits since `ca0708e` were the Interface 120107 bump, the LibKa0s v1.130.1 and v1.131.0 re-vendors and a README title change; none added a case. The count has been flat at 1242 across the last three runs, which `RESULTS.md` flags as a possible coverage gap; the addon's own code did not change across those runs either.
- **perf:** skip → skip. Same reason.
- **complexity:** every figure unchanged: NLOC 21681, functions 2764, avg NLOC/function 7.3, avg CCN 2.0, avg tokens 58.7, max CCN 15, warnings 0. Band files stay at 1 (`tests/test_slash.lua`, 1263 LOC). Over-cap, blind and crashed files 0.
- **Forever profile:** same counts as Retail, and the same as the previous run's Forever figure.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1263 | **Accepted** (carried, unchanged). Case growth, not tangle. Re-check trigger 1300, 37 lines away. Seam: the profile-verb cases lift out whole into a sibling suite. Two release runs have carried it as Accepted (1.3.0, 2.0.0); a third owes a fix or a tracked deviation ID (anti-pattern #53). |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** `tests/test_sample_names.lua` (the only file the discovery matched on substance: its name matches `sample`, it names `LibKa0s-Sim-1.0`, and it is the suite that guards that no sample person is typed outside `tests/`). The name pattern also matched `media/artwork/class/demon-hunter.tga` and `media/artwork/other/demon.tga`, because `demo` is in `demon`; they are catalog artwork, not test-mode data. No placeholder table, no simulator file and no `tests/test_*preview*`, `*testmode*`, `*sim*` suite or `tests/sim_support.lua` exist. Panel Master has no test mode and no sim: its preview is the unlock, which draws the player's own panels.
- **Commits since the previous release touching them:** 2 (`0c4ab3b`, `a98da3c`, both to `tests/test_sample_names.lua`), against 57 commits since `1.3.0-release` that touched `core/`, `modules/` or `settings/`.
- **Note:** Refreshed by the 2026-12-09 test and sim mode pass (`docs/test-sim/2026-12-09/`, audit `a390431`). Its fix commits since `1.3.0-release` are `1a363b8` (TS-1, an unlock with no panels says how to make one), `1774cd3` (TS-2 to TS-4, the unlock over hidden panels, names and long names) and `859dc79` (TS-5, the Forever secret strata cases on the kit simulator). None of them touched the discovered files: they touched the unlock path itself (`modules/Unlock.lua`, `core/SkinSetup.lua`, `settings/Slash.lua`) and its suites (`tests/test_unlock.lua`, `tests/test_layers.lua`), which is where this addon's preview lives.

## Actions

1. `tests/test_slash.lua`: 37 lines below its 1300 re-check trigger, Accepted for the second release run. The next release run owes a fix (the profile-verb seam) or a tracked deviation ID.
2. The previous run's Action 1 (perf blocking the tag) is withdrawn: the gate accepts this skip under `automated-tests-§3`'s exception. Whether to wire `tests/perf.lua` stays the owner's call under the `performance-§1` deviation ([#31](https://github.com/tusharsaxena/PanelMaster/issues/31), [#44](https://github.com/tusharsaxena/PanelMaster/issues/44)).
