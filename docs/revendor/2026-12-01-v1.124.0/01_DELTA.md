Delta: LibKa0s v1.113.0 -> v1.124.0

# 01 Delta

Written 2026-12-01, before the copy, by item RV124-PM of Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`. It covers Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.13.0). Steps 5 to 7 belong to that run's milestone M2, and the run decided the adoptions upfront.
The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools`
(tag commit `d77d4858`, pushed).

## Step 0: pre-flight

The newest single-tag bundle is `docs/revendor/2026-11-20-v1.108.0/`. Its line 1 says base v1.107.0. The provenance
line before its re-vendor commit `3b88826` also names v1.107.0, so the result is **ok** and there is no base correction.

## 3a: claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` returns `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `aede368` (FB2-PM-02, the re-cut
  v1.113.0), and its CLAUDE.md names v1.113.0. The two agree, and no CLAUDE.md roll has happened since.
- `diff -rq` of the `v1.113.0` archive against both payloads matches the kit exactly. The library differs only by the
  icons the declaration prunes and the Callout sound packs, which no `LibKa0s sounds:` line declares.

**Base v1.113.0.** The range `v1.113.0..v1.124.0` holds 93 commits and eleven tags (v1.114.0 to v1.124.0).
`git -C ../LibKa0s diff --shortstat v1.113.0 v1.124.0 -- LibKa0s testkit` reports 46 files changed, 13288 insertions
and 242 deletions.

## 3b: actual version

The vendored minors (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`) are those of v1.113.0, and
they agree with the line.

## 3c: per-file minor delta (only the files that move; new files show `new`)

Command: the spec's loop over `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml`.

| File | old | new |
|---|---|---|
| `CorePixel.lua` | 1 | 2 |
| `Tooltip.lua` | 1 | 2 |
| `TooltipBlock.lua` | new | 1 |
| `ForeverDB.lua` | new | 4 |
| `Verdict.lua` | new | 3 |
| `VerdictConstants.lua` | new | 1 |
| `VerdictClassData.lua` | new | 1 |
| `VerdictTierTokens.lua` | new | 1 |
| `VerdictEvaluate.lua` | new | 1 |
| `VerdictReads.lua` | new | 1 |
| `VerdictCollect.lua` | new | 1 |
| `VerdictFacts.lua` | new | 1 |
| `VerdictScore.lua` | new | 1 |
| `VerdictGear.lua` | new | 2 |
| `VerdictSettings.lua` | new | 2 |
| `Feed.lua` | new | 3 |
| `FeedModel.lua` | new | 5 |
| `FeedRow.lua` | new | 4 |
| `FeedRowFit.lua` | new | 1 |
| `FeedInput.lua` | new | 2 |
| `FeedPreview.lua` | new | 1 |
| `Media.lua` | 13 | 14 |
| `Widgets.lua` | 30 | 31 |
| `WidgetsDragHandle.lua` | 17 | 18 |
| `WidgetsHeader.lua` | 2 | 3 |
| `WidgetsDragPlace.lua` | new | 1 |
| `DebugLogDiagnostics.lua` | 11 | 15 |
| `Options.lua` | 38 | 39 |
| `OptionsTabs.lua` | 17 | 18 |
| `OptionsSwitch.lua` | 1 | 2 |
| `OptionsIconChooser.lua` | new | 1 |
| `IconBrowser.lua` | 2 | 3 |
| `Sim.lua` | 5 | 6 |

Every other file keeps its minor. The consumer is behind on every file and ahead on none, so there is no cross-major skew.

## 3d: both diffs, before the copy

The content and byte diffs against the v1.124.0 extract show the expected re-vendor delta: every new file is
`Only in <scratch>`, and every moved file differs. Nothing shows `Only in libs/LibKa0s` except what the v1.113.0
comparison above already explains, so nothing upstream was removed. After the copy, the content diff must be empty
(Step 4).

## 3e: consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/` finds
Lifecycle, Launcher, DebugLog, Env, Media, Compat, Bus, Core, Skin (core/), Options, Slash and Schema (settings/). These
twelve are unchanged. The new majors ForeverDB, Verdict, Feed and TooltipBlock have no lookup, and Widgets stays
declined (#43).

## 3f: kit revision

`grep -n 'Kit.VERSION'` reports 60 in the vendored kit and 68 at the tag. The two payloads move together in one
commit, which satisfies the pairing rule by construction.

## 3g: contract delta (consumed majors whose minor moved)

- **Options 38 -> 39** (`OptionsIconChooser.lua` minor 1, attached from `attachHalves`). This one is a **blocker**,
  below. OptionsTabs 18 only raises the banner acts cap (this addon passes no acts). OptionsSwitch 2 adds the `all` form
  (the schema uses no `shownWhen`).
- **Media 13 -> 14**: adds the `dash` icon. It is additive and not drawn here.
- **Core (CorePixel 2)**: adds `Core.PixelSize`. It is additive, and there is no `__PixelSize` read in the addon.
- **DebugLogDiagnostics 11 -> 15**: the report's `LibKa0s running:` line names ForeverDB, Verdict, Feed and
  TooltipBlock, and the identity section gains a ForeverDB line. No member changes, and no host suite pins a
  DebugLogDiagnostics minor.
- `grep -rn '__Attach' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds only a test comment, so the
  addon supplies no host member to a moved call site.

## Blockers (fixed in the re-vendor commit)

1. **Options 39's five new instance members.** `OptionsIconChooser.lua` (v1.124.0, `lib.__AttachIconChooser`) puts
   `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp`, `IconChooserIsStoodDown` and `IconChooser` on
   every Options instance. The degraded `NS.Helpers` stub in `settings/OptionsSetup.lua` has none of them, so
   `tests/test_surface_parity.lua`'s Options parity case would go red. The fix adds inert stub members: the chooser
   draws nothing, the lease answers nil, stand-down and stand-up do nothing, and stood-down answers false.
2. **Kit 68's `test_toc_paths` suite.** `Kit.assertSuiteInventory` fails until the suite is declared, so
   `{ name = "test_toc_paths", dir = "tests/_kit/" }` goes in `tests/run.lua`'s SUITES.
3. **`PanelMaster.toc:77`.** The comment names the retired `modules/DebugLog.lua`, and `test_toc_paths`
   (toc-file-§5) fails on a path that does not resolve. The comment is reworded so it no longer names a path.

No test lists library files or majors by name, because the load list comes from `LibKa0s.xml`, and no test pins an
exact library minor. Nothing else needs re-pinning.

## 3h: tags vendored and never recorded

The listing (the audit's walk plus CLAUDE.md provenance rolls, from horizon 2026-08-25) found 76 vendored tags and 73
recorded ones. Vendored minus recorded: **v1.109.0, v1.112.0, v1.113.0**. One span bundle,
`docs/revendor/2026-12-01-v1.109.0-v1.113.0/`, is written beside this one.

## 3i: the icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` finds the line directly under the provenance line:
`LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.`
It is **kept as written**, because nothing in the span adds a library-drawn name for a surface this addon wires. There
is no `LibKa0s sounds:` line, so no sound pack ships. The provenance line is already split, so no split is needed.
Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`). The
owner's in-client smoke is the backstop, because a pruned icon still resolves to a path and draws blank.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` finds
`tests/test_mediasetup.lua:82` and `:109`. Both are already narrowed to the declared or drawn names. There is no
whole-catalog loop and no blocker.
