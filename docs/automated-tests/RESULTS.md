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

**1354 cases** — 1353 passed, 0 failed, 1 skipped. The generated inventory
[`20261226-134101/test-cases.md`](20261226-134101/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 1354 cases.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 98 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**0 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-134101/perf.json`](20261226-134101/perf.json).

This run's `tests/perf.lua` printed no scenario table this generator could read, so the
names are in [`20261226-134101/perf.txt`](20261226-134101/perf.txt) rather than here.

**Frame budgets: 39 of 39 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `panelsPageFirstOpen` | open | ok | `ms=0.874/100 bytes=241159/247900 api=17/18 frames=10/11 widgets=7/8` |
| `panelsPageFirstFill` | frame | ok | `ms=0.670/32 bytes=291275/299700 api=11/11 frames=0/0 widgets=23/24` |
| `tabGeneral` | transition | ok | `ms=1.286/32 bytes=342606/349500 api=3/4 frames=0/0 widgets=23/24` |
| `tabGeneralBack` | transition | ok | `ms=0.530/32 bytes=72693/74200 api=3/4 frames=0/0 widgets=0/0` |
| `tabSizeandposition` | transition | ok | `ms=3.388/32 bytes=605389/617500 api=3/4 frames=0/0 widgets=45/46` |
| `tabSizeandpositionBack` | transition | ok | `ms=0.819/32 bytes=68597/70000 api=3/4 frames=0/0 widgets=0/0` |
| `tabBackgroundandborder` | transition | ok | `ms=1.772/32 bytes=294710/300700 api=3/4 frames=0/0 widgets=23/24` |
| `tabBackgroundandborderBack` | transition | ok | `ms=1.364/32 bytes=70909/72400 api=3/4 frames=0/0 widgets=0/0` |
| `tabAccentbar` | transition | ok | `ms=3.439/32 bytes=685798/699600 api=3/4 frames=0/0 widgets=39/40` |
| `tabAccentbarBack` | transition | ok | `ms=1.365/32 bytes=72933/74400 api=3/4 frames=0/0 widgets=0/0` |
| `tabArtwork` | transition | ok | `ms=2.878/32 bytes=570370/581800 api=3/4 frames=0/0 widgets=47/48` |
| `tabArtworkBack` | transition | ok | `ms=1.022/32 bytes=68949/70400 api=3/4 frames=0/0 widgets=0/0` |
| `tabLabel` | transition | ok | `ms=2.672/32 bytes=848542/865600 api=3/4 frames=0/0 widgets=33/34` |
| `tabLabelBack` | transition | ok | `ms=0.914/32 bytes=71165/72600 api=3/4 frames=0/0 widgets=0/0` |
| `pickerChange` | transition | ok | `ms=1.463/32 bytes=284413/290200 api=0/0 frames=0/0 widgets=23/24` |
| `panelsStructural` | repaint | ok | `ms=1.686/32 bytes=316995/323400 api=1/2 frames=0/0 widgets=23/24` |
| `panelsScalar` | frame | ok | `ms=0.152/32 bytes=192/200 api=0/0 frames=0/0 widgets=0/0` |
| `artworkList` | frame | ok | `ms=0.017/32 bytes=0/0 api=0/0 rows=103/106 frames=0/0 widgets=0/0` |
| `generalPageFirstOpen` | open | ok | `ms=1.446/100 bytes=372883/377300 api=8/9 frames=6/7 widgets=24/25` |
| `generalPageRerender` | repaint | ok | `ms=1.216/32 bytes=270171/276500 api=2/3 frames=0/0 widgets=22/23` |
| `renderAll1` | frame | ok | `ms=0.334/32 bytes=12192/12500 api=1/2 frames=0/0 widgets=0/0` |
| `unlockFirst1` | frame | ok | `ms=0.387/32 bytes=58080/59300 api=5/6 frames=1/2 widgets=0/0` |
| `unlockAgain1` | frame | ok | `ms=1.012/32 bytes=20464/20900 api=4/5 frames=0/0 widgets=0/0` |
| `profileSwitch1` | frame | ok | `ms=1.355/32 bytes=301275/307200 api=2/3 frames=0/0 widgets=23/24` |
| `renderAll10` | frame | ok | `ms=1.396/32 bytes=122696/125200 api=10/11 frames=0/0 widgets=0/0` |
| `unlockFirst10` | frame | ok | `ms=1.675/32 bytes=255328/260500 api=40/41 frames=9/10 widgets=0/0` |
| `unlockAgain10` | frame | ok | `ms=2.402/32 bytes=197152/201100 api=31/32 frames=0/0 widgets=0/0` |
| `profileSwitch10` | frame | ok | `ms=2.893/32 bytes=424675/433200 api=11/12 frames=0/0 widgets=23/24` |
| `renderAll40` | frame | ok | `ms=3.524/32 bytes=495440/505400 api=40/41 frames=0/0 widgets=0/0` |
| `unlockFirst40` | frame | ok | `ms=0.133/32 bytes=912/1000 api=1/2 frames=0/0 widgets=0/0` |
| `unlockFirstSteps40` | step | ok | `ms=1.451/10 bytes=982122/1002900 api=205/210 steps=5/6 frames=30/31 widgets=0/0` |
| `unlockAgain40` | frame | ok | `ms=0.111/32 bytes=912/1000 api=1/2 frames=0/0 widgets=0/0` |
| `profileSwitch40` | frame | ok | `ms=4.780/32 bytes=326675/333300 api=1/2 frames=0/0 widgets=23/24` |
| `profileSwitchSteps40` | step | ok | `ms=0.897/10 bytes=521642/533200 api=95/97 steps=5/6 frames=0/0 widgets=0/0` |
| `reportPanels` | frame | ok | `ms=2.124/32 bytes=194921/198700 api=98/102 frames=17/18 lines=41/42 widgets=0/0` |
| `reportDiagnostics` | frame | ok | `ms=14.590/32 bytes=842678/859000 api=53/55 frames=1/2 lines=327/335 queued=326/335 widgets=0/0` |
| `reportDiagnosticsSteps40` | step | ok | `ms=1.157/10 bytes=112222/114500 api=680/694 steps=7/8 frames=0/0 widgets=0/0` |
| `reportPanels120` | frame | ok | `ms=3.409/32 bytes=40969/44200 api=1/2 frames=0/0 queued=121/=121 widgets=0/0` |
| `reportPanelsSteps120` | step | ok | `ms=1.073/10 bytes=71479/73000 api=254/260 steps=3/=3 frames=0/0 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-134101`](20261226-134101/) — **this run's measurement, not its diff.** Max CCN **15** across 3155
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
| 1000–1500 (on notice) | `modules/Canvas.lua` | 1197 | **Newly crossed (2.1.0 release run); Accepted.** 961 at the 2.0.0 release run, 1116 now: feature growth, not tangle, from the animated mouseover fade (PM-8), the live slider preview `Canvas:Preview` (PM-5), the label and attach hooks (PM-2, PM-13; their bodies already live in `modules/PanelLabel.lua` and `modules/PanelAttach.lua`) and the fader routing (FF-2). Seam: the mouseover fade driver (`Canvas.RestingAlpha` to `Canvas.SetMouseoverTracked`, about 150 lines) lifts out whole into its own module. Re-check trigger 1200. |
| 1000–1500 (on notice) | `modules/Registry.lua` | 1052 | **Newly crossed (2.1.0 release run); Accepted.** 991 at the 2.0.0 release run, 1052 now: the label and attach fields' repairs and sanitizing (PM-2, PM-13). Seam: the per-field `REPAIR` table with `R.SanitizeField` and `R.Sanitize` lifts out whole into a sibling. Re-check trigger 1150. |
| 1000–1500 (on notice) | `settings/PanelEditorTabs.lua` | 1005 | **Newly crossed (2.1.0 release run); Accepted.** 916 at the 2.0.0 release run, 1003 now: the wiring for the attach rows (PM-13) and the Label tab (PM-2), whose bodies already live in `settings/PanelEditorAttach.lua` and `settings/PanelEditorLabel.lua`, and the live slider preview (PM-5). Seam: another tab body lifts out to a sibling, as those two did. Re-check trigger 1100. |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1022 | **Newly crossed (2.1.0 release run); Accepted.** 984 at the 2.0.0 release run, 1022 now: the General > Window tab's fade rows (FF-2). Seam: `hostSchemaStub` (about 230 lines) lifts out whole into a sibling, the move PrettyChat made with `settings/SchemaStub.lua`. Re-check trigger 1100. |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1046 | **Newly crossed (2.1.1 release run [`20261226-112144`](20261226-112144/)).** 829 at the 2.1.0 release, 1046 now (+217): the PL-R and IR-R cases for the library seams this addon newly opts into (the idle font preload and picker warm, stepped reports, the [TIMING] lines and the long-frame watch, `/pm diagnostics` a step a frame). Case count, one subject (the LibKa0s adoption); the degraded install already lives in `tests/test_libka0s_degraded.lua`, and the timing and report cases are the seam for a third sibling if it grows. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_panels_page.lua` | 1178 | **Newly crossed (2.1.1 release run [`20261226-112144`](20261226-112144/)).** 976 at the 2.1.0 release, 1178 now (+202): PL-R's tab-body cache and the partial first show and first fill of the Panels page (d843548, 6d95b22, d2da6a9, 152684f). Case count, one subject (the Panels page); the first-show and first-fill cases are the seam for a `tests/test_panels_page_fill.lua` sibling if it grows again. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_slash.lua` | 1263 | **Accepted ×3: owed a fix or a tracked deviation ID (anti-pattern #53).** Unchanged at 1263 since the 2.0.0 release run (933 at the 1.2.0 release, 1167 at the 1.3.0 release run): case growth rather than tangle, from the `/pm profile` verb (`9bceeab`, +150), the session-row sweep on Reset all (`3060ec4`, +54), the delete-all profile name (`5c42c0d`, +19), `/pm panels` and `/pm panel <name>` through `D:Report` (`67608bf`, `17cbe86`) and the per-panel id in `/pm panels` (`2e889c0`). This 2.1.0 release run is the third in a row to carry it as Accepted (1.3.0, 2.0.0, 2.1.0), so it now needs the fix (seam: the profile-verb cases lift out whole into a sibling suite) or a deviation ID; neither exists yet. Re-check trigger 1300, 37 lines away. |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

