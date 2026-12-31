# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20270101-023125`](20270101-023125/) | `436a888` | clean | 2.2.0 → 2.3.0 | 0/0 | 102 | 1396/1/1397 | pass (budgets 42/42) | 26118 | 3318 | 7.4 | 2.1 | 15 | 0 | **green** |
| [`20261226-134101`](20261226-134101/) | `35b852e` | clean | 2.1.1 → 2.2.0 | 0/0 | 98 | 1353/1/1354 | pass (budgets 39/39) | 24757 | 3155 | 7.3 | 2.0 | 15 | 0 | **green** |
| [`20261226-112144`](20261226-112144/) | `1ae634c` | clean | 2.1.0 → 2.1.1 | 0/0 | 98 | 1353/1/1354 | pass (budgets 39/39) | 24757 | 3155 | 7.3 | 2.0 | 15 | 0 | **green** |
| [`20261217-221938`](20261217-221938/) | `d0cb214` | clean | 2.0.0 → 2.1.0 | 0/0 | 96 | 1323/1/1324 | skip | 23782 | 2989 | 7.4 | 2.1 | 15 | 0 | **green** |
| [`20261210-233338`](20261210-233338/) | `6c2035f` | clean | 1.3.0 → 2.0.0 | 0/0 | 89 | 1241/1/1242 | skip | 21681 | 2764 | 7.3 | 2.0 | 15 | 0 | **green** |
| [`20261209-220142`](20261209-220142/) | `ca0708e` | clean | 1.3.0 | 0/0 | 89 | 1241/1/1242 | skip | 21681 | 2764 | 7.3 | 2.0 | 15 | 0 | **green** |
| [`20261209-191631`](20261209-191631/) | `9e9ddd4` | clean | 1.3.0 | 0/0 | 89 | 1241/1/1242 | skip | 21679 | 2763 | 7.3 | 2.0 | 20 | 1 | **green** |
| [`20261104-042117`](20261104-042117/) | `43855eb` | clean | 1.3.0 | 0/0 | 86 | 1194/1/1195 | skip | 20733 | 2635 | 7.3 | 2.0 | 15 | 0 | **green** |
| [`20261101-201645`](20261101-201645/) | `a703eae` | clean | 1.3.0 | 0/0 | 85 | 1175/1/1176 | skip | 20419 | 2583 | 7.3 | 2.0 | 15 | 0 | **green** |
| [`20261101-142650`](20261101-142650/) | `23859cb` | clean | 1.3.0 | 0/0 | 84 | 1166/1/1167 | skip | 20387 | 2562 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20261101-030136`](20261101-030136/) | `d8024b8` | clean | 1.3.0 | 0/0 | 84 | 1162/1/1163 | skip | 20294 | 2543 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20261101-000723`](20261101-000723/) | `d157fe4` | clean | 1.3.0 | 0/0 | 84 | 1161/1/1162 | skip | 20293 | 2537 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20261031-211558`](20261031-211558/) | `5732e01` | clean | 1.3.0 | 0/0 | 84 | 1161/1/1162 | skip | 20287 | 2536 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20261031-202058`](20261031-202058/) | `e63877d` | clean | 1.3.0 | 0/0 | 83 | 1161/1/1162 | skip | 20290 | 2537 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20261009-191730`](20261009-191730/) | `0fcb643` | clean | 1.2.0 → 1.3.0 | 0/0 | 71 | 1063/1/1064 | skip | 17849 | 2222 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260927-032003`](20260927-032003/) | `8cda106` | clean | 1.2.0 | 0/0 | 68 | 964/0/964 | skip | 16138 | 1917 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260927-030403`](20260927-030403/) | `83e958f` | clean | 1.1.1 → 1.2.0 | 0/0 | 66 | 964/0/964 | skip | 16108 | 1915 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260926-193106`](20260926-193106/) | `5119ae1` | clean | 1.1.1 | 0/0 | 66 | 964/0/964 | skip | 16108 | 1915 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260926-160448`](20260926-160448/) | `1763c0c` | clean | 1.1.1 | 0/0 | 64 | 964/0/964 | skip | 16058 | 1914 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260924-104311`](20260924-104311/) | `bf1291d` | **dirty** | 1.1.1 | 0/0 | 61 | 921/0/921 | skip | 15134 | 1775 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260916-184500`](20260916-184500/) | unknown | unknown | 1.1.0 | 0/0 | 59 | 834/0/834 | skip | 13887 | 1624 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260916-094518`](20260916-094518/) | unknown | unknown | 1.1.0 | 0/0 | 57 | 798/0/798 | skip | 13359 | 1554 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260910-234511`](20260910-234511/) | unknown | unknown | 1.0.0 → 1.1.0 | 0/0 | 57 | 783/0/783 | skip | 12825 | 1502 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260908-181416`](20260908-181416/) | unknown | unknown | 1.0.0 | 0/0 | 55 | 778/0/778 | skip | 12627 | 1494 | 7.4 | 2.0 | 15 | 0 | **green** |
| [`20260825-103450`](20260825-103450/) | unknown | unknown | 1.0.0 | 0/0 | 27 | 731/731 | skip | 11223 | 1379 | 7.1 | 1.9 | 15 | 0 | **green** |
| [`20260807-160022`](20260807-160022/) | unknown | unknown | 0.1.0 | 0/0 | 25 | 717/717 | skip | 11061 | 1357 | 7.2 | 2.0 | 15 | 0 | **green** |
| [`20260807-114409`](20260807-114409/) | unknown | unknown | 0.1.0 | 0/0 | 25 | 713/713 | skip | 10997 | 1352 | 7.2 | 2.0 | 15 | 0 | **green** |
| [`20260807-110543`](20260807-110543/) | unknown | unknown | 0.1.0 | 0/0 | 25 | 713/713 | skip | 10997 | 1352 | 7.2 | 2.0 | 15 | 0 | **green** |
| [`20260807-023000`](20260807-023000/) | unknown | unknown | 0.1.0 | 0/0 | 25 | 713/713 | skip | 10997 | 1352 | 7.2 | 2.0 | 15 | 0 | **green** |
| [`20260804-233329`](20260804-233329/) | unknown | unknown | 0.1.0 | 0/0 | 25 | 706/706 | skip | 10941 | 1348 | 7.1 | 2.0 | 15 | 0 | **green** |
| [`20260804-215132`](20260804-215132/) | unknown | unknown | 0.1.0 | 0/0 | 25 | 706/706 | skip | 10936 | 1348 | 7.1 | 2.0 | 0 | 0 | **green** |
| [`20260804-182223`](20260804-182223/) | unknown | unknown | 0.1.0 | 0/0 | 25 | 696/696 | skip | 10651 | 1291 | 7.2 | 2.0 | 51 | 9 | **green** |

