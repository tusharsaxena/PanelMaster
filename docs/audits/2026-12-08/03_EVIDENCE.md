# 03 — Evidence (2026-12-08)

Every command below was run at `b61dbcc` from the repo root, its real output pasted, its scope stated.
Every `file:line` this bundle cites was re-read before writing and is quoted beside the citation.
Bounded runs went through `~/.claude/dev-copilot/bin/ka0s-bounded`; none exited 124 or 137.

## §1 Kind, roster and standard source

```
$ dev-copilot-profile
profile=wow  kind=addon  repo=…/PanelMaster  name=PanelMaster  reason=toc:## Interface
$ git -C ../WowAddonStandards status --porcelain          # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
```

- `standards/STANDARDS.md:1` — "# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)".
- Sections list links 32 files; `ls standards/standards/*.md | wc -l` → 32.
- `standards/ADDONS.md:31` — "| Ka0s Panel Master | `../../PanelMaster/` | … | Retail · Forever | Enabled · Locked | unlock | none |".

## §2 Lint and the headless suite

```
$ ka0s-bounded lua tests/run.lua                         → 1216 passed, 0 failed, 1 skipped, 1217 total  (exit 0)
$ KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua → 1216 passed, 0 failed, 1 skipped, 1217 total  (exit 0)
$ ka0s-bounded luacheck .                                → Total: 0 warnings / 0 errors in 87 files       (exit 0)
```

The one skip: "diagnostics contract: an addon that opts out lands the report and leaves logging off —
this addon keeps the default … the case above holds it" (kit-declared, not a failure).

`.luacheckrc` scope (read before quoting 0/0): `:12` — `exclude_files = { "libs/", "docs/audits/",
"docs/reviews/", "_dev/", "tests/_kit/" }`; no top-level `ignore` (`grep -nE '^ignore'` empty; the
`212/self` ignores are all per-file stanzas, `:106-209`); harness globals in `files["tests/"]` (`:60`).
The 87 linted files equal the 87 authored `.lua` of the §5 census.

`docs/test-cases.md` is current: `lua tests/run.lua --list` diffed against it (CR-stripped) → empty;
its Totals read `| Skipped | 1 |`, `| **Total** | **1216** |`; README badge
`README.md:7` — "![Tests](https://img.shields.io/badge/Tests-1216%2F1216_passing-green)".

## §3 Vendored LibKa0s drift (tag from `CLAUDE.md:61`)

`CLAUDE.md:61` — "Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT)."
`CLAUDE.md:62` — "LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high."
Provenance only in `CLAUDE.md` (`grep -n 'Bundles \[LibKa0s\]' README.md` → none).

```
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C <scratch>/lk
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s | grep -v '^Only in .*media/icons'
Only in <scratch>/lk/LibKa0s/media/sounds: callout
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s | grep -c '^Only in .*LibKa0s/media/icons'
215
$ diff -r <scratch>/lk/testkit tests/_kit ; echo rc=$?
rc=0
$ ls libs/LibKa0s/media/icons
CREDITS.txt LICENSE-open-iconic.txt chevron-down.tga chevron-up.tga clear.tga close.tga confirm.tga
copy.tga eye.tga info.tga move.tga reset.tga settings.tga volume-high.tga
$ ls -R libs/LibKa0s/media/sounds        # empty
```

Scope: the whole ship folder and the whole kit. Every `Only in` line is on the library side, under
`media/icons/` (icons the declaration omits) or `media/sounds/` (no sounds line = `none`): the subset
gates working, not #45/#48. No `differ` line, no `Only in libs/…` line. `tests/_kit/framework.lua:20` —
"Kit.VERSION = 68". Sibling HEAD `git describe` → `v1.128.0-1-ge61a8c7c` (newer tags v1.125.0–v1.128.0
exist; scheduling only). 29 distinct `"LibKa0s-*-1.0"` majors in the payload — matches `CLAUDE.md:46`
"Twelve of the twenty-nine majors".

