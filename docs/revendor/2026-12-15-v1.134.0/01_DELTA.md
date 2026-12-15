Delta: LibKa0s v1.133.0 -> v1.134.0

# 01 Delta

Written 2026-12-15, before the copy, as item FF-1 of the M2 rollout of Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (branch `feat/2026-12-15-fade-fold-marker`). It covers Steps 0 to 4 of
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0), with no owner interview: the run's calls C1-C8 decide the
adoption. The payload comes from the tag, never the sibling tree:
`git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools` (tag commit `e977ef52`,
`git -C ../LibKa0s rev-parse v1.134.0`). The tag is local only (`git -C ../LibKa0s ls-remote --tags origin v1.134.0`
prints nothing). `<scratch>/tools/prune-icons.lua` is present, so the declaration-aware steps apply.

## Step 0: pre-flight

Run for this addon only. The newest single-tag bundle is `docs/revendor/2026-12-14-v1.133.0/`; its line 1 says base
v1.132.0, and the provenance line before its re-vendor commit `cdda6bb` names v1.132.0. **ok**, no base correction.

## 3a: claimed version, and the base

`grep -n '[Bb]undles' CLAUDE.md` returns line 61, v1.133.0. The last payload commit
(`git log -1 --format=%H -- libs/LibKa0s tests/_kit`) is `cdda6bb` ("RV133-PM: re-vendor LibKa0s v1.133.0"), whose
CLAUDE.md names v1.133.0. They agree. **Base v1.133.0.** `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0` lists
`dae90103` (LK-139 releasing.md), `dad7f028` (LK-FOLD), `0605e005` (LK-FADE), `c3d7a6a8` (LK-REV), `fda63234`,
`c80e28ef`, `a7d4b3a8` (LK-REL) and the merge `c0f12ea0`. `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s
testkit`: 15 files, 932 insertions, 44 deletions.

## 3b: actual version

The vendored minors are those of v1.133.0 (the vendor gate was green at `cdda6bb`); claim and bytes agree.

## 3c: per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, rows that differ only:

| File | Old | New |
|---|---|---|
| `WaypointArrow.lua` | 4 | 5 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 8` | 9 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 5` | 6 |
| `WidgetsFade.lua` | (new) | `FADE_MINOR = 1` |
| `ExportWindow.lua` | `WINDOW_MINOR = 1` | 2 |
| `DebugLog.lua` | 24 | 25 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 8` | 9 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 13` | 14 |
| `IconBrowser.lua` | `BROWSER_MINOR = 4` | 5 |
| `PerfPanel.lua` | `PANEL_MINOR = 14` | 15 |
| `SimPanelRender.lua` | `RENDER_MINOR = 7` | 8 |

One file added (`WidgetsFade.lua`), no major new, no `NEEDS_*` floor rises. No skew.

## 3d: both diffs, before the copy

`diff -rq --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s`: the eleven files above differ and
`WidgetsFade.lua` is `Only in <scratch>`; every other line is `Only in <scratch>` for the undeclared icons, icon-set
folders and Callout sounds (the declaration working). Nothing is `Only in libs/LibKa0s`. The kit: `README.md`,
`framework.lua` and `mock_base.lua` differ. After the copy, before the prune, both content diffs are empty.

## 3e: consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings`: Bus, Compat, Core, DebugLog, Env,
Launcher, Lifecycle, Media, Skin, Options, Schema, Slash, and Widgets (`core/Compat.lua`, the frame picker). Of the
moved majors this addon consumes DebugLog, Options and Widgets.

## 3f: kit revision

`Kit.VERSION` 75 -> 76 (`tests/_kit/framework.lua:20`): `mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`. Both
payloads copied whole in one commit.

## 3g: contract delta

Read the CHANGELOG v1.134.0 block, `docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md`,
`docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md` and the run's host brief
(`plan-data/api-brief.md`).

- **The Options degraded stub (blocker, the parity gate).** The instance gains `O.FadeRows`, so
  `tests/test_surface_parity.lua`'s Options case went red after the copy ("FadeRows is missing (live: function)").
  Fixed in the re-vendor commit: `settings/OptionsSetup.lua`'s stub answers `FadeRows = function() return {} end`,
  the empty row list the other composers' stubs answer.
- **The debug console's `IsShown` is logical** (DebugLog minor 25). The one host reader is the composed
  `state.debugConsole` row's `get` (`settings/Schema.lua`), which wants exactly that answer; under the kit's instant
  mode every existing case is unchanged. Not a blocker.
- `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds only a comment in `tests/test_libka0s.lua`.

## 3h: unrecorded tags

None: every tag vendored since the store's horizon has a bundle (v1.133.0's is the newest).

## 3i: the icon declaration

`CLAUDE.md:62` is unchanged (fourteen names). The fade and the fold marker draw no icon. The prune kept the declared
icons and removed the 362 Callout sound files the tag ships; `libs/LibKa0s/media/` is otherwise unchanged.

## 3j: tests that assume the whole icon folder

None new.
