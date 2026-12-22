Delta: LibKa0s v1.137.0 -> v1.138.0

Run `IR-RV-PanelMaster` of the cross-repo bundle `Ka0sAddonsCommonTasks/docs/2026-12-21-IS_REDESIGN_LK140/`
(`04_EXECUTION_PLAN.md` M3), non-interactive: no interview, no GitHub issue.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: `CLAUDE.md:62` names v1.137.0.
- The newest commit touching `libs/LibKa0s`, `tests/_kit` or rolling the line, `de123b8`, names v1.137.0;
  its parent named v1.135.0. Agrees with the claim.
- The vendored minors before the copy are v1.137.0's (Core 22, Options 42, Widgets 34, DebugLog 26, kit
  revision 78), and the pre-copy suite's `tests/test_vendor_sync.lua` was green. Claim and fact agree.
- Step 0 for this addon: newest single-tag bundle `2026-12-20-v1.137.0` states base v1.135.0; the
  provenance before `de123b8` was v1.135.0. `ok`. No base correction.
- 3h: every tag vendored since the store's first bundle is recorded; no span bundle.
- Source: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools` (local tag only, not yet pushed).
- `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0`: 22 commits, `IR-LK-ICON` through `IR-LK-REL`.

## Per-file minors (3c)

From the tag's `LibKa0s/LibKa0s.xml`, every file whose minor moved (others unchanged):

| File | old | new |
|---|---|---|
| CoreIcon.lua | new | 1 |
| TooltipBlock.lua | 3 | 4 |
| TooltipBlockRoles.lua | new | 1 |
| FeedModel.lua | 8 | 9 |
| FeedRow.lua | 8 | 9 |
| WaypointArrowProvider.lua | new | 1 |
| SkinPaintExtras.lua | 19 | 20 |
| SkinPaintTitle.lua | new | 1 |
| SkinPaintControls.lua | 21 | 22 |
| SkinEUI.lua | 5 | 6 |
| Widgets.lua | 34 | 35 |
| WidgetsReorder.lua | 7 | 8 |
| WidgetsAutocomplete.lua | 8 | 9 |
| WidgetsHeader.lua | 7 | 8 |
| WidgetsReorderPool.lua | new | 1 |
| WidgetsVirtualBand.lua | new | 1 |
| Export.lua | 1 | 2 |
| ExportWindow.lua | 2 | 3 |
| DebugLog.lua | 26 | 27 |
| DebugLogDiagnostics.lua | 18 | 19 |
| Options.lua | 42 | 43 |
| OptionsFlow.lua | 4 | 5 |
| OptionsIdSuggest.lua | 2 | 3 |
| OptionsIdList.lua | 9 | 10 |
| OptionsTabbed.lua | 4 | 5 |
| OptionsScroll.lua | 14 | 15 |
| OptionsNav.lua | 7 | 8 |
| OptionsIconChooser.lua | 2 | 3 |
| IconBrowserWindow.lua | 3 | 4 |

The Forever data files (ForeverDB 9->10, ForeverDBCreatures 2->3, ForeverDBLoad 1->2, Recipes 2->3,
RecipesForever 1->2, GatherNodes) moved out of `LibKa0s.xml` into the new `LibKa0sForever.xml`
(LibKa0s#153). This addon declares `LibKa0s forever: no.`, so the prune removed all six plus the XML.
No cross-major skew: the whole folder was copied.

## Diffs (3d)

After the copy and before the prune, `diff -rq --strip-trailing-cr` of the extract against `libs/LibKa0s`
and against `tests/_kit`: both empty. After the prune the only difference is the `Only in <extract>` lines
for the undeclared icons, the Callout sounds and the seven Forever files.

## Consumption (3e)

`grep -rhoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core settings modules locales defaults`: the
fourteen adopted majors, one lookup each (Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media,
Options, Schema, Skin, Slash, Stepper, Widgets). Moved and consumed: Core (CoreIcon), Skin, Widgets,
DebugLog, Options.

## Kit (3f)

`Kit.VERSION` 78 -> 81 (r79 mask textures in the paint recorder, r80 the Forever declaration in
`vendor_sync`, r81 the diagnostics contract drains a stepped report). Both payloads move in one commit.

## Contract delta (3g)

Read the changelog's *What a consumer owes* lines for the consumed majors that moved:

- Core, Skin, Widgets: nothing in code; re-pins only for suites pinning minors (none here).
- DebugLog 27 / Diagnostics 19: this addon already sets `stepReports = true` (`core/DebugLogSetup.lua:203`),
  so #154 reaches it on the copy (class A). Kit r81's contract passes.
- Options 43 (#160): a host stub of the instance answering `Kit.assertSurfaceParity` adds `KeepProbe`.

### Blockers

- **Options seam's degraded stub lacks `KeepProbe`.** `tests/test_surface_parity.lua` (the kit's
  `assertSurfaceParity`, `tests/_kit/asserts.lua:330`) went red: "KeepProbe is missing (live: function)".
  Live member: `libs/LibKa0s/OptionsTabbed.lua:345`. Fixed in the re-vendor commit:
  `settings/OptionsSetup.lua` stub gains `KeepProbe = noop` (records nothing, the live answer when no body
  is being recorded).
- The kit's eol and client-globals gates read every tracked file; the pruned Forever files read as
  missing until the deletions are staged. Not a code fix: the commit carries the deletions.

## Icons (3i, 3j)

- Declaration kept: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye,
  info, minimise, move, reset, settings, volume-high.` (unchanged from v1.137.0).
- New line directly under it: `LibKa0s forever: no.` No `LibKa0s sounds:` line (none).
- Prune (`lua <extract>/tools/prune-icons.lua .`): kept the 14 declared Open Iconic marks plus
  `LICENSE-open-iconic.txt` and `CREDITS.txt`; removed 211 undeclared Open Iconic, 1435 Phosphor and
  4180 Game-icons files, all 362 Callout sound files, and the 7 Forever files.
- 3j: `tests/test_mediasetup.lua:110` opens files only for declared names; no whole-catalog loop. No
  blocker.
- TOC: `PanelMaster.toc` lists `libs\LibKa0s\LibKa0s.xml` only, never `LibKa0sForever.xml`.
- `__releaseChrome` mirror: none (`tests/test_panels_page.lua:527` is a history comment).
