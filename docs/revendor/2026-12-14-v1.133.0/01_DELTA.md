Delta: LibKa0s v1.132.0 -> v1.133.0

# 01 Delta

Written 2026-12-14, before the copy, as the PanelMaster item (RV133-PM) of the M6 minimize rollout of the 2026-12-13
issue batch (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`, branch
`feat/2026-12-13-issue-batch`). It covers Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0),
with no owner interview. The payload comes from the tag, never the sibling tree:
`git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools` (tag commit `3607ab4c`,
`git -C ../LibKa0s rev-parse v1.133.0`). The tag is local only (`git -C ../LibKa0s ls-remote --tags origin v1.133.0`
prints nothing). `<scratch>/tools/prune-icons.lua` is present, so the declaration-aware steps apply.

## Step 0: pre-flight

Run for this addon only. The newest single-tag bundle is `docs/revendor/2026-12-13-v1.132.0/`; its line 1 says base
v1.131.1, and the provenance line before its re-vendor commit `bca22b9` (`git show bca22b9^:CLAUDE.md`) names
v1.131.1. **ok**, no base correction.

## 3a: claimed version, and the base

`grep -n '[Bb]undles' CLAUDE.md` returns line 61, v1.132.0. The last payload commit
(`git log -1 --format=%H -- libs/LibKa0s tests/_kit`) is `bca22b9` ("RV-PM: re-vendor LibKa0s v1.132.0"), whose
CLAUDE.md names v1.132.0. They agree. **Base v1.132.0.** `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` lists
four LK-139 commits (`183b1cdf` characterization, `cd765532` the fold, `39231f1e` the release, `07813e50` the release
record). `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit` names one file:
`LibKa0s/DebugLogWindow.lua` (93 insertions, 10 deletions).

## 3b: actual version

The vendored minors are those of v1.132.0 (the vendor gate was green at `bca22b9`); claim and bytes agree.

## 3c: per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml`, rows that differ only:

| File | Old | New |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR = 5` | 6 |

`LibKa0s-DebugLog-1.0` key 24.17.2.5 -> 24.17.2.6. No file added, no major new, no `NEEDS_*` floor rises. No skew.

## 3d: both diffs, before the copy

`diff -rq --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s`: `DebugLogWindow.lua` differs; every
other line is `Only in <scratch>` for the undeclared icons, icon-set folders and Callout sounds (the declaration
working). Nothing is `Only in libs/LibKa0s`. The kit is identical to the tag's (revision 75 both sides).

## 3e: consumption map

Unchanged from the v1.132.0 bundle: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Skin, Options,
Slash, Schema, and Widgets for its frame picker (PM-13). The one moved file belongs to `DebugLog`, which this addon
consumes (`core/DebugLogSetup.lua`).

## 3f: kit revision

`Kit.VERSION = 75` in both `tests/_kit/framework.lua:20` and the tag's. Both payloads are still copied whole in one
commit.

## 3g: contract delta

Read `git -C ../LibKa0s diff v1.132.0 v1.133.0 -- LibKa0s/DebugLogWindow.lua`, the CHANGELOG v1.133.0 block and
`docs/api/DebugLog/version-24.17.2.6-docs.md` against `version-24.17.2.5-docs.md`. No member this addon supplies moves
(`core/DebugLogSetup.lua` passes `name`, `addonName`, `onSettings`; no `makeCloseButton`). What moves under an
unchanged signature:

- **The title bar (blocker, a byte pin).** The console's title bar is now Copy | Clear | minimize | settings | close.
  `titleBarOffsets` gain `minimize = -54`, and Clear and Copy move one slot in (-54 to -78, -78 to -102; CHANGELOG
  v1.133.0 *What a consumer owes* names this addon's `tests/test_libka0s.lua`). Fixed in the re-vendor commit: the
  case re-pins Clear -78 and Copy -102, adds the minimize mark at -54, and its comment's word-fallback figure moves
  from -102 to -126 (a 42-wide Clear at -78), so the case still tells the icon pitch from the words.
- **Two library-drawn icon names the CHANGELOG does not list (blocker, the declaration).** The minimize mark draws
  `minimise` while expanded and `expand` while folded (`libs/LibKa0s/WidgetsHeader.lua`'s `btn:SetMinimized`, art
  through `artOf` -> `Media.Icon(owner, name)`), with the console's `addonName` as owner. Under this addon's list
  declaration both would be pruned, and a pruned icon still answers a path, so the mark would draw blank (the tag's
  `docs/releasing.md`, *Library-drawn icons are the host's to declare*). The tag's table and `VendorSync.LIBRARY_MARKS`
  do not name them, so the vendor gate would stay green on a blank mark; this addon's own
  `tests/test_mediasetup.lua` DRAWN list is what holds it. Fixed in the re-vendor commit: both names join the
  `LibKa0s icons:` line and DRAWN (fourteen names), and `CLAUDE.md` and `tests/test_mediasetup.lua` are waived for
  `minimis` in `tests/prose_waivers.lua`, because the catalog's name is the library's spelling.
- `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds only the comment at `tests/test_libka0s.lua:672`.
- No suite pins `MODULES.DebugLogWindow` (`grep -rn DebugLogWindow tests --include='*.lua' | grep -v _kit` finds only
  a comment).

**Blockers: two, both fixed in Step 4's commit.**

## 3h: tags vendored and never recorded

v1.132.0 has its bundle (`docs/revendor/2026-12-13-v1.132.0/`) and v1.131.1 its span bundle. Nothing unrecorded; no
span bundle.

## 3i: the icon declaration

`CLAUDE.md:62`, directly under the provenance line. Updated, as decided in this run (the batch's M6 item, no
re-ask), to: `chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset,
settings, volume-high.` Evidence for the two new names: `libs/LibKa0s/DebugLogWindow.lua:262` (`minimize = spec.fold
and { fold = spec.fold, ... }`) and `libs/LibKa0s/WidgetsHeader.lua:351-362` (`expand` / `minimise` art). Hand lists
have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's
in-client smoke (DIAG-32) is the backstop. No provenance split is needed.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds only
`tests/test_mediasetup.lua`, which checks declared and drawn names. **Blockers: none.** `__releaseChrome`: only a
history comment.