## §4 Line endings (`line-endings`)

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'   → 26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'        → 36:*.sh text eol=lf / 37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'                          → 21
$ tr -d '\r' < .gitattributes | head -84 | diff <client-bound canonical body, line-endings.md:164-247> -   → (empty)
$ tr -d '\r' < .gitattributes | sed -n '85,$p' | grep -m1 .                 → # --- line-endings-§5 appendix ---
$ git ls-files -z | xargs -0 sh -c '<the (e) loop from the agent spec>' sh | tr -cd '\0' | wc -c   → 0
```

Scope of (e): the whole tracked set, no exclusions. **0 tracked files disagree with the declared pin.**
The kit gate `test_eol` (declared `tests/run.lua:129`) agrees.

## §5 Census: the `layout-§1` denominator

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | wc -l          → 87
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -rn | head -4
  34067 total
   1259 tests/test_slash.lua
    991 modules/Registry.lua
    972 settings/Schema.lua
```

Scope: every tracked authored `.lua`, `tests/` included, `libs/` and `tests/_kit/` excluded; no
generated-data exemption is declared (`docs/ARCHITECTURE.md:503` — "Nothing in this repo is generated
non-shipping data"). Nothing over 1500; the census heading `### Files over the 1500-line cap`
(`docs/ARCHITECTURE.md:499`) reads "**Nothing is over the cap today.**" (`:511`). Gate declared:
`tests/run.lua:121` — `{ name = "test_layout_cap", dir = "tests/_kit/" },`.
Generators: `git ls-files '*.py' '*.sh' | grep -vE '^(libs/|tests/_kit/)'` → `tools/artwork/artwork_cleaner.py`,
`tools/artwork/make_poster.py`, `tools/artwork/update_catalog.py`, `tools/sunn/build_manifest.py` — all
under `tools/` (ignored, `.pkgmeta:18`).

## §6 Packaging (`packaging`)

The playbook's (a), (b) and (c) blocks, run verbatim with CR stripped from `.pkgmeta` → **no output**.
Root dot-entries: `.git .gitattributes .gitignore .luacheckrc .pkgmeta`; `.pkgmeta:6-9` ignores the four;
`:23-24` — "- CLAUDE.md" / "- DEPENDENCIES.md"; `:18` — "- tools"; `:25` — "- media/screenshots".

## §7 Disabled state (`slash-commands-§7`) — the registration census

Scope: the **TOC-derived load list** (34 authored `.lua`), never `grep -r`.

```
$ loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent|RegisterCallback|EventRegistry|AddTooltipPostCall|hooksecurefunc|HookScript|SecureHook'
core/Database.lua:124:  NS.db.RegisterCallback(NS, "OnProfileChanged", function()
core/Database.lua:130:  NS.db.RegisterCallback(NS, "OnProfileCopied", function(_, _, source)
core/Database.lua:160:  NS.db.RegisterCallback(NS, "OnProfileReset", function()
core/LifecycleSetup.lua:151:      if not NS.SafeRegisterEvent(NS.addon, reg[1], reg[2], NS.State.rejectedEvents) then
core/PanelMaster.lua:71:  NS.SafeRegisterEvent(self, "PLAYER_LOGIN", function()
core/SkinSetup.lua:401:    NS.SafeRegisterEvent(pickerTarget, "PLAYER_REGEN_ENABLED", function()
modules/Canvas.lua:940:  ev:RegisterMessage(NS.Registry.MSG.PANELS, function() Canvas:RenderAll() end)
modules/Canvas.lua:941:  ev:RegisterMessage(NS.Registry.MSG.PANEL, function(_, id) Canvas:Render(id) end)
modules/Canvas.lua:942:  ev:RegisterMessage(NS.Schema.MSG.SETTINGS, function() Canvas:RenderAll() end)
settings/Panel.lua:186:    bar:HookScript("OnMouseDown", function() closeOpenDropdowns(ctx) end)
settings/PanelEditor.lua:767:  ev:RegisterMessage(NS.Registry.MSG.PANELS, function()
settings/PanelEditor.lua:778:  ev:RegisterMessage(NS.Registry.MSG.PANEL, function(_, id)
(+ the helper definition core/CoreSetup.lua:76-77, :122)
$ loadlist | xargs grep -nE 'C_Timer\.(After|NewTimer|NewTicker)|ScheduleTimer|ScheduleRepeatingTimer|SetScript\("OnUpdate"'
core/SkinSetup.lua:438:    if why == "combat" and not noticeWaiting and type(_G.C_Timer) == "table" and _G.C_Timer.After then
core/SkinSetup.lua:440:        _G.C_Timer.After(NOTICE_RETRY, function()
core/SkinSetup.lua:480:  if not (addon and addon.ScheduleTimer) then return end
core/SkinSetup.lua:482:  pickerTimer = addon:ScheduleTimer(function()
modules/Canvas.lua:670:  mouseoverDriver:SetScript("OnUpdate", mouseoverTick)
modules/Canvas.lua:688:      mouseoverDriver:SetScript("OnUpdate", nil)
settings/OptionsSetup.lua:276:    if NS.addon and NS.addon.ScheduleTimer then return NS.addon:ScheduleTimer(fn, delay) end
```

Undone where: `core/LifecycleSetup.lua:115-118` (three `UnregisterEvent`), `:105-106` (`Canvas:RenderAll`,
`Canvas:Disable` — the three bus subscriptions and the `OnUpdate` clear at `modules/Canvas.lua:688`),
`:114` — "if NS.HideSkinPicker then NS.HideSkinPicker() end", which reaches
`core/SkinSetup.lua:377-379` — "function NS.HideSkinPicker() / dropPickerDeferral() / dropPickerTimer()"
(`:353` "pickerTarget:UnregisterAllEvents()", `:360` "NS.addon:CancelTimer(pickerTimer)").
Survivors: AceDB callbacks (slash-commands-§7 *What MUST survive*), `PLAYER_LOGIN` bootstrap, Panels page
subscriptions (open-evolutions), the scroll hook (settings body). The colour-picker throttle is a 50 ms
one-shot armed only by a drag.

**PM-056 evidence:**
- `core/SkinSetup.lua:414-415` — "In combat nothing is claimed; it asks again every NOTICE_RETRY seconds until combat ends." / "local NOTICE_RETRY = 5"
- `core/SkinSetup.lua:440-443` — "_G.C_Timer.After(NOTICE_RETRY, function() / noticeWaiting = false / NS.MaybeShowSkinNotice() / end)"
- `core/SkinSetup.lua:431-434` — "if NS.IsStoodDown and NS.IsStoodDown() then … O.SkinNotice(nil, noticeStore, true)"
- `libs/LibKa0s/OptionsSkinPicker.lua:1341-1342` — "if lib.__noticeClaimed and lib.__noticeClaimed >= v then / store.set(v)"
- `core/SkinSetup.lua:425` — "set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,"
- `AUDIT.md:852-854` — "the per-addon `core/SkinSetup.lua` skin-notice retry (`C_Timer.After(NOTICE_RETRY, …)` in `NS.MaybeShowSkinNotice`) is the known instance".

**Conformance suite walk** (`tests/test_disabled.lua`, listed `tests/run.lua:111`):

| Step | Line | What it asserts |
|---|---|---|
| 1 baseline | `:160-169` | `R_on` non-empty, by name; two panels shown; ticker armed |
| 2 single seam | `:185` | `S:Set(ENABLED, false)` |
| 3 registrations | `:180`, `:187-195` | `-- red under:`; empty by name; survivor set exact |
| 4 timers | `:206-208` | ticker off; `#mocks.__timers() == 0` — **does not arm the notice retry (PM-056a)** |
| 5 frames | `:221` | panels hidden at the source |
| 6 fires | `:312`, `:348-349` | `-- red under:`; `__fireUnconditional(...) == 1` per event |
| 7 slash | `:368`, `:416`, `:467`, `:500` | every `NS.COMMANDS` row through the dispatcher; feature verbs refused on one line |
| 8 launcher | `:538-569` | LeftButton opens, RightButton menu Enabled live / Locked grayed, no write, no show, no chat |
| 9 re-enable | `:573-583` | registration set equals `R_on` |
| 10 latch | `:629`, `:639`, `:645-666` | `-- red under:`; both hold orders |

## §8 README and `CLAUDE.md` greps

```
$ grep -n 'WoW_Addon_Standard' README.md      → 6:![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
$ grep -n 'media/logos\|<img' README.md        → (none)
$ grep -nE '^## (Libraries|Bundled libraries|Libraries and credits|Credits and libraries|Credits and bundled libraries)' README.md → (none)
$ grep -inE 'font|OFL' README.md                → (none)
$ grep -nE '^[[:space:]]*[0-9]+[.)][[:space:]]' README.md → (none)
$ grep -n '<[a-z][a-z ]*>' README.md | grep -v '<br>'    → (none)
$ grep -n 'LibKa0s' README.md
301:marks LibKa0s draws beside skinned controls are from
303:addon draws are shipped. The icons are bundled inside the LibKa0s payload, with their license text
```

- `README.md:1` — "# Panel Master"; TOC `## Title: Ka0s Panel Master` (`PanelMaster.toc:2`), launcher `label = NS.BRAND` (`core/LauncherSetup.lua:199`): the H1 may drop the brand.
- `README.md:3` — "![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5_and_Forever_1.60.1-purple)"; `PanelMaster.toc:1` — "## Interface: 120105, 16001".
- `README.md:9` — "Supports Retail and WoW Forever. Panel Master draws plain backdrop panels…".
- Usage names the skin verb: Usage paragraph lines `README.md:68-72` ("…a skin picker asks how the addon's own windows should look…" with `/pm skin`).
- `## Reporting a bug` `README.md:269-275` verbatim for `/pm`.
- `CLAUDE.md:37` green gate precedes `:61` provenance; `:62` icons line is the next non-blank line.

## §9 Register and issue store

`gh issue list --state all --limit 200 --json number,title,state,labels` → 55 issues, all carrying a
`state:` and a `severity:` label; `… --jq '.[].title' | grep -cE '^\['` → 0; `ls docs/pending` → absent.
Will-not-do: #4, #16, #17, #18, #24, #25, #27, #28, #29, #30, #31, #43, #45, #46, #51, #53, #55.
#51's closing comment: "Closing as superseded by #49 … with instance-relative rows (#49 option 1) the
drag becomes a schema-row write"; #54 (done) shipped those rows (retired-row entry
`docs/ARCHITECTURE.md:481-486`).

