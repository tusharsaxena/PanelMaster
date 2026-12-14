Delta: LibKa0s v1.131.1 -> v1.132.0

# 01 Delta

Written 2026-12-13, before the copy, as the PanelMaster item (RV-PM) of the 2026-12-13 issue batch
(Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, branch `feat/2026-12-13-issue-batch`). It covers Steps 0 to 4
of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0). The payload comes from the tag, never the sibling tree:
`git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools` (tag commit `0c70eaf4`,
`git -C ../LibKa0s rev-parse v1.132.0^{commit}`). The tag is local only (`git -C ../LibKa0s ls-remote --tags origin
v1.132.0` prints nothing); it is pushed at the batch's finalize. `<scratch>/tools/prune-icons.lua` is present, so the
declaration-aware steps (3i, 3j, the prune, the credits) apply.

## Step 0: pre-flight

Run for this addon only. The newest single-tag bundle is `docs/revendor/2026-12-10-v1.131.0/`. Its line 1 says base
v1.130.1. The provenance line before its re-vendor commit `6dc07d7` (`git show 6dc07d7^:CLAUDE.md`) also names
v1.130.1, so the result is **ok** and there is no base correction.

## 3a: claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` returns line 61, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `516469c` ("RV-1311: re-vendor
  LibKa0s v1.131.1"), and its CLAUDE.md names v1.131.1. The two agree. `git log --format='%h %s' 516469c..HEAD --
  CLAUDE.md` lists `83a2572` (SD-FIN-07), a docs sync that leaves the line alone.
- `diff -rq` of the `v1.131.1` archive against both payloads: the kit matches exactly; the library differs only by
  `Only in <scratch>` lines for the icons the declaration prunes and the Callout sound packs.

**Base v1.131.1.** `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` lists ten commits: LK-138 `173ca1e1`, LK-137
`a5e713a3`, LK-136 `b517dfd6`, LK-135 `3f6c5604`, LK-FP `8a432870`, LK-TABS `534096c5`, LK-EUI `05ef2fc2`, LK-REV
`af5e44a2`, and the release pair LK-TAG `9371f3da` and `0c70eaf4`. `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0
-- LibKa0s testkit` names eleven files: `LibKa0s.xml`, `OptionsComposeMaster.lua`, `OptionsTabs.lua`, `Perf.lua`,
`Sim.lua`, `SkinEUI.lua`, `WidgetsFramePick.lua` (new), `WidgetsHeader.lua`, and in the kit `README.md`,
`framework.lua` and `real_name.lua` (new).

## 3b: actual version

The vendored minors (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`) are those of v1.131.1, so the
claim and the bytes agree.

## 3c: per-file minor delta

The loop over the `.lua` files the tag's `LibKa0s/LibKa0s.xml` lists, printing only rows whose old and new constant
differ:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR = 4` | 5 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | 5 |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR = 1` |
| `OptionsTabs.lua` | `TABS_MINOR = 18` | 19 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | 3 |
| `Perf.lua` | `MINOR = 18` | 19 |
| `Sim.lua` | `MINOR = 8` | 9 |

One payload file is new (`WidgetsFramePick.lua`, loaded by `LibKa0s.xml` after `WidgetsDragPlace.lua`); no major is
new (thirty-one majors) and no `NEEDS_*` floor rises (CHANGELOG v1.132.0 version block). No cross-major skew.

## 3d: both diffs, before the copy

- `diff -r --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s`: the seven files of 3c plus
  `LibKa0s.xml` differ in content; `WidgetsFramePick.lua` is `Only in <scratch>`. The other `Only in <scratch>` lines
  (217 in all, the new file among them) are the undeclared icons, icon-set folders and the Callout sound folder: the
  declaration working, not a fork. Nothing is `Only in libs/LibKa0s`, so nothing is to be deleted.
- `diff -rq` of the tag's `testkit` against `tests/_kit`: `README.md` and `framework.lua` differ, `real_name.lua` is
  `Only in <scratch>`. No line-ending-only drift.

