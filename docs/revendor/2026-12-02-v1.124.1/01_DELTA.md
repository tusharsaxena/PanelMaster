Delta: LibKa0s v1.124.0 -> v1.124.1

# 01 Delta

Written 2026-12-02, before the copy, by item RV1241-PM of Ka0sAddonsCommonTasks
`docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`. It covers Steps 0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.13.0). The hotfix adds no surface, so Steps 5 to 7 have nothing to work on and the bundle has no
02, 03 or 04 file. The payload comes from the tag, never the sibling tree:
`git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools` (tag commit `2189d2e0`, pushed).

## Step 0: pre-flight

The newest single-tag bundle is `docs/revendor/2026-12-01-v1.124.0/`. Its line 1 says base v1.113.0. The provenance
line before its re-vendor commit `ec346fd` (`git show ec346fd^:CLAUDE.md`) also names v1.113.0, so the result is
**ok** and there is no base correction.

## 3a: claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` returns line 61, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `ec346fd` (RV124-PM), and its
  CLAUDE.md names v1.124.0. The two agree. The one CLAUDE.md commit since (`1a8ee95`, SD124-PM) left the line alone.
- `diff -rq` of the `v1.124.0` archive against both payloads matches the kit exactly. The library differs only by the
  icons the declaration prunes and the Callout sound packs (`media/sounds/callout`), which no `LibKa0s sounds:` line
  declares.

**Base v1.124.0.** `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` lists six commits (two SD124-LK doc commits
and their merge, then the hotfix `19b18d98`, `e9592d61`, `b295f4e9` and its merge `2189d2e0`).
`git -C ../LibKa0s diff --shortstat v1.124.0 v1.124.1 -- LibKa0s testkit` reports 8 files changed, 63 insertions and
18 deletions, all under `LibKa0s/`.

## 3b: actual version

The vendored minors (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`) are those of v1.124.0, so
the claim and the bytes agree.

## 3c: per-file minor delta

The loop over the files the tag's `LibKa0s/LibKa0s.xml` lists, printing only the rows that differ:

| File | Old | New |
|---|---|---|
| `WidgetsDragPlace.lua` | `PLACE_MINOR = 1` | `PLACE_MINOR = 2` |
| `Feed.lua` | `LibKa0s-Feed-1.0`, 3 | `LibKa0s-Feed-1.0`, 4 |
| `FeedModel.lua` | `MODEL_MINOR = 5` | `MODEL_MINOR = 6` |
| `FeedRow.lua` | `ROW_MINOR = 4` | `ROW_MINOR = 5` |
| `FeedRowFit.lua` | `FIT_MINOR = 1` | `FIT_MINOR = 2` |
| `FeedInput.lua` | `INPUT_MINOR = 2` | `INPUT_MINOR = 3` |
| `FeedPreview.lua` | `PREVIEW_MINOR = 1` | `PREVIEW_MINOR = 2` |
| `Callout.lua` | `LibKa0s-Callout-1.0`, 6 | `LibKa0s-Callout-1.0`, 7 |

The version keys move to Widgets `31.4.7.18.3.8.8.7.3.2.2`, Feed `4.6.5.2.3.2` and Callout `7.1.1.6`. No file is
added or removed, and no `NEEDS_*` floor rises. There is no cross-major skew.

## 3d: both diffs, before the copy

- `diff -r --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s` shows content differences in exactly
  the eight files above, plus the undeclared icons and `media/sounds/callout` as `Only in <scratch>` lines. Nothing
  is `Only in libs/LibKa0s`, so nothing is to be deleted.
- `diff -rq` of the tag's `testkit` against `tests/_kit` is empty.

## 3e: consumption map

The lookups outside `libs/` and `tests/` are unchanged from v1.124.0: `core/BusSetup.lua:28` (Bus),
`core/Compat.lua:12` (Compat), `core/CoreSetup.lua:34` (Core), `core/DebugLogSetup.lua:22` (DebugLog),
`core/EnvSetup.lua:41` (Env), `core/LauncherSetup.lua:128` (Launcher), `core/LifecycleSetup.lua:70` (Lifecycle),
`core/MediaSetup.lua:42` (Media) and `core/SkinSetup.lua:95` (Skin), plus `settings/OptionsSetup.lua:26` (Options),
`settings/Slash.lua:517` (Slash) and `settings/Schema.lua:550` (Schema).
None of `Widgets`, `Feed` or `Callout`, the three majors that moved, is looked up by addon code; Widgets reaches the
addon only through the library's own Options pages and debug console.

## 3f: kit revision, and the pairing rule

`grep -n 'Kit.VERSION'` reads 68 in both the tag's `testkit/framework.lua` and `tests/_kit/framework.lua`. The kit
does not move. Both payloads are still copied whole, which keeps the pairing rule satisfied by construction.

## 3g: contract delta

The moved majors intersected with the consumed ones is empty, so no contract applies to this addon. For the record,
each change is private: every `finite` number reader now asks `issecretvalue` before it compares (the Aura Master
secret-anchor error that prompted the hotfix). No member, argument or return shape moved, and the API documents
add one new version file and members manifest per major (`git -C ../LibKa0s diff --stat v1.124.0 v1.124.1 -- docs/api`).
`grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds only a comment at `tests/test_libka0s.lua:670`.

**Blockers: none.**

## 3h: tags vendored and never recorded

Every tag the addon vendored since the store's horizon has a bundle; the newest, v1.124.0, is
`docs/revendor/2026-12-01-v1.124.0/`. No span bundle is written.

## 3i: the icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` returns line 62, the next non-blank line after the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` It is kept as
written; the hotfix draws no new mark. The provenance line already ends its own line, so no split is needed. There is
no `LibKa0s sounds:` line, so the prune removes every Callout sound pack, as at v1.124.0.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds
`tests/test_mediasetup.lua:82` and `:109`, which check only the declared and drawn names, and comments at
`tests/test_libka0s.lua:202` and `tests/test_mediasetup.lua:11`. None loops over the whole catalog. **Blockers:
none.** `grep -rn '__releaseChrome'` finds only a history comment at `tests/test_panels_page.lua:557`.

## Pins and doc lines

`grep -rnE 'PLACE_MINOR|DragPlace|31\.4\.7\.18|4\.6\.5\.2\.3|7\.1\.1\.[0-9]|Feed-1\.0|Callout-1\.0|Widgets-1\.0' tests`
outside `tests/_kit/` finds no test pinning a Widgets, Feed or Callout minor or key. The doc lines that state the
bundled version as current are `CLAUDE.md:46` (the payload the twelve adopted majors are counted in) and the
provenance line `CLAUDE.md:61`; both roll to v1.124.1. `CLAUDE.md:58` and `docs/testing.md:202` and `:206` record
what the v1.124.0 re-vendor did and stay as written.
