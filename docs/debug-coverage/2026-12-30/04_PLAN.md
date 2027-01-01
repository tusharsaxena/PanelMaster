# Panel Master: debug coverage, plan, 2026-12-30

Status: closed

## The rulings

2026-12-31, by the owner: "yes, as recommended" to all ten, DC-1 to DC-10. The answers are in
`docs/pre-release-checklist/attempt.json`, under the `debug` step, with these ids.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:core/Database.lua:OnProfileReset` | yes | yes, 2026-12-31 | Reset all settings copies and compares nothing while logging is off; a reset with no snapshot still reports itself landed | none: no line changed | 6cfa473 |
| DC-2 | `DEBUG:unsafe:core/Database.lua:RunMigrations` | yes | yes, 2026-12-31 | a migration writes its summary only while logging is on; a copy and a reset name their act only while logging is on; no debug call turns a value to text before the gate | none: no line changed | 6cfa473 |
| DC-3 | `DEBUG:missing:modules/Canvas.lua:RenderAll` | yes | yes, 2026-12-31 | the repaint line says why each hidden panel is hidden; a stood-down repaint says so once | DIAG-37 | 57a8c45 |
| DC-4 | `DEBUG:missing:modules/PanelAttach.lua:Prepare` | yes | yes, 2026-12-31 | a panel says whether it is attached to its target, or why it waits, and four beside it | DIAG-37 | 6c11270 |
| DC-5 | `DEBUG:missing:diagnostics:panels` | no | yes, 2026-12-31 | the report says whether an attached panel's target is showing | DIAG-37 | 6c11270 |
| DC-6 | `DEBUG:missing:modules/Artwork.lua:resolve` | no | yes, 2026-12-31 | missing artwork is named once, by a repaint and never by the report | DIAG-38 | 5fc412a |
| DC-7 | `DEBUG:missing:settings/Slash.lua:CliNew` | no | yes, 2026-12-31 | a command of this addon typed without what it needs is one [Cmd] line, and three beside it | DIAG-38 | e3a1305 |
| DC-8 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | no | yes, 2026-12-31 | the skin picker says when it is held, shown and closed; a picker behind another addon's says it is queued | DIAG-38 | 972eee2 |
| DC-9 | `DEBUG:noise:modules/Unlock.lua:SetUnlocked` | no | yes, 2026-12-31 | an unlock and a lock are one line each, and a replayed hold still has its own | DIAG-38 | f7b491b |
| DC-10 | `DEBUG:missing:modules/Canvas.lua:Preview` | no | yes, 2026-12-31 | none: words only | none | c2e7125 |

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 155 | 153 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report, two panels | 61 | 62 |

The tests are the `trace:` cases of `tests/test_debug_trace.lua`. The after counts are the same session, from
`docs/debug-coverage/2026-12-31/02_COVERAGE.md`, which plays one step more (157 with it). DC-9 took away the second line of each lock and unlock, and the new
ones came from DC-4, DC-6, DC-7 and DC-8: a target frame's state, missing artwork, refusals that only chat had, and the skin
picker. The report's one more line is the library's, there before the fixes since the re-vendor of LibKa0s v1.151.0.
