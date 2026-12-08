Delta: LibKa0s v1.124.1 -> v1.129.0

# 01 Delta

Written 2026-12-08, before the copy, by item RV-PanelMaster of Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6). It covers Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.13.1). The payload comes from the tag, never the sibling tree:
`git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools` (tag commit `1e8cca11`, pushed).

## Step 0: pre-flight

The newest single-tag bundle is `docs/revendor/2026-12-02-v1.124.1/`. Its line 1 says base v1.124.0. The provenance
line before its re-vendor commit `726f66d` (`git show 726f66d^:CLAUDE.md`) also names v1.124.0, so the result is
**ok** and there is no base correction.

## 3a: claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` returns line 61, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `726f66d` (RV1241-PM), and its
  CLAUDE.md names v1.124.1. The two agree. The one CLAUDE.md commit since (`d1f0f93`, PM-068) left the line alone.
- `diff -rq` of the `v1.124.1` archive against both payloads matches the kit exactly. The library differs only by the
  icons the declaration prunes and the Callout sound packs (`media/sounds/callout`), which no `LibKa0s sounds:` line
  declares.

**Base v1.124.1.** `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` lists 69 commits (v1.125.0 to v1.129.0,
four merges among them). `git -C ../LibKa0s diff --shortstat v1.124.1 v1.129.0 -- LibKa0s testkit` reports 56 files
changed, 3727 insertions and 610 deletions.

## 3b: actual version

