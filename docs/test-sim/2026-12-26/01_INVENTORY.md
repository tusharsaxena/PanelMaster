# Test and sim mode re-look, 2026-12-26: the inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0), read-only on addon code, run on
branch `feat/2026-12-26-release` at `0b84ca3`. The owner's request (2026-12-26): *"regenerate test/sim
mode data for all addons in the roster"*, ahead of a release of every addon.

**What Panel Master's preview is.** The unlock view of the player's own panels (preview-mode, the
player-authored display and the test-mode *Exception*): each panel drawn with its edit chrome (the
outline, the name label, the drag), *Lock frame* the switch, and on a profile with no panels one chat
line naming the verb that creates the first (`NS.Slash.NO_PANELS_LINE`). There is no sample data set,
and the standard rules out inventing one; there is no simulator. "Regenerating the test data" here
means re-checking what the unlock view draws against what changed.

**What changed since the last re-look.** The last deep re-look is `docs/test-sim/2026-12-16/` (TS2,
executed 2026-12-17: TS-1 to TS-5 done, no carry-overs). Since `2.1.0` (`d11cddf`), `git log` on
`core/ modules/ settings/ locales/ defaults/`:

| Batch | Commits | Player-visible change | Reaches the unlock view? |
|---|---|---|---|
| Perf, loads and windows | `38ef614` … `152684f` PL-R | **STEP: a repaint the player causes over more than 15 panels runs a step a frame** (`modules/Canvas.lua` `Canvas:RenderAllSoon`, `renderStep`, `prepareRun`; `C.RENDER_STEP_ABOVE = 15`, `C.RENDER_STEP_MAX = 8`, `core/Constants.lua:157-158`), **including the unlock** (`modules/Unlock.lua:457` `U:SetUnlocked` → `RenderAllSoon`); the Panels page's first show and kept tab bodies (settings only); the artwork list cached; timing lines | **Yes**: an unlock or a lock over more than 15 panels draws or clears the edit chrome over several frames |
| IR run | `4783891` IR-R | `/pm diagnostics` fills a step a frame | No |
| Re-vendors and doc runs | v1.137.0 … v1.142.0, std v2.136.0 … v2.140.1, SD-FIN-10, README | No change to the unlock view | |

What stays one frame on purpose (the `Canvas.lua` header of the stepped repaint): the loading screen's
repaint, the stand-up and the stand-down, and the combat edges (`RenderForCombat`, `U:LockForCombat`
`:547`). A one-frame `Canvas:RenderAll` cancels a run under way (`Canvas.lua:1049-1051`).

## Inputs read

