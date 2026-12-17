# Analysis — 20261217-221938

- **Addon:** PanelMaster 2.0.0 → 2.1.0 (release run, [`manifest.json`](manifest.json) `release` `2.1.0`; `addonVersion` reads 2.0.0 because the run gates the tree before the bump is written)
- **Verdict:** green
- **Commit:** `d0cb214` (feat/2026-12-17-release-2.1.0)
- **Previous run:** `20261210-233338` (the 2.0.0 release run)

## Headline

Green on both client profiles, and the release gate for 2.1.0 passed on all six rows. Lint is 0/0 over 96 files, the headless suite is 1323 passed, 1 skipped, 0 failed of 1324 under Retail and again under Forever, and complexity is sighted with 0 warnings and max CCN 15. Perf is skipped because the addon ships no `tests/perf.lua`, the one skip the release gate accepts (`automated-tests-§3`), so it was not measured and the release notes say so. Four files newly crossed into the 1000–1500 band, and `tests/test_slash.lua` has now been Accepted across three release runs, so it is owed a fix or a tracked deviation ID.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261210-233338` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 96 files | [`lint.txt`](lint.txt) | 89 → 96 files, still 0/0 |
| tests | pass | 1323 passed, 1 skipped, 0 failed, 1324 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +82 passed, +82 total (1241/1/1242 before) |
| tests (Forever profile) | pass | 1323 passed, 1 skipped, 0 failed, 1324 total | none: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` writes no bundle, so this row comes from that run's console | +82 passed, +82 total |
| perf | skip | 0 scenarios: "no tests/perf.lua — this addon ships no offline scenarios" ([`manifest.json`](manifest.json) `suites.perf.skipReason`) | none | unchanged (skip) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +2101 NLOC, +225 functions; see What moved |

**Complexity is reported in full**, because a single figure cannot be compared across a change in size. Every value comes from [`manifest.json`](manifest.json) `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 23782 |
| Functions | 2989 |
| Avg NLOC / function | 7.4 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 60.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 5 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The run is sighted: `blindFiles` and `crashedFiles` are both present and both 0, so every function was measured.

**tests.** All 1324 cases ran, with one skip, the same one as the last run: the diagnostics-contract opt-out case. This addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), so the opt-out branch has nothing to check, and the case above it covers the default. It counts in the total and never in `passed`.

**perf.** Skipped because the addon ships no `tests/perf.lua`. That is the standing state: `docs/ARCHITECTURE.md` → `## Documented deviations` records a deviation from `performance-§1` (owner's decision of 2026-08-25), and it is not a `performance-§12` exemption (`modules/Canvas.lua`'s mouseover driver is a combat-time path). So this run says nothing about runtime cost. At the tag this skip passes the gate under `automated-tests-§3`'s narrow exception, and that exception requires a sentence in the release notes; the README's 2.1.0 Version History row carries it, as the 2.0.0 row did.

**complexity.** Passes the release gate's CCN half: 0 functions above CCN 15. Three functions sit at the limit: `U.SetUnlocked` (`modules/Unlock.lua`:457–486), `R.ApplyArtSize` (`modules/Registry.lua`:780–808) and an anonymous case in `tests/test_settings_layout.lua`:236–269 ([`complexity.txt`](complexity.txt)).

## What moved

- **lint:** 0/0, now over 96 files (89 before). The seven files added since 2.0.0 are `modules/PanelAttach.lua`, `modules/PanelLabel.lua`, `settings/PanelEditorAttach.lua`, `settings/PanelEditorLabel.lua`, `tests/test_attach.lua`, `tests/test_fade.lua` and `tests/test_label.lua`. `.luacheckrc`'s exclusions are unchanged: `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/`.
- **tests:** 1242 → 1324 cases, 1241 → 1323 passed, skip unchanged at 1. The flat count `RESULTS.md` flagged across three runs ended: the 45 commits (37 without merges) since `2.0.0-release` carry the animated mouseover fade (PM-8), the live slider preview (PM-5), the panel label (PM-2), attaching a panel to a target frame (PM-13), the show/hide fade (FF-2), two test/sim passes (TS, TS2) and four LibKa0s re-vendors (v1.132.0 to v1.135.0).
- **perf:** skip → skip. Same reason.
- **complexity:** 21681 → 23782 NLOC and 2764 → 2989 functions; avg NLOC/function 7.3 → 7.4, avg CCN 2.0 → 2.1, avg tokens 58.7 → 60.0, max CCN 15 unchanged, warnings 0. The two averages that rose did so by one tenth with the new feature code; nothing crossed CCN 15. Band files 1 → 5; over-cap, blind and crashed files 0.
- **Forever profile:** same counts as Retail, and +82 on the previous run's Forever figure.

