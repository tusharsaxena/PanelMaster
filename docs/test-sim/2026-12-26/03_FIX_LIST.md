# Test and sim mode re-look, 2026-12-26: the fix list

Phase 2a. Cells are `02_COVERAGE.md`'s. Both clients.

**Status: proposed, awaiting the owner's rulings.** Nothing is approved; Phase 2 has not run.

**In one line:** Panel Master's preview is the unlock view of the player's own panels, with no sample
data to regenerate and no simulator; it is current (no game content, nothing in it changed since TS2
but when the chrome lands). The release's stepped repaint adds **one row**: a pin on the unlock run's
mid-run edges.

**No P1, no P2.** No marker, refusal, fidelity or currency finding; the unlock view draws every state the
release adds, and FRAME-38, FRAME-39 and STATE-8 (signed 2026-12-25) check it in game.

## The rows

### TS-1 (P3): pin the stepped unlock's edit chrome and its three mid-run edges

- **Closes.** U2's chrome pin, U3, U4, U5 on the case column.
- **Evidence.** Since PL-R STEP an unlock over more than 15 panels is a `LibKa0s-Stepper-1.0` run
  (`modules/Unlock.lua:457` `U:SetUnlocked` → `Canvas:RenderAllSoon`, `modules/Canvas.lua`'s
  `renderStep`, 8 panels a step). `tests/test_canvas.lua:518`, `:553` count `Canvas:Render` calls per
  frame; none checks the overlay, outline and armed drag on every panel at the run's end, or what a lock
  (`prepareRun` restarting), combat (`U:LockForCombat` `:547`, whose one-frame `RenderAll` cancels the
  run at `Canvas.lua:1051`) or a stand-down (`NS.StandDown` `core/LifecycleSetup.lua:106-110`) leaves
  when it lands mid-run. A step that outlined a panel after combat had locked it would be a draggable
  frame in a fight, and nothing would go red.
- **Fix kind.** Suite-only cases.
- **Files.** `tests/test_unlock.lua` (the unlock's chrome contract lives there; seed with
  `C.RENDER_STEP_ABOVE + 5` panels as `test_canvas.lua`'s `seedPanels` does, drained with
  `T.mocks.__fireTimers()`).
- **Characterization tests.**
  1. "Unlock among many panels: no outline in the caller's frame, every panel outlined and draggable
     after the steps". `-- red under:` a `renderStep` that stops at `C.RENDER_STEP_MAX` without
     rescheduling.
  2. "Unlock among many panels: a lock, combat start or stand-down one step into the run leaves no
     panel outlined or draggable, then or after the timers drain"; three halves (`U:SetUnlocked(false)`,
     `U:LockForCombat()` with `InCombatLockdown` true, `NS.StandDown()`), each after one
     `__fireTimers()`. `-- red under:` a `Canvas:RenderAll` that does not cancel the stepper (the
     remaining steps then re-render panels from a stale queue).
- **Smoke.** None new: FRAME-38 and STATE-8 check U2 and U5 in game; U3 and U4 cannot be timed into a
  three-frame run by hand.
- **Effort.** S (two cases on existing helpers).
- **Recommendation.** Take it (additive, on a feature this release adds).

## Side findings, reported and left alone

- **The diagnostics report reads `f:IsShown()` mid-fade** (carried from 2026-12-16; for
  `/dev-copilot:review`).
- **The 2026-12-16 Forever `--jobs auto` shard failure** (`tests/test_launcher.lua:348`) did not
  reproduce in this baseline (both profiles 1351 / 0 / 1). Nothing to carry.

## Upstream items

None. The Stepper's cancel and latch, the fader and the strip behave as documented.

## Deferred carry-overs

None. Every earlier row was executed and its smoke signed.

## Trade-offs, and the calls

| Trade-off | Call | Why |
|---|---|---|
| One data set against many states | No data, no state word | A player-authored display ships no samples, and the *Exception* allows no second switch |
| Overflow without noise | The "many panels" state is the player's own (16 or more panels); not sampled | Inventing panels is ruled out (2026-12-09) |
| Determinism | Unchanged | The cases drain the timers by hand |
| A scenario against a suite case | Cases | No simulator; the edges are frame-timed |
| Per-client | Both kit profiles | One code path |
| Test churn | Additive: two cases in `tests/test_unlock.lua`; the README badge and `docs/test-cases.md` move | |

## Open decisions (for the owner)

1. **TS-1**: take it now (recommended).