| Input | What was read |
|---|---|
| The standard | `standards/STANDARDS.md` **v2.142.0 (2026-12-26)**, from the sibling `../WowAddonStandards`, clean, HEAD `10ff37b` equal to `git ls-remote origin master`. `preview-mode` read whole (the player-authored display paragraph, the *Exception*, *Placement outranks a visibility rule*, the fade, *Kept current at every release* and its player-authored paragraph) |
| The Sim document | Not used: no simulator |
| Deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`: none covers the unlock view or the stepped repaint |
| Last re-looks | `docs/test-sim/2026-12-16/`, `2026-12-14/`, `2026-12-09/`: all rows executed, smoke signed |
| Clients | `roster_clients.py PanelMaster` → **`retail+forever`** |

## 1.1 What the addon draws (the rows this re-look adds)

### The unlock view at scale (PL-R STEP)

| Row | State | Source |
|---|---|---|
| U1 | `/pm unlock` (or *Lock frame* unticked, the launcher, the picker's eye) over 15 panels or fewer: every outline in the caller's frame | `U:SetUnlocked` → `RenderAllSoon` → `RenderAll` |
| U2 | **Over more than 15 panels: no outline in the caller's frame, every outline after the steps** (8 panels a step, about 5 ms) | `RenderAllSoon`, `renderStep` |
| U3 | **A lock while the unlock run is under way** (`/pm lock` a frame later): the run starts over from the record list, and no panel is left outlined or draggable | `U:SetUnlocked(false)` → `RenderAllSoon` (`prepareRun` restarts the run) |
| U4 | **Combat starting while the unlock run is under way**: `U:LockForCombat` clears the unlock, holds it for the combat exit and repaints in one frame, which cancels the run; nothing left outlined in combat; the hold replays at `PLAYER_REGEN_ENABLED` | `Unlock.lua:547-564`, `Canvas.lua:1051` |
| U5 | **A stand-down while the unlock run is under way**: nothing drawn, no outline | the stand-down's one-frame repaint |
| U6 | A per-panel unlock (the editor's row) renders that panel only, unstepped | `U:SetPanelUnlocked` → `Canvas:Render(id)` |

### Event-driven features in the focus

U4 (combat during the run) and U5 (a stand-down during it). No simulator; a case can drive both.

## 1.2 The inventory of test and sim data

Discovery re-run; unchanged since 2026-12-16.

- **A. Test mode.** None separate: the unlock view is the test mode (the *Exception*), *Lock frame* its
  switch, through the one handler `U:SetUnlocked` (`/pm unlock`, `/pm lock`, the Master-controls row,
  the launcher's *Locked* entry, the skin picker's eye). The empty-profile line on an applied unlock
  (`Unlock.lua:479`, `owesEmptyLine`).
- **B. The unlock preview.** As A: `U:Decorate` (overlay, outline, name label, drag), `U:StripOverlay`
  on lock, the fade (`Canvas.RestingAlpha`'s unlocked branch, TS2).
- **C. The simulator.** None.
- **D. One-shot previews.** The skin picker enters the unlock view quietly (`U:Quietly`). The showcase
  deck.
- **E. Sample people.** None.
- **F. Suites.** `tests/test_unlock.lua`, `test_skin_unlock.lua`, `test_disabled.lua`, `test_fade.lua`,
  `test_canvas.lua`'s stepped-repaint block (`:480-600`: many panels render none in the caller's frame
  and all in steps, few stay one frame, a create, a per-id render before the first step), `tests/perf.lua`
  (`unlockFirst40`, `unlockFirstSteps40`, `unlockAgain40`). **The stepped block counts renders; no case
  asserts the edit chrome after a stepped unlock, or that a lock, combat or a stand-down during the run
  leaves none.**
- **G. Smoke rows.** **FRAME-38** (20 panels: every outline appears within a blink), **FRAME-39** (15 or
  fewer stay one frame), **STATE-8** (a disable during a stepped repaint): owner reported pass
  2026-12-25 (`56c4cac`). No row for a lock or combat during the run (combat cannot be timed into a
  three-frame run by hand).
- **H. Docs.** `docs/scope.md`, `docs/rendering.md`, `docs/slash-dispatch.md`, README Usage.

## 1.4 The client split

Both clients, one code path; the stepped run uses `LibKa0s-Stepper-1.0` and `C_Timer.NewTimer` on both
(without either it repaints in one frame). Currency: satisfied, not skipped. The unlock view names no
game content (preview-mode, *Kept current*, the player-authored paragraph); the TOC reads
`## Interface: 120107, 16001`, unchanged since 2026-12-16.

## 1.5 Secret values and combat

The unlock view refuses combat (an unlock asked in combat is held; one made before the pull is locked
and held by `U:LockForCombat`). No value the view draws is secret. The new combat-and-stepping edge is U4.

## 1.7 The baseline

`ka0s-bounded luacheck .`: 0 warnings / 0 errors in 98 files. `ka0s-bounded lua tests/run.lua --jobs
auto`: Retail **1351 passed, 0 failed, 1 skipped** (1352); `KA0S_KIT_CLIENT=forever`: **1351 passed, 0
failed, 1 skipped** (1352). Green (the 2026-12-16 side finding about a Forever `--jobs auto` shard
failure in `tests/test_launcher.lua:348` did not reproduce).