Rows: `docs/ARCHITECTURE.md:474` (`performance-§1`), `:475` (`events-frames-taint-§8`), `:476`
(`frame-layering-§1`), `:477` (`localization-§1`).
- `performance-§1` trigger: `SetScript("OnUpdate"` → one site (§7); `ScheduleRepeatingTimer` → none;
  `performance.md:334` heading "### 12. When the wiring does not apply — the no-combat-path exemption",
  no bounded-cost clause (`awk '/^### 12\./,0' performance.md | grep -i bounded` → none).
- `events-frames-taint-§8`: `events-frames-taint.md:85-89` — "**A localized line is formatted once, at
  the call site, through `L[...]` (v2.127.0).** … the SHOULD NOT above covers only non-localized text"
  (PM-062).
- `frame-layering-§1`: `frame-layering.md:45` — "**Player-layered backdrops.** An addon whose purpose is
  letting the player compose strata and level … **MAY** offer every strata, as a row in its `## Documented deviations`".
- `localization-§1`: `git ls-files locales/` → `locales/PostLoad.lua`, `locales/enUS.lua`.

## §10 Re-vendor bundles (`audit-review-history`)

The playbook block run verbatim: `horizon=2026-08-25`; 113 commits touched `libs/LibKa0s` or
`tests/_kit` since `2026-08-25 00:00`; **78** distinct tags vendored, **78** recorded, unrecorded list
**empty**. 43 bundle folders under `docs/revendor/`.

