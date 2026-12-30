# 04 - Technical design (2026-12-30)

## PM-069 - clear the world-entry and regen frames

**Now.** `addon:OnEnterWorld` calls `Canvas:RenderAll()` directly; `addon:OnRegenEnabled` calls
`Unlock:ResumePending()` directly; the skin picker's one-shot regen handler calls
`NS.MaybeShowSkinPicker()` directly.

**Then.** One helper beside the latch, `NS.NextFrame(key, fn)`: it arms `C_Timer.NewTimer(0, fn)` under
`key`, replaces a pending one for the same key, and keeps the handle. `NS.StandDown` cancels every pending
key, because `slash-commands-§7` allows no bare `C_Timer.After` on a feature path. Without
`C_Timer.NewTimer` it runs `fn` at once.

- World entry: `NextFrame("enterWorld", RenderAll)`. Still one repaint, a frame later, never stepped, so
  smoke row FRAME-39 keeps its meaning.
- Combat exit: `NextFrame("resume", ResumePending)`. It re-asks `InCombatLockdown()` when it fires and leaves the
  queue held if a new fight began. `RenderForCombat(false)` stays in the handler.
- Picker: its regen handler drops the registration, then uses `NextFrame("picker", ...)`, which
  re-checks combat as it does now.

Tests first: nothing is drawn in the event's own frame and all of it is on the next; a disable in between
leaves no timer and draws nothing; a second pull in between keeps the unlock held. Existing cases that fire
the event and read frames at once advance the mock clock. Update `docs/performance.md` (*What stays one
frame*), `docs/data-flow.md` and the event table.

**Alternative.** Keep the loading-screen repaint, ratified as a `performance-§13` row with its reason and
trigger, and move only the other two.

## PM-070 - end the standing acceptances

- `tests/test_slash.lua`: the `/pm profile` cases move whole to `tests/test_slash_profile.lua`.
- `modules/Canvas.lua`: the mouseover fade driver (`Canvas.RestingAlpha` to `Canvas.SetMouseoverTracked`)
  moves whole to `modules/CanvasMouseover.lua`, after `Canvas.lua` in the TOC. The names on `Canvas` stay,
  so no caller changes. The `performance-§1` row and `docs/performance.md` cite the new file.
- `modules/Registry.lua`, `settings/Schema.lua`, `settings/PanelEditorTabs.lua`: each *Disposition* cell in
  `docs/automated-tests/RESULTS.md` reads `Tracked: PM-070`, with its named seam and re-check trigger.

No behavior change. The suite, `tests/perf.lua` and the runner's complexity suite are the proof.

## PM-071 - the frozen-store list

Add ``docs/pre-release-checklist/`` (written by `/dev-copilot:wow-release-checklist`, its `attempt.json`
living) and say `docs/settings-rework/` is history that gets no new bundles.

## PM-072 - fire the whole baseline

Take the event names from the baseline set (`featureRegistrations()`, entries `event|<name>`) before the
disable, and drive both loops from it, asserting it is non-empty and includes the combat-entry event. Keep
the reach count of 1 per event. Falsify once: a fifth event in `STAND_UP_EVENTS` with a handler that prints
must turn the case red.

## PM-044 and PM-059 - words

- `docs/performance.md`: a fourth `ScheduleTimer` row (0.3 s, one-shot, re-armed while the button is held,
  settings pages only), the heading dated, and "none of the three" reworded.
- The six comment sites name `STAND_UP_EVENTS` instead of a number.
- `docs/ARCHITECTURE.md`: `modules/Unlock.lua`, `owesEmptyLine`.