## 3e: consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/` is unchanged: Bus, Compat, Core,
DebugLog, Env, Launcher, Lifecycle, Media, Skin, Options, Slash and Schema. Twelve majors consumed, as `CLAUDE.md:46`
states. Of 3c's moved files, `OptionsTabs` and `OptionsComposeMaster` belong to `Options`, and `SkinEUI` to `Skin`.
`Perf` is declined (ratified); `Widgets` and `Sim` are vendored but not consumed (the suite's
`tests/test_sample_names.lua` names Sim only in prose; `tests/test_harness.lua` looks up Perf self-relatively).

## 3f: kit revision, and the pairing rule

`grep -n 'Kit.VERSION'` reads 75 in the tag's `testkit/framework.lua:20` and 74 in `tests/_kit/framework.lua:20`.
Revision 75 adds `real_name.lua` (`Kit.guardRealName`, `Kit.assertNoRealName`, `Kit.REAL_NAME`, LibKa0s#138). Both
payloads are copied whole in one commit, which keeps the pairing rule satisfied by construction.

## 3g: contract delta

The intersection of 3c's moved majors with 3e's consumed majors is `Options` (OptionsTabs 19, OptionsComposeMaster 3)
and `Skin` (SkinEUI 5). Read: `git -C ../LibKa0s diff v1.131.1 v1.132.0 -- LibKa0s/OptionsComposeMaster.lua
LibKa0s/OptionsTabs.lua LibKa0s/SkinEUI.lua` and the CHANGELOG v1.132.0 block.

- **OptionsComposeMaster 3 (LK-135, this addon's own S-2 finding).** `LOCK_PREVIEW_TIP`
  (`libs/LibKa0s/OptionsComposeMaster.lua:49` at the tag, `:52`) now reads "Stop the frame being dragged. While it is
  unlocked the display shows placeholder content, or your own content, so it can be seen and placed; this is the
  addon's test mode." No member moves, but this addon passes `lockIsPreview = true` (`settings/Schema.lua:727`) and
  pins the old sentence byte for byte in `tests/test_settings_layout.lua:464-465` and in smoke row PANEL-38
  (`docs/smoke-tests.md:737-740`). **Blocker:** the suite goes red the moment the bytes land. Fixed in the re-vendor
  commit: the test constant re-pins to the new sentence, and PANEL-38 quotes it with its `Result:` reopened.
  `docs/settings-panel.md:43` and `:246` name the sentence only by reference (`lockIsPreview`), so they stay.
- **OptionsTabs 19 (LK-TABS):** an additive `muted` tab field. This addon sets none; nothing moves.
- **SkinEUI 5 (LK-EUI):** an additive `borderInset` option on the EllesmereUI checkbox painter. This addon passes none;
  the default path is unchanged.
- Pins: `grep -rnE 'KIT_VERSION|Kit\.VERSION|MODULES\.|WidgetsDragPlace|SAMPLE_YOU|SampleYou|FramePick|client:|who:'
  tests --include='*.lua' | grep -v '/_kit/'` finds only `tests/test_harness.lua`'s self-relative Perf check. No suite
  loads library files by name (the harness loads `LibKa0s.xml`), stubs the Widgets or Sim table by name, or counts a
  Perf report's context lines. Nothing else re-pins.
- `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds only the comment at `tests/test_libka0s.lua:670`.

**Blockers: one, the Lock frame sentence pin, fixed in Step 4's commit.**

## 3h: tags vendored and never recorded

The listing (the audit's walk plus the CLAUDE.md rolls, against the folder names under `docs/revendor/`) prints
`v1.131.1`: vendored by `516469c` with no bundle. One consolidated span bundle is written beside this one,
`docs/revendor/2026-12-13-v1.131.1-v1.131.1/` (one tag).

## 3i: the icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` returns line 62, the next non-blank line after the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` Kept as
written: this range adds library-drawn names only for surfaces this addon does not wire (the stock minimize mark's
`minimise`/`expand` for `W.Fold` and HeaderButtons, which need Widgets), and no adoption draws a new name. No split
is needed. There is no `LibKa0s sounds:` line, so the prune removes every Callout sound pack, as before.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds
`tests/test_mediasetup.lua:82` and `:109`, which check only the declared and drawn names, and comments at
`tests/test_libka0s.lua:202` and `tests/test_mediasetup.lua:11`, as before. **Blockers: none.**
`grep -rn '__releaseChrome'` finds only a history comment at `tests/test_panels_page.lua:527`.
