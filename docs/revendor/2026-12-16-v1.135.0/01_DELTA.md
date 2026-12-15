Delta: LibKa0s v1.134.0 -> v1.135.0

# 01 Delta

Written 2026-12-16 as item R8B-RV1 of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`
(branch `feat/2026-12-16-owner-feedback-r8b`). It covers Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.31.2), with no owner interview: the run's grip brief (`plan-data/grip-brief.md`) decides the
adoption. The payload comes from the tag, never the sibling tree:
`git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools` (tag commit `9a7e646f`). The tag is local only.

## Step 0 and 3a: base

`CLAUDE.md:61` names v1.134.0, and the last payload commit `2654e8d` ("FF-1: re-vendor LibKa0s v1.134.0")
agrees; the newest bundle is `docs/revendor/2026-12-15-v1.134.0/`. **Base v1.134.0**, no correction.
`git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`: `c6f27cd2` (R8B-LK1), `07386942` and `ec4c6d03` (R8B-LK2).
`git diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit`: 4 files, 103 insertions, 41 deletions.

## 3c: per-file minor delta

| File | Old | New |
|---|---|---|
| `Core.lua` | 21 | 22 |
| `Widgets.lua` | 32 | 33 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 6` | 7 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 3` | 4 |

No file added, no major new, no `NEEDS_*` floor rises.

## 3d: both diffs

Before the copy, `diff -rq --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s` listed the four
files above and, otherwise, only the undeclared icons and Callout sounds. The kit: no difference (revision 76 both
sides). After the copy, the content diff was empty; the prune then kept the fourteen declared icons and removed
the 362 Callout sound files again.

## 3e: consumption map

Consumed majors (unchanged): Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Skin, Options, Schema,
Slash, Widgets. Of the moved files this addon consumes Core, Widgets and Options (the composed master rows).

## 3g: contract delta

- **Core 22 `MakeResizable` `opts.isLocked`, `grip:Sync()`, `Core.SyncResizeGrips`.** This addon calls neither
  `MakeResizable` nor `W.Footer`'s `opts.resize`, and folds no window of its own (`grep -rni
  "grip\|sizing\|resiz" core modules settings`: comments and `StopMovingOrSizing` only). Its panels move but are
  never resized by a grip. Nothing to adopt.
- **The Core stub (releasing.md step 8).** `core/CoreSetup.lua`'s degraded branch publishes onto `NS`, never a
  stub of the Core library table, so there is no `SyncResizeGrips` to add; `tests/test_surface_parity.lua`'s
  Core case is green unchanged.
- **Re-pinned minors.** No suite pins Core 21, Widgets 32, WidgetsHeader 6 or OptionsComposeMaster 3
  (`tests/test_libka0s.lua:47` compares `MODULES.Core` to the live `MINOR`).
- **The Lock frame tooltip.** This addon's Lock frame row is `lockIsPreview = true` (`settings/Schema.lua:727`),
  whose sentence did not change; `tests/test_settings_layout.lua:486` stays green.

## 3h / 3i / 3j

No unrecorded tags. `CLAUDE.md:62`, the icon declaration, is unchanged. No whole-catalog file test.
