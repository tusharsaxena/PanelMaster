Delta: LibKa0s v1.129.0 -> v1.130.0

# 01 Delta

Written 2026-12-09, before the copy, as the PanelMaster re-vendor of the 2026-12-09 addon polish
(Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, P4 follow-up). It covers Steps 0 to 4 of
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1). The payload comes from the tag, never the sibling tree:
`git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools` (tag commit `b59690cd`, pushed:
`git -C ../LibKa0s ls-remote --tags origin v1.130.0` answers).

## Step 0: pre-flight

The newest single-tag bundle is `docs/revendor/2026-12-08-v1.129.0/`. Its line 1 says base v1.124.1. The provenance
line before its re-vendor commit `796f205` (`git show 796f205^:CLAUDE.md`) also names v1.124.1, so the result is
**ok** and there is no base correction.

## 3a: claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` returns line 61, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `796f205` (RV-PanelMaster), and
  its CLAUDE.md names v1.129.0. The two agree. `git log --format='%h %s' 796f205..HEAD -- CLAUDE.md` lists no commit.
- `diff -rq` of the `v1.129.0` archive against both payloads matches the kit exactly. The library differs only by the
  icons the declaration prunes and the Callout sound packs (`media/sounds/callout`), which no `LibKa0s sounds:` line
  declares.

