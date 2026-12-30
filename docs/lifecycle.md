# The disabled state is total

What `/pm disable` and the master switch tear down, what survives, and why (`slash-commands-§7`).
Split out of [ARCHITECTURE.md](ARCHITECTURE.md) ▸ *The disabled state is total*, which keeps the
summary.

**Disabled means the addon is not running.** Not hidden, not quiet, not skipping a repaint. Until
this was adopted, *disabled* here was a **draw gate**: `settings.enabled ~= false` was one rung of
`Canvas.BuildSpec`'s show ladder and one condition on the slash verbs, and nothing else changed —
every bus subscription stayed registered, all three game events (`PLAYER_ENTERING_WORLD`, `PLAYER_REGEN_ENABLED`, `PLAYER_REGEN_DISABLED`) stayed registered, and the
shared 10Hz mouseover `OnUpdate` kept ticking over panels nobody could see. The addon had stopped
*reacting*; it had not stopped *watching*, and it went on paying the dispatch for both.

**Owner: `core/LifecycleSetup.lua`**, which publishes `NS.Lifecycle` — one `LibKa0s-Lifecycle-1.0`
instance — plus `NS.StandDown`, `NS.StandUp`, `NS.IsAddonEnabled` and `NS.RefreshEnabled`.

**Two named holds on one latch.** The addon is stood down whenever at least one hold is taken and
stood up only when the last is released, so **releasing one hold cannot resurrect an addon the other
still holds down**. `disabled` is taken from `settings.enabled`; `perf` is the hold
`LibKa0s-Perf-1.0`'s suspended arm takes — nothing takes it here today, because this addon declines
`Perf` (the ratified `performance-§1` row in [ARCHITECTURE.md](ARCHITECTURE.md) ▸ *Documented deviations*), and the latch is still the right shape because a
second teardown path beside the first is the anti-pattern (#85), not an implementation detail.

| Stands down | How |
|---|---|
| The renderer's three bus subscriptions | `Canvas:Disable()` — actually unregistered, and the target dropped. Not gated: a handler that early-returns still pays the dispatch. |
| `PLAYER_ENTERING_WORLD`, `PLAYER_REGEN_ENABLED`, `PLAYER_REGEN_DISABLED`, `ADDON_LOADED` | `NS.StandDown` unregisters each by name; `NS.StandUp` re-registers them. `ADDON_LOADED` is the attach re-resolve (#13). |
| A start owed to the next frame: the loading screen's repaint, the held unlock, the held skin picker | `NS.StandDown` calls `NS.CancelNextFrame()`, which cancels every handle `NS.NextFrame` holds; `NS.NextFrame` arms nothing while the latch is down. |
| A frame pick in progress (#13) | `NS.StandDown` calls `Compat.StopFramePick()`, which ends the LibKa0s picker with no callback. |
| The attach hooks on a target frame (#13) | `HookScript` has no unhook, so `PanelAttach.TargetChanged` is gated on `NS.Lifecycle:IsDown()` (`slash-commands-§7`'s one-way carve-out); `NS.StandUp`'s `RenderAll` re-attaches every panel. |
| The shared 10Hz mouseover `OnUpdate` | Through the show ladder: `Canvas:Render` passes `spec.shown and spec.mouseover`, so the tracked set empties and `SetMouseoverTracked` takes the script off the driver frame. |
| Every panel frame | **At the source** — one rung in `Canvas:Render` reading `NS.Lifecycle:IsDown()`. Never an imperative sweep of `Hide()`: a hidden frame comes back on the next combat transition or settings change. |

| Survives, because it is SETUP | Why |
|---|---|
| The chat command, the dispatcher and `NS.COMMANDS` | Without them `/pm enable` does not exist and the switch goes one way. |
| The settings-category registration and the panel body | Including the `PLAYER_LOGIN` bootstrap ([ARCHITECTURE.md](ARCHITECTURE.md) ▸ *Event Subscriptions*), which is that registration's deferred half and reads nothing about panels, and the Panels page's own two bus subscriptions (`NS.PanelEditor.__evPanels`), which keep an **open** page in step with the store and are addon messages the client never dispatches. |
| The AceDB handle, `NS.Schema:Set`, and AceDB's three profile callbacks | A profile switch can flip `settings.enabled` with no checkbox and no verb touched, so the addon must be able to re-evaluate the latch there (`core/Database.lua` calls `NS.RefreshEnabled` before anything repaints a panel; only the skin picker's hide and the new profile's skin run ahead of it, because the settings pages a stood-down addon still shows wear the skin). |
| The launcher's registration | The button stays on the minimap and the broker row stays in the display. Left-click still opens the settings panel (`launcher-§2`: the panel is setup). The right-click menu's *Enabled* entry stays live; *Locked* is grayed and reads `Locked (enable the addon first)`, and a grayed entry writes nothing. The hover tooltip still shows, reading **Enabled: No**. |

**Those three survivors are the whole list, and `tests/test_disabled.lua` asserts it by name** — a
fourth registration reddens the suite rather than joining the exemption quietly.

**No secure work, so no pending completion.** `slash-commands-§7` lets a disabled addon keep one
`PLAYER_REGEN_ENABLED` so that secure-attribute and state-driver work refused under lockdown can
finish. This addon has none to hold: every panel is a plain non-secure `CreateFrame("Frame")`, it
calls no `SetAttribute`, registers no state or attribute driver and installs no secure hook. The
stand-down therefore completes in the same turn as the write, every time. The unlock module's
combat queue is a UX deferral, not secure work: the stand-down drops it
(`NS.Unlock:DropPending`), and while the addon is down an unlock applies at once instead of queueing.

**Restoration is from current state, never from a snapshot** (`performance-§6`): `NS.StandUp`
re-registers and repaints from the registry and the settings *as they are now*, so a panel created
or a setting changed while the addon was off comes back correct.

`tests/test_disabled.lua` is the conformance suite the standard MUSTs, asserting on the
**registration set** rather than on any handler's return value.

