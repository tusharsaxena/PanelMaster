Delta: LibKa0s v1.135.0 -> v1.137.0

Run `PL-RV-PanelMaster` of the cross-repo bundle `Ka0sAddonsCommonTasks/docs/2026-12-19-PERF_LOADS_WINDOWS/`
(`M4_REVENDOR_STEP.md`), non-interactive: no interview, no GitHub issue.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: `CLAUDE.md:62` names v1.135.0.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `b294d82`; its `CLAUDE.md` names v1.135.0. Agrees.
- `diff -rq` of the v1.135.0 archive against the payload: the kit matches; `libs/LibKa0s` differs only by
  the undeclared icons and the Callout sounds the prune removes (no `LibKa0s sounds:` line means none).
  The minors are v1.135.0's. Claim and fact agree.
- Step 0 for this addon: newest single-tag bundle `2026-12-16-v1.135.0` states base v1.134.0; the
  provenance before `b294d82` was v1.134.0. `ok`. No base correction.
- Source: `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools` (tag commit `3a37d229`, local only).
- `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0`: 41 commits (v1.136.0 never vendored here; the
  range covers it). `git diff --stat v1.135.0 v1.137.0`: 207 files.

## Per-file minors (3c)

From the tag's `LibKa0s/LibKa0s.xml`, every file whose minor moved (others unchanged):

| File | old | new |
|---|---|---|
| Stepper.lua | new | 1 |
| ForeverDB.lua | 6 | 8 |
| ForeverDBCreatures.lua | new | 2 |
| ForeverDBLoad.lua | new | 1 |
| VerdictScore.lua | 1 | 3 |
| VerdictGear.lua | 2 | 4 |
| FeedPreview.lua | 3 | 4 |
| Skin.lua | 19 | 20 |
| Widgets.lua | 33 | 34 |
| WidgetsSearchBox.lua | new | 1 |
| WidgetsLoading.lua | new | 1 |
| WidgetsVirtualList.lua | new | 1 |
| DebugLog.lua | 25 | 26 |
| DebugLogDiagnostics.lua | 17 | 18 |
| DebugLogTiming.lua | new | 1 |
| Options.lua | 41 | 42 |
| OptionsTabbed.lua | 3 | 4 |
| OptionsScroll.lua | 13 | 14 |
| OptionsSkinPicker.lua | 14 | 15 |
| OptionsSkinPickerQueue.lua | 3 | 4 |
| OptionsMedia.lua | 5 | 6 |
| IconBrowserSources.lua | 1 | 2 |
| IconBrowser.lua | 5 | 6 |

No cross-major skew (whole-folder copy). One new major: `LibKa0s-Stepper-1.0` (32 majors, was 31).

## Diffs (3d)

Before the prune, `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract:
empty. After the prune, only `Only in <extract>/LibKa0s/media/icons…` and `…/media/sounds…` lines.

## Consumption (3e)

Host lookups (`core/`, `settings/`): Bus, Compat, Widgets, Core, DebugLog, Env, Launcher, Lifecycle,
Media, Skin, Options, Schema, Slash. Unchanged from v1.135.0. Moved and consumed: Skin, Widgets,
DebugLog, Options.

## Kit (3f)

`Kit.VERSION` 76 -> 78. Both payloads move together in one commit (the pairing rule).

## Contract delta (3g)

Read against `CHANGELOG.md` v1.136.0 and v1.137.0 *What a consumer owes* and the new API documents
(`docs/api/DebugLog/version-26.18.2.6.1-docs.md:53,74`,
`docs/api/Options/version-42.5.48.4.7.2.9.19.4.2.4.22.4.14.7.5.8.9.15.4.1.2.6.2-docs.md:35`).

- `W.SearchBox` debounces `onChange` (0.15 s): this addon builds no search box. No host change.
- `Skin:Repaint` paints only shown frames: no host `Repaint`, `OnLooksChanged` measuring pass or suite
  reading a hidden frame's paint after a switch. No host change.
- No `__Attach*` call in host code (`grep -rn '__Attach' --include='*.lua'` outside libs/_kit: none).

### Blockers (fixed in the re-vendor commit)

1. Kit suite inventory: `tests/_kit/test_foreverdb_loads.lua` arrived undeclared
   (`tests/_kit/framework.lua:929`, `inventory.lua:501`). Fix: declared in `tests/run.lua`.
2. DebugLog degraded-stub parity (`tests/_kit/asserts.lua:330`): `CancelReport`, `OpenTimer`,
   `TimingNote`, `TimingSection`, `Timings`, `WatchLongFrames` missing. Fix: empty-shape members in
   `core/DebugLogSetup.lua`'s library-absent stub.
3. Options degraded-stub parity: `ViewSwitch`, `ForgetTabs` missing. Fix: `settings/OptionsSetup.lua`'s
   stub (`ViewSwitch` runs the wrapped switch; `ForgetTabs` a no-op).

## Span (3h)

The vendored-versus-recorded listing printed nothing. No span bundle.

## Icons (3i, 3j)

`CLAUDE.md:63` `LibKa0s icons:` line kept unchanged (fourteen names; decided, no new library-drawn name:
the search box's clear mark draws `close`, already declared). No `LibKa0s sounds:` line (none).
The prune: `sounds none … kept 0 file(s), removed 362` plus the undeclared icons. 3j:
`tests/test_mediasetup.lua:110` opens declared names only; no whole-catalog loop. Hand lists have drifted
before (KickCD, WhatGroup); the owner's in-client smoke is the backstop.