The vendored minors (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`) are those of v1.124.1, so
the claim and the bytes agree.

## 3c: per-file minor delta

The loop over the files the tag's `LibKa0s/LibKa0s.xml` lists, printing only the rows that differ (an empty Old cell
is a file new in this range):

| File | Old | New |
|---|---|---|
| `Core.lua` | `LibKa0s-Core-1.0`, 20 | 21 |
| `CorePixel.lua` | `PIXEL_MINOR = 2` | 3 |
| `TooltipBlock.lua` | `LibKa0s-TooltipBlock-1.0`, 1 | 2 |
| `Lifecycle.lua` | `LibKa0s-Lifecycle-1.0`, 3 | 4 |
| `Bus.lua` | `LibKa0s-Bus-1.0`, 2 | 3 |
| `Schema.lua` | `LibKa0s-Schema-1.0`, 3 | 4 |
| `ForeverDB.lua` | `LibKa0s-ForeverDB-1.0`, 4 | 6 |
| `Recipes.lua` | | `LibKa0s-Recipes-1.0`, 2 |
| `RecipesForever.lua` | | `DATA_MINOR = 1` |
| `GatherNodes.lua` | | `GATHER_MINOR = 1` |
| `Verdict.lua` | `LibKa0s-Verdict-1.0`, 3 | 4 |
| `VerdictSettings.lua` | `SETTINGS_MINOR = 2` | 3 |
| `Toast.lua` | `LibKa0s-Toast-1.0`, 4 | 5 |
| `Feed.lua` | `LibKa0s-Feed-1.0`, 4 | 5 |
| `FeedModel.lua` | `MODEL_MINOR = 6` | 8 |
| `FeedRow.lua` | `ROW_MINOR = 5` | 8 |
| `FeedRowFit.lua` | `FIT_MINOR = 2` | 3 |
| `FeedPreview.lua` | `PREVIEW_MINOR = 2` | 3 |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 6` | 7 |
| `Charts.lua` | `LibKa0s-Charts-1.0`, 3 | 4 |
| `Skin.lua` | `LibKa0s-Skin-1.0`, 18 | 19 |
| `SkinAce.lua` | `ACE_MINOR = 9` | 10 |
| `Widgets.lua` | `LibKa0s-Widgets-1.0`, 31 | 32 |
| `WidgetsDragHandle.lua` | `DRAG_MINOR = 18` | 19 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 7` | 8 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 3` | 4 |
| `WidgetsDragPlace.lua` | `PLACE_MINOR = 2` | 3 |
| `Export.lua` | | `LibKa0s-Export-1.0`, 1 |
| `ExportWindow.lua` | | `WINDOW_MINOR = 1` |
| `DebugLog.lua` | `LibKa0s-DebugLog-1.0`, 23 | 24 |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR = 15` | 17 |
| `DebugLogGates.lua` | `GATES_MINOR = 1` | 2 |
| `Slash.lua` | `LibKa0s-Slash-1.0`, 23 | 24 |
| `Launcher.lua` | `LibKa0s-Launcher-1.0`, 11 | 12 |
| `Options.lua` | `LibKa0s-Options-1.0`, 39 | 40 |
| `OptionsWidgets.lua` | `WIDGETS_MINOR = 46` | 47 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 7` | 8 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 1` | 2 |
| `OptionsMedia.lua` | `MEDIA_MINOR = 4` | 5 |
| `OptionsIconChooser.lua` | `CHOOSER_MINOR = 1` | 2 |
| `IconBrowser.lua` | `BROWSER_MINOR = 3` | 4 |
| `IconBrowserLease.lua` | | `LEASE_MINOR = 1` |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 16 | 17 |
| `Sim.lua` | `LibKa0s-Sim-1.0`, 6 | 7 |
| `SimPanel.lua` | `SIM_PANEL_MINOR = 11` | 12 |
| `SimPanelRender.lua` | `RENDER_MINOR = 4` | 5 |

Two majors are new in this range, `LibKa0s-Recipes-1.0` (v1.127.0) and `LibKa0s-Export-1.0` (v1.129.0), so the
payload carries thirty-one majors (`tests/majors.lua` at the tag). No `NEEDS_*` floor rises. The consumer was behind
on no file it already carried in a way the copy does not settle; there is no cross-major skew after it.

## 3d: both diffs, before the copy

- `diff -r --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s` shows content differences in the moved
  files above and in `media/fonts/FONTS.md`, `Only in <scratch>` lines for the six new files (`Export.lua`,
  `ExportWindow.lua`, `GatherNodes.lua`, `IconBrowserLease.lua`, `Recipes.lua`, `RecipesForever.lua`), and the
  undeclared icons and `media/sounds/callout`. Nothing is `Only in libs/LibKa0s`, so nothing is to be deleted.
- `diff -rq` of the tag's `testkit` against `tests/_kit` shows the kit's moved files and two new ones,
  `flush_notes.lua` and `mock_recipes.lua`.

## 3e: consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`
is unchanged from v1.124.1: `core/BusSetup.lua:28` (Bus), `core/Compat.lua:12` (Compat), `core/CoreSetup.lua:34`
(Core), `core/DebugLogSetup.lua:22` (DebugLog), `core/EnvSetup.lua:41` (Env), `core/LauncherSetup.lua:128`
(Launcher), `core/LifecycleSetup.lua:70` (Lifecycle), `core/MediaSetup.lua:42` (Media) and `core/SkinSetup.lua:95`
(Skin), plus `settings/OptionsSetup.lua:26` (Options), `settings/Slash.lua:522` (Slash) and
`settings/Schema.lua:550` (Schema). Neither new major, Recipes nor Export, is looked up.

## 3f: kit revision, and the pairing rule

`grep -n 'Kit.VERSION'` reads 72 in the tag's `testkit/framework.lua` and 68 in `tests/_kit/framework.lua`. Kit
revisions 69 to 72 arrive with this copy (the ForeverDB and Recipes mocks, `afterSuite`, `flushNotes`, the cheaper
`M.__fire` and the `__hooks` / `__fireHooks` recorder). Both payloads are copied whole, which keeps the pairing rule
satisfied by construction. No suite here pins `KIT_VERSION`.

## 3g: contract delta

The moved majors this addon looks up are Core, Lifecycle, Bus, Schema, Skin, DebugLog, Slash, Launcher and Options.
Read against the CHANGELOG blocks v1.125.0 to v1.129.0 (`git -C ../LibKa0s show v1.129.0:CHANGELOG.md`, each
release's *What a consumer owes*) and the API documents: every change under those majors is additive or private
(the LKA-7 lint hygiene, the perf-hold refusal, the notice retry, row gaps, function tooltips, the media picker, the
pixel stop, the unchanged-pass suffix, `Skin.Escape`). No member, argument or return shape moved, and no call
moved under a host-supplied member. `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds only a comment
at `tests/test_libka0s.lua:670`.

**Blockers: one, fixed in the re-vendor commit.** Options minor 40 adds the public member `O.SkinNoticeArm`
(`OptionsSkinPickerQueue.lua`, `lib.__AttachSkinNoticeArm`). The Options degradation stub in
`settings/OptionsSetup.lua` mirrors the live surface, and `tests/test_surface_parity.lua`'s
"Parity: the Options seam's degraded surface matches the live one" went red after the copy
(`SkinNoticeArm is missing (live: function)`). The stub gains an inert `SkinNoticeArm` whose handle's `Ask` answers
what the stub's `SkinNotice` answers (`nil, "unavailable"`) and whose `Cancel` is a no-op. The Slash instance's new
`PerfHeldLine` member needs nothing: the Slash parity case compares the live instance, and it stays green.

## 3h: tags vendored and never recorded

The listing (vendored tags since the horizon 2026-08-25 against the store's bundles) returns nothing: every tag this
addon vendored has a bundle, the newest being `docs/revendor/2026-12-02-v1.124.1/`. No span bundle is written.

## 3i: the icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` returns line 62, the next non-blank line after the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` It is kept as
written; nothing in this range adds a library-drawn mark to the surfaces this addon wires, and no adoption below
draws a new name. The provenance line already ends its own line, so no split is needed. There is no `LibKa0s sounds:`
line, so the prune removes every Callout sound pack, as at v1.124.1.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds
`tests/test_mediasetup.lua:82` and `:109`, which check only the declared and drawn names, and comments at
`tests/test_libka0s.lua:202` and `tests/test_mediasetup.lua:11`. None loops over the whole catalog. **Blockers:
none.** `grep -rn '__releaseChrome'` finds only a history comment at `tests/test_panels_page.lua:557`.

## Pins and hand-typed file lists

No suite outside `tests/_kit/` pins a moved minor, a module key or `KIT_VERSION` (`grep -rn 'MODULES\.\|MINOR\|KIT_VERSION' tests`
finds only self-consistency checks such as `core.MODULES.Core == core.MINOR`). The harness loads the library from
`libs/LibKa0s/LibKa0s.xml`, not from a hand-typed list, so `IconBrowserLease.lua`, `Export.lua` and
`ExportWindow.lua` need no entry. The doc lines that state the bundled payload as current are `CLAUDE.md:46`
(twenty-nine majors at v1.124.1, now thirty-one at v1.129.0, `Recipes` and `Export` added to the not-consumed list),
`docs/module-map.md:46` (the same count and list) and the provenance line `CLAUDE.md:61`.
