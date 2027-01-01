# 03 - Evidence (2026-12-31)

All commands ran from the repo root at `dfaf584` unless a row says otherwise. "Load list" is the 39 authored `.lua`
files the TOC loads. "Authored Lua" is `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

## 1. Checks that were run

| Check | Command | Result |
|---|---|---|
| Lint | `ka0s-bounded luacheck .` | `0 warnings / 0 errors in 100 files` |
| Suite, Retail and Forever | `ka0s-bounded lua tests/run.lua --jobs 4`, once per client profile | `1394 passed, 0 failed, 1 skipped, 1395 total`, both |
| Frame budgets | `ka0s-bounded lua tests/perf.lua` | exit 1, `39 checks, 1 over (factor 2)` |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 25166 NLOC, 3238 functions, average CCN 2.0, max 15 |
| Record drift | newest bundle `20261226-134101`, measured `35b852e` | 34 commits behind HEAD; no function crossed, no file entered the band |
| Vendored ship folder | `diff -r` against `git archive v1.151.0` of `../LibKa0s` | only undeclared icons, sounds and the ten Forever files are missing here; nothing differs |
| Vendored test kit | `diff -r` of `testkit/` at that tag against `tests/_kit` | empty |
| Line endings | the byte count of `AUDIT.md` over `git ls-files -z` (whole tracked set) | 0 |
| Packaging | every tracked root dot-entry against `.pkgmeta` | all ignored |
| Re-vendor records | commits touching `libs/LibKa0s` or `tests/_kit` since 2026-12-30: `a80d23b`, `38a6c55` | both tags have a bundle |
| Issues | `gh issue list --state all --limit 200 --json ...` | #10 and #11 open, both triaged; every closed one has a state label |

File sizes, authored Lua (`tests/` in, `libs/` and `tests/_kit/` out), `xargs wc -l | sort -rn`:
`tests/test_slash.lua` 1263, `modules/Canvas.lua` 1197, `tests/test_panels_page.lua` 1178,
`modules/Registry.lua` 1052, `tests/test_libka0s.lua` 1046, `settings/Schema.lua` 1029,
`settings/PanelEditorTabs.lua` 1003. The next is 956.

## 2. PM-073

The figure, `lua tests/perf.lua`, with each older tree unpacked by `git archive` into its own folder:

| Tree | What it is | `panelsScalar` bytes / ceiling | Checks over |
|---|---|---|---|
| `a80d23b` | the last audit's tree | 192 / 200, twice | 0 |
| `2007c9b` | before the re-vendor | 192 / 200, twice | 0 |
| `38a6c55` | LibKa0s v1.151.0, no save box in use | 192 / 200, twice | 0 |
| `dfaf584` | the five save boxes | **1360 / 200**, every run | **1** |

- The cause, by removal: `dfaf584` with only `addRefresher(ctx, rec, sync)` taken out of `saveBox` gives 0 checks over.
- `settings/PanelEditor.lua:297` `local function sync() NS.Helpers.SaveBox(widget, opts) end`, and `:299` `addRefresher(ctx, rec, sync)`.
- `tests/perf.lua:109` `panelsScalar           = { bytes = 200, api = 0, widgets = 0, frames = 0 },`; the scenario is at `:229`.
- `git log -- tests/perf.lua`: last changed in `3e65bbc`, so the ceiling was not looked at in `dfaf584`.
- The rule: "`B:finish()` exits 1 on any breach, so a scenario over budget or over a ceiling is `perf` not passing, which blocks the tag".
- The alternative fix, tried in a throwaway copy: a refresher that calls the library only when the stored text moved measures 192 again, 0 checks over, and the suite's results are the same as the untouched copy's.

## 3. PM-069, PM-070, PM-071

- `core/PanelMaster.lua:124` `if NS.Canvas and NS.Canvas.RenderAll then NS.Canvas:RenderAll() end`, in `OnEnterWorld`.
- `core/PanelMaster.lua:150` `if NS.Unlock and NS.Unlock.ResumePending then NS.Unlock:ResumePending() end`, in `OnRegenEnabled`.
- `core/SkinSetup.lua:416` `NS.SafeRegisterEvent(pickerTarget, "PLAYER_REGEN_ENABLED", function()`, and `:418` `NS.MaybeShowSkinPicker()`.
- `docs/performance.md:243` "**What stays one frame, on purpose.** The loading screen's `RenderAll`"; `:247` "Nothing else runs in the login, loading-screen or regen frames".
- `docs/automated-tests/RESULTS.md`, *Files by `layout-§1` band*: Canvas, Registry, PanelEditorTabs and Schema read "Newly crossed (2.1.0 release run); Accepted"; `tests/test_slash.lua` reads "Accepted ×3: owed a fix or a tracked deviation ID (anti-pattern #53)".
- `docs/ARCHITECTURE.md:324` "`docs/settings-rework/` (the frozen bundle `/dev-copilot:wow-settings-rework` writes per run)".
- `grep -rn pre-release-checklist docs/*.md`: no output. The folder holds two dated bundles.

## 4. PM-072, and the disabled state fired in full

- `tests/test_disabled.lua:326` and `:347` `for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", COMBAT_ENTRY }) do`.
- `core/LifecycleSetup.lua:74-82` lists four events; `ADDON_LOADED` is the fourth.
- In a throwaway copy, `"ADDON_LOADED"` was added to both loops and `NS.addon:OnAddonLoaded()` to the direct calls. `Disabled 6` passes: the handler is reached once, and nothing is written, printed or shown.

The other nine steps are where the audit of 2026-12-30 put them, and the file has not changed since.

## 5. PM-044 and PM-059

- `docs/performance.md:178` "### `ScheduleTimer` / `ScheduleRepeatingTimer` — 3 hits, 0 repeating". Arming calls: `core/SkinSetup.lua:453`, `:504`, `settings/OptionsSetup.lua:309`, `settings/PanelEditorTabs.lua:223`.
- "three" where there are four: `core/LifecycleSetup.lua:35`, `:72-73`, `:138`, `core/PanelMaster.lua:92`, `.luacheckrc:138`, `tests/test_disabled.lua:180`.
- `grep -nE '[A-Za-z_/]+\.(lua|md|toc|xml):[0-9]+' docs/*.md docs/automated-tests/*.md README.md CLAUDE.md DEPENDENCIES.md` finds one line, `docs/ARCHITECTURE.md:23`. Frozen bundles are out of scope.

## 6. The disabled state, counted over the load list

| Registered | Undone |
|---|---|
| `STAND_UP_EVENTS`, four events (`core/LifecycleSetup.lua:74-82`) | `:120-123`, one `UnregisterEvent` each |
| Three renderer messages (`modules/Canvas.lua:1176-1178`) | `Canvas:Disable`, `:1195` |
| Picker's regen one-shot (`core/SkinSetup.lua:416`) | `dropPickerDeferral`, `:360` |
| Picker and notice timers (`core/SkinSetup.lua:504`, `:453`) | `NS.HideSkinPicker`, called at `core/LifecycleSetup.lua:118` |
| Mouseover `OnUpdate` (`modules/Canvas.lua:776`) | `:795`, when the tracked set empties |
| Attach hooks (`modules/PanelAttach.lua:171-173`) | no unhook exists; gated at `:149` |
| Stepped repaint | canceled at `modules/Canvas.lua:1051` |

Kept as setup: `PLAYER_LOGIN`, the Panels page's two messages (`settings/PanelEditor.lua:832`, `:843`; an open question
in the standard, neither reading a finding), and AceDB's three profile callbacks (`core/Database.lua:128`, `:134`, `:164`).
The reserved verbs, `config`, the bare `/pm` and the schema CLI answer while disabled (`Disabled 7`, passing).

## 7. Not run

In-game behavior. Smoke rows are the owner's; none was marked.