**Base v1.129.0.** `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` lists 26 commits (two merges among them; the
first eight are the v1.129.0 branch's post-tag census and review commits, then LG-01 to LG-13 and LG-REL).
`git -C ../LibKa0s diff --shortstat v1.129.0 v1.130.0 -- LibKa0s testkit` reports 18 files changed, 506 insertions and
82 deletions.

## 3b: actual version

The vendored minors (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`) are those of v1.129.0, so
the claim and the bytes agree.

## 3c: per-file minor delta

The loop over the files the tag's `LibKa0s/LibKa0s.xml` lists, printing only the rows that differ:

| File | Old | New |
|---|---|---|
| `Callout.lua` | `LibKa0s-Callout-1.0`, 7 | 8 |
| `WaypointArrow.lua` | `LibKa0s-WaypointArrow-1.0`, 3 | 4 |
| `Options.lua` | `LibKa0s-Options-1.0`, 40 | 41 |
| `OptionsWidgets.lua` | `WIDGETS_MINOR = 47` | 48 |
| `OptionsFlow.lua` | `FLOW_MINOR = 3` | 4 |
| `OptionsHeader.lua` | `HEADER_MINOR = 1` | 2 |
| `OptionsCompose.lua` | `COMPOSE_MINOR = 21` | 22 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 1` | 2 |
| `Sim.lua` | `LibKa0s-Sim-1.0`, 7 | 8 |
| `SimPanel.lua` | `SIM_PANEL_MINOR = 12` | 13 |
| `SimPanelRender.lua` | `RENDER_MINOR = 5` | 6 |

No file is new and no major is new, so the payload still carries thirty-one majors (`tests/majors.lua` at the tag).
`Schema.lua` and `SimTimeline.lua` change in comments only, so their minors stay. No `NEEDS_*` floor rises. The
consumer is behind on no file in a way the copy does not settle; there is no cross-major skew after it.

## 3d: both diffs, before the copy

- `diff -rq --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s` shows content differences in the
  eleven files above plus `Schema.lua` and `SimTimeline.lua`, and the undeclared icons and `media/sounds/callout`.
  Nothing is `Only in libs/LibKa0s`, so nothing is to be deleted.
- `diff -rq` of the tag's `testkit` against `tests/_kit` shows `README.md`, `framework.lua`, `prose_lists.lua`,
  `prose_selftests.lua` and `secrets.lua`. No kit file is new or removed.

## 3e: consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`
is unchanged from v1.129.0: `core/BusSetup.lua:28` (Bus), `core/Compat.lua:12` (Compat), `core/CoreSetup.lua:34`
(Core), `core/DebugLogSetup.lua:22` (DebugLog), `core/EnvSetup.lua:41` (Env), `core/LauncherSetup.lua:128`
(Launcher), `core/LifecycleSetup.lua:70` (Lifecycle), `core/MediaSetup.lua:42` (Media) and `core/SkinSetup.lua:95`
(Skin), plus `settings/OptionsSetup.lua:26` (Options), `settings/Slash.lua:528` (Slash) and
`settings/Schema.lua:550` (Schema). Of the moved majors only Options is looked up (Schema moved no minor). Callout,
WaypointArrow and Sim are not consumed; `tests/test_sample_names.lua:127` looks Sim up only to read its sample names.

## 3f: kit revision, and the pairing rule

`grep -n 'Kit.VERSION'` reads 73 in the tag's `testkit/framework.lua` and 72 in `tests/_kit/framework.lua`. Revision
73 arrives with this copy: `Kit.installSecretValue(env)` reaching the mock env, the new `Kit.installSecretType(env)`,
`Kit.expose` publishing the secret simulator (LG-12), and the prose gate skipping `docs/seed-research/`,
`docs/test-sim/` and `docs/settings-rework/` (LG-13). Both payloads are copied whole, which keeps the pairing rule
satisfied by construction. No suite here pins `KIT_VERSION` (below).

## 3g: contract delta

The moved major this addon looks up is Options. Read against the CHANGELOG block v1.130.0
(`git -C ../LibKa0s show v1.130.0:CHANGELOG.md`, each entry's *What a consumer owes*) and the two API documents
(`docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md` at v1.129.0 against
`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` at v1.130.0, 131 changed
lines):

- **`OptionsFlow` minor 4 (LG-09)** is the one change in this range that alters what an existing call does without a
  signature moving: a drawn row with no `subgroup` that follows a subsection in the same group is now reported through
  `geterrorhandler` (v1.130.0 document, *What changed at this version: a row with no subgroup after a subsection is
  reported*). The kit's mocks define no `geterrorhandler`, so the headless harness cannot see the report. Checked
  after the copy with a scratch probe that records `geterrorhandler` and renders every schema page and tab (result
  under *Post-copy checks*, below).
- `OptionsComposeMaster` minor 2 (LG-03): the composed *Test mode* row gains `default = false`. This addon passes no
  `testModePath` (`settings/Schema.lua:723`), so nothing it draws moves.
- `OptionsCompose` minor 22 (LG-04, LG-05): `spec.needs` and the Skin-tab location wording. This addon calls no group
  composer (`ColorPair`, `FontGroup`, `BorderGroup`, `BarGroup` and `PositionBlock` appear only in the degradation stub,
  `settings/OptionsSetup.lua:75-76`, `:138`), and no test or smoke row quotes the old wording
  (`grep -rn "Font outline setting" tests docs/smoke-tests.md` finds nothing).
- Options minor 41, `OptionsHeader` minor 2, `OptionsWidgets` minor 48: additive (`O.RefuseInCombat`,
  `PageHeader{ layout }`, `Section{ parent }`). Each leaves the old call unchanged.

No call moved under a host-supplied member: `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds only a
comment at `tests/test_libka0s.lua:670`.

**Blockers: one, predicted before the copy and fixed in the re-vendor commit.** Options minor 41 adds the public
instance member `O.RefuseInCombat` (`Options.lua`, the alias of `O.__combatRefused`; v1.130.0 document, *The instance
surface*, row `RefuseInCombat(kind, subject[, subject2])`). The Options degradation stub in
`settings/OptionsSetup.lua` mirrors the live surface, and `tests/test_surface_parity.lua`'s
"Parity: the Options seam's degraded surface matches the live one" compares member names, so it goes red after the
copy. The stub gains an inert `RefuseInCombat` that answers `false`: with no library there is no combat lock and no
notice to print, so nothing is refused, which is what the live member answers outside combat.

## 3h: tags vendored and never recorded

The listing (vendored tags since the horizon 2026-08-25 against the store's bundles) returns nothing: every tag this
addon vendored has a bundle, the newest being `docs/revendor/2026-12-08-v1.129.0/`. No span bundle is written.

## 3i: the icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` returns line 62, the next non-blank line after the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` It is kept as
written; nothing in this range adds a library-drawn mark to the surfaces this addon wires, and no adoption below
draws a new name. The provenance line already ends its own line, so no split is needed. There is no
`LibKa0s sounds:` line, so the prune removes every Callout sound pack, as at v1.129.0.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds
`tests/test_mediasetup.lua:82` and `:109`, which check only the declared and drawn names, and comments at
`tests/test_libka0s.lua:202` and `tests/test_mediasetup.lua:11`. None loops over the whole catalog. **Blockers:
none.** `grep -rn '__releaseChrome'` finds only a history comment at `tests/test_panels_page.lua:558`.

## Pins and hand-typed file lists

No suite outside `tests/_kit/` pins a moved minor, a module key or `KIT_VERSION`
(`grep -rn 'MODULES\.\|MINOR\|KIT_VERSION\|Kit.VERSION' tests --include='*.lua' | grep -v '/_kit/'` finds only
self-consistency checks such as `o.MODULES.Options == o.MINOR` at `tests/test_libka0s.lua:480`). The harness loads
the library from `libs/LibKa0s/LibKa0s.xml`, not from a hand-typed list. The doc lines that state the bundled payload
as current are `CLAUDE.md:46` (the vendored v1.129.0 payload, now v1.130.0, still thirty-one majors) and the
provenance line `CLAUDE.md:61`.

## Post-copy checks

- Both diffs after the whole copy, before the prune: `diff -r --strip-trailing-cr` and `diff -r` of the tag's
  `LibKa0s` against `libs/LibKa0s` are empty, and `diff -r` of the tag's `testkit` against `tests/_kit` is empty.
- `lua <scratch>/tools/prune-icons.lua .` kept 14 files for the 12 declared icons and removed 5828 (213 Open
  Iconic, 1435 Phosphor, 4180 Game-icons), and removed the 362 Callout sound files.
- The predicted blocker: `lua tests/run.lua` after the copy read 1233 passed, 1 failed, 1 skipped, the failure
  being "Parity: the Options seam's degraded surface matches the live one" (`RefuseInCombat is missing (live:
  function)`). Fixed in the re-vendor commit as stated in 3g.
- The `OptionsFlow` minor 4 probe: the runner copied to scratch with `_G.geterrorhandler` set to a recorder that
  writes every report to stderr, then the whole suite run (which renders the General page and its tabs). It
  recorded no flow report. Its one report comes from the Skin seam (`LibKa0s-Skin-1.0 SkinAce`, `SkinPaint.lua:210`) inside `tests/test_skinsetup.lua`, a mock widget without the color setter the painter calls, not from the flow engine; the harness never installs a `geterrorhandler`, so that report predates this range and is silent in the gate. The static read
  agrees: `grep -rn 'subgroup *=' core modules settings` finds nothing, and the library-composed rows
  (`OptionsComposeMaster.lua`, `OptionsAppearance.lua`, `OptionsKeybinds.lua`) carry no `subgroup` either, so no
  schema page here has a subsection for a later row to fall under. **No blocker.**
- The kit's revision-73 prose self-test adds one case (`test_prose.lua` 15 to 16), so the total moves from 1233
  to 1234; `docs/test-cases.md` is regenerated and the README badge follows.
