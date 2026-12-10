Delta: LibKa0s v1.130.0 -> v1.130.1

# 01 Delta

Written 2026-12-10, before the copy, as the PanelMaster re-vendor of the 2026-12-10 side-findings run (branch
`feat/2026-12-10-side-findings`). It covers Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1).
The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools`
(tag commit `0fb3ee3e`, `git -C ../LibKa0s rev-parse v1.130.1^{commit}`; pushed: `git -C ../LibKa0s ls-remote --tags
origin v1.130.1` answers `871239e8 refs/tags/v1.130.1`). `<scratch>/tools/prune-icons.lua` is present, so the
declaration-aware steps (3i, 3j, the prune, the credits) apply.

## Step 0: pre-flight

Run for this addon only. The newest single-tag bundle is `docs/revendor/2026-12-09-v1.130.0/`. Its line 1 says base
v1.129.0. The provenance line before its re-vendor commit `e742508` (`git show e742508^:CLAUDE.md`) also names
v1.129.0, so the result is **ok** and there is no base correction.

## 3a: claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` returns line 61, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `e742508` (the v1.130.0
  re-vendor), and its CLAUDE.md names v1.130.0. The two agree. `git log --format='%h %s' e742508..HEAD -- CLAUDE.md`
  lists no commit.
- `diff -rq` of the `v1.130.0` archive against both payloads matches the kit exactly. The library differs only by
  `Only in` lines for the icons the declaration prunes and the Callout sound packs (`media/sounds/callout`), which no
  `LibKa0s sounds:` line declares.

**Base v1.130.0.** `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` lists four commits: `97540632` (the merge of
v1.130.0's branch), `67f4cb8f` (kit revision 74), `8fbfb952` (the v1.130.1 release) and `0fb3ee3e` (its release
record). `git -C ../LibKa0s diff --shortstat v1.130.0 v1.130.1 -- LibKa0s testkit` reports 3 files changed, 36
insertions and 14 deletions, all three under `testkit/`.

## 3b: actual version

The vendored minors (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`, 113 constants) are those of
v1.130.0, so the claim and the bytes agree.

## 3c: per-file minor delta

The loop over the 113 `.lua` files the tag's `LibKa0s/LibKa0s.xml` lists, printing only rows whose old and new
constant differ, prints nothing. **No LibStub minor moved**, no file is new, no major is new (thirty-one majors, as
at v1.130.0), and no `NEEDS_*` floor rises (CHANGELOG v1.130.1: "every file at its v1.130.0 minor"). There is no
cross-major skew before or after the copy.

## 3d: both diffs, before the copy

- `diff -r --strip-trailing-cr` and `diff -rq` of the tag's `LibKa0s` against `libs/LibKa0s`: no `differ` line and
  nothing `Only in libs/LibKa0s`. The only lines are `Only in <scratch>/LibKa0s/media/icons` (215, the undeclared
  icons and icon-set folders) and `Only in <scratch>/LibKa0s/media/sounds` (1, `callout`). That is the declaration
  working, not a fork. Nothing is to be deleted.
- `diff -rq --strip-trailing-cr` and `diff -rq` of the tag's `testkit` against `tests/_kit`: `README.md`,
  `framework.lua` and `run-automated-tests.sh` differ, identically under both, so the difference is content, not
  line endings. No kit file is new or removed.

## 3e: consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, outside `libs/` and `tests/`, is
unchanged from v1.130.0: `core/BusSetup.lua:28` (Bus), `core/Compat.lua:12` (Compat), `core/CoreSetup.lua:34`
(Core), `core/DebugLogSetup.lua:22` (DebugLog), `core/EnvSetup.lua:41` (Env), `core/LauncherSetup.lua:128`
(Launcher), `core/LifecycleSetup.lua:70` (Lifecycle), `core/MediaSetup.lua:42` (Media), `core/SkinSetup.lua:95`
(Skin), `settings/OptionsSetup.lua:26` (Options), `settings/Slash.lua:563` (Slash) and `settings/Schema.lua:550`
(Schema). Twelve majors consumed, as `CLAUDE.md:46` states. No major moved a minor, so none of them is in range.

## 3f: kit revision, and the pairing rule

`grep -n 'Kit.VERSION'` reads 74 in the tag's `testkit/framework.lua:20` and 73 in `tests/_kit/framework.lua:20`.
Revision 74 changes one behavior, in `run-automated-tests.sh`: the perf suite counts and tables a scenario row wider
than five columns when every field from the third on is a number, and a five-column table renders byte for byte as
before (`docs/api/testkit/version-74-docs.md` at the tag, *What changed*). This addon has no `tests/perf.lua`
(`ls tests/perf.lua` fails; the `Perf` decline is ratified, `CLAUDE.md`), so its runner records perf as skipped at
both revisions and the change reaches nothing it measures. Both payloads are copied whole, which keeps the pairing
rule satisfied by construction.

## 3g: contract delta

No major moved a minor, so the intersection of 3c's moved majors with 3e's consumed majors is empty and no library
API document needs reading. The one moved contract is the kit's: `git -C ../LibKa0s diff v1.130.0 v1.130.1 --
docs/api/testkit/version-73-docs.md` only marks revision 73 superseded and adds *Moving to revision 74* ("Copy the
whole folder again. ... A suite pinning `KIT_VERSION` at 73 re-pins it at 74; nothing else moves."). The version-74
document states "no public member moves" and that `perf.json` is never read or rewritten by the runner.

`grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds only the comment at `tests/test_libka0s.lua:670`,
so the addon hands no member to a library call site in this range.

**Blockers: none.**

## 3h: tags vendored and never recorded

The listing (vendored tags since the horizon 2026-08-25, 80 of them, against the store's bundles) returns nothing:
every tag this addon vendored has a bundle, the newest being `docs/revendor/2026-12-09-v1.130.0/`. No span bundle is
written.

## 3i: the icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` returns line 62, the next non-blank line after the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` It is kept as
written; this range moves no library-drawn surface and no adoption below draws a new name. The provenance line already
ends its own line, so no split is needed. There is no `LibKa0s sounds:` line, so the prune removes every Callout sound
pack, as at v1.130.0.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds
`tests/test_mediasetup.lua:82` and `:109`, which check only the declared and drawn names, and comments at
`tests/test_libka0s.lua:202` and `tests/test_mediasetup.lua:11`, as at v1.130.0. None loops over the whole catalog.
**Blockers: none.** `grep -rn '__releaseChrome'` finds only a history comment at `tests/test_panels_page.lua:527`.

## Pins and hand-typed file lists

`grep -rn 'KIT_VERSION\|Kit.VERSION' tests --include='*.lua' | grep -v '/_kit/'` finds nothing, so no suite pins
revision 73 and nothing re-pins. The doc lines that state the bundled payload as current are `CLAUDE.md:46` (the
vendored v1.130.0 payload, now v1.130.1, still thirty-one majors) and the provenance line `CLAUDE.md:61`. The other
`v1.130.0` and `revision 73` mentions outside the frozen stores (`docs/settings-panel.md`, `docs/smoke-tests.md`,
`docs/module-map.md`, `docs/ARCHITECTURE.md:301`, `docs/testing.md:342`, source comments) date when a surface arrived,
and stay true.
