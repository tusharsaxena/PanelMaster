# Test and sim mode re-look, 2026-12-26: coverage and the standards check

Marks as the command defines them. The preview is the unlock view, so its column is `U`; there is no
test-mode data set and no simulator. Columns would pair Retail / Forever where a source can differ;
here none does (one code path, every case run under both kit profiles), so one mark stands for both.
Every older row keeps the mark the 2026-12-09, 2026-12-14 and 2026-12-16 matrices gave it.

## The matrix: the unlock view at scale

| Row | U | K | M | Note |
|---|---|---|---|---|
| U1 unlock over 15 or fewer, one frame | U | K:test_canvas "a repaint of few panels… stay in the caller's frame"; K:test_unlock (the chrome) | M:FRAME-39 | Covered |
| U2 unlock over more than 15: every outline after the steps | U | K:test_canvas "a repaint of many panels renders none in the caller's frame and all in steps" (render **counts** only); K:perf `unlockFirstSteps40` (budget) | M:FRAME-38 | Drawn and checked in game; **no case asserts the edit chrome** (overlay, outline, drag armed) on every panel after a stepped unlock |
| U3 a lock during the unlock run | U | **—** | **—** | `prepareRun` restarts the run from the record list; nothing pins that no panel stays outlined or draggable |
| U4 combat during the unlock run | n/a for the preview (it refuses combat) | **—** | **—** (a three-frame run cannot be timed by hand) | `U:LockForCombat`'s one-frame `RenderAll` cancels the run (`Canvas.lua:1051`); nothing pins that a later step cannot re-outline a panel in combat |
| U5 a stand-down during the unlock run | U | **—** | M:STATE-8 | `NS.StandDown` → `RenderAll` (cancels) → `Canvas:Disable` (`core/LifecycleSetup.lua:106-110`); in game only |
| U6 a per-panel unlock, unstepped | U | K:test_unlock | M:FRAME rows | Covered |

## Totals (rows of this bundle)

| | Rows | U | K only | `—` on the case column | n/a |
|---|---|---|---|---|---|
| Unlock view at scale | 6 | 5 | 0 | **3 (U3, U4, U5); U2 counts only** | 1 (U4 for the preview itself) |

The same on Retail and WoW Forever.

## Event-driven features with no scenario step

U4 (combat starting mid-run) and U5 (a stand-down mid-run). No simulator; a case is the pin for both,
and STATE-8 already checks U5 in game.

## The standards check (v2.142.0)

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, the player-authored display: the player's own content with its edit chrome, no made-up samples, and the empty case said in one line naming the creating verb | Unchanged: `U:Decorate`, `NO_PANELS_LINE` on an applied unlock (`Unlock.lua:479`) | Compliant |
| preview-mode, the test-mode *Exception*: the unlocked view is the test mode and *Lock frame* its switch; no second switch; the lock verbs take no state | Unchanged; the stepped repaint changes when the chrome lands, not how it is switched | Compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | Unchanged (TS2 and 2026-12-14 pins) | Compliant |
| preview-mode, *A display fades in and out* (#134) | Unchanged; a stepped unlock fades each panel in as its step reaches it, through the same `Decorate` path | Compliant |
| preview-mode, *MUST NOT hand an invented id to the client* | No game content | n/a |
| preview-mode, *Sample characters*; the simulator | None | n/a |
| *Kept current at every release*: Coverage (the edit chrome and the empty-state line) | The unlock view draws every new state; three mid-run edges of the stepped unlock (a feature this release adds) have no case | TS-1 (depth) |
| *Kept current*: Currency | Satisfied: the preview names no game content | Current |
| *Kept current*: Fidelity | The edit chrome still drives the current render path (`Canvas:Render` → `U:Decorate`), every switch surface still reaches `U:SetUnlocked` | Current |
| testing, *a test that cannot fail* | `test_canvas`'s stepped cases count `Canvas:Render` calls; a `Decorate` that read a stale unlock flag mid-run would still pass them | TS-1 |