## §11 Doc checks (`documentation-§3/§5/§6/§9`)

- Hub length: `wc -l docs/ARCHITECTURE.md` → 525. Sections (`grep -n '^## '`): Overview 9, Module Map 25,
  Settings Schema 52, Message Bus 104, Slash Commands 139, launcher 184, Event Subscriptions 225,
  disabled 246, Skins 297, Frame layering 377, Taint Notes 398, Known Limitations 405, Documentation map
  412, Documented deviations 462 (census `### Files over the 1500-line cap` 499). Skins = 80 lines.
- Conditional table `docs/ARCHITECTURE.md:431-440`: rows for slash-dispatch, profiles, debug,
  message-bus (N/A), midnight-quirks, forever-quirks, compat-layer, perf-analysis/README (N/A) — **no
  `known-limitations.md`, `taint.md` or `forever-probes.md` row** (PM-058).
- `docs/ARCHITECTURE.md:437` — "| `midnight-quirks.md` | Present | Required in every addon from v2.102.0: the vendored client-quirks catalog…" (PM-044).
- Quirks blocks: `docs/midnight-quirks.md:9-327` vs `client-quirks.md` → `diff` empty; `docs/forever-quirks.md`
  block (between `:12` BEGIN and the END marker) vs `forever-quirks.md` → empty. Stamps `v2.127.0`.
