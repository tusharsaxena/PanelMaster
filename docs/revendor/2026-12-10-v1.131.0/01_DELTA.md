Delta: LibKa0s v1.130.1 -> v1.131.0

# 01 Delta

Written 2026-12-10, before the copy, as the PanelMaster item (RV-PM) of the 2026-12-10 LibKa0s re-vendor and adoption
pass (Ka0sAddonsCommonTasks `docs/2026-12-10-V1131_REVENDOR/`, branch `feat/2026-12-10-v1131-revendor`). It covers
Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.15.0). The payload comes from the tag, never the
sibling tree: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools` (tag commit `1eb4f011`,
`git -C ../LibKa0s rev-parse v1.131.0^{commit}`; pushed: `git -C ../LibKa0s ls-remote --tags origin v1.131.0`
answers `503b26c7 refs/tags/v1.131.0`). `<scratch>/tools/prune-icons.lua` is present, so the declaration-aware steps
(3i, 3j, the prune, the credits) apply.

## Step 0: pre-flight

Run for this addon only. The newest single-tag bundle is `docs/revendor/2026-12-10-v1.130.1/`. Its line 1 says base
v1.130.0. The provenance line before its re-vendor commit `1f06b26` (`git show 1f06b26^:CLAUDE.md`) also names
v1.130.0, so the result is **ok** and there is no base correction.

## 3a: claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` returns line 61, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `1f06b26` (the v1.130.1
  re-vendor), and its CLAUDE.md names v1.130.1. The two agree. `git log --format='%h %s' 1f06b26..HEAD -- CLAUDE.md`
  lists no commit.
- `diff -rq --strip-trailing-cr` of the `v1.130.1` archive against both payloads matches the kit exactly; the library
  differs only by `Only in <scratch>` lines for the icons the declaration prunes and the Callout sound packs.

