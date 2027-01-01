# PanelMaster: release checklist, 2026-12-31

Standard v2.153.1, read from the sibling ../WowAddonStandards, clean, HEAD 2a41941c = `git ls-remote origin master`.
Moment: check. HEAD 7449ab6 on feat/2026-12-30-pre-release. Last release 2.2.0-release (2026-12-26), 18 commits since.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | porcelain empty (record left out); after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0 |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:62 names v1.150.0 = newest remote tag; byte identity is part of the green commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present; both quirks files stamped v2.153.1 = current |
| releasing-§2.B4 | Four-suite battery | block | Commit gate at HEAD: green. `lua tests/run.lua` 1358 passed, 0 failed, 1 skipped; the same under `KA0S_KIT_CLIENT=forever`; the same two with `--jobs auto`; `luacheck .` 0/0 in 98 files. Battery: `holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0". It waits for DC-1 to DC-4 (B18); the chain's trial, which records nothing, was green |
| releasing-§2.B5 | Interface numbers current | pass | PanelMaster.toc `120107, 16001`, the shape for Retail · Forever; Retail 120107 passed by the chain as the Live number (`retail=120107`); Forever 16001 = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both v2.153.1 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:109 INSTALL-10, result at :114: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`. Both are cleared but one day older than the tag (2026-12-26), so neither is of this release's build |
| releasing-§2.B8 | No smoke debt since the last release | block | 3 checks new since the tag; FADE-14 (docs/smoke-tests.md:504) is blank. FADE-12 (:490) and FADE-13 (:497) are cleared |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/PanelMaster --state open --label bug` with severity:critical, then severity:high: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | schema 3 at the tag and at HEAD (core/Namespace.lua:17); no migration or database file changed |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot path changed since the tag; the reading is below |
| releasing-§2.B12 | Version named everywhere | owed | after the bump |
| releasing-§2.B13 | No doc drift outside the README | block | 7 findings, every one an unanswered question (list below). No other: the docs step ran the sync-docs analysis over the tree at 0aad1b7, `holds --step docs` prints `holds`, and only attempt.json changed since |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json present at HEAD; the page is read after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | block | Read from the release bundle's ANALYSIS.md, and there is no bundle yet (B4). The re-look itself is done: docs/test-sim/2026-12-30/03_FIX_LIST.md, "Nothing to fix.", no P1 row, answer Current |
| releasing-§2.B16 | README passes wow-readme check | block | one finding, an unanswered question: README.md:112 (The General page and profiles) never names Tool window scale. The rest passed in the readme step, and README.md has not changed since; the counter, run again here, prints the rows below |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-30/ (standard v2.153.1): 6 findings, all graded Low, none Medium or High |
| releasing-§2.B18 | The log can explain a bug, no unsafe line | block | docs/debug-coverage/2026-12-30/ (`holds --step debug` prints `holds`): 4 blocking rows open, DC-1 to DC-4, below |
| releasing-§2.W1 | Older smoke debt | warn | 4 older checks not cleared, below |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs: medium 0, low 0; enhancements: 2 (#10, #11) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots commit 2026-12-27; 3e65bbc (2026-12-28) adds a row to General > Window. Showcase: captured at 89a8c47c (2026-12-12), 28 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: settings/, core/, defaults/, libs/ and README.md changed |
| releasing-§2.W5 | Seed lists checked against the current build | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 5: PM-044, PM-069, PM-070, PM-071, PM-072 |
| releasing-§2.W7 | Noisy debug output, small gaps | warn | 6 open rows, DC-5 to DC-10, below |

## B7 and B8: smoke rows that block

| Id | Where | State | Why it counts |
|---|---|---|---|
| INSTALL-10 | docs/smoke-tests.md:109 | cleared on 2026-12-25 for both clients | the load check has to be dated on or after 2026-12-26 for each client |
| FADE-14 | docs/smoke-tests.md:504 | blank | new since the tag |

## B11: the changes since 2.2.0-release, read for hot paths

- The addon's own Lua: core/Compat.lua (a comment), defaults/Profile.lua (one default), settings/OptionsSetup.lua (a
  comment), settings/PanelEditorTabs.lua (tooltip defaults for the composed rows), settings/Schema.lua (the Window tab's
  rows). All of it runs on a settings page or at load. modules/ did not change.
- libs/LibKa0s: no added or removed line sets an `OnUpdate`, registers an event or starts a timer.
  OptionsSkinPicker.lua holds an `OnUpdate`, but the change is to where the window is placed when it opens.
  WidgetsToolScale.lua, WidgetsCopyWindow.lua and DebugLog.lua apply a scale when a window shows.
- TooltipBlockRoles.lua changes a tooltip block, and Charts*, Verdict*, Export*, SimPanel*, Callout* and WaypointArrow*
  also changed. This addon asks LibStub for none of those majors, so none runs on its frames. StepperIndex.lua is new
  and nothing here calls it.

## B13: findings, all unanswered questions

| Question | Where | Finding |
|---|---|---|
| PM-044 | docs/performance.md:178 | says 3 `ScheduleTimer` hits; settings/PanelEditorTabs.lua:222 is a fourth. Comments in four files count three events where there are four |
| PM-059 | docs/ARCHITECTURE.md:23 | cites modules/Unlock.lua by line number |
| PM-071 | docs/ARCHITECTURE.md:319 | the documentation map leaves out docs/pre-release-checklist/ and says docs/settings-rework/ is still written |
| DOCS:tests/test_lintconfig.lua:OptionsSetup-212-filter | tests/test_lintconfig.lua:29 | cites settings/OptionsSetup.lua:231; the exception is at :274 |
| DOCS:tests/test_surface_parity.lua:DebugLogSetup-instance | tests/test_surface_parity.lua:110 | cites core/DebugLogSetup.lua:115; the console is built further down |
| DOCS:tests/test_envsetup.lua:Namespace-version | tests/test_envsetup.lua:13, tests/wow_mock.lua:299 | say the constant is "1.0.0"; core/Namespace.lua:7 holds 2.2.0 |
| DOCS:core/DebugLogSetup.lua:DebugBuild-call-sites | core/DebugLogSetup.lua:244 | counts 14 call sites; there are 4 |

## B16: the Usage counter

(lead) 0; Getting started 269; The Panels page 226; Target frames 120; The General page and profiles 169; Skins 151;
configuration line 25; total 960. README.md is 287 lines.

## B18 and W7: rows of docs/debug-coverage/2026-12-30/

| Row | Where | Blocks | A few words |
|---|---|---|---|
| DC-1 | core/Database.lua:165 | yes | unsafe: a reset copies and compares every setting with logging off |
| DC-2 | core/Database.lua:259 | yes | unsafe: nine debug texts built before the debug check |
| DC-3 | modules/Canvas.lua:1060 | yes | missing: the repaint line does not say why panels are hidden |
| DC-4 | modules/PanelAttach.lua:182 | yes | missing: attaching, waiting, refused and hidden with the target leave no line |
| DC-5 | modules/Diagnostics.lua:227 | no | gap: the report does not say whether the target shows |
| DC-6 | modules/Artwork.lua:624 | no | gap: artwork that is not installed |
| DC-7 | settings/Slash.lua:195 | no | gap: refusals that only reach chat |
| DC-8 | core/SkinSetup.lua:405 | no | gap: the first-run skin picker |
| DC-9 | modules/Unlock.lua:484 | no | noise: two lines for one unlock |
| DC-10 | modules/Canvas.lua:995 | no | gap: five flows with no recorded reason for having no line |

Counts of that bundle, measured headless: 155 lines in a normal session, 0 in a steady state of 100 passes, 61 in the
report.

## W1: older smoke checks not cleared

- INSTALL-8 (docs/smoke-tests.md:94) and SKIN-24 (:1688): `not run (re-opened by R3-FRIZ)`.
- DIAG-1 (:1212): blank.
- LOOK-10 (:353): no Result line. Its id line says it is retired; a `Result: retired` line would clear it.

## W2: open enhancements

- #11 Let players supply their own artwork via a companion addon folder
- #10 Ship bundled artwork as optional download packs to cut download size

## Commits since 2.2.0-release

- 7449ab6 README check 2026-12-30: one question, Tool window scale is not named
- 0aad1b7 Docs sync 2026-12-30: counts, color fields, vendoring and debug lines match the code
- c9a5ea0 Test and sim re-look 2026-12-30: the unlock view is current, nothing to fix
- 4247170 docs(debug): debug coverage bundle, 2026-12-30, ten findings awaiting rulings
- dd54b76 Settings review 2026-12-30: 13 decisions, awaiting rulings
- 18f5a4c Audit 2026-12-30: standard v2.153.1, minor deviations, six questions
- a80d23b Re-vendor LibKa0s v1.150.0
- 18ef991 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call
- a3a96c4 R2-PM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows
- bccc3bf Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch
- 3e65bbc RV-PM: re-vendor LibKa0s v1.148.0 and add Tool window scale
- 37c1c79 Link the README's License, Standard and Tests badges (LibKa0s#174)
- 9d8400f Re-vendor LibKa0s v1.145.0: no change in game
- 57d4b50 Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game
- 742ca7e README: the artwork image follows the new showcase upload
- 0a27511 Showcase: publish to CurseForge
- 2a40575 Showcase: render the deck
- f15e5af Re-vendor LibKa0s v1.143.0: no visible change