- Orphans: every live `.md` (23, `git ls-files 'docs/*.md'` minus the five frozen stores the map names at
  `:414-416`) appears in exactly one table; no dangling row.
- `docs/performance.md:147-151` — "### `C_Timer` — 0 hits / None. The one scheduling seam is the options
  descriptor's `scheduleTimer`…" vs §7's two `C_Timer` lines and `core/SkinSetup.lua:482` (PM-044).
- `docs/schema.md:20-27` stored tree: `global.schemaVersion`, `global.minimap`, `profile.*` — no
  `global.skinNotice`; `xargs grep -ln skinNotice < livedocs` → none (PM-057).
- 2026-10-07 PM-044 rows re-read: `docs/ARCHITECTURE.md:511-515` census now a command, not figures;
  `grep 'revision 36' docs/testing.md` → none; `core/LifecycleSetup.lua:54` — "its LEFT click opens the
  settings panel in either state"; `core/LauncherSetup.lua:227` — "Register runs at OnInitialize";
  `settings/Slash.lua:388` — "The README carries no command table"; `settings/Slash.lua:783` —
  "its left click opens the settings panel in either state". All fixed.
- Headers (documentation-§9): `for f in <source files>; do sed -n '2,3p' $f | grep -qF -- "-- $f" && echo $f; done`
  → `core/BusSetup.lua`, `core/EnvSetup.lua`, `core/SkinSetup.lua` (3 of 34).
  `git log --since=2026-09-23 --diff-filter=A --name-only -- core modules settings defaults locales` →
  `core/SkinSetup.lua` (10-29), `settings/PanelSchema.lua` (10-01), `modules/ArtworkGeometry.lua` (09-27),
  `settings/PanelEditorTabs.lua` (09-26), `modules/Diagnostics.lua` (09-26), `core/BusSetup.lua` (09-24).
  `modules/Diagnostics.lua:1-4` — "local _, NS = ... / NS.Diagnostics = NS.Diagnostics or {} / …" (no header).

## §12 Citation and count sweeps

Scope A (live tracked set): `git ls-files` minus `libs/ tests/_kit/ docs/audits/ docs/reviews/
docs/automated-tests/2* docs/revendor/ docs/superpowers/` and binaries → 125 files.
- Retired global notation `(^|[^a-z-])§[0-9]+\.[0-9]+` → **0**. Bare `§N` elisions → 108 (not filed).
- `filename-§N` citations: 862 occurrences, 110 distinct, each checked against the section's highest
  `### N.` heading → **0 out of range, 0 unknown file**.

Scope B (the 23 live `docs/*.md`): present-tense in-repo `path:line` (`[A-Za-z_]+\.(lua|toc|md):[0-9]+`)
→ **0**; also 0 in `README.md`, `CLAUDE.md`, `DEPENDENCIES.md`.

Scope C (22 live docs + root trio, minus the two vendored quirks files, `test-cases.md`, `RESULTS.md`):
`grep -niE '\b(<number or number-word>)\s+(verbs|files|modules|messages|shims|cases|rows|pages|tabs|suites|commands|majors|fields|events|registrations|tests)\b' | grep -viE 'as (measured|of)|20[0-9]{2}-…'`
→ **42** candidate lines (PM-059). Examples spot-checked accurate: `NS.COMMANDS` has 22 rows
(`settings/Slash.lua:401-501`); `cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` → 9;
`grep -c 'group = "' settings/Schema.lua` → 16 (+7 composed = 23).

## §13 Remaining greps (code only, `core modules settings`, `libs/` and `tests/_kit/` excluded)

