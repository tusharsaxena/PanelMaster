# PanelMaster: release checklist, 2027-01-01

Standard v2.154.0, fetched from its default branch (e0d5927). Moment: check. HEAD 56b4ce6 on feat/2026-12-30-pre-release.
Last release 2.2.0-release (2026-12-26), 64 commits since.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty (record left out); after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0 |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:62 names v1.152.0 = the newest remote tag; byte identity is part of the green commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present; both quirks files stamped v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | Commit gate at HEAD, green: `lua tests/run.lua` 1396 passed, 0 failed, 1 skipped of 1397; the same under `KA0S_KIT_CLIENT=forever`; the same two in parallel, with `--jobs 4` where CLAUDE.md writes `--jobs auto`, to keep the machine free; `luacheck .` 0/0 in 102 files. Battery docs/automated-tests/20270101-023125/manifest.json, release 2.3.0: lint, tests, perf and complexity pass, tests.failed 0, complexity warnings 0, blindFiles 0, crashedFiles 0; its ANALYSIS.md records the Forever pass at 0 failed; `holds --step tests --version 2.3.0` prints "holds" |
| releasing-§2.B5 | Interface numbers current | pass | PanelMaster.toc `120107, 16001`, the shape for Retail · Forever; Retail 120107 is the Live number the chain passed (`retail=120107`, worked out by a command, not the owner); Forever 16001 (`forever=16001`) = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:117 INSTALL-10, result at :122: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`. Both cleared, both one day older than the tag (2026-12-26) |
| releasing-§2.B8 | No smoke debt since the last release | block | 16 checks new since the tag: FADE-12 and FADE-13 are cleared, 14 are blank (list below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/PanelMaster --state open --label bug` with severity:critical, then severity:high: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `NS.SCHEMA_VERSION` is 3 at the tag and at HEAD (core/Namespace.lua:17). core/Database.lua changed, so its diff was read: three debug calls and the reset snapshot around them; no migration step added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block | 736cac1 changes `stepFade` (modules/CanvasMouseover.lua:67), which the shared mouseover `OnUpdate` runs in normal play; there is no docs/perf-analysis/ bundle, and the addon holds a performance-§1 deviation, not the performance-§12 exemption. Not waived. The reading is below |
| releasing-§2.B12 | Version named everywhere | owed | after the bump |
| releasing-§2.B13 | No doc drift outside the README | pass | the sync-docs analysis, report-only, finds nothing to change; what was read is below |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json present at HEAD; the page is read after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-023125/ANALYSIS.md, *Preview and simulation data*: Refreshed (41fb4db, b54424b). docs/test-sim/2026-12-31-3/03_FIX_LIST.md: "Nothing to fix.", no P1 row |
| releasing-§2.B16 | README passes wow-readme check | pass | no finding; README.md is 288 lines and the Usage counter prints the rows below |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-2/ (standard v2.154.0): 3 findings, all graded Low |
| releasing-§2.B18 | The log can explain a bug, no unsafe line | pass | docs/debug-coverage/2026-12-31-3/ (`holds --step debug` prints "holds"): no blocking row |
| releasing-§2.W1 | Older smoke debt | warn | 4 older checks not cleared, below |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs: medium 0, low 0; enhancements: 2 (#10, #11) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots commit 2026-12-27; later commits change the settings pages: 3e65bbc (Tool window scale), 96108a3, d9186c9, 037a909 (labels, percents, second anchor row), dea827b (Panel visibility), 736cac1 (two fade sliders). How a panel is drawn by default did not change. Showcase: captured at 89a8c47c (2026-12-12), 48 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: core/, defaults/, modules/, settings/, libs/ and README.md changed |
| releasing-§2.W5 | Seed lists checked against the current build | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 1 by the letter of the test, PM-044, and nothing in it is left to fix; the reading of all three is below |
| releasing-§2.W7 | Noisy debug output, small gaps | warn | 2 open gaps, DC-1 and DC-2, both answered "leave" by the owner on 2026-12-31; no noise row |

## B7 and B8: smoke rows that block

| Id | Where | State | Why it counts |
|---|---|---|---|
| INSTALL-10 | docs/smoke-tests.md:117 | cleared on 2026-12-25 for both clients | B7: the load check has to be dated on or after 2026-12-26 for each client |
| FRAME-40 | docs/smoke-tests.md:326 | blank | new since tag |
| LOOK-34 | docs/smoke-tests.md:446 | blank | new since tag |
| FADE-14 | docs/smoke-tests.md:522 | blank | new since tag |
| PANEL-52 | docs/smoke-tests.md:1090 | blank | new since tag |
| PANEL-53 | docs/smoke-tests.md:1099 | blank | new since tag |
| PANEL-54 | docs/smoke-tests.md:1105 | blank | new since tag |
| PANEL-55 | docs/smoke-tests.md:1116 | blank | new since tag |
| PANEL-56 | docs/smoke-tests.md:1124 | blank | new since tag |
| COMBAT-10 | docs/smoke-tests.md:1268 | blank | new since tag |
| COMBAT-11 | docs/smoke-tests.md:1274 | blank | new since tag |
| DIAG-37 | docs/smoke-tests.md:1444 | blank | new since tag |
| DIAG-38 | docs/smoke-tests.md:1453 | blank | new since tag |
| SKIN-50 | docs/smoke-tests.md:1975 | blank | new since tag |
| SKIN-51 | docs/smoke-tests.md:1979 | blank | new since tag |

## B11: the changes since 2.2.0-release, read for hot paths

- **modules/CanvasMouseover.lua, changed.** f699e92 moved the mouseover fade here from modules/Canvas.lua without changing
  it. 736cac1 then changed `stepFade` (:67): the fade length is read from the panel's own settings instead of a constant,
  and a length of 0 settles in one step. `updateMouseover` (:85) calls it for each panel with Fade unless hovered on, from
  the shared `OnUpdate` (`mouseoverTick`, :118). The work per visit is the same two API calls. What can grow is how long the
  every-frame phase lasts: up to 1 second after the cursor crosses a panel, where it was 0.3.
- Not a hot path by releasing-§2.B11: the combat transitions (core/PanelMaster.lua, `OnRegenEnabled`;
  modules/Canvas.lua, `RenderForCombat`) run once when a fight starts or ends, not through it. The perf suite holds them
  (`combatEdge40`, `combatEdgeOwn40`), and COMBAT-10, COMBAT-11 and PANEL-55 cover them in game.
- Not a hot path: the new debug lines (`PanelAttach.Trace`, `renderCounts`) build nothing while logging is off
  (modules/PanelAttach.lua, `if not (NS.State and NS.State.debug) then return end`).
- libs/LibKa0s: no changed line sets an `OnUpdate`, registers an event or fills a tooltip on a surface this addon
  draws. OptionsSkinPicker.lua holds an `OnUpdate`, but the change is to where the window is placed. TooltipBlockRoles.lua
  changes a tooltip block of a major this addon never calls; the same is true of Charts, Verdict, Export, SimPanel, Callout
  and WaypointArrow. WidgetsSaveBox.lua is new, and nothing here calls it.
- The offline suite cannot stand in for the capture. `hoverFade10` passes there.
- **A capture by performance-§7 cannot be taken as the addon stands.** docs/ARCHITECTURE.md ratifies having no `/pm perf`
  (performance-§1). So the owner's waiver is the practical way to clear this row; B11 was waived for 2.2.0 too.

## B13: what was read

- The docs step last ran at 251e7a1 and found nothing else. Files changed since, outside dated bundles:
  docs/data-flow.md, docs/rendering.md, docs/settings-panel.md, docs/smoke-tests.md, docs/automated-tests/RESULTS.md,
  settings/Schema.lua, tests/perf.lua, tests/test_settings_layout.lua and README.md. Each diff was read against the code.
- Counts: docs/test-cases.md equals a fresh `lua tests/run.lua --list`; 102 linted files (docs/testing.md:23) match.
- Every file in docs/ has a row in the documentation map, every relative link in the live docs resolves, and no comment
  names a line past the end of its file. No function was added since 251e7a1, so there is no new dead export.
- Read and not drift: docs/automated-tests/RESULTS.md links a `perf.json` the runner never wrote. The file is generated and
  the words are the kit's, so the fix belongs in LibKa0s.
- Read and not drift: the comment at defaults/Profile.lua:51 still says "gold outline". It names no path,
  line or symbol, so the citation check does not cover it, and no player reads it. Worth one word when the file is next open.

## B16: the Usage counter

(lead) 0; Getting started 269; The Panels page 240; Target frames 120; The General page and profiles 193; Skins 151;
configuration line 25 (README.md:132); total 998. No table lines, no numbered list, no angle-bracket placeholder; the Tests
badge (1396/1396) equals docs/test-cases.md; every slash verb named is a row of `NS.COMMANDS`.

## W1: older smoke checks not cleared

- INSTALL-8 (docs/smoke-tests.md:102): `not run (re-opened by R3-FRIZ: schema v3)`.
- SKIN-24 (docs/smoke-tests.md:1778): `not run (re-opened by R3-FRIZ)`.
- DIAG-1 (docs/smoke-tests.md:1284): `not run (re-opened by R4-SEP)`.
- LOOK-10 (docs/smoke-tests.md:366): no Result line; its id line says it is retired, and a `Result: retired` line would clear it.

## W2: open enhancements

- #11 Let players supply their own artwork via a companion addon folder
- #10 Ship bundled artwork as optional download packs to cut download size

## W6: the audit's three findings, read at HEAD

- PM-074: closed by 067e908. tests/perf.lua holds `tabAccentbar` at 488300 bytes (478676 measured) and `tabLabel` at 738100
  (723596 measured), about 2% each.
- PM-075: closed by 5fdf5fa. settings/Schema.lua:99 names no color.
- PM-044: fixed by 251e7a1 (docs/midnight-quirks.md:344 and :347, docs/testing.md:23 and :511). That commit's subject does
  not open with the id, so the test of releasing-§2.B17 cannot call it closed. Nothing is left to do.

## W7: small gaps left open

- DC-1 (modules/PanelLabel.lua:127): a label font the client refuses leaves no line. Left by the owner, 2026-12-31.
- DC-2 (modules/Registry.lua:731, :738, :843, :845, :879): five refusals do not name the panel. Left by the owner, 2026-12-31.

Counts of that bundle, measured headless: 157 lines in a normal session, 0 in a steady state of 100 passes, 62 in the report.

## Commits since 2.2.0-release

- 56b4ce6 Record automated tests 20270101-023125 for 2.3.0
- 436a888 TEST-SIM: re-look at the unlock view after PM-075, with nothing to fix
- 0585c8f DEBUG: check the debug output after PM-075, with nothing new to fix
- b97b0a6 SETTINGS: review the settings after PM-075, with nothing to rule on
- 067e908 PM-074: bring the Accent bar and Label tab byte ceilings down to what they use now
- 5fdf5fa PM-075: stop calling the unlock outline gold, which only Ka0s Default draws
- 1bb8797 Pre-release: the owner's answers to the last list, 2026-12-31
- 251e7a1 Docs sync 2026-12-31: Interface 120107 in the quirks page, 102 linted files and 64 suites
- b54424b TS-1: check that a panel made or renamed while unlocked is outlined under its new name
- 08f4f3d DEBUG: check the debug output at LibKa0s v1.152.0, two small findings awaiting rulings
- 86f5627 SETTINGS: review the settings against standard v2.154.0, with nothing to rule on
- d4849c0 Audit 2026-12-31, second run: standard v2.154.0, minor deviations, three small findings
- 139226e Quirks catalogs restamped to the standard's v2.154.0
- 2d99d24 SB-SET: LibKa0s v1.152.0, and the Panels page's text boxes are plain again
- 884b9a1 README: name Tool window scale, and say unlocking overrides either visibility setting
- fe92ade Docs sync 2026-12-31: bring the docs up to the code and fix four stale comment citations
- 41fb4db TS-1 + TS-2: check the unlock view with a panel's own visibility and its own fade-out
- 0c464b5 DEBUG: check the debug output again after the fixes, with nothing to fix
- c2e7125 DC-10: list the five flows left untraced on purpose, with smoke row DIAG-38
- f7b491b DC-9: an unlock or lock of every panel is one log line
- 972eee2 DC-8: say when the skin picker is held, queued, shown or closed
- e3a1305 DC-7: log the refusals that only reached chat
- 5fc412a DC-6: name artwork that is not installed any more
- 6c11270 DC-4 + DC-5: say what became of an attached panel's target frame
- 57a8c45 DC-3: say in the repaint line why panels are hidden
- 6cfa473 DC-1 + DC-2: build nothing for a debug line while logging is off
- 83b49a5 SETTINGS: review the settings again after the changes, with nothing to rule on
- d9f2163 SETTINGS D-4, D-13: record what is fixed by design, and close the bundle of 2026-12-30
- 037a909 SETTINGS D-8, D-11: the two text boxes left over state their default too
- 736cac1 SETTINGS D-3: the hover fade's two durations are the player's to set, per panel
- dea827b SETTINGS D-2: a panel can be shown only in combat, or only out of it
- d9186c9 SETTINGS D-1, D-7 to D-12: the Panels page says its units, defaults and needs, and grays what does nothing
- 96108a3 SETTINGS D-5, D-6: Moving panels and New panels state their unit and default
- 4dc5d6b SETTINGS: record the thirteen rulings and the final layout
- e2f87bb PM-059: cite the unlock's empty line by function name
- 5964087 PM-071: name the pre-release record store and call the settings-rework store history
- 2f46ff6 PM-044: list the fourth timer, and name the event list instead of a count
- f699e92 PM-070: peel the mouseover fade and the /pm profile suite, track the other large files
- fda3c1a PM-069: start the world-entry and combat-exit work a frame later
- e1be9cd PM-072: the disabled-state test fires every registered event
- 813d34e Audit 2026-12-31: standard v2.153.1, minor deviations, one new (PM-073, perf ceiling)
- dfaf584 SB-PM-02: the Panels page's text boxes store on Enter or Save and show whether they did
- 38a6c55 SB-PM-01: re-vendor LibKa0s v1.151.0
- 2007c9b Pre-release: LibKa0s findings filed upstream
- 5372fb5 Pre-release: the owner's answers of 2026-12-31
- 0d93c9b Record release checklist 2026-12-31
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