**Base v1.130.1.** `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` lists seven commits: `86dfe54f` (the merge of
v1.130.1's branch), `247cee3e` (PF-LK-01), `075790de` and `7b1687f1` (PF-LK-02), `75db4188` and `889da520`
(PF-LK-04), `034cfdcb` (the v1.131.0 release) and `1eb4f011` (its release record). Under the two payload folders,
`git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit` names four files, all under `LibKa0s/`:
`OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua` and `TooltipBlock.lua`. The kit does not change.

## 3b: actual version

The vendored minors (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`) are those of v1.130.1, so the
claim and the bytes agree.

## 3c: per-file minor delta

The loop over the 113 `.lua` files the tag's `LibKa0s/LibKa0s.xml` lists, printing only rows whose old and new
constant differ:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `MINOR = 2` | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 12` | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 2` | 3 |
| `Perf.lua` | `MINOR = 17` | 18 |

No file is new, no major is new (thirty-one majors, as at v1.130.1), and no `NEEDS_*` floor rises (CHANGELOG
v1.131.0: "No payload file is added, no major is new, and no `NEEDS_*` floor rises"). There is no cross-major skew
before or after the copy.

## 3d: both diffs, before the copy

- `diff -r --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s`: the four files of 3c differ in
  content, nothing else. `diff -r` (bytes) reports the same four files and nothing more, so no line-ending drift.
  Nothing is `Only in libs/LibKa0s`. The other 216 lines are `Only in <scratch>/LibKa0s/media/...`, the undeclared
  icons and icon-set folders and the Callout sound folder: the declaration working, not a fork. Nothing is to be
  deleted.
- `diff -r` of the tag's `testkit` against `tests/_kit`: empty, in content and in bytes.

## 3e: consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core settings --include='*.lua'` is unchanged from v1.130.1:
Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Skin, Options, Slash and Schema. Twelve majors consumed,
as `CLAUDE.md:46` states. Of 3c's moved files, only the two `OptionsSkinPicker*` files belong to a consumed major
(`Options`). `Perf` is declined (ratified, `CLAUDE.md:46`; there is no `tests/perf.lua`) and `TooltipBlock` is
vendored but not consumed.

## 3f: kit revision, and the pairing rule

`grep -n 'Kit.VERSION'` reads 74 in the tag's `testkit/framework.lua:20` and 74 in `tests/_kit/framework.lua:20`. The
kit is byte-identical at both tags. Both payloads are copied whole, which keeps the pairing rule satisfied by
construction.

## 3g: contract delta

The intersection of 3c's moved majors with 3e's consumed majors is `Options` (OptionsSkinPicker 13,
OptionsSkinPickerQueue 3). Read: `git -C ../LibKa0s diff v1.130.1 v1.131.0 -- docs/api/Options/` and the CHANGELOG
v1.131.0 block, *A skin picker closed with no choice leaves the client's default skin (PF-LK-04)*.

- What moved: every close the player makes (close control, Escape, Apply, the gear, *Apply to all*) now settles a
  store whose `spec.get` answers **no skin** on `Skin:DefaultSkin()`, applied and written through `spec.set`, after
  the put-back and before `onClose`. A stored skin, an absent or raising `get`, and `O.HideSkinPicker()` (the host's
  own close) are left alone. "No member moves." The CHANGELOG's *What a consumer owes*: nothing in code; a suite
  pinning `MODULES.OptionsSkinPicker` 12 or `MODULES.OptionsSkinPickerQueue` 2 re-pins.
- Bound to what this addon hands over: `NS.SkinPickerSpec()` (`core/SkinSetup.lua:343`) passes `get = NS.SkinChoice`,
  `set = NS.WriteSkinChoice`. `NS.SkinChoice` (`core/SkinSetup.lua:175-179`) always answers a skin: the stored
  `skin.skin`, else `NS.DEFAULT_SKIN`, and the same when the database is not up. So the new settle reads a skin on
  every close and writes nothing; the host never sees `spec.set` called by a plain close. `NS.HideSkinPicker`
  (`core/SkinSetup.lua:391`) calls `O.HideSkinPicker`, which the library marks quiet. Nothing here is wrong when the
  bytes land.
- Pins: `grep -rn 'MODULES\.\(OptionsSkinPicker\|OptionsSkinPickerQueue\|TooltipBlock\|Perf\)\|KIT_VERSION\|Kit.VERSION'
  tests --include='*.lua' | grep -v '/_kit/'` finds only `tests/test_harness.lua:220`, which compares
  `perf.MODULES.Perf` with `perf.MINOR` (self-relative, no pinned number). Nothing re-pins.
- `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds only the comment at `tests/test_libka0s.lua:670`.

**Blockers: none.**

## 3h: tags vendored and never recorded

Every tag this addon vendored has a bundle, the newest being `docs/revendor/2026-12-10-v1.130.1/` (Step 0 above, and
the v1.130.1 bundle's own 3h listing, which was empty one re-vendor ago; no re-vendor has landed since). No span
bundle is written.

## 3i: the icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` returns line 62, the next non-blank line after the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` It is kept as
written; this range moves no library-drawn surface and no adoption draws a new name. The provenance line already ends
its own line, so no split is needed. There is no `LibKa0s sounds:` line, so the prune removes every Callout sound
pack, as at v1.130.1.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds
`tests/test_mediasetup.lua:82` and `:109`, which check only the declared and drawn names, and comments at
`tests/test_libka0s.lua:202` and `tests/test_mediasetup.lua:11`, as at v1.130.1. None loops over the whole catalog.
**Blockers: none.** `grep -rn '__releaseChrome'` finds only a history comment at `tests/test_panels_page.lua:527`.

## Step 4: the copy, as it ran

- `cp -r <scratch>/LibKa0s/. libs/LibKa0s/` and `cp -r <scratch>/testkit/. tests/_kit/`; then, before the prune,
  `diff -r --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s` and `diff -r` of the tag's `testkit`
  against `tests/_kit` were both empty.
- `CLAUDE.md:61` rolled to v1.131.0 and `CLAUDE.md:46`'s payload sentence with it; `CLAUDE.md:62` kept.
- `lua <scratch>/tools/prune-icons.lua .` kept 14 files for the 12 declared icons and removed 5828 (213 Open Iconic,
  1435 Phosphor, 4180 Game-icons), and removed the 362 Callout sound files. `git status` then shows no net change
  under `libs/LibKa0s/media/`; the only payload changes are the four files of 3c.
- `OptionsFlow` report probe (the lead's "open every settings page headless" check): `ka0s-bounded lua -e
  "_G.geterrorhandler = <recorder writing to stderr>" tests/run.lua`, which renders every schema page and tab the
  suite builds. It recorded no flow report. Its one report is the Skin seam one the v1.130.0 bundle already named
  (`LibKa0s-Skin-1.0 SkinAce`, `SkinPaint.lua:210`, a mock widget in the Profile panel case without the color setter
  the painter calls), which predates this range. `grep -rn 'subgroup *=' core modules settings` finds nothing.
