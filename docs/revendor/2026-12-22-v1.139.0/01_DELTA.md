Delta: LibKa0s v1.138.0 -> v1.139.0

Run `FU-RV-PanelMaster` of the cross-repo bundle `Ka0sAddonsCommonTasks/docs/2026-12-22-IR_FOLLOWUPS/`
(`03_SPEC.md` section 2), non-interactive: no interview, no GitHub issue.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: `CLAUDE.md:62` names v1.138.0.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit`: `3ea4c0b` (IR-RV-PanelMaster), whose line names
  v1.138.0; its parent named v1.137.0. Agrees with the claim.
- The vendored payload before the copy matched `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit` file by
  file (`diff -rq`: only the pruned icons, sounds and Forever files on the tag's side; kit identical).
  Claim and fact agree.
- Step 0 for this addon: newest single-tag bundle `2026-12-22-v1.138.0` states base v1.137.0; the
  provenance before `3ea4c0b` was v1.137.0. `ok`. No base correction.
- 3h: every tag vendored since the store's first bundle is recorded; no span bundle.
- Source: `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools` (local tag only, not yet pushed).
- `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0`: 9 commits, `FU-LK-VB` through `FU-LK-REL`.

## Per-file minors (3c)

From the tag's `LibKa0s/LibKa0s.xml`, every file whose minor moved (others unchanged):

| File | old | new |
|---|---|---|
| TooltipBlock.lua | 4 | 5 |
| TooltipBlockRoles.lua | 1 | 2 |
| WidgetsReorder.lua | 8 | 9 |
| WidgetsReorderPool.lua | 1 | 2 |
| WidgetsVirtualBand.lua | 1 | 2 |
| ExportWindow.lua | 3 | 4 |
| ExportChat.lua | new | 1 |
| OptionsTabbed.lua | 5 | 6 |

No cross-major skew: the whole folder was copied.

## Diffs (3d)

After the copy and before the prune, `diff -r --strip-trailing-cr` of both payloads against the extract
was empty in both directions. After the prune the only differences are the tag's undeclared icons and
sounds and the Forever files (`LibKa0s forever: no.`).

## Kit (3f)

`Kit.VERSION` 81 on both sides: the kit did not move in this range. It is still copied whole, with the
library, in the same commit.

## Consumption (3e)

Lookups outside `libs/` and `tests/`: Bus, Compat, Widgets (core/Compat.lua), Core, DebugLog, Env,
Launcher, Lifecycle, Media, Skin, Stepper (core/*Setup.lua), Options, Schema, Slash (settings/).
Of the moved majors, this addon consumes Options and Widgets. It does not call `W.ReorderPool`,
`W.VirtualBand`, TooltipBlock or Export (`grep -rnE 'Reorder|VirtualBand|TooltipBlock|ExportWindow'
core settings modules`: comments only).

## Blockers (3g)

- **Options degraded stub: `KeepOwn` and `KeepDefer`.** OptionsTabbed minor 6 adds both public members
  (`LibKa0s/OptionsTabbed.lua:793` and `:842` at v1.139.0; CHANGELOG v1.139.0, *What a consumer owes*:
  "a degraded stub checked by `Kit.assertSurfaceParity` adds `KeepOwn` and `KeepDefer`"). The suite's
  `Parity: the Options seam's degraded surface matches the live one` went red after the copy (1350 passed,
  1 failed). Fixed in the re-vendor commit: `settings/OptionsSetup.lua` stub answers what the live
  members answer with no recorded body (KeepOwn false; KeepDefer a part that runs its fill, a no-op
  done, and false).
- No `__Attach*` call site in the addon's own code (one comment in `tests/test_libka0s.lua:672`). No
  other contract moved under a consumed surface.

## Icons (3i, 3j)

- Kept: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise,
  move, reset, settings, volume-high.` (`CLAUDE.md:63`) and `LibKa0s forever: no.` (`CLAUDE.md:64`).
- `lua <scratch>/tools/prune-icons.lua .`: the same 14 icons kept; the Forever files and
  `LibKa0sForever.xml` removed (7). The TOC lists `libs\LibKa0s\LibKa0s.xml` only.
- 3j: `tests/test_mediasetup.lua:110` opens files for declared names only; no blocker.
- No `__releaseChrome` mirror (`tests/test_panels_page.lua:527` is a history comment).
