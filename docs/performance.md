# Performance

`documentation-§3` requires this page unconditionally — the question *"how much does this addon
cost?"* gets an answer whether or not a harness is wired.

**The answer is: the one in-combat path is two API calls per tracked panel at 10Hz, or every frame
for the 1 s at most that a mouseover fade is running, the panel count is set by the player and
defaults to none, and wiring a harness to bracket that is a cost the
measurement could not repay. That is a ratified deviation from `performance-§1`, decided
2026-08-25 — not a `performance-§12` exemption, which this addon does not qualify for.**

Until 2026-08-25 this page said "nobody has measured, and this addon is not entitled to skip
measuring", and no register row existed, so an audit re-filed `performance-§1` every cycle. That
was correct while the choice was unmade. It is recorded rather than deleted because the reasoning
below — why `§12` does not apply — is unchanged and still load-bearing.

## State: no harness, a ratified `§1` deviation, and still no `§12` exemption

| | |
|---|---|
| `libs/LibKa0s/Perf.lua` + `PerfPanel.lua` | **vendored** — the ship folder is copied whole, never partially (`library-stack-§7`, anti-pattern #48) |
| `core/PerfSetup.lua` | not present |
| `PanelMasterPerfDB` | not declared — the TOC declares one SavedVariables global, `PanelMasterDB` |
| `perf` slash verb | not registered. The verb stays **reserved** (`slash-commands-§2`) so it can never mean anything else here |
| `tests/perf.lua` | **present** since 2026-12-20: the offline frame-budget scenarios `performance-§13` asks of every window and settings page, which this row's deviation never covered (S-1 of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md`). See *Frame budgets* below |
| `docs/perf-analysis/` | not present |
| `performance-§12` exemption | **not claimed, and not claimable** — see below. The deviation below does not rest on it |
| `## Documented deviations` row | **present** since 2026-08-25, citing `performance-§1` directly |
| `suspend` / `resume` | **not a second mechanism.** `performance-§6`'s suspended arm is the `perf` hold on the one `LibKa0s-Lifecycle-1.0` latch (`core/LifecycleSetup.lua`). Nothing takes that hold here, because there is no harness to take it — but the latch and `NS.StandDown` / `NS.StandUp` are built, wired and exercised, so arming the harness later is a caller rather than a teardown path |

**What changed on 2026-09-17, and why it does not reopen this decision.** `slash-commands-§7` made
the disabled state total and required it to be built on the suspend/resume seam every addon already
ships. This addon shipped no such seam, because it declines `Perf` — so the seam was built here for
the DISABLED hold and the `perf` hold sits beside it with no caller. That is the right way round:
`§7` is explicit that a second teardown path beside the first is the anti-pattern (#85), and the
cost this row declines to pay was never the teardown, it was the measurement harness around it — a
setup file, a second SavedVariables global and a slash verb. Those are still absent and this row
still stands. (It also named an offline scenario until 2026-12-20; the `tests/perf.lua` below is a
frame-budget file, not a bracket around the in-combat path, and the deviation never exempted it.) `tests/test_disabled.lua` takes and releases the `perf` hold
directly, so the two-hold rule is asserted before any harness relies on it.

`Perf` is the one LibKa0s major this addon declines. The decline is reasoned in
[`PLAN-06`](https://github.com/tusharsaxena/PanelMaster/issues/24), which carried `performance-§1`–`§4`
deliberately rather than by oversight. It now also carries a row in
[`ARCHITECTURE.md`](ARCHITECTURE.md)'s `## Documented deviations`, which is what makes it ratified
(`documentation-§3`) — an issue alone never was.

## Why `performance-§12` does not apply

The no-combat-path exemption is the narrow, recorded exit from the wiring MUST. It requires
criterion **(a)** — *no `OnUpdate` handler, no repeating ticker, and no event handler doing more
than occasional work while the player is in combat* — proven by a committed whole-repo sweep.

**This addon has an `OnUpdate` handler, and it runs in combat.** `modules/CanvasMouseover.lua`'s `mouseoverTick` is the
tick and `ensureMouseoverDriver` installs it on a single shared driver, the first time any panel is tracked for
mouseover:

```lua
local function mouseoverTick(_, delta)
  delta = delta or 0
  if not mouseoverFading then
    mouseoverElapsed = mouseoverElapsed + delta
    if mouseoverElapsed < MOUSEOVER_INTERVAL then return end   -- 0.1 == 10Hz
    mouseoverElapsed = 0
  end
  mouseoverFading = updateMouseover(delta)
end
```

`updateMouseover` walks every mouseover-tracked panel and calls `NS.Compat.MouseIsOver(f)` on each,
stepping its alpha toward the target and setting it. Since the fade was animated
([#8](https://github.com/tusharsaxena/PanelMaster/issues/8), 2026-12-13) it reports whether any panel
is still between its two alphas; while one is, the tick skips the 10Hz gate and visits every frame,
and the first visit after every panel has settled puts it back on the poll. A full fade takes
the panel's own `mouseoverFadeIn` rising and `mouseoverFadeOut` falling: 0.15 s and 0.3 s by default
(`C.MOUSEOVER_FADE_IN`, `C.MOUSEOVER_FADE_OUT`), and at most `C.MAX_MOUSEOVER_FADE` (1 s) since the player
can set them (2026-12-31, `docs/settings/2026-12-30/` D-3). There is no `InCombatLockdown` gate and none is wanted — the whole point of the fade
is that it keeps working while the player is busy.

The driver exists only once a panel has **Fade unless hovered** ticked (`mouseover` defaults to
`false` in `C.PANEL_TEMPLATE`, `core/Constants.lua`), and the frame is never destroyed afterwards — only its script,
which `Canvas.SetMouseoverTracked` removes when the tracked set empties and re-installs when it
refills. That makes it a user-reachable hot path, not dead code, so:

- **(a) fails.** There is an `OnUpdate` handler doing per-frame-budget work in combat.
- **(b) fails with it.** A declared bucket around `updateMouseover` would not read `0.000` by
  construction; it would read whatever a `MouseIsOver` call per tracked panel at 10Hz costs, which
  is exactly the number nobody has.
- **(c) does not apply.** This addon records nothing that `suspend` could suppress.

Claiming the exemption anyway would put a false row in the register, and none was written for as
long as the choice was open.

## What was decided instead, and why it is not the same claim

The register's job is ratified deviations from the standard, and `§12` is only one route to one. A
row that cites **`performance-§1` directly** says something different and true: this addon is
required to wire the harness, it does not, and here is the owner's reason.

The reason is the shape of the one path, not a claim that the path does not exist:

- **The body is two calls per tracked panel.** `updateMouseover` does one
  `NS.Compat.MouseIsOver(f)`, a few arithmetic operations and one `SetAlpha(...)` for each panel in
  the tracked set. There is no per-record work, no allocation, no string building, and no scan that
  grows with saved data.
- **The rate is 10Hz except while a fade runs.** The animated fade (#8, re-argued 2026-12-13)
  visits every frame, but only until every tracked panel has reached its target: at most 1 s
  after the cursor last crosses a faded panel, and 0.3 s at the default lengths. Moving the cursor is the only thing that starts it,
  so a fight with the cursor parked costs exactly what the 10Hz poll did before. `hoverFade10` in
  `tests/perf.lua` holds one such frame, ten panels fading, to one API call a panel; the
  960 bytes it counts are the mock's, which makes a closure for each `SetAlpha` it is asked for.
- **The set is bounded by a number the player sets.** A panel joins it only with *Fade unless
  hovered* ticked, and `mouseover` defaults to `false` (`C.PANEL_TEMPLATE`, `core/Constants.lua`). With none ticked
  `ensureMouseoverDriver` is never called and the frame does not exist. Emptied afterwards, the frame
  survives but its `OnUpdate` does not — `SetMouseoverTracked` clears the script on the untrack that
  empties the set, so the dormant cost is a bare frame and no per-frame callback at all.
- **Nothing a raid does changes it.** Group size, combat log volume and saved-data size are all
  irrelevant to this loop, which is what separates it from the paths `performance-§1` exists for.

Against that: a `core/PerfSetup.lua` with a full degradation stub, a second SavedVariables global,
a slash verb, a `suspend`/`resume` contract that must make the host inert without `/reload`, and a
`docs/perf-analysis/` tree — to bracket two API calls per panel at
10Hz, or per frame for the fraction of a second a fade runs.

**This is a judgment, and it is recorded as one.** It is not a proof that the cost is zero; nobody
has a number, and the row does not claim one. What it claims is that the number cannot be large
enough to repay the wiring, given a body that cannot grow without the re-check trigger firing.

The re-check trigger is in the register row and is deliberately narrow: a second `OnUpdate` or
repeating ticker, `updateMouseover` growing work that is not O(tracked panels) of two API calls,
the per-frame phase outliving a running fade, a panel count that stops being player-bounded, or `performance-§12` gaining a bounded-cost clause
upstream — at which point the exemption becomes claimable and the `§1` row is replaced by one that
cites it.

## The committed sweep

`performance-§12` asks for this as evidence. It is committed here because it is the artifact that
settles the question either way, and re-running it is how anyone checks whether the answer has
changed.

```sh
grep -rn "RegisterEvent\|RegisterUnitEvent\|RegisterBucketEvent" core modules settings defaults locales
grep -rn 'SetScript("OnUpdate"\|HookScript("OnUpdate"' core modules settings defaults locales
grep -rn "C_Timer" core modules settings defaults locales
grep -rn "ScheduleRepeatingTimer\|ScheduleTimer" core modules settings
```

### `OnUpdate` — 1 hit

| Site | Per-tick work | Runs in combat? |
|---|---|---|
| `modules/CanvasMouseover.lua`, `mouseoverTick` | 10Hz gate (skipped while a fade runs, at most 1 s), then `updateMouseover`: one `MouseIsOver` + an alpha step + `SetAlpha` per mouseover-tracked panel | **yes**, whenever any panel has *Fade unless hovered* ticked |

The sweep reads this addon's own code. The vendored `libs/LibKa0s/OptionsSkinPickerRows.lua` also sets a throttled `OnUpdate`, from v1.83.0, only while the skin picker's rows are drawn locked; it removes itself once the lock clears, and it does no per-panel work.

### `RegisterEvent` — 6 registrations

| Site | Event | Work | Runs in combat? |
|---|---|---|---|
| `core/PanelMaster.lua`, `addon:OnInitialize` | `PLAYER_LOGIN` | `NS.Panel:Register()` — builds the settings category | no — once |
| `core/LifecycleSetup.lua` (handler `addon:OnEnterWorld`, `core/PanelMaster.lua`) | `PLAYER_ENTERING_WORLD` | `NS.Canvas:RenderAll()`, a frame later (`NS.NextFrame`) | login and each zone change; not a combat path |
| `core/LifecycleSetup.lua` (handler `addon:OnRegenEnabled`, `core/PanelMaster.lua`) | `PLAYER_REGEN_ENABLED` | `NS.Canvas:RenderForCombat(false)`, then `NS.Unlock:ResumePending()` a frame later (`NS.NextFrame`) | fires on **leaving** combat, by definition |
| `core/SkinSetup.lua`, `NS.MaybeShowSkinPicker` | `PLAYER_REGEN_ENABLED` | the first-run skin picker's combat hold: one-shot, on a private target, made only while a start waits out combat; the picker shows a frame later (`NS.NextFrame`) | fires on **leaving** combat, by definition |
| `core/LifecycleSetup.lua` (handler `addon:OnRegenDisabled`, `core/PanelMaster.lua`) | `PLAYER_REGEN_DISABLED` | `NS.Unlock:LockForCombat()` — returns at once unless an unlock is up, else a `RenderAll` that puts it away — then `NS.Canvas:RenderForCombat(true)` — a `RenderAll` when `settings.visibility` is `inCombat` or `outOfCombat`, else one table read per panel and a render of only the panels whose own `visibility` is (none by default; `combatEdge40` and `combatEdgeOwn40` in `tests/perf.lua`) | fires on **entering** combat; it is the pull itself, not work during the fight |
| `core/LifecycleSetup.lua` (handler `addon:OnAddonLoaded`, `core/PanelMaster.lua`) | `ADDON_LOADED` | `NS.PanelAttach.Settle()`: panels waiting for a target frame look for it again (#13) | when an addon loads on demand, rarely in a fight |

### `C_Timer` — 1 site

| Site | Delay | Work | Runs in combat? |
|---|---|---|---|
| `core/LifecycleSetup.lua`, `NS.NextFrame` | one frame, **one-shot**, one per key | what the world-entry and combat-exit events owe: the loading screen's repaint, the held unlock, the skin picker a fight held; every handle is canceled by the stand-down (`NS.CancelNextFrame`) | no: the unlock and the picker ask the lockdown again and wait for the next combat exit |

The command's other hits are comments. Every longer delay goes through the addon's AceTimer embed, so
each one has a handle that can be canceled too.

### Steppers (`LibKa0s-Stepper-1.0`, `core/StepperSetup.lua`) — 2

The library arms each step on a `C_Timer.NewTimer(0)` handle it owns and cancels. Neither repeats:
each run ends when its work is done.

| Site | Work a step | Runs in combat? |
|---|---|---|
| `settings/PanelEditor.lua`, `E:FirstFill` | one step: the Panels page's editor, the frame after the page's first show; not held by the stand-down latch (the settings pages work while stood down) | no: a step that lands in combat (the page opened in the frame a pull starts) waits for `PLAYER_REGEN_ENABLED` (`combat = "pause"`), as the library refuses a structural render in combat |
| `modules/Canvas.lua`, `Canvas:RenderAllSoon` | up to 8 panels and about 5 ms, above 15 panels only; held by the stand-down latch, and the stand-down's one-frame `RenderAll` cancels it | **yes** (`combat = "run"`), when the player's own act (a `/pm` verb, a replayed unlock) lands in a fight: a few frames of panel paints, then done |

### `ScheduleTimer` / `ScheduleRepeatingTimer` — 4 sites, 0 repeating (2026-12-31)

| Site | Delay | Work | Runs in combat? |
|---|---|---|---|
| `settings/OptionsSetup.lua`, the options descriptor's `scheduleTimer` | 50 ms, **one-shot** | the color picker's and live slider's drag throttle | no — the settings pages are combat-locked |
| `core/SkinSetup.lua`, `NS.ArmSkinPicker` | 2 s, **one-shot**, once per session | the first-run skin picker's login start; canceled by the stand-down (`NS.HideSkinPicker`) | no — it re-checks and holds for `PLAYER_REGEN_ENABLED` in combat |
| `core/SkinSetup.lua`, `NS.MaybeShowSkinNotice` (the `schedule` it hands `O.SkinNoticeArm`) | 5 s, **one-shot**, re-armed only while a notice ask meets combat | the one-time skin notice's combat retry, armed by the library's `O.SkinNoticeArm` (LibKa0s v1.129.0) on this addon's AceTimer: one `InCombatLockdown` read per fire; canceled by the stand-down (`NS.HideSkinPicker` -> `NS.CancelSkinNoticeRetry`) | **yes**, one cheap re-ask every 5 s, only in a fight that begins with the notice still due (once per account per notice version) |
| `settings/PanelEditorTabs.lua`, the editor sliders' commit debounce (`arm`) | 0.3 s (`C.EDITOR_COMMIT_DELAY`), **one-shot**, re-armed only while the mouse button is held | one slider write after the gesture ends (#5), on the settings pages only | one at most, when a fight starts inside the 0.3 s; the pages are combat-locked after that |

No `ScheduleRepeatingTimer` anywhere: none of these is a repeating ticker. The notice retry is
the nearest to one, and it is not the re-check trigger's "repeating ticker": it does no per-panel
work, and it ends for good once the notice is shown or recorded, which happens on the first ask out
of combat.

## What re-opens this page

- A capture of the mouseover driver, once `performance-§1`'s harness is wired — at which point this
  page becomes the addon's real performance page: which paths are bracketed and why.
- The mouseover fade being replaced by an `OnEnter`/`OnLeave` design, which would remove the only
  `OnUpdate` in the repo and make the `performance-§12` question worth asking again from a clean
  sweep.

## Frame budgets (`tests/perf.lua`, `performance-§13`)

The `§1` deviation above covers the in-game harness only. The frame budgets are a separate rule
and are kept: a first open within 50 ms, any later frame the addon causes within 16 ms (a tab
switch, a picker change, a repaint), and a step of stepped work within 5 ms. Settings pages count.
`tests/perf.lua` checks them offline through the kit's `tests/_kit/perf_budget.lua`. It loads the
addon the way `tests/run.lua` does and prints one `budget:` line per check. Any breach makes it
exit 1, and it gates the tag (`docs/testing.md`).

The ms figure is judged against the budget times the kit's machine factor (2), and the AceGUI is
the mock, so it covers the Lua logic only. The figures held strictly are the deterministic ones:
bytes allocated, client API calls, AceGUI widgets acquired, frames created, steps, and the lines a
report writes. Each ceiling is the measured figure plus about 2%, in the file's `CEIL` table, whose
history note says why a row last moved. The file lends the mock a queueing `C_Timer.NewTimer`, so
one `mocks.__fireTimers()` is one frame of stepped work.

| Surface | Checks |
|---|---|
| Panels page | first open (band and strip); the first fill (the editor, a frame later); each of the six editor tabs on a first visit and on a click back (`...Back`, a kept body); a picker change; the structural repaint (`MSG.PANELS`); the scalar refresh (`MSG.PANEL`); `Artwork.List` |
| General page | first open; the re-render after a hidden refresh |
| HUD, at 1, 10 and 40 panels | `RenderAll`; the first unlock (one overlay per panel); a later unlock; a profile switch with the Panels page shown; at 40 panels the stepped runs of the first unlock and the switch (`...Steps40`), the pull with every panel on Always (`combatEdge40`) and with three on their own combat visibility (`combatEdgeOwn40`), and one hover-fade frame with ten panels fading (`hoverFade10`) |
| Report verbs | `/pm panels` and `/pm diagnostics` at 40 panels, each into an emptied console; `/pm panels` at 120 panels, the stepped fill (`stepReports`): the caller's frame queues 121 lines (exact) and the fill writes them in exactly 3 steps (`reportPanels120`, `reportPanelsSteps120`); `/pm diagnostics` at 40 panels through the same fill since LibKa0s#154 (v1.138.0): the verb's frame gathers the sections, writes the head and queues the other 327 lines (`reportDiagnostics`, `queued`), and the fill writes them in 7 steps of at most 50 lines (`reportDiagnosticsSteps40`) |

The addon has no standalone window of its own (the skin picker, the debug console and the launcher
menu belong to LibKa0s). Unlock is its preview, so there is no test or sim start to measure.

## What the 2026-12-19 perf run changed (PL-R-PanelMaster)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, `01_AUDIT.md` section 5. Nothing here
was measured over budget offline; the audit's ranked rows were estimates of the in-client cost
(real AceGUI frame creation and skin paint), which the widget and API counts carry. Before -> after,
on the mock:

| Fix | What changed | Before -> after |
|---|---|---|
| 1, MEASURE | `tests/perf.lua` (new) | no scenario -> the checks above |
| 2, CACHE | A tab click keeps the body it leaves and re-shows it on the click back (`E:SelectTab`, `settings/PanelEditor.lua`); a structural rebuild, a picker change or a skin change lets the kept bodies go | a click back 23-47 widgets -> 0 |
| 3, CACHE | `Artwork.List` sorted once, kept until the catalog changes; `SunnArt.Inject` drops it | 27,220 bytes and a sort a read -> 0 |
| 4, PARTIAL | The first show draws the band and the strip with the library's loading line; the editor is built a frame later by a one-step `LibKa0s-Stepper-1.0` run (`E:FirstFill`) | one frame of 30 widgets -> 7, then 23 |
| 5, STEP | Above `C.RENDER_STEP_ABOVE` (15) panels, a repaint the player causes (`MSG.PANELS`, `MSG.SETTINGS`, an unlock) runs a step a frame, at most `C.RENDER_STEP_MAX` (8) panels and about 5 ms a step (`Canvas:RenderAllSoon`) | first unlock at 40: one frame of 151 API calls and 30 frames -> 1 API call, then 5 steps; profile switch at 40: 41 -> 1, then 5 steps. The run's preparation (the record list read, the mismatched frames retired) is in the caller's frame, so a per-id render before the first step cannot make a second frame under a name a swap left active |
| 6, IDLE | The library's opt-ins: `fontPreload = "idle"`, `skinPickerWarm = "idle"`, `stepReports = true` (with `D:CancelReport` at the stand-down) | the font preload left the Label tab's frame (rank 1, 20-150 ms estimated, library-owned) |
| 7, STEP (2026-12-22, LibKa0s#154) | Nothing in this addon: `stepReports = true` (fix 6) now reaches `D:RunDiagnostics` too (DebugLogDiagnostics minor 19, v1.138.0, IR-R-PanelMaster), and chat says "Diagnostics: N lines written, M to come" while it fills | `/pm diagnostics` at 40 panels: one frame writing 327 lines (383 API calls) -> the head and 326 queued (53), then 7 steps of at most 50 lines |
| — | `[TIMING]` lines (`D:OpenTimer`): `Panels page`, `Panels page fill`, `Panels tab: <name>` (`kept` or `built`), `Panels picker`; the Stepper's own run lines; the long-frame watch while logging is on; a `timing` section in `/pm diagnostics` | the owner reads the in-client cost in game |

**What stays one frame, on purpose.** The loading screen's `RenderAll` (`PLAYER_ENTERING_WORLD`,
under the loading screen, the panels' own display; one frame after the event), the stand-up and stand-down repaints (the
latch's edge must leave nothing running), and the combat edges (`RenderForCombat` and
`Unlock:LockForCombat`: the visibility the player asked for, at the moment the fight starts or
ends). Nothing else runs in the login, loading-screen or regen frames: `PLAYER_LOGIN` registers the
settings category, and the loading screen's repaint, the replayed unlock and a skin picker held by
combat each start a frame after their event (`NS.NextFrame`, `core/LifecycleSetup.lua`, PM-069). The
replayed unlock goes through the stepped repaint above 15 panels.
No login timer walks SavedVariables.

**Not fixed, with the reason (deviations of this run).**

- **A tab's first visit is still one frame** (rank 3: Artwork 47 widgets, Size and position 45; 15-35
  ms estimated cold in the client). The kept bodies make every later visit free; splitting a tab's
  build over frames would need each tab cut into sections drawn a frame apart, a rewrite of
  `settings/PanelEditorTabs.lua` for a cost that is an estimate. The `[TIMING] Panels tab: <name>
  (first)` line settles it in game; over 16 ms there, the split is the next step.
- **The artwork pick** (rank 7, one TGA decode in the dropdown's commit frame) stays a one-off
  hitch, as the audit rules.

## Large data

None. No LoadOnDemand dependency, no ForeverDB or QuestieDB, and no SavedVariables walk at login
(`DEPENDENCIES.md` ▸ *Runtime*: "Large data: none"). The art catalog is inline rows; the 101
`media/artwork` TGAs load one at a time, when a panel draws one. So the diagnostics report has no
large load to show a time or memory for. The kit's `test_foreverdb_loads` gate runs in
`tests/run.lua` and finds no load call.
