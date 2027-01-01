# 03 - Evidence (2026-12-30)

All commands ran from the repo root at `a80d23b`. "Load list" is the 39 authored `.lua` files the TOC
loads. "Authored Lua" is `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

## 1. Checks that were run

| Check | Command | Result |
|---|---|---|
| Lint | `ka0s-bounded luacheck .` | `0 warnings / 0 errors in 98 files` |
| Suite, Retail and Forever | `ka0s-bounded lua tests/run.lua`, once per client profile | `1358 passed, 0 failed, 1 skipped, 1359 total`, both |
| Frame budgets | `ka0s-bounded lua tests/perf.lua` | `39 checks, 0 over (factor 2)`; highest `reportDiagnostics` 20.3 of 32 ms |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 24838 NLOC, 3165 functions, average CCN 2.0, max 15 |
| Record drift | newest bundle `20261226-134101`, measured `35b852e` | 23 commits behind HEAD; no function crossed, no file entered the band |
| Vendored ship folder | `diff -r` against the archive of LibKa0s tag `v1.150.0` | only the pruned Forever files, undeclared icons and the unshipped callout sounds |
| Vendored test kit | `diff -r` of `testkit/` at that tag against `tests/_kit` | empty |
| Line endings | `AUDIT.md`'s byte count over `git ls-files -z` (whole tracked set) | 0 |
| `.gitattributes` | diff against the client-bound body in `line-endings.md` | 6 lines, all the §5 appendix |
| Packaging | every tracked root dot-entry against `.pkgmeta` | all 4 ignored |
| Re-vendor records | tags vendored against tags recorded | none unrecorded |
| Issues | `gh issue list --state all --limit 200 --json ...` | #10 and #11 open, both triaged; every closed one has a state label |

File sizes, authored Lua (`tests/` in, `libs/` and `tests/_kit/` out), `xargs wc -l | sort -rn`:
`tests/test_slash.lua` 1263, `modules/Canvas.lua` 1197, `tests/test_panels_page.lua` 1178,
`modules/Registry.lua` 1052, `tests/test_libka0s.lua` 1046, `settings/Schema.lua` 1029,
`settings/PanelEditorTabs.lua` 1015. The next is 956.

## 2. PM-069

- `core/PanelMaster.lua:124` `if NS.Canvas and NS.Canvas.RenderAll then NS.Canvas:RenderAll() end`, in `OnEnterWorld`.
- `core/PanelMaster.lua:150` `if NS.Unlock and NS.Unlock.ResumePending then NS.Unlock:ResumePending() end`, in `OnRegenEnabled`.
- `core/SkinSetup.lua:416` `NS.SafeRegisterEvent(pickerTarget, "PLAYER_REGEN_ENABLED", function()`, and `:418` `NS.MaybeShowSkinPicker()`.
- `docs/performance.md:242` "**What stays one frame, on purpose.** The loading screen's `RenderAll`"; `:246` "Nothing else runs in the login, loading-screen or regen frames".
- `docs/ARCHITECTURE.md:388-391` are the four register rows; none cites `performance-§13`.
- `tests/perf.lua`: `renderAll40 ... ms=4.594/32`, `unlockFirst10 ... ms=1.875/32`.
- `docs/smoke-tests.md:313` FRAME-39, "Few panels and the loading screen stay one frame", owner pass 2026-12-25.

## 3. PM-070

- `docs/automated-tests/RESULTS.md:166-169`: Canvas, Registry, PanelEditorTabs and Schema each read "**Newly crossed (2.1.0 release run); Accepted.**"
- `docs/automated-tests/RESULTS.md:172`: "**Accepted ×3: owed a fix or a tracked deviation ID (anti-pattern #53).**"
- Runs counted from `git log -- docs/automated-tests/RESULTS.md` and the table at each release commit: `d11cddf` (2.1.0), `35b852e` (2.1.1), `a76a499` (2.2.0), and for `test_slash.lua` the 1.3.0 and 2.0.0 runs.
- `docs/automated-tests/20261226-134101/ANALYSIS.md`: "Accepted for a third consecutive release run (anti-pattern #53). Each is owed a fix or a tracked deviation ID."

## 4. PM-071

- `docs/ARCHITECTURE.md:319-322` names `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `docs/revendor/`, `docs/superpowers/`, `docs/test-sim/`, `docs/settings-rework/`.
- `docs/ARCHITECTURE.md:322` "(the frozen bundle `/dev-copilot:wow-settings-rework` writes per run)".
- `ls docs/pre-release-checklist`: `2026-12-26`. `grep -rn pre-release-checklist docs/*.md`: no output.

## 5. PM-072

- `tests/test_disabled.lua:164` `"event|ADDON_LOADED, event|PLAYER_ENTERING_WORLD, event|PLAYER_REGEN_DISABLED, "`, the baseline.
- `tests/test_disabled.lua:326` and `:347` `for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", COMBAT_ENTRY }) do`.
- `grep -n ADDON_LOADED tests/test_disabled.lua`: line 164 only.

The ten steps, walked:

| Step | Where | State |
|---|---|---|
| 1 baseline, non-empty | `:155-173` | met |
| 2 through the write seam | `:185` | met |
| 3 registrations read from the registry | `:175-198` | met, falsification comment `:180` |
| 4 no timer or `OnUpdate` | `:200-219` | met |
| 5 frames hidden | `:221-302` | met |
| 6 every event fired anyway | `:306-365` | **three of four events** |
| 7 live verbs answer, feature verbs refuse | `:368-536` | met |
| 8 launcher, both buttons | `:538-569` | met |
| 9 re-enable from current state | `:573-600` | met |
| 10 latch, both orders | `:629-670` | met, falsification comment `:639` |

## 6. PM-044 and PM-059

- `grep -rn "ScheduleRepeatingTimer\|ScheduleTimer" core modules settings` (the page's own command) finds arming calls at `core/SkinSetup.lua:453`, `:504`, `settings/OptionsSetup.lua:304` and `settings/PanelEditorTabs.lua:222`.
- `docs/performance.md:177` "### `ScheduleTimer` / `ScheduleRepeatingTimer` — 3 hits, 0 repeating".
- `core/LifecycleSetup.lua:72` "-- The three game events NS.StandUp registers"; `:80` `{ "ADDON_LOADED",          "OnAddonLoaded" },`.
- `core/PanelMaster.lua:92` "Canvas:Enable and the three event"; `.luacheckrc:138` "three handlers registered by name"; `tests/test_disabled.lua:180` "drop the three UnregisterEvent calls".
- `grep -nE '[A-Za-z_/]+\.(lua|md|toc|xml):[0-9]+' docs/*.md docs/automated-tests/*.md README.md CLAUDE.md DEPENDENCIES.md` finds one line, `docs/ARCHITECTURE.md:23`. Frozen bundles are out of scope.

## 7. The disabled state, counted over the load list

| Registered | Undone |
|---|---|
| `STAND_UP_EVENTS`, four events (`core/LifecycleSetup.lua:74-81`) | `:120-123`, one `UnregisterEvent` each |
| Three renderer messages (`modules/Canvas.lua:1176-1178`) | `Canvas:Disable`, `:1195` |
| Picker's regen one-shot (`core/SkinSetup.lua:416`) | `dropPickerDeferral`, `:360` |
| Picker and notice timers (`:453`, `:504`) | `NS.HideSkinPicker`, `:391-394` |
| Mouseover `OnUpdate` (`modules/Canvas.lua:776`) | `:795`, when the tracked set empties |
| Attach hooks (`modules/PanelAttach.lua:171-173`) | no unhook exists; gated at `:149` |
| Stepped repaint | canceled at `modules/Canvas.lua:1051` |

Kept as setup: `PLAYER_LOGIN`, the Panels page's two messages (`settings/PanelEditor.lua:811`, `:822`; open
question upstream, neither reading a finding), and AceDB's three profile callbacks
(`core/Database.lua:124`, `:130`, `:160`).

## 8. Not run

In-game behavior. Smoke rows are the owner's; none was marked.