**The first gate run.** The collection's first release-gate run on 2026-12-17 was refused in 15 of 21 addons. This addon's own first run (`20261217-215011`, same commit `d0cb214`) was green on every gate, with no CCN warning; its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/PanelMaster/`. No REL-FIX commit was needed here. This bundle is the release run taken with the rest of the collection afterwards.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Canvas.lua` | 1116 | **Newly crossed; Accepted.** 961 at 2.0.0. Feature growth (PM-8, PM-5, PM-2, PM-13, FF-2). Seam: the mouseover fade driver lifts out into its own module. Re-check trigger 1200. |
| 1000–1500 (on notice) | `modules/Registry.lua` | 1052 | **Newly crossed; Accepted.** 991 at 2.0.0. The label and attach fields' repairs (PM-2, PM-13). Seam: the `REPAIR` table with `R.SanitizeField` and `R.Sanitize`. Re-check trigger 1150. |
| 1000–1500 (on notice) | `settings/PanelEditorTabs.lua` | 1003 | **Newly crossed; Accepted.** 916 at 2.0.0. Wiring for the attach rows and the Label tab, plus the live slider preview. Seam: another tab body lifts out to a sibling. Re-check trigger 1100. |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1022 | **Newly crossed; Accepted.** 984 at 2.0.0. The Window tab's fade rows (FF-2). Seam: `hostSchemaStub` lifts out whole. Re-check trigger 1100. |
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1263 | **Accepted ×3: owed a fix or a tracked deviation ID (anti-pattern #53).** Unchanged at 1263. Third consecutive release run carrying it as Accepted (1.3.0, 2.0.0, 2.1.0). Seam: the profile-verb cases lift out whole into a sibling suite. |

The full dispositions are in [`RESULTS.md`](../RESULTS.md).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** `tests/test_sample_names.lua` (its name matches `sample`, it names `LibKa0s-Sim-1.0`, and it guards that no sample person is typed outside `tests/`), and `settings/PanelEditorTabs.lua`, a placeholder-table match on `PREVIEW_FIELDS`, the editor's live slider preview (PM-5) rather than test-mode data. Dropped: `media/artwork/class/demon-hunter.tga` and `media/artwork/other/demon.tga` (`demo` is in `demon`; catalog artwork) and `media/screenshots/showcase/social-preview.png` (the showcase's social card). No simulator file and no `tests/test_*preview*`, `*testmode*`, `*sim*` suite or `tests/sim_support.lua` exist. Panel Master has no test mode and no sim: its preview is the unlock, which draws the player's own panels.
- **Commits since `2.0.0-release` touching them:** 3 (`596a279`, `624e765`, `8bd367b`, all to `settings/PanelEditorTabs.lua`), against 8 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-16 pre-release test/sim pass, [`docs/test-sim/2026-12-16/`](../../test-sim/2026-12-16/): `c6e1386` (TS2-0, the re-look), `3b7591f` (TS2-1, unlocking mid fade-out reverses it), `7e11621` (TS2-2, unlocking a hidden faded panel fades it in to full), `e5b11b9` (TS2-1 + TS2-2 smoke rows FADE-10 and FADE-11), `9c32618` (TS2-3, smoke ATTACH-17), `6d8436e` (TS2-4, smoke FOREVER-18), `3819405` (TS2-5, docs) and `363007a` (TS2-REV). Like the 2026-12-14 pass before it ([`docs/test-sim/2026-12-14/`](../../test-sim/2026-12-14/), TS-0 to TS-11), it worked on the unlock path and its suites, which is where this addon's preview lives, not on the discovered files.

## Showcase

Showcase: captured at `89a8c47` (2026-12-12), 8 UI commits since. Re-run `/dev-copilot:wow-screenshot-showcase` to refresh the screenshots.

## Actions

1. `tests/test_slash.lua`: Accepted for the third consecutive release run (anti-pattern #53). It is owed the fix (the profile-verb seam) or a tracked deviation ID before the next release; neither exists yet. New here.
2. The four newly crossed files (`modules/Canvas.lua`, `modules/Registry.lua`, `settings/PanelEditorTabs.lua`, `settings/Schema.lua`) carry their first Accepted; each names its seam in `RESULTS.md`. New here.
