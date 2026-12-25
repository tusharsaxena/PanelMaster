# Test and sim mode re-look, 2026-12-26: Phase 2b plan and ledger

Files 01 to 03 are frozen from approval on. Only this file's ledger moves.

## The approval

The owner asked for the test and sim data of every roster addon to be regenerated and said "use your
best judgement for this, dont wait for my approval". The run lead recorded the rulings in
Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`. For Panel Master the one row,
TS-1, is **Taken**. Nothing is deferred.

## Claude's calls in Phase 2b

1. **Where the cases live.** Both are in `tests/test_unlock.lua`, as the fix list says, with a local
   copy of `tests/test_canvas.lua`'s timer lender (`withSteps`). Each suite stands on its own under
   `--jobs`, so the helper is copied, not shared.
2. **The lock half is checked once the timers drain.** A lock is the player's own act, so its repaint
   is stepped like the unlock's, and the first step's panels keep their chrome for the few frames until
   the run reaches them. That is the documented design (modules/Canvas.lua's stepped-repaint comment),
   not a defect: nothing is in a fight. Combat and the stand-down are one-frame edges, so they are
   checked in their own frame as well as after the drain.
3. **The red-under is corrected.** The fix list named "a `Canvas:RenderAll` that does not cancel the
   stepper" for case 2. A mutation run on a scratch copy showed that this mutation does not turn the
   case red: each later step's `Canvas:Render` reads the live lock state, so the stale queue strips the
   panels it reaches. The case's `-- red under:` names the mutations that did turn it red on the
   scratch copy: `U:LockForCombat` or `NS.StandDown` repainting through the stepped `RenderAllSoon`,
   and a `U:SetUnlocked(false)` that does not repaint. Case 1 went red under the fix list's own
   mutation, a `renderStep` that stops without rescheduling. Both cases pass on the shipped code. They
   pin behavior that is already right.
4. **No smoke row.** As the fix list says: FRAME-38 and STATE-8 cover U2 and U5 in game, and U3 and U4
   cannot be timed into a three-frame run by hand.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | Done | the commit whose subject starts `TS3-1:` |

## Smoke rows this run owes or touched

None new, none amended, none cleared.

## Side findings, still left alone

- The diagnostics report reads `f:IsShown()` mid-fade (carried from 2026-12-16; for `/dev-copilot:review`).
