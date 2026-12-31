# Architecture — Ka0s Panel Master

Engineer context for the addon, and the **hub** of its doc set: each section below summarizes and
links, it does not store (`documentation-§3`).

Built to the [Ka0s WoW Addon Standard](https://github.com/tusharsaxena/WowAddonStandards). Read the
root [CLAUDE.md](../CLAUDE.md) first.

## Overview

A backdrop-panel creator, in the lineage of kgPanels and ElvUI's panels. The user creates named
rectangles with a color, a border, a size, a position and a layer, and the addon draws them behind the
rest of the UI. That is the whole product.

**It does not host anything.** A panel is scenery, not a container — which is why the addon needs no
secure frames, no combat gating on its render path, and no taint story. Full boundary in
**[scope.md](scope.md)**.

**It draws no sample data.** There is no separate test mode and no simulator: unlocking is the
preview (preview-mode, the test-mode bullet's *Exception*), and since the display is made entirely of
player-authored content it shows the player's own panels with their edit chrome (outline, name label,
drag handle) rather than invented rows; an unlock with no panels says so in one chat line naming
`/pm new` (`NS.Slash.NO_PANELS_LINE`, `modules/Unlock.lua`, `owesEmptyLine`), the same string `/pm panels` prints
(preview-mode's opening, standard v2.129.0). So no step panel is owed and no sample person is drawn
(`preview-mode`, standard v2.120.0). `tests/test_sample_names.lua` holds that: a `Sample…`/`Mock…`
person typed anywhere outside `tests/`, `libs/` and the frozen bundles goes red, because any future
sample comes from `Sim.Sample` / `Sim.SampleCrowd`.

## Module Map

`core/` holds the bootstrap, the Compat firewall (which also routes `LibKa0s-Compat-1.0`'s `IsSecret`),
the AceDB layer and nine of the twelve LibKa0s seams; `modules/` holds the registry, the artwork catalog, the Sunn adapter, the canvas renderer
and unlock mode; `settings/` holds the schema, the other three seams and the four panel pages. Load
order is fixed by the TOC — `core/Compat.lua` first, `settings/` last — and the LibKa0s seams pin
several steps of it.

File-by-file table and the seam/load-order contract in **[module-map.md](module-map.md)**.

### Per-client features

The addon serves Retail and WoW Forever from one codebase (clients-§1; the roster's Clients value is
`Retail · Forever`; `## Interface: 120107, 16001`). **All features serve both clients.** No module,
settings page or tab, slash verb, launcher entry or event registration carries a `clients`
declaration, and the addon never asks which client it is on. It reads no character names, and it
ships no seed list (clients-§5). The headless suite runs under both kit profiles (clients-§6), and
the kit's missing-globals suite checks the tracked source against both clients' API sets.

One guard exists for Forever: **the strata read.** On WoW Forever a `GetFrameStrata` read can come
back secret (`Enum.SecretAspect.FrameStrata`; the port's classification, Ka0sAddonsCommonTasks
`docs/2026-11-07-WOW_FOREVER_PORT_STEP5/00_CLASSIFICATION.md`), and the unlock code indexes `C.STRATA_RANK` with a panel's strata, which
raises on a secret key. So the four unlock sites read `U.PanelStrata(f)` (`modules/Unlock.lua`)
instead: the panel's own stored strata first (`f.__spec.strata`, which `modules/Canvas.lua`'s
`applySpec` wrote with `SetFrameStrata`), a live read only when `NS.Compat.IsSecret` says it is not
secret, and the template's strata (`LOW`) as the last answer. The guard costs nothing on Retail.

## Settings Schema

Two SavedVariables scopes: `defaults/Profile.lua` (the panel registry, `nextID`, the settings block;
profile-scoped) and `defaults/Global.lua` (`schemaVersion = 0` and LibDBIcon's `minimap` table).
`settings/Schema.lua` holds **27 rows in 5 tabs** (as measured 2026-12-28) — `Master controls` (7, composed), `Moving panels` (4),
`New panels` (4), `Window` (4, composed by `O.FadeRows`: the fade, LibKa0s#98, and Tool window scale, LibKa0s#167) and the Skin tab's eight `skin.*` rows (all `skipRender`, drawn by the library's
`O.AppearanceTab`; [skins.md](skins.md)) — on a `LibKa0s-Schema-1.0` runtime behind this addon's own seam names, and is the
sole sender of `SettingsChanged`. The same runtime also holds the **69 per-panel `panel.<field>`
rows** (as measured 2026-12-31: one per `C.PANEL_FIELD_ORDER` field except `name`) that `settings/PanelSchema.lua` generates (below); they are hidden from every profile
surface. `global.minimap.shown` is the one `db.global` row, and it inverts.

**The panel registry (`architecture-§5`).** The panel set is the addon's one structural registry:
the player creates and deletes panels at runtime, the defaults ship it empty, and no schema row
names a panel's existence.

- **Storage keys.** `db.profile.panels` is an array of records whose order is the array index, and
  `db.profile.nextID` is the monotonic id counter; each record's stamped `id` and `frameName` are
  its identity, and `name` is a unique label.
- **Writer.** `modules/Registry.lua` (`NS.Registry`) is the one registry writer: its local `create`,
  behind `New`, mints `rec.id` from `nextID`, stamps `frameName` and appends; its local
  `destroy`, behind `Delete`, and `DeleteAll` remove; `Rename` relabels
  `name` and leaves `id` and `frameName` alone; there is no duplicate or reorder operation.
- **Load pass.** `NS:RunMigrations` and `NS:SweepPreviewPanels`, both in `core/Database.lua`. The
  migration runner's v1 → v2 step backfills `frameName` (its v2 → v3 step, R3-FRIZ, moves every stored string naming a retired font to its successor, a panel's `labelFont` included), and it is called only from `NS:InitDB`.
  The sweep drops sample panels an older build's test mode left in a profile (the only use left of
  `C.PREVIEW_FIELD`), and it is called from `NS:InitDB`, right after the
  migrations, and from the `OnProfileChanged` / `OnProfileCopied` / `OnProfileReset` callbacks.
  Neither is called from a slash verb or a control.

Nothing else writes membership or bookkeeping, so membership carries no `Documented deviations`
row, and since PanelMaster#54 neither do the fields on a panel (below).
`/pm resetall` and Profiles → Reset Profile (`db:ResetProfile()`), and AceDB's own profile switch
and copy, replace the store wholesale, which is not a registry write; the load pass and
`NS.Registry:ReloadProfile` run after each of them. Each is logged once, by the profile handler in
`core/Database.lua` and worded by the event (`debug-logging-§10`; `docs/debug.md`).

**The fields on a panel are instance-addressed schema rows**
([#54](https://github.com/tusharsaxena/PanelMaster/issues/54)). `settings/PanelSchema.lua` generates
one `panel.<field>` row per `C.PANEL_FIELD_ORDER` field but `name`, and `S.ResolveRoot` maps the
write's instance id, the panel id, to that panel's record. `NS.Registry:Set`, `:SetPosition`
(which Unlock's drag-stop calls with the point it ended on) and every whole-record and bulk verb
(`:Reset`, `:CopyFrom`, `:FitToArtwork`, `:Recover`, `:ResetPositions`) write through
`SchemaRuntime.Set` / `SetMany` with that id. The rows validate and repair the value, the seam logs
`[Set] panel.<field> = <value> on '<name>'` once, and the Registry's `announce` sends
`PanelChanged` (one per act), or holds it back so a sweep sends one `PanelsChanged`. The rows carry
`hidden` and `skipRender`, and the Slash and Options descriptors read `S.ProfileRows` /
`S.FindProfileRow`, so `/pm list|get|set|reset`, the General page, the reset snapshot and the
diagnostics dump never see them. `name` and `frameName` are identity and have no row.

The schema runtime, its degradation stub, the Master controls composition, the panel record and
every field on it, and the instance rows, are in **[schema.md](schema.md#the-schema-runtime)**.

## Message Bus

Three messages, one sender each, consumers registering on their **own** AceEvent target via
`NS.NewBusTarget()`. CallbackHandler keys callbacks by `(message, target)`, so two consumers sharing
a target would silently clobber each other.

| Message | Sender | Meaning | Consumers |
|---|---|---|---|
| `Ka0s_PanelMaster_PanelsChanged` | `modules/Registry.lua` | The **set** changed (add / delete / rename) — rebuild everything. | `Canvas`, the Panels settings page |
| `Ka0s_PanelMaster_PanelChanged` | `modules/Registry.lua` | **One** panel's fields changed — repaint just it. | `Canvas`, the Panels settings page (only when it is editing that panel) |
| `Ka0s_PanelMaster_SettingsChanged` | `settings/Schema.lua` | An addon-level setting changed **in a way a panel can show**. | `Canvas` |

The three wire names are declared **once each**, through `LibKa0s-Bus-1.0`'s `Catalog`
(`core/BusSetup.lua`): `NS.Registry.MSG` (`PANELS`, `PANEL`) and `NS.Schema.MSG` (`SETTINGS`). The
catalog validates the declaration at load and answers a **strict** table, so every reader —
senders and the `Canvas` / Panels-page receivers alike — reads `MSG.<KEY>` and a mistyped key raises
at the read instead of sending or subscribing to `nil`. Only `Catalog` is adopted; the receiver
factory stays `NS.NewBusTarget`. With no library the catalog is the plain table, with the same wire
names.

Not every row broadcasts: `settings.snapToGrid` and `settings.gridSize` carry no `onChange`, because
`Unlock.SnapPosition` reads them live at drag-stop and nothing renders from them. Announcing would
repaint every panel on each tick of the Grid size slider for no visible difference.

The split between the two panel messages is what lets a drag repaint one frame instead of all of
them. A test asserts that no other file sends any of the three.

`PanelsChanged` and `SettingsChanged` reach `Canvas` through `Canvas:RenderAllSoon`: above
`C.RENDER_STEP_ABOVE` (15) panels the repaint runs a step a frame through `LibKa0s-Stepper-1.0`
(`core/StepperSetup.lua`), at most `C.RENDER_STEP_MAX` (8) panels a step, and at or under it it is
`RenderAll` in one frame (`performance-§13`; `docs/performance.md` ▸ *What the 2026-12-19 perf run
changed*). An unlock does the same. The loading screen's repaint, the stand-up and stand-down, and
the combat edges stay one frame.

`Canvas:Enable()`, which installs those subscriptions, is called from **`NS.StandUp`**
(`core/LifecycleSetup.lua`). `OnEnable` runs that stand-up whenever nothing holds the addon down. This is not
incidental: an early build omitted it, so every message broadcast into a bus with no listener and
nothing was live. The only repaints left were the two paths that call `Canvas:RenderAll()` directly
(lock/unlock and test mode), which is why panels appeared frozen until test mode was toggled. The
test harness hid it by calling `Canvas:Enable()` itself; it now drives the real `OnInitialize` /
`OnEnable`, so a dropped step fails the suite.

## Slash Commands

`/pm` (and the `/panelmaster` alias) via AceConsole. Every verb comes from `NS.COMMANDS` in
`settings/Slash.lua`, so the help index and the settings landing page's command list are generated
from one table and cannot drift. No hand-kept copy of the descriptions is carried anywhere: `slash-dispatch.md` names the verbs to
structure its own prose, and that is the only list of them outside the table.

Report verbs: `panels` and the field dump `panel <name>` are reports (LibKa0s#79): they write
through `NS.DebugLog:Report` to the debug console, ungated, show it, and print one pointer line in
chat; an empty registry and every refusal stay in chat (`slash-dispatch.md`). The field dump is
titled by the panel's own name, so `/pm panel dumped` or `/pm panel 1` heads it `panel Dumped`.

Schema-driven verbs: `config version get set list reset resetall debug diagnostics enable disable help` — `resetall` is a
**profile reset** (`options-ui-§12`): confirm-gated, the same act as Profiles → Reset Profile, and it
takes the player's panels with it because `db.profile.panels` is in the profile. Profile verb:
`profile` — bare lists the profiles with the current one marked, `profile <name>` switches to an
**existing** profile (quotes stripped, case and inner spaces kept; an unknown name is refused with the
list, never created). The row is this addon's and the behavior is `LibKa0s-Slash-1.0`'s
`CliProfile` (minor 17), reached through the descriptor's `profiles` field; the switch lands in
AceDB's `SetProfile`, so the same `OnProfileChanged` handler a Profiles-page switch runs does the
rebuild and writes the one `[Profile]` line. Skin verb: `skin`, right after `config`, the
reserved verb behind every Ka0s addon's `/xx skin` (LibKa0s v1.82.0's `O.SkinVerb`): it opens the
first-run skin picker on demand, whatever `skin.pickerSeen` says, through `NS.RunSkinVerb`
(`core/SkinSetup.lua`). A feature verb, so it is refused while disabled; in combat the library
prints its gray line on every call; without LibKa0s it prints the library-absent line. Panel verbs: `new
delete rename panels panel unlock lock recover` — no `test` verb, because unlocking is this addon's
test mode (`options-ui-§15`). `enable` and `disable` are **aliases** onto `settings.enabled`, the
path the Master-controls checkbox writes, through the same write seam and holding no state of their
own (`slash-commands-§2`). While the addon is **disabled** the whole reserved surface still answers
— a bare `/pm` opens the settings panel, and the standard's thirteen reserved verbs (`help config
version enable disable debug perf diagnostics get set list reset resetall`, read from
`lib.LIVE_VERBS`) stay live, which standard v2.57.0 restored after v2.56.0 briefly narrowed it, and
so does `profile`, the one host verb this addon adds to its own live set so a player can switch to a
profile where the addon is enabled without opening the panel.
`perf` sits in that set as a **reservation**, not a command: this addon does not register it —
`NS.COMMANDS` (`settings/Slash.lua`) holds 22 verbs as measured on 2026-11-06, and `perf` is not among them — so the
twelve reserved verbs it does ship, `diagnostics` among them (`debug-logging-§14`), are the ones
that behave normally. The only
refusal is the addon's own **feature verbs**, on one tagged line naming `/pm enable`, and that gate is **the library's**:
`settings/Slash.lua` passes `isEnabled` and `brandName`, and a `liveVerbs` that is
`lib.LIVE_VERBS` plus `profile` and narrows nothing. Verb
detail and the host/library split in
**[slash-dispatch.md](slash-dispatch.md)**; what *disabled* actually means in
**[The disabled state](#the-disabled-state-is-total-slash-commands-7)** below.

## The launcher (`launcher-§1`)

**Owner: `core/LauncherSetup.lua`**, which publishes `NS.Launcher` — a `LibKa0s-Launcher-1.0`
instance. `NS.Launcher:Register()` is called once, from `addon:OnInitialize`, after `NS:InitDB()`.

It is **one** LibDataBroker-1.1 object of `type = "launcher"`, registered twice: with
LibDBIcon-1.0, which draws the minimap button, and under the same name for any broker display the
player runs (Titan Panel, ElvUI data texts, Bazooka), which draws its own row from that same object.
One `OnClick`, one icon, one label — so `launcher-§2`'s click rule holds on both surfaces by
construction rather than by two implementations agreeing. The name is the **folder** name,
`PanelMaster`, because LibDBIcon keys the button's saved position by it.

| Part | Where it lives | Note |
|---|---|---|
| The object and its clicks | `core/LauncherSetup.lua` → the library | `LibKa0s-Launcher-1.0` minor 4 (`launcher-§2`, standard v2.67.0) owns both buttons. **Left-click opens the settings panel**, in either state. **Right-click opens the options menu** — the client's context menu, titled `Ka0s Panel Master` — with the entries **Enabled · Locked** (the row the standard's `ADDONS.md` records): *Enabled* is `isEnabled` + `setEnabled` → `NS.Slash:CliEnable`, the body of `/pm enable` / `/pm disable`; *Locked* is `isLocked` + `toggleLock` → `NS.Slash:CliLock`, the body of `/pm lock` / `/pm unlock`, which writes `state.locked` through the same seam the *Lock frame* checkbox writes through. No *Test mode* (unlocking is this addon's preview; there is no test mode) and no *Show window* (no primary window). Below the two checkboxes the library adds two action rows: **Open settings** (on every host, never grayed) and, since Launcher minor 6 (SF-F2), **Open skin selector**, offered because the descriptor passes `openSkinPicker` → `NS.RunSkinVerb` (the act of `/pm skin`) and this addon is a registered skin owner; it grays with *enable the addon first* while disabled. The descriptor holds no copy of either state. `tests/test_launcher.lua` drives the menu through `tests/mock_menu.lua`; `tests/test_launcher_skin_entry.lua` pins the `openSkinPicker` wiring. |
| The status tooltip | `core/LauncherSetup.lua` → the library | Drawn by `LibKa0s-Launcher-1.0` (`launcher-§1`; minor 3, hints fixed at minor 4) on every hover, **disabled included**; the descriptor only answers it, read on every show: `version` (`NS.Version`, the TOC's `## Version`), `isEnabled` (the master switch, `NS.IsAddonEnabled`), `isLocked` (`state.locked`, the *Lock frame* row). The hints are the library's fixed `Left-click: Open settings` / `Right-click: Options menu`. No `isTestMode` (there is no test mode) and no `onTooltipShow` (nothing of its own to add). `tests/test_launcher.lua` pins every line through the object's `OnTooltipShow`. |
| The icon | `C.ICON_PATH` (`core/Constants.lua`) | `media/logos/panelmaster.logo.128.tga`, the same file the TOC's `## IconTexture` names (`launcher-§4`). `tests/test_constants.lua` asserts the two spellings name one file and reads its header bytes. |
| The broker label | `core/LauncherSetup.lua` | `Ka0s Panel Master` — the **brand name in plain text** (`launcher-§1`), which is what a broker display prints in its row beside the other Ka0s addons. Deliberately **not** the TOC `## Title` and not wired to it (a Title may carry color escapes, and one in the collection does), and not the folder name, which is the registration `name` above. A literal here, with no escape sequence of any kind. |
| The visibility row | `settings/Schema.lua` | *Minimap button*, composed by `MasterControls`' `minimapPath` — `/pm get global.minimap.shown`. Stored at `db.global.minimap.hide` — LibDBIcon's own table, handed to the library whole. `S:Get`/`S:Set` **negate**: the row says shown, the key says hidden. No `shown` key is ever stored. |
| The stored default | `defaults/Global.lua` | `minimap = { hide = false }`, **declared** rather than seeded, which is what materializes the table (`architecture-§5`). `minimapPos` is LibDBIcon's to write and has no row. |
| The libraries | `libs/LibDataBroker-1.1`, `libs/LibDBIcon-1.0` | Vendored and listed in the TOC's `# Libraries` block. Both are resolved with `LibStub(..., true)` at Register time, so a client missing either degrades by name and raises nothing. |

**The scope is global on purpose**: a minimap button belongs to the installation, and no migration
is owed because no minimap table was ever stored in `db.profile`. Whether it is shown survives both
*Reset all settings* and the General page's **Defaults** (`launcher-§3`); the per-reset finding, and
the `tests/test_launcher.lua` cases that hold it, are in [schema.md](schema.md).

## Event Subscriptions

| Event | Handler | Why |
|---|---|---|
| `PLAYER_ENTERING_WORLD` | `NS.ArmSkinPicker()`, and `Canvas:RenderAll()` a frame later (`NS.NextFrame`) | Panels are drawn here, not at `OnEnable`: every panel is anchored to `UIParent`, and `UIParent`'s final size and the frame anchors are settled by this event, not that early. (Off-screen recovery is on demand only, `/pm recover`.) The first-run skin picker's login start is armed here, once per session, two seconds in (`core/SkinSetup.lua`). |
| `PLAYER_REGEN_ENABLED` | `Canvas:RenderForCombat(false)`, then `Unlock:ResumePending()` a frame later (`NS.NextFrame`) | Replays a combat-deferred unlock (one requested in combat, or one put away at the pull), and repaints for the visibility rules that depend on the combat state: every panel when `settings.visibility` does, else only the panels whose own `visibility` does. |
| `PLAYER_REGEN_DISABLED` | `Unlock:LockForCombat()`, then `Canvas:RenderForCombat(true)` | Puts away an unlock made before the pull, onto the queue `PLAYER_REGEN_ENABLED` replays, so no panel is draggable in combat. Then the other half of the general-visibility rule (`options-ui-§15`). Panels are non-secure, so showing or hiding one at the start of a pull needs no gate. |
| `ADDON_LOADED` | `PanelAttach.Settle()` | A panel attached to a frame that did not exist yet ([#13](https://github.com/tusharsaxena/PanelMaster/issues/13)) looks again: the frame may belong to the addon that just loaded. Only panels already drawn are retried, so nothing paints before the first `PLAYER_ENTERING_WORLD`. |
| `PLAYER_LOGIN` | `Panel:Register()` | A second **eager** attempt at settings-category registration. Subscribed from `OnInitialize`, not `OnEnable`: AceAddon runs `OnEnable` from inside its own `PLAYER_LOGIN` handler, and subscribing mid-dispatch misses that firing. |

The render pipeline these drive, and the combat gating around unlock and the options panel, are in
**[data-flow.md](data-flow.md)**.

**The first four are registered by `NS.StandUp` and unregistered by `NS.StandDown`, not by
`OnEnable`** — see the next section. `PLAYER_LOGIN` is the exception, because it is setup.

**Every registration is pcalled through Core** (`events-frames-taint-§1`): all five go through
`NS.SafeRegisterEvent` (`core/CoreSetup.lua`), so a name the client refuses is appended once to
`NS.State.rejectedEvents` and costs only itself; the other registrations, `Canvas:Enable()` and the
repaint still happen. The rejected list is surfaced as the `events` section of
the `/pm diagnostics` report, the last before the library's `timing` section ([debug.md](debug.md)). `NS.StandDown` keeps its bare `UnregisterEvent` calls. The first-run skin picker's combat hold is a sixth, separate registration: a one-shot `PLAYER_REGEN_ENABLED` on a private target of `core/SkinSetup.lua`'s, also through `NS.SafeRegisterEvent`, made only while a start waits out combat and dropped by the stand-down.

## The disabled state is total (`slash-commands-§7`)

**Disabled means the addon is not running**, not hidden. `core/LifecycleSetup.lua` publishes
`NS.Lifecycle` (one `LibKa0s-Lifecycle-1.0` instance, two named holds, `disabled` and `perf`, on one
latch) plus `NS.StandDown`, `NS.StandUp`, `NS.IsAddonEnabled` and `NS.RefreshEnabled`. The stand-down
drops the renderer's bus subscriptions, the four game events above, the mouseover `OnUpdate` and
every panel frame at the source; the chat command, the settings registration, the AceDB handle with
its profile callbacks and the launcher survive, because they are setup. There is no secure work, so
nothing is held for a pending completion, and restoration is from current state. The tables, the
reasons and the survivor list `tests/test_disabled.lua` asserts by name are in
**[lifecycle.md](lifecycle.md)**.

## Skins

PanelMaster wears the collection's skins (`skinning-§3`) through `core/SkinSetup.lua`, which registers
the owner `"PanelMaster"` and publishes `NS.Skin` and the read, write and apply seams. The choice is
per-profile under `profile.skin`, set on the General page's **Skin** tab (the library's
`O.AppearanceTab`). The unlock overlay, the Panels picker's *(disabled)* marker, the acquired AceGUI
widgets and the debug console follow the skin; **the panels themselves never do**, because they are
the player's content. The seam, what follows and what does not, the first-run skin picker, the font
outline, EllesmereUI and the gates are in **[skins.md](skins.md)**. The 0.08 icon crop
(`skinning-§11`, LibKa0s v1.138.0) has no site here, since no surface draws game icon art; the
exempt `SetTexCoord` uses (accent bars, the player's artwork) are listed in
[rendering.md](rendering.md) → *Icon art*.

## Frame layering

The whole stack is stated once, in the header comment of `NS.Constants.LAYERS`
(`core/Constants.lua`, `frame-layering-§5`); every `SetFrameStrata` and `SetFrameLevel` in the addon
reads that table, and `tests/test_layers.lua` pins it. The addon's tiers:

- **Panels (T1b, player-layered backdrops).** The record's `strata` (any of the eight, see the
  register below) and level `level × LAYERS.PANEL_STRIDE`, with an eleven-rung internal ladder: artwork
  below the fill, fill, artwork above the fill, border, accent container, accent bars, accent bar
  border, artwork above all, the text label (#2), unlock overlay. A new frame states `LAYERS.STRATA.BACKDROP` (`LOW`) at
  creation. Panels on the same strata and level can interleave, and the Frame level tooltip says so.
- **Unlock overlay (T2, edit chrome).** Its own strata while unlocked, `max(panel, HIGH)`, fixed and
  re-lifted on every render; mouse-off, which is what allows the `HIGH` floor.
- **The addon's confirmations (T6).** Blizzard's StaticPopups at `DIALOG`, never re-strata'd. While
  one is shown, an unlocked panel at `DIALOG` or above goes mouse-off and is re-armed by a render
  when the last popup closes.
- **Library and Blizzard tiers it relies on.** The debug console (`DIALOG`), the first-run skin
  picker (`DIALOG`), its copy window
  (`FULLSCREEN`), AceGUI pullouts and the color picker (`FULLSCREEN_DIALOG`), an open pullout and
  tooltips (`TOOLTIP`), the Settings panel (`HIGH`) and the LibDBIcon button (`MEDIUM`).

## Taint Notes

There is none to speak of, and that is a design property rather than luck: the addon creates only
non-secure frames of its own, never reparents anything, and never calls a protected API. The single
protected call anywhere near it is `Settings.OpenToCategory`, which is refused under lockdown.

The one place it reaches another frame is attaching a panel to a target frame
([#13](https://github.com/tusharsaxena/PanelMaster/issues/13), `modules/PanelAttach.lua`), which the
player names. It anchors its **own** panel to the target (`SetPoint` on the panel, never on the
target; anchoring a non-secure frame to a secure one is allowed in and out of combat) and post-hooks
the target's `OnShow`, `OnHide` and `OnSizeChanged` with `HookScript`, which is taint-safe on a
Blizzard secure frame. The hook body writes nothing but this addon's own panel (`events-frames-taint-§10`).
It never reads the target's position, and its size only through a pcall that treats a secret answer
as unreadable. A target the client will not anchor to (an anchor loop through another addon's frame,
or a frame that accepts only trusted anchors) makes the pcalled `SetPoint` fail, and the panel falls
back to its own geometry. `HookScript` has no unhook, so the hook body is gated on the stand-down
latch (`slash-commands-§7`'s carve-out for a one-way registration), and `NS.StandUp`'s repaint
re-applies what it skipped.

## Known Limitations

The addon serves Retail and WoW Forever (Interface 120107, 16001), one codebase and no client
branching ([Per-client features](#per-client-features)); no Classic flavor. Six limitations, each with its reasoning — CLI names with spaces, a renamed panel's frame name, frame-name
reservation across renames, player-class-only coloring, the Panels
list's ASCII-only sort, and manual `/pm recover`. All in **[scope.md](scope.md)**.

## Documentation map

Every `.md` under `docs/` appears in exactly one table below (`documentation-§3`). Frozen and
generated directories are named once each and never enumerated per run: `docs/audits/`,
`docs/reviews/`, `docs/automated-tests/`, `docs/revendor/`, `docs/superpowers/`,
`docs/settings/` (the frozen bundle `/dev-copilot:wow-settings` writes per run),
`docs/debug-coverage/` (the frozen bundle `/dev-copilot:wow-debug-coverage` writes per run),
`docs/pre-release-checklist/` (the record `/dev-copilot:wow-release-checklist` writes per run; the
`attempt.json` beside its dated folders is a living file, not a frozen one),
`docs/test-sim/` (the frozen bundle `/dev-copilot:wow-test-sim-mode-data` writes per run) and
`docs/settings-rework/` (history: `docs/settings/` replaced it, and it gets no new bundles).

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon draws, and what it deliberately refuses to become |
| `module-map.md` | Every non-vendored file, what it publishes, and the load order the seams pin; the declined LibKa0s adoptions |
| `schema.md` | The two SavedVariables scopes, the panel record, the skin keys, artwork fields, sanitizing, the schema runtime and its stub |
| `settings-panel.md` | The four canvas pages and the two AceGUI widget workarounds |
| `data-flow.md` | Record → spec → frame, the frame ladder and pool, the leftover-sample sweep, combat, events |
| `common-tasks.md` | Add a setting, a verb, a panel field, an artwork entry, a migration |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `slash-dispatch.md` | Present | 22 verbs in `NS.COMMANDS` as measured 2026-12-08 (threshold is 8) |
| `profiles.md` | Present | AceDB profiles are user-visible — the Profiles settings page |
| `debug.md` | Present | The diagnostics report's sections (`modules/Diagnostics.lua`) `NS.DebugBuild`, `NS.DebugOnce` and the tag-by-tag Coverage map are the addon's own, beyond the library console |
| `message-bus.md` | Not applicable | Three messages; threshold is more than ten. The table lives in `ARCHITECTURE.md` → `## Message Bus` |
| `midnight-quirks.md` | Present | Clients includes Retail (Retail · Forever, documentation-§3 since v2.117.0): the vendored client-quirks catalog (client-quirks-§1). The addon's own section is empty — no client-version workaround of its own; the one fixup this addon ever carried was for a vendored **widget**, not a client behavior, and that widget is gone: the library's `Ka0sMedia_*` pickers replaced it |
| `forever-quirks.md` | Present | The addon ships on WoW Forever (Clients `Retail · Forever`): the vendored Forever quirks catalog (forever-quirks-§1). The addon's own section is empty |
| `compat-layer.md` | Present | 19 shims in `core/Compat.lua` as measured 2026-12-25, by the `documentation-§3` count, nine of them PanelMaster's own (threshold is 3) |
| `perf-analysis/README.md` | Not applicable | `LibKa0s-Perf` is declined on structural grounds ([`LIBKA0S-31`](https://github.com/tusharsaxena/PanelMaster/issues/31)); see `## Documented deviations` and `performance.md` |
| `known-limitations.md` | Not applicable | `## Known Limitations` is 7 lines as of 2026-12-08 (it spills at roughly 60); the six limitations themselves live in `scope.md` |
| `taint.md` | Not applicable | `## Taint Notes` is 19 lines as of 2026-12-16 (it spills at roughly 60) |
| `forever-probes.md` | Not applicable | Clients includes Forever, but the addon carries no unanswered WoW Forever probe as of 2026-12-08: no probe sheet and no `probe` verb, and the own section of `forever-quirks.md` holds none |

### Verification and record

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate |
| `smoke-tests.md` | The in-game smoke-test suite |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The performance position and the sweep behind it |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated, except the watch list's authored Disposition column |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `rendering.md` | Mouseover fade, the four accent bars, the artwork pipeline, the Sunn composite adapter |
| `artwork-spec.md` | Authoring artwork for the addon: folder tree, naming, the cleaner, source-image choice |
| `localization.md` | The `NS.L` seam, the key-is-the-string rule, and the 1.0.0 unwrapped position |
| `media.md` | What ships under `media/`, and why each asset is there |
| `skins.md` | How the addon wears the collection's skins: the seam, what follows and what does not, the first-run picker, the font outline, the gates |
| `lifecycle.md` | The disabled state: what the stand-down tears down, what survives as setup, and restoration from current state |
| `curseforge.json` | The CurseForge-only project settings (categories, flags, relations, logo hash) that `/dev-copilot:wow-update-curseforge-project` manages; absent keys are unmanaged |

## Documented deviations

The **single home** for a ratified deviation from the Ka0s WoW Addon Standard (`documentation-§3`).
A decision may be *reasoned* at length in this repo's GitHub issues or in a frozen
audit bundle, and the **Why** column cites that id — but a deviation that is not in this table is
**not ratified**, and an audit that cannot find it re-files it as an open MUST failure every cycle.

This is not a graveyard. A row whose cited rule the standard has since changed — so the behavior is
now mandated or permitted outright — is **retired**, not kept for the history.

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `performance-§1` (the wiring MUST) | No `core/PerfSetup.lua`, no `PanelMasterPerfDB`, no `perf` verb. (`tests/perf.lua` exists since 2026-12-20 for the `performance-§13` frame budgets, which this row does not cover.) The `perf` verb stays **reserved** so it can never mean anything else here. | **Ratified as a deviation from `§1`, NOT as a `§12` exemption — `§12` does not apply and is not claimed.** The addon's one in-combat path is a single shared `OnUpdate` (`modules/CanvasMouseover.lua`, `mouseoverTick`) whose whole body is, per mouseover-tracked panel, one `NS.Compat.MouseIsOver`, a step of arithmetic and one `SetAlpha`. It polls at 10Hz; since the fade was animated ([#8](https://github.com/tusharsaxena/PanelMaster/issues/8), re-argued 2026-12-13) it visits every frame only while some panel is between its two alphas, which ends at most `C.MAX_MOUSEOVER_FADE` (1 s; 0.3 s at the default lengths, which the player can set per panel since 2026-12-31) after the cursor last crosses a faded panel, and then drops back to the poll. The per-frame phase is bounded by the player's own cursor, not by anything a raid does. The cost is bounded by a number the player sets: panels with *Fade unless hovered* (the `mouseover` field) ticked, which defaults to `false` (`C.PANEL_TEMPLATE` in `core/Constants.lua`). With none ticked the driver is never created; with the set emptied afterwards the frame survives but its script does not — `SetMouseoverTracked` clears the `OnUpdate` on the untrack that empties the set, and `ensureMouseoverDriver` re-installs it when the set refills, so the dormant cost is no per-frame callback at all. There is no per-record work, no allocation, no scan that grows with saved data, and nothing whose cost a raid can change. Wiring the full harness — a setup file, a second SavedVariables global, a slash verb and a `suspend`/`resume` contract — to bracket two API calls per panel at 10Hz, or per frame for the second at most that a fade runs, is a cost the measurement could not repay. Owner's decision, 2026-08-25, over [#31](https://github.com/tusharsaxena/PanelMaster/issues/31) and [#44](https://github.com/tusharsaxena/PanelMaster/issues/44). | 2026-08-25; re-argued 2026-12-13 for the animated fade (#8) | Any of: a second `OnUpdate` or repeating ticker; `updateMouseover` growing work that is not O(tracked panels) of two API calls; the per-frame phase outliving a running fade (`mouseoverTick` staying off the 10Hz poll once every panel has settled); a panel count that stops being player-bounded; or `performance-§12` gaining a bounded-cost clause upstream, at which point the exemption becomes claimable and this row is replaced by one that cites it. |
| `events-frames-taint-§8` (the pre-formatting **SHOULD**) | Roughly 25 chat and slash lines build their text with `("…"):format(…)` or `..` before handing it to `NS.Print` — `settings/Slash.lua`, `settings/PanelEditor.lua`, `settings/PanelEditorTabs.lua`, `settings/Schema.lua` — rather than the preferred `print("count", n)` varargs form. | **The MUST does not engage here, and this was re-graded, not waived.** §8 scopes the MUST NOT to call sites whose arguments are, or derive from, a return of a named combat-protected API. This addon reads **none** of them: a whole-repo sweep of `core/ modules/ settings/ defaults/ locales/` for the trigger set (`UnitGetTotalAbsorbs`, `UnitGetTotalHealAbsorbs`, `UnitGetIncomingHeals`, `UnitHealth`, `UnitHealthMax`, `UnitThreatSituation`, `UnitDetailedThreatSituation`, the aura amount/`points` fields, `UNIT_AURA`) returns nothing, and the only unit and AddOns APIs it calls at all are `UnitAffectingCombat` (`core/Compat.lua`) and the `C_AddOns` readers `GetAddOnMetadata`, `GetNumAddOns` and `GetAddOnInfo` (the class color resolves through the library's `ResolveColor`). Every one of these lines formats values the addon owns — a panel name, a stored geometry field, a count it computed, a literal — so none can be handed a secret and the residue is the SHOULD, graded Info. Neither of §8's two unrelaxed points is touched: no site calls the global `print()` (every file takes `local print = NS.Print`), and the seam's guarantee is unconditional — `core/CoreSetup.lua` publishes the library's `IsConcatSafe` / `SafeToString` and builds the printer from `lib:New`, so every argument is stringified through the `table.concat` probe whatever a call site hands it. Converting the sites is therefore a readability change with no reachable behavior, and is declined at `1.0.0`. | 2026-08-05 | The first chat or debug line whose arguments include, or derive from, a return of any API in §8's trigger set — that site converts as a MUST, and an audit files it as one. Re-check also when §8's trigger list grows upstream. And the first non-English locale file added to `locales/` (the change that retires the `localization-§1` row below): it routes these sites through `L[...]`, formatted once at the call site (`L["…"]:format(…)`), which §8 as of standard v2.127.0 rules compliant for addon-owned arguments because its SHOULD NOT covers only non-localized text, so that change retires this row. |
| `frame-layering-§1` (player-chosen strata: `BACKGROUND` to `HIGH` only) | A panel's **Frame strata** and **Default frame strata** offer all eight strata, `DIALOG` to `TOOLTIP` included, and a panel's level is the player's too. | PanelMaster is the standard's own example of a **player-layered backdrop**, whose purpose is letting the player compose strata and level, and `§1` lets such an addon offer every strata as a row here. A high-strata backdrop is a legitimate choice (`core/Constants.lua`'s `C.STRATA` comment); both rows' tooltip is the library's `O.StrataTooltip(C.STRATA)`, which says what `DIALOG` and above cover. What `§1` asks in return is met: the four confirmation popups stay answerable while panels are unlocked (`NS.Unlock:PopupShown` / `PopupHidden`, `tests/test_layers.lua`). The debug console and the Settings window are not covered by that hand-off; `/pm lock` is their escape. Decided in the 2026-10-24 frame-strata run (`Ka0sAddonsCommonTasks/docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/`, PanelMaster analysis). | 2026-10-24 | The standard dropping or narrowing the player-layered backdrop variant, or this addon's value set changing (which is a migration). |
| `localization-§1` | Two user-facing strings route through `NS.L`: the collection's library-absent line (`"%s is unavailable: the LibKa0s library did not load."`, `slash-commands-§1`), printed by `Sl:LibraryAbsentLine` and by the degraded DebugLog stub's `RunDiagnostics` (`core/DebugLogSetup.lua`), and the `profile` verb's `NS.COMMANDS` description. (The launcher tooltip's two left-click hints went with Launcher minor 4, whose hints are the library's.) Everything else — every label, tooltip, other slash line and message — is still hardcoded English. | `1.0.0` ships **English-only** — the second of the two terminal compliant states `localization-§3` names, not an open routing gap. Both MUSTs are met unconditionally: the `NS.L` seam is exported with the key-returning metatable fallback (`locales/enUS.lua`, the `NS.L` metatable) and `enUS.lua` ships, so a later pass wraps strings without touching call sites. Reasoned in `locales/enUS.lua`'s header comment. Panel **names** are user data and must never route through `NS.L`; neither must the stored `point` / `strata` tokens (`localization-§4`). | 2026-08-05 | The first non-English locale file added to `locales/` — that change routes the strings and retires this row |

**Retired rows** (date and evidence; the reasoning is in the cited issue or bundle):

- `architecture-§5` (the fields on a panel): 2026-10-01, [#54](https://github.com/tusharsaxena/PanelMaster/issues/54) over [#49](https://github.com/tusharsaxena/PanelMaster/issues/49).
- `options-ui-§16` ×3 (border, bar and bar-border blocks): 2026-09-12, [#48](https://github.com/tusharsaxena/PanelMaster/issues/48), `docs/revendor/2026-09-12-v1.31.0/`.
- `documentation-§4` (no root `TODO.md`): 2026-09-08, PM-029 (`docs/audits/2026-09-07/`, closed in `docs/audits/2026-09-08/`).
- `options-ui-§1` (Master controls absent on a library-less load): 2026-09-08, `M5-02` (`docs/audits/2026-09-08/`).
- `line-endings-§5` (extension-less binary mark): 2026-09-08, `M5-02` (`docs/audits/2026-09-08/`).

### Files over the 1500-line cap

`layout-§1` caps every **authored** `.lua` file this repository tracks at 1500 lines — `tests/`
included, with vendored code (`libs/`, `tests/_kit/`) the only carve-out that reaches anything here.
Nothing in this repo is generated non-shipping data, so the second carve-out has no instance and
`tests/run.lua` sets no `Kit.layoutCap`. A file **over** the cap has three terminal states and no
others: peeled, an open issue naming the seam a peel would follow, or a ratified row in the register
above carrying a re-check trigger. This census records which one each breach sits in. The kit's gate,
`tests/_kit/test_layout_cap.lua` (kit revision 25, LibKa0s v1.55.0), reads it from here and fails the
suite on an over-cap file it does not name, on a row naming a file that is no longer over the cap,
and on a heading that is missing, misplaced or standing empty.

**Nothing is over the cap today.** Measure it, rather than trusting a figure written here, with

```
git ls-files '*.lua' | grep -v '^libs/' | grep -v '^tests/_kit/' | xargs wc -l | sort -rn
```

The first line after the total is the largest authored file; while it reads under 1500, this
census stays empty. The 1000–1500 band is not recorded here: `layout-§1` and `automated-tests-§4`
disposition it only in the *Files by `layout-§1` band* table of
[`automated-tests/RESULTS.md`](automated-tests/RESULTS.md), whose rows the runner generates and whose
`Disposition` cell is the one authored field (past peels are in
[#47](https://github.com/tusharsaxena/PanelMaster/issues/47) and the automated-test bundles).

**Retired on 2026-09-23: this repo's own band gate** — the kit's `test_layout_cap.lua` took the
cap, and the band moved to the watch list (`docs/revendor/2026-09-23-v1.55.0/`).