| Check | Command (abridged) | Result |
|---|---|---|
| bus literal at call site | `grep -rnE '(Send\|Register)Message\("Ka0s_'` | none |
| bus casing | `grep -rnoE '"Ka0s_[A-Za-z]+_[A-Za-z0-9_]+"'` | `…_PanelsChanged`, `…_PanelChanged` (`modules/Registry.lua:25-26`), `…_SettingsChanged` (`settings/Schema.lua:34`) |
| client branching | `grep -rnE 'WOW_PROJECT_\|GetBuildInfo'` | none |
| chat as player | `grep -rn 'SendChatMessage\|macrotext'` | none |
| Blizzard handler calls | `grep -rnE '\b[A-Z][A-Za-z]+_(On[A-Z]…\|Hide\|Show\|Update)\('` | only `StaticPopup_Show` (own popups) |
| strata / level | `SetFrameStrata("`, `SetFrameLevel\([0-9]`, `SetFrameLevel(x:GetFrameLevel())` | none |
| close button | `grep -rn 'MakeCloseButton('` | the one wrapper, `core/CoreSetup.lua:143` — "return lib.MakeCloseButton(parent, onClick, addonName)" |
| settings window | `SettingsPanel\|HideUIPanel\|ToggleGameMenu\|OpenToCategory` | `settings/Panel.lua:527` combat-gated open guard only |
| tooltip anchors | `SetOwner(\|ANCHOR_\|GetCursorPosition\|OnTooltipShow` | none |
| media pickers | `LSM30_`, `(:\|LSM\.)(List\|HashTable)(`; `ls libs/AceGUI-3.0-SharedMediaWidgets` | `core/Compat.lua:192` key list for validation only; folder absent |
| keybind | `Create("Keybinding")\|SetBinding(\|SaveBindings`; `ls Bindings.xml` | none; absent |
| reorder arrows | `ScrollUp-Up\|ScrollDown-Up` | none |
| sample names | `"(Sample\|Mock)[a-z]+` | none |
| skin bypass | `stockDefault\|EllesmereUIDB` | none |
| skin adoption | `RegisterOwner(` | `core/SkinSetup.lua:583` |
| preview spec | `onPreview\|preview *=` | `core/SkinSetup.lua:344` — "preview = {" (mode `unlock`, `:345`) |
| removed `__` members | `__releaseChrome\|__PatchLSM30Border` | only a comment in `tests/test_panels_page.lua:557` |
| diagnostics | `grep -n '"diagnostics"' settings/*.lua core/*.lua`; `'"(diag\|dump\|dx)"'` | one row `settings/Slash.lua:499`, live-list fallback `:553`, debug word `core/DebugLogSetup.lua:105`; no alias |
| painted glyphs | `grep -rnP '[^\x00-\x7F]'`, `'\\[12][0-9]{2}'` | `\226\128\148` (—) and `\226\128\166` (…) only, both in localization-§7's safe set |
| icon TGA | `od -An -tu1 -N18 media/logos/panelmaster.logo.128.tga` | `0 0 2 … 128 0 128 0 32 8` → type 2, 128×128, 32-bit |

## §14 Complexity (verbatim runner) and reconciliation

```
$ ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
PanelMaster 1.3.0 — automated tests — 20261208-012130
  complexity  pass  — 0 warnings (fun rate 0.00), 21108 NLOC / 2688 funcs, avg NLOC 7.3, avg CCN 2.0 (max 15), avg tokens 58.6 (recorded, non-gating)
  verdict: green
  record:  newest bundle 20261104-042117 measured 43855eb, 66 commit(s) behind HEAD — its figures describe a tree this one is no longer
exit=0
```

`docs/automated-tests/20261104-042117/manifest.json` → `"blindFiles": 0`, `"crashedFiles": 0`;
`"release": null` there; newest release bundle `20261009-191730` (`"release": "1.3.0"`).
`docs/automated-tests/RESULTS.md` band row: `tests/test_slash.lua | 1167 | **Newly crossed; Accepted.** … Re-check trigger 1300. First release run carrying it.`
`tests/run.lua:137` declares `test_lizard_sighted`.

**Reconciliation.** Figures that appear in more than one artifact were compared after all five were
written: 10 roots / 11 total; Medium 1, Low 7 (8 with dependents), Info 2; MUST 5 / 6; 87 authored
files; 1216/1/1217 tests; 525 hub lines; 42 candidate count lines; 4 headerless new files; 66 commits;
78/78 tags; 862 citations. `02_DEVIATIONS.md` and `05_EXECUTION_PLAN.md` agree on every one.
