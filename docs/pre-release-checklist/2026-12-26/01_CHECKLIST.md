# PanelMaster: pre-release checklist, 2026-12-26

Standard v2.142.0 (sibling checkout ../WowAddonStandards, clean, HEAD 10ff37b = `git ls-remote origin master`; the
raw.githubusercontent.com STANDARDS.md fetched today is byte-identical). Run with dev-copilot 2.37.0,
`interface=120107`, `commit`: releasing-§4 step 7, after the 2.2.0 bump, its push and the CurseForge apply. HEAD
a76a499 on master; last release 2.1.0-release (2026-12-17), 54 commits since.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | branch master = default; porcelain empty (record left out); 0 ahead, 0 behind origin/master after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:62 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the B4 commit gate |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); docs/midnight-quirks.md and docs/forever-quirks.md stamps v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | check: `ka0s-bounded lua tests/run.lua` 1353 passed, 0 failed, 1 skipped (1354); `KA0S_KIT_CLIENT=forever` 1353 passed, 0 failed, 1 skipped (1354); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 98 files. bump: docs/automated-tests/20261226-134101/manifest.json (release 2.2.0, git 35b852e clean, committed in a76a499) verdict green, lint/tests/perf/complexity all `pass`, complexity warnings 0, maxCcn 15, blindFiles 0 |
| releasing-§2.B5 | Interface numbers current | pass | PanelMaster.toc `120107, 16001` (Clients Retail · Forever); Retail 120107 confirmed by the owner (`interface=120107`, Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md); Forever 16001 = clients-§1; badges Midnight-12.1.7, Forever-1.60.1 match (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | both expected files present, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:109-114 INSTALL-10 `Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since last release | pass | 17 checks new since 2.1.0-release, all cleared; `smoke.blocking` empty (INSTALL-2 and FOREVER-2 count because the bumps rewrote the example version on their opening lines; their Results stand, cleared) |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/PanelMaster --state open --label bug --label severity:critical` → none; severity:high → none |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` null; SCHEMA 3 at tag and HEAD (core/Namespace.lua:17); `git diff 2.1.0-release..HEAD -- core/Database.lua` is comment-only (the "schema v2" → "schema v3" line and the `[Init]` example's version) |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a (owner-waived) | owner waived B11 for this release (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md, *B11 waived for this release* names PanelMaster); hot paths changed since the tag listed below; no docs/perf-analysis/ capture exists |
| releasing-§2.B12 | Version named everywhere | pass | PanelMaster.toc:5 `## Version: 2.2.0`; README.md:269 top Version History row `2.2.0 \| 2026-12-26`; core/Namespace.lua `NS.version = "2.2.0"`; docs/smoke-tests.md examples name 2.2.0; no README badge carries the version; `git grep 2.1.1` outside frozen bundles finds nothing |
| releasing-§2.B13 | No doc drift outside README | pass | report-only sync-docs pass found nothing (below) |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (PanelMaster.toc X-Curse-Project-ID 1642836); docs/curseforge.json present at HEAD; the lead's apply after the push, Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/CF_SYNC.md (*Second pass*): save PUT answered 200 with the 2.2.0 row, public page shows 2.2.0 dated 2026-12-26, name/slug/summary equal the repo, no other managed source changed since the 2026-12-24/25 sync (no browser opened by this run) |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20261226-134101/ANALYSIS.md:70-76 `## Preview and simulation data`, Answer: Refreshed (TS3-1, cca4947), carried from the 2.1.1 run with nothing changed since |
| releasing-§2.B16 | README passes wow-readme check | pass | no finding; README.md 287 lines; Usage 5 sub-sections, total 960 (outline below) |
| releasing-§2.W1 | Older smoke debt | warn | 4 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium 0, low 0; 2 open enhancements (#11, #10) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots commit 2026-12-12; LibKa0s re-vendors since the tag change skinned window chrome |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false (TOC, core/, modules/, settings/, libs/ changed) |

No id in the fetched releasing-§2 is missing from or new to the command's list; no description in the
command is stale against v2.142.0.

## B11: hot-path files and handlers (base 2.1.0-release), owner-waived

- modules/Canvas.lua: `RenderAllSoon` replaces `RenderAll` on the PANELS and SETTINGS messages and in
  modules/Unlock.lua; above 15 panels the repaint runs as `renderStep` on a per-frame stepper that also runs in
  combat (`combat = "run"`). New per-frame work in normal play.
- Not hot or debug-only: core/DebugLogSetup.lua `WatchLongFrames(true)` (gated on logging); Artwork.List cache;
  PanelEditor tab-body cache (settings page); `/pm diagnostics` stepped (#154).
- a76a499 (the 2.2.0 re-version) changes no Lua beyond `NS.version` and a comment example.
- The owner waived the capture for this release, so the row reads n/a with the ruling cited.

## B13: report-only pass

- The morning pass: documentation map both ways (clean), docs/ slash verbs against `NS.COMMANDS`
  (docs/slash-dispatch.md covers all), count claims against docs/test-cases.md (Total 1353,
  docs/test-cases.md:1618; README badge 1353/1353), comment citations (unresolved ones are cross-repo or
  historical).
- Commits since read: 35b852e (2.1.1 bump) and a76a499 (2.2.0: TOC, `NS.version`, core/Database.lua comment
  example, README row retitled, docs/smoke-tests.md example versions, release bundle and RESULTS.md row). No current
  doc quotes an older version; the counts still agree (1353).

## B16: README check (documentation-§1, v2.142.0)

| Rule | Result |
|---|---|
| Section order, no logo | pass |
| H1 (item 1) | pass, README.md:1 `# Panel Master (Retail and Forever)` |
| Badge row and keep-in-sync (item 2, #59) | pass, Midnight-12.1.7 / Forever-1.60.1 = TOC; Tests 1353/1353 = test-cases.md Total |
| Description and clients sentence (item 3) | pass |
| Screenshots (item 4) | pass |
| Usage (item 5, #148) | pass |
| How it works (item 6) | pass, `## How panels work` is a player narrative; the per-setting table lives in docs/settings-panel.md |
| FAQ, Troubleshooting (items 7, 8) | pass |
| Reporting a bug (item 9) | pass |
| Issues (item 10) | pass |
| Version History (item 11) | pass, top row 2.2.0 (2026-12-26) = TOC, bulleted highlights |
| Credits (item 12, #58) | pass |
| No numbered lists, no angle-bracket placeholders | pass |
| README-side slash parity | pass, README.md:131 names `/pm config` |
| Links resolve | pass |
| de-AI (check mode) | pass |

Usage outline: (lead) 0; Getting started 269; The Panels page 226; Target frames 120; The General page and
profiles 169; Skins 151; (configuration line, README.md:131) 25; total 960. Since the morning check the README
changed only by the new Version History row (added as 2.1.1, retitled 2.2.0).

## W1: older smoke debt (4)

- INSTALL-8 (not run, re-opened by R3-FRIZ); SKIN-24 (not run, re-opened by R3-FRIZ).
- LOOK-10 (no Result line); DIAG-1 (blank).

## W2: open enhancements (2)

#11 Let players supply their own artwork via a companion addon folder; #10 Ship bundled artwork as optional
download packs to cut download size.

## Smoke checks new since 2.1.0-release

17 checks, every one cleared: INSTALL-2 (id line changed), INSTALL-10, FRAME-38, FRAME-39, PANEL-44..48, STATE-8,
DIAG-33..36, SKIN-49, FOREVER-2 (id line changed), FOREVER-19; see facts.json `smoke.since_tag`.