## Test suite

**1397 cases** — 1396 passed, 0 failed, 1 skipped. The generated inventory
[`20270101-023125/test-cases.md`](20270101-023125/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1354 → 1397** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 102 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**0 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-023125/perf.json`](20270101-023125/perf.json).

This run's `tests/perf.lua` printed no scenario table this generator could read, so the
names are in [`20270101-023125/perf.txt`](20270101-023125/perf.txt) rather than here.

**Frame budgets: 42 of 42 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `panelsPageFirstOpen` | open | ok | `ms=0.566/100 bytes=241155/247900 api=17/18 frames=10/11 widgets=7/8` |
| `panelsPageFirstFill` | frame | ok | `ms=0.471/32 bytes=344773/355600 api=11/11 frames=0/0 widgets=28/28` |
| `tabGeneral` | transition | ok | `ms=0.886/32 bytes=385208/394200 api=3/4 frames=0/0 widgets=28/28` |
| `tabGeneralBack` | transition | ok | `ms=0.247/32 bytes=72693/74200 api=3/4 frames=0/0 widgets=0/0` |
| `tabSizeandposition` | transition | ok | `ms=1.170/32 bytes=623348/636300 api=3/4 frames=0/0 widgets=46/46` |
| `tabSizeandpositionBack` | transition | ok | `ms=0.394/32 bytes=68597/70000 api=3/4 frames=0/0 widgets=0/0` |
| `tabBackgroundandborder` | transition | ok | `ms=0.756/32 bytes=361451/368800 api=3/4 frames=0/0 widgets=23/24` |
| `tabBackgroundandborderBack` | transition | ok | `ms=0.349/32 bytes=70909/72400 api=3/4 frames=0/0 widgets=0/0` |
| `tabAccentbar` | transition | ok | `ms=1.189/32 bytes=478676/488300 api=3/4 frames=0/0 widgets=39/40` |
| `tabAccentbarBack` | transition | ok | `ms=0.387/32 bytes=72933/74400 api=3/4 frames=0/0 widgets=0/0` |
| `tabArtwork` | transition | ok | `ms=1.343/32 bytes=581976/597100 api=3/4 frames=0/0 widgets=47/48` |
| `tabArtworkBack` | transition | ok | `ms=0.400/32 bytes=68949/70400 api=3/4 frames=0/0 widgets=0/0` |
| `tabLabel` | transition | ok | `ms=1.853/32 bytes=723596/738100 api=3/4 frames=0/0 widgets=33/34` |
| `tabLabelBack` | transition | ok | `ms=0.450/32 bytes=71165/72600 api=3/4 frames=0/0 widgets=0/0` |
| `pickerChange` | transition | ok | `ms=1.184/32 bytes=335212/343300 api=0/0 frames=0/0 widgets=28/28` |
| `panelsStructural` | repaint | ok | `ms=1.240/32 bytes=367794/376500 api=1/2 frames=0/0 widgets=28/28` |
| `panelsScalar` | frame | ok | `ms=0.057/32 bytes=192/200 api=0/0 frames=0/0 widgets=0/0` |
| `artworkList` | frame | ok | `ms=0.014/32 bytes=0/0 api=0/0 rows=103/106 frames=0/0 widgets=0/0` |
| `generalPageFirstOpen` | open | ok | `ms=1.110/100 bytes=371299/377300 api=8/9 frames=6/7 widgets=24/25` |
| `generalPageRerender` | repaint | ok | `ms=1.183/32 bytes=271851/276500 api=2/3 frames=0/0 widgets=22/23` |
| `renderAll1` | frame | ok | `ms=0.244/32 bytes=12192/12500 api=1/2 frames=0/0 widgets=0/0` |
| `unlockFirst1` | frame | ok | `ms=0.325/32 bytes=58080/59300 api=5/6 frames=1/2 widgets=0/0` |
| `unlockAgain1` | frame | ok | `ms=0.280/32 bytes=20464/20900 api=4/5 frames=0/0 widgets=0/0` |
| `profileSwitch1` | frame | ok | `ms=1.237/32 bytes=352105/360400 api=2/3 frames=0/0 widgets=28/28` |
| `renderAll10` | frame | ok | `ms=0.736/32 bytes=122696/125200 api=10/11 frames=0/0 widgets=0/0` |
| `unlockFirst10` | frame | ok | `ms=1.802/32 bytes=255328/260500 api=40/41 frames=9/10 widgets=0/0` |
| `unlockAgain10` | frame | ok | `ms=1.217/32 bytes=197152/201100 api=31/32 frames=0/0 widgets=0/0` |
| `profileSwitch10` | frame | ok | `ms=1.998/32 bytes=475505/486400 api=11/12 frames=0/0 widgets=28/28` |
| `combatEdge40` | frame | ok | `ms=0.020/32 bytes=0/200 api=0/0 frames=0/0 widgets=0/0` |
| `combatEdgeOwn40` | frame | ok | `ms=0.404/32 bytes=40384/40600 api=0/0 frames=0/0 widgets=0/0` |
| `hoverFade10` | frame | ok | `ms=0.045/32 bytes=960/1000 api=10/10 frames=0/0 widgets=0/0` |
| `renderAll40` | frame | ok | `ms=1.983/32 bytes=498960/505400 api=40/41 frames=0/0 widgets=0/0` |
| `unlockFirst40` | frame | ok | `ms=0.061/32 bytes=912/1000 api=1/2 frames=0/0 widgets=0/0` |
| `unlockFirstSteps40` | step | ok | `ms=1.134/10 bytes=985642/1002900 api=205/210 steps=5/6 frames=30/31 widgets=0/0` |
| `unlockAgain40` | frame | ok | `ms=0.085/32 bytes=912/1000 api=1/2 frames=0/0 widgets=0/0` |
| `profileSwitch40` | frame | ok | `ms=3.459/32 bytes=377505/386400 api=1/2 frames=0/0 widgets=28/28` |
| `profileSwitchSteps40` | step | ok | `ms=0.649/10 bytes=525162/533200 api=95/97 steps=5/6 frames=0/0 widgets=0/0` |
| `reportPanels` | frame | ok | `ms=1.535/32 bytes=195280/198700 api=98/102 frames=17/18 lines=41/42 widgets=0/0` |
| `reportDiagnostics` | frame | ok | `ms=10.570/32 bytes=850433/859000 api=53/55 frames=1/2 lines=328/335 queued=327/335 widgets=0/0` |
| `reportDiagnosticsSteps40` | step | ok | `ms=0.916/10 bytes=113000/114500 api=682/694 steps=7/8 frames=0/0 widgets=0/0` |
| `reportPanels120` | frame | ok | `ms=1.842/32 bytes=40967/44200 api=1/2 frames=0/0 queued=121/=121 widgets=0/0` |
| `reportPanelsSteps120` | step | ok | `ms=0.611/10 bytes=71479/73000 api=254/260 steps=3/=3 frames=0/0 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-023125`](20270101-023125/) — **this run's measurement, not its diff.** Max CCN **15** across 3318
functions, **0** of them warned on; 7 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Canvas.lua` | 1138 | **Fixed 2026-12-31 (PM-070); the rest tracked: PM-070.** The mouseover fade driver, the seam this row named, moved whole to `modules/CanvasMouseover.lua`, which took this file from 1197 lines to 1047. It is back at 1138 at the 2.3.0 release run: panel visibility and the fade lengths (dea827b, 736cac1), then the debug lines (57a8c45, 6c11270, 5fc412a). Next seam: the stepped repaint (`prepareRun` to `Canvas:RenderAllSoon`) lifts out into its own module. Re-check trigger 1150. |
| 1000–1500 (on notice) | `modules/Registry.lua` | 1064 | **Tracked: PM-070.** Accepted from the 2.1.0 to the 2.2.0 release run; growth from the label and attach fields' repairs and sanitizing (PM-2, PM-13); 1064 lines at the 2.3.0 release run, from the debug lines (6cfa473, e3a1305). Seam: the per-field `REPAIR` table with `R.SanitizeField` and `R.Sanitize` lifts out whole into a sibling. Re-check trigger 1150. |
| 1000–1500 (on notice) | `settings/PanelEditorTabs.lua` | 1064 | **Tracked: PM-070.** Accepted from the 2.1.0 to the 2.2.0 release run; 1064 lines at the 2.3.0 release run, with the units, defaults and gray states of the Panels rows, the visibility and fade rows, and the plain text boxes (d9186c9, dea827b, 736cac1, 2d99d24). Earlier growth from the wiring of the attach rows (PM-13) and the Label tab (PM-2), whose bodies already live in `settings/PanelEditorAttach.lua` and `settings/PanelEditorLabel.lua`, and the live slider preview (PM-5). Seam: another tab body lifts out to a sibling, as those two did. Re-check trigger 1100. |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1037 | **Tracked: PM-070.** Accepted from the 2.1.0 to the 2.2.0 release run; 1037 lines at the 2.3.0 release run, with Tool window scale and the reworded tooltips (3e65bbc, a3a96c4, 96108a3). Earlier growth from the General > Window tab's fade rows (FF-2). Seam: `hostSchemaStub` (about 230 lines) lifts out whole into a sibling, the move PrettyChat made with `settings/SchemaStub.lua`. Re-check trigger 1100. |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1046 | **Newly crossed (2.1.1 release run [`20261226-112144`](20261226-112144/)).** 829 at the 2.1.0 release, 1046 now (+217): the PL-R and IR-R cases for the library seams this addon newly opts into (the idle font preload and picker warm, stepped reports, the [TIMING] lines and the long-frame watch, `/pm diagnostics` a step a frame). Case count, one subject (the LibKa0s adoption); the degraded install already lives in `tests/test_libka0s_degraded.lua`, and the timing and report cases are the seam for a third sibling if it grows. Re-check at 1300. **Third release run in the band at 2.3.0, unchanged at 1046: owed that split or a tracked deviation ID (anti-pattern #53).** No ID exists yet. |
| 1000–1500 (on notice) | `tests/test_panels_page.lua` | 1173 | **Newly crossed (2.1.1 release run [`20261226-112144`](20261226-112144/)).** 976 at the 2.1.0 release, 1178 now (+202): PL-R's tab-body cache and the partial first show and first fill of the Panels page (d843548, 6d95b22, d2da6a9, 152684f). Case count, one subject (the Panels page); the first-show and first-fill cases are the seam for a `tests/test_panels_page_fill.lua` sibling if it grows again. Re-check at 1300. **Third release run in the band at 2.3.0, at 1173: owed that split or a tracked deviation ID (anti-pattern #53).** No ID exists yet. |
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1116 | **Fixed 2026-12-31 (PM-070); the rest tracked: PM-070.** The `/pm profile` cases, the seam this row named, moved whole to `tests/test_slash_profile.lua`, which took this file from 1263 lines to 1116, where it still is at the 2.3.0 release run. Case count, not tangle. Next seam: the report-verb and panel CLI cases. Re-check trigger 1200. |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

