# PanelMaster: release checklist, 2027-01-02

HEAD 68902503 on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show f578131c^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 68902503 after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:62 names v1.152.0 = the newest remote tag; tests/test_vendor_sync.lua, byte identity with that tag, is green in B4's gate |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: three places present; both quirks files stamped v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (f578131c, the same tree as HEAD): Total: 0 warnings / 0 errors in 102 files; 1396 passed, 0 failed, 1 skipped, 1397 total (4 shards); 1396 passed, 0 failed, 1 skipped, 1397 total (4 shards). The battery docs/automated-tests/20270101-023125 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: PanelMaster.toc `120107, 16001`, the shape for Retail · Forever; Retail 120107 is the Live number the chain passed (`retail=120107`, worked out by a command, not the owner); Forever 16001 (`forever=16001`) = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md present, both v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | carried from the ready record of 2027-01-02: docs/smoke-tests.md:117 INSTALL-10, result at :122: `Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`, both after the tag (2026-12-26) |
| releasing-§2.B8 | No smoke debt since the last release | pass | carried from the ready record of 2027-01-02: 16 checks new since the tag, all cleared (`smoke.blocking` is empty); 14 of them by 886b978, on the owner's word of 2027-01-01 |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/PanelMaster --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: `NS.SCHEMA_VERSION` is 3 at the tag and at HEAD (core/Namespace.lua:17). core/Database.lua changed, so its diff was read: three debug calls and the reset snapshot around them; no migration step added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf") | carried from the ready record of 2027-01-02: 736cac1 changes `stepFade` (modules/CanvasMouseover.lua:67), which the shared mouseover `OnUpdate` runs in normal play; there is no docs/perf-analysis/ bundle. The waiver is in the attempt file (5a0cad5). The reading is below |
| releasing-§2.B12 | Version named everywhere | pass | `PanelMaster.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:7` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 5 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 68902503: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-023125/ANALYSIS.md, *Preview and simulation data*: Refreshed (41fb4db, b54424b). docs/test-sim/2026-12-31-3/03_FIX_LIST.md: "Nothing to fix.", no P1 row |
| releasing-§2.B16 | README passes wow-readme check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 288 lines, Usage 998 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31-2/ (standard v2.154.0): 3 findings, all graded Low |
| releasing-§2.B18 | The log can explain a bug, no unsafe line | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2026-12-31-3/ (`holds --step debug` prints "holds"): no blocking row |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 4 older checks not cleared, a known number; the ids are in facts.json (`smoke.older_open`) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: bugs: medium 0, low 0; enhancements: 2 (#10, #11) |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: newest media/screenshots commit 2026-12-27; later commits change the settings pages: 3e65bbc (Tool window scale), 96108a3, d9186c9, 037a909 (labels, percents, second anchor row), dea827b (Panel visibility), 736cac1 (two fade sliders). How a panel is drawn by default did not change. Showcase: captured at 89a8c47c (2026-12-12), 48 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `pkgmeta.nothing_for_players` is false: core/, defaults/, modules/, settings/, libs/ and README.md changed |
| releasing-§2.W5 | Seed lists checked against the current build | n/a | carried from the ready record of 2027-01-02: no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | carried from the ready record of 2027-01-02: 1 by the letter of the test, PM-044, and nothing in it is left to fix; the reading of all three is below |
| releasing-§2.W7 | Noisy debug output, small gaps | warn | carried from the ready record of 2027-01-02: 2 open gaps, DC-1 and DC-2, both answered "leave" by the owner on 2026-12-31; no noise row |

## B13: the files changed since the ready record

- `PanelMaster.toc`
- `README.md`
- `core/Database.lua`
- `core/Namespace.lua`
- `docs/smoke-tests.md`
