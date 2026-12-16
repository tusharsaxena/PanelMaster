# Test and sim mode re-look — 03 Fix list (2026-12-16)

Phase 2a. The cells under *Closes* refer to `02_COVERAGE.md`'s F5 matrix (the show and hide fade,
LibKa0s#98, FF-2). Every row below is on a feature this release changed since `2.0.0-release`, so
every row is **APPROVED** (see *Owner approval*).

**No P1.** There is no MUST finding on the preview surface (the fade is routed as the standard asks,
`02_COVERAGE.md`'s standards check), no fidelity break (no data set or step exists to go stale) and no
currency error (the fade names no game content).

## Owner approval

The owner's request, given to the run that started this re-look (2026-12-16), is: *"update test/sim
mode data (we'll be releasing changes soon) for all addons that support it"*. Under it, the run lead
approves:

- every P1 row (there are none);
- every P2 and P3 row that closes a gap on a feature changed since `2.0.0-release`: test-mode data,
  a held state word, a scenario or step, a characterization case, a smoke row or a doc line. Here
  that is the show and hide fade (FF-2), and the unlock view and attach as the fade changed them.

Rows only about older, unchanged features would be **DEFERRED** for the owner. This re-look found
none (see *Deferred*).

**What "test-mode data" means here.** Panel Master's preview is the unlock view of the player's own
panels (preview-mode, player-authored displays, the test-mode *Exception*). There is no sample data
set to grow and the standard rules out inventing one, and the release added no unlock state the view
fails to draw. So the request is carried out by pinning what the unlock view draws through the fader
(TS-1, TS-2), adding the in-game checks the fade still owes (TS-3, TS-4) and the doc (TS-5).

## The fix list

| ID | Priority | Status | Gap | Closes | Fix kind | Files | Characterization test (red without the fix) | Smoke row owed | Clients |
|---|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | **APPROVED** | `U:Decorate` shows a panel through the fader precisely so that an unlock arriving **during a fade-out** reverses it (its comment, `modules/Unlock.lua:278-280`). No case or smoke row does that: `tests/test_fade.lua:186` unlocks a panel whose fade-out has finished. standalone-windows, *Fading in and out*, Testing bullet: each routed toggle SHOULD carry a live case pressed inside a fade-out; the Enabled toggle has one (`:156`), the unlock view does not | F5-7 | **suite-only** case + **smoke** | `tests/test_fade.lua` | "Panels fade: unlocking mid fade-out reverses it, the panel stays with its outline". Live fade. A panel at 0.6, `enabled` false, `W.FadeStep(0.1)` (mid fade-out). `U:SetUnlocked(true)`: `W.FadeIsFading(f)` is `"in"`, alpha not reset to 0 or to 0.6 (it turns round from where it was). `W.FadeFinish()`: `f:IsShown()` true, alpha 0.6, the overlay's edges shown. Then `U:SetUnlocked(false)` and finish: hidden. `-- red under:` `U:Decorate`'s `NS.Compat.FadeSetShown(f, true)` replaced by a plain `f:Show()` (the running fade-out still hides the panel at its end, under the unlock view) | FADE-10: set **Fade-out duration** to 1, untick **Enabled** on FadeTest and, while it fades, `/pm unlock` → it turns round and fades back in with its outline and name, and stays. `/pm lock` → it fades out | R, F |
| TS-2 | P3 | **APPROVED** | A fade-in under the unlock view ends at `Canvas.RestingAlpha`, whose unlocked branch answers the panel's own opacity (`modules/Canvas.lua:658`). Without it, a *Fade unless hovered* panel that is hidden (disabled, or hidden by a visibility rule) while its reached fade alpha is low fades in under unlock to that faded rest, possibly 0, and stays there: a hidden panel is not tracked by the mouseover driver, so nothing lifts it to full. That is the one thing the unlock view exists to prevent (*you cannot place a panel you cannot see*). No case pins the branch: `:186` unlocks a non-mouseover panel, `:203` is locked. Nor is the per-panel unlock pinned through the fader | F5-8 | **suite-only** case + **smoke** | `tests/test_fade.lua` | "Panels fade: unlocking a hidden faded panel fades it in to its full opacity, globally and on its own". Live fade. A panel at `alpha` 1, `mouseover` true, `mouseoverAlpha` 0, settled at its faded rest (`f.__fadeAlpha` 0), then `enabled` false and finished. `U:SetUnlocked(true)`, `W.FadeFinish()`: alpha 1. Lock, finish; then `U:SetPanelUnlocked(rec.id, true)`, finish: alpha 1. `-- red under:` `Canvas.RestingAlpha` without its `NS.Unlock:IsPanelUnlocked` branch (the fade-in ends at 0) | FADE-11: a panel with **Fade unless hovered**, **Faded opacity** `0`, resting faded. Untick **Enabled**, then `/pm unlock` → it fades in to full with its outline, never to nothing. `/pm lock`, then the editor's per-panel unlock → the same | R, F |
| TS-3 | P3 | **APPROVED** | An attached panel now fades after its target hides or shows: the client's frame goes at once and the panel follows over **Fade-out duration**. It is the attach hide (#13) through the fade (FF-2), both new since the release, and the player sees it every time a bag or the character window closes. ATTACH-5 was written before the fade and asks only that the panel hides | F5-13 | **smoke** | `docs/smoke-tests.md` | none: the fade path is `applySpec`'s, pinned by `tests/test_fade.lua:115` and `:130`, and the hook's render by `tests/test_attach.lua` | ATTACH-17: attach a panel to `CharacterFrame` (open it with C first). Close the window → the panel fades out over about 0.2 s after the window is gone; open it → the panel fades in with it. Untick **Fade windows and displays** → closing and opening take the panel at once. **Fail:** a panel left over nothing, a pop with the fade on, or a fade with it off | R |
| TS-4 | P3 | **APPROVED** | FOREVER-17 runs FADE-1 to FADE-8 on Forever, so the delete at once and the combat-edge fade (FADE-9) and the new rows (FADE-10, FADE-11, ATTACH-17) have no Forever check. The code is one path, but the frame clock, the combat edge and the hook timing are the client's | F5-11, F5-12, and Forever for F5-7, F5-8, F5-13 | **smoke** | `docs/smoke-tests.md` | none | FOREVER-18: on the Forever client, run FADE-9, FADE-10, FADE-11, and ATTACH-17 with `ContainerFrame1` (the first bag, opened with B before typing the name) in place of `CharacterFrame` → as on Retail, with no Lua error | F |
| TS-5 | P3 | **APPROVED** | `docs/rendering.md` holds a panel's drawing decisions but describes only the mouseover fade (`:3-33`). It does not say that every show and hide goes through the fader, how the resting alpha is chosen (unlocked → own opacity, else the mouseover rest, else the spec's), that the mouseover driver and the fader take turns, what the unlock view does through the fader (fade in, fade out on lock, reversal mid fade-out), that an attached panel fades after its target, or that a delete is at once | (doc for TS-1 to TS-4) | **doc** | `docs/rendering.md` (a *Showing and hiding* paragraph beside the fade), `docs/smoke-tests.md` (index rows FADE-1 to 11, ATTACH-1 to 17, FOREVER-1 to 18; the FADE section's intro), `docs/test-cases.md` and the README Tests badge (regenerated: +2 cases, 1321 → 1323), `docs/testing.md` if a count moves | none | none | R, F |

**Test churn.** No existing case changes its expectation. TS-1 and TS-2 add two cases to
`tests/test_fade.lua` (13 → 15), so `docs/test-cases.md`, the README badge and any count in
`docs/testing.md` move. No signed smoke row changes: ATTACH-5 and FADE-7 keep their steps and their
sign-offs, and the new checks are new rows with blank Results.

## Trade-offs

- **One data set against many states.** There is no data set, and none is added. The unlock view
  already draws every state the fade adds; the gaps are pins and in-game checks, not drawing.
- **A held state word.** None: preview-mode's *Exception* gives the unlock view no second switch, and
  a fade is a transition, not a state a word could hold.
- **Overflow without noise.** Not applicable: the fade changes no amount.
- **Determinism.** The fader is time-driven and the cases step it with `W.FadeStep`; nothing random.
- **A scenario against a suite case.** No scenario (no simulator, and a step cannot enter combat or
  open a client window, `02_COVERAGE.md`). TS-1 and TS-2 are cheap cases on edge paths; TS-3 and TS-4
  are the in-game checks for what only the client shows.
- **Per client.** TS-1 and TS-2 run under both kit profiles. TS-3 is the Retail row and TS-4 its
  Forever pass, in the 2026-12-14 shape (a Retail series row and one FOREVER row that re-runs it).

## Claude's calls (open decisions, made by the run lead under the owner's request)

1. **Rows taken:** all five, TS-1 to TS-5. Every one is on the fade, which the release adds.
2. **No new data, state word or scenario.** Inventing sample panels stays ruled out (2026-12-09).
3. **Smoke IDs:** FADE-10, FADE-11 (the unlock view through the fader belongs with FADE-7),
   ATTACH-17 (with the attach rows), FOREVER-18. The index rows move to match.
4. **TS-2 covers both unlock routes in one case** (global, then per panel), because both read the
   same `IsPanelUnlocked` and the red-under mutation fails both halves.
5. **F5-10 (a re-render mid-fade) gets no smoke row.** It is pinned (`tests/test_fade.lua:216`) and
   reached in game inside FADE-4 and FADE-9; a row of its own would ask the tester to time a settings
   drag against a 0.2 s fade.
6. **The library-absent arm (F5-17) gets no row.** The DEGRADED rows already run the addon without the
   library, where a show is a plain `SetShown` as before the fade.

## Side findings (reported, left alone)

- **The diagnostics report reads `f:IsShown()` mid-fade.** `modules/Diagnostics.lua:228`, `:235`
  print `shown=` from `f:IsShown()`, which stays true until a fade-out's real `Hide`, and the live
  alpha against the spec's. A `/pm diag` taken within a fade reports `shown=true want=false` and an
  alpha mismatch for a panel that is on its way out. It is a report line, not a toggle, so it is not
  anti-pattern #134's toggle clause, but the line could read `NS.Compat.FadeIsFading` and say
  "fading out". For `/dev-copilot:review`.
- **An attached panel lingers over nothing for the fade-out.** By the fade rule every hide fades,
  and an attach hide is a visibility rule, so this is correct today. TS-3 lets the owner judge how it
  reads; an owner call to hide an attached panel with its target at once would be a standard
  question (standalone-windows, *Fading in and out*, *What fades*), not a local patch.
- **The CurseForge showcase deck** still shows no label, attached panel or fade (carried from
  2026-12-14; `/dev-copilot:wow-screenshot-showcase`'s job).

## Upstream items

- **Library (LibKa0s): none.** The fader, the kit's `W.FadeMode`/`W.FadeStep` and the Window tab
  rows did everything this re-look needed.
- **Standard: none new.** The two clarifications the 2026-12-14 bundle recorded (an editor's live
  preview on a player-authored display; attach's hide as a visibility rule) still stand as written
  there.

## Deferred

- **Carry-overs:** none. The 2026-12-09 and 2026-12-14 bundles' rows were all executed and their
  smoke rows signed (2026-12-10, 2026-12-16).
- **Older features:** none found. The whole-addon inventory (01, groups A to H) shows no change to
  the unlock view's older parts since 2026-12-14 other than its show going through the fader, which
  is TS-1 and TS-2.
