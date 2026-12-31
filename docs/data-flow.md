# Data flow

Record → spec → frame: how a stored panel record becomes something on screen, the frame ladder it is
placed in, the pool that owns the frames, and the events that drive a render. The stored shape is
[schema.md](schema.md); the artwork and accent-bar drawing detail is [rendering.md](rendering.md).

The README's player-facing description of how panels work is the same pipeline one level up; the two
must not contradict each other.

**How a field edit reaches the record** ([#54](https://github.com/tusharsaxena/PanelMaster/issues/54)).
An editor control, `/pm panel <name> <field> <value>` and a drag-stop all call into
`NS.Registry` (`:Set`, or `:SetPosition` for a move), which resolves the name or id and hands the
write to the schema seam as `SchemaRuntime.Set("panel.<field>", value, id)` (a move, and every
whole-record verb, is one `SetMany` with that id). The seam resolves the id to the record
(`S.ResolveRoot`), parses and repairs the value through the row's normalize, stores it, writes the
one `[Set] panel.<field> = <value> on '<name>'` line, and calls the descriptor's announce:
`NS.Registry.AnnounceWrite`, which repairs the whole record and sends `PanelChanged` with the id.
The canvas repaints that one panel and the open editor refreshes in place. `Recover` and
`ResetPositions` hold the per-panel announce back and send one `PanelsChanged` instead.

`Canvas.BuildSpec(record, settings, inCombat)` is **pure**: record + settings + the combat state →
exactly what the frame should look like, with every value already validated and clamped. All of
"what does this panel render as" is therefore unit-testable headlessly, and `applySpec` is a thin,
uninteresting application of the result. `spec.shown` folds **four** independent switches into one
answer so no call site has to remember them: the addon-wide master (`settings.enabled`), the
addon-wide general-visibility rule (`settings.visibility`, decided by the separately published and
equally pure `Canvas.VisibilityShows(mode, inCombat)`), the panel's own `enabled`, and the panel's own `visibility`,
decided by the same function. The two rules combine, so a panel shows only when both say yes. `inCombat` is
an input rather than something read inside, which is what keeps the rule assertable; a caller that
omits it gets the out-of-combat answer, which is what every profile written before `visibility`
existed already meant.

**A fifth switch sits one level up, in `Canvas:Render` rather than in `BuildSpec`, and it is the
stand-down rung** (`slash-commands-§7`): `NS.Lifecycle:IsDown()` forces `spec.shown` false whenever
any hold is taken. It is not in `BuildSpec` because the latch is not one of that function's three
pure inputs, and it is not an imperative sweep of `Hide()` because a hidden frame comes back — the
next combat transition or settings change re-renders it, and the addon is visibly running again
while it claims to be off. It is a different question from `settings.enabled`, which answers the
player's master switch; the latch's other hold has nothing to do with that switch. Nothing shows a
panel frame except `Canvas:Render`, so one rung there reaches every path. Every show and hide it
makes goes through the library's fader (`NS.Compat.FadeSetShown`, LibKa0s#98), so all five switches
fade; [rendering.md](rendering.md) ▸ *Showing and hiding* has the detail.

The other two addon-wide rows on the **Master controls** tab are honored in the same place, as
**multipliers** rather than replacements: `settings.scale` multiplies each panel's own `scale` and
`settings.alpha` its own `alpha`, so the editor's per-panel sliders keep showing what the player
typed for that panel. All three degrade to the identity, so a profile written before they existed
renders exactly as it did.

A panel is drawn as a background **texture** (an LSM `background` name, tinted with the resolved
color) plus a `BackdropTemplate` **edge** (an LSM `border` name at the user's thickness). The
backdrop's `bgFile` is deliberately unused — it insets under the edge, and a panel wants its fill to
run to the frame's actual bounds.

That fill texture lives on its **own child frame** (`f.bgFrame`, `SetAllPoints`), not on the panel
frame itself. The reason is artwork: a child frame always draws above its parent's textures whatever
draw layer those use, so with the fill on the panel there is **no** frame level a child could take
to get underneath it, and `artLayer = "BELOW_BG"` would be unreachable. The texture keeps the field
name `f.bg`, so every call site and test that paints it is unchanged; only what it hangs off moved.

The border lives on its **own child frame** (`f.borderFrame`), not on the panel frame itself. A
backdrop is always drawn at its own frame's bounds, so moving the border in or out relative to the
panel — `borderOffset` — is only possible by moving the frame that carries it. Being a child, it
inherits the panel's strata, level and alpha automatically, so the border can never end up on a
different layer from the panel it belongs to.

`SetBackdropBorderColor` **must** follow `SetBackdrop`: applying a backdrop resets its border color
to white, so coloring first is silently undone. A test asserts the recorded color survives.

#### The frame ladder

Everything a panel draws sits on a child frame with an explicitly assigned level, ten slots deep,
stated once in `core/Constants.lua` (`C.LAYERS.LEVEL`; `C.ART_FRAME_LEVEL` maps the stored
`artLayer` token onto it) and applied in `applySpec` — except the accent bar border, set in
`applyAccentBorder` because that call can build it mid-render, the text label, set in
`modules/PanelLabel.lua` for the same reason, and the unlock overlay, which `modules/Unlock.lua`
builds lazily and sets itself:

```
f                             base          the panel frame
  f.artFrame        BELOW_BG  base + 1
  f.bgFrame                   base + 2      background fill
  f.artFrame        ABOVE_BG  base + 3      ← artLayer default
  f.borderFrame               base + 4
  f.accentFrame               base + 5      the bars' container
    accent bar ×4             base + 6
      bar.borderFrame         base + 7      the bar's own border (ships at size 1)
  f.artFrame        ABOVE_ALL base + 8
  f.labelFrame                base + 9      the panel's text label (#2, built when first shown)
  f.overlay.frame             base + 10     unlock outline and name label
```

The accent bars and their border are nested one level deeper than the other children, and they have
explicit rungs for that reason: a container at +5 does not reserve +6 for its children. Left
implicit, the bars tied with above-all artwork and the bar border tied with the unlock overlay, which
showed wherever a negative accent offset pulled a bar over the panel.

While a panel is unlocked, the overlay also takes a **strata** of its own, `max(panel, HIGH)`
(`NS.Unlock.ChromeStrata`), fixed and re-lifted after every `applySpec`, so a `LOW` panel's outline
and name show over the action bars while you edit. It takes no mouse, which is what allows that floor;
the panel itself takes the drag and keeps its own strata.

The unlock overlay is on the ladder at all because of this change. It used to be textures on the
panel frame itself, kept above the panel's art by *draw layer*; that works only while the art is
also a region of `f`. Once the fill became a child frame, frame level took precedence over draw
layer and the fill drew straight over the outline — so on every unlock, the gold
outline and the panel name vanished under the panel's own 85%-opaque background. It now has its own
frame above every other rung, which is what its job requires: nothing may cover the thing that makes
an invisible panel findable.

#### Panel levels are strided

`scale` is the panel's own frame scale, applied by `applySpec` **before** the size and the anchor —
that order is load-bearing, because a frame's scale is the unit both `SetSize` and `SetPoint`'s
offsets are expressed in, so setting it afterwards leaves the panel sized and placed in the previous
scale's units until some unrelated write repaints it. It is deliberately not folded into
`width`/`height`: the stored size is what the user typed and what the editor's sliders show. Bounded
by `C.MIN_PANEL_SCALE`/`C.MAX_PANEL_SCALE` (0.25–4.0) rather than by the artwork's own scale range
(0.1–4.0), because `artScale` resizes a texture inside a panel whose clickable area is unchanged
while this resizes the frame itself — a floor of 0.1 would walk straight around the `C.MIN_SIZE`
floor that exists to keep a panel findable and grabbable. One consequence worth knowing: because
`SetPoint` offsets are in the frame's own scaled units, changing the scale also moves the panel
relative to its anchor.

A panel's own frame level is `level × C.LAYERS.PANEL_STRIDE`, not `level`. A panel occupies eleven
rungs, so consecutive raw levels would *interleave* — one panel's accent bar landing on the same
frame level as the next panel's background fill, with the winner decided by frame creation order,
which the name-keyed pool does not keep in panel order. The `level` setting means "higher draws in
front"; the stride is what makes that true for every distinct value rather than only for values far
enough apart to clear the footprint. `level` is bounded by `C.MIN_PANEL_LEVEL`/`C.MAX_PANEL_LEVEL`
(0–100), named once and read by the Registry's clamp, `BuildSpec` and the editor's **Frame level**
slider, so the highest stack ends at frame level 1 110 (100 × the stride of 11, plus the overlay's 10). Panels on the **same** strata and level
still interleave rung by rung; the Frame level tooltip says so and tells the player to give
overlapping panels different levels (`frame-layering-§3`).

The levels are **spread out** rather than consecutive because the artwork has to *interleave* with
the other rungs: three of the ten slots are the same single `f.artFrame`, whose level is reassigned
per render from `C.ART_FRAME_LEVEL[art.layer]`. Frame levels are mutable at any time, so one frame
covers all three choices — three art frames per panel would be two created to sit hidden forever.
This is also the only arrangement in which "behind the background" and "above the accent bar" are
both expressible.

Left alone, every child frame merely defaults to `parent + 1`, which would pile the fill, the border
and the accent onto one level and leave their order to creation sequence. `base` is read back with
`GetFrameLevel()` rather than reusing `spec.level`, since the client clamps a frame's level and the
value that landed may not be the one asked for.

#### Frame names and the pool

Every panel frame is created under a global name, `PanelMaster_Panel_<slug>`, derived from the
panel's name by `Util.Slugify` **at create time and then stored on the record** as `rec.frameName`.
That is a **public contract**: another addon or a WeakAura anchors to it by name with no API call.
The slug keeps ASCII letters and digits, collapses each run of ASCII punctuation to one `_`, and
writes every byte >= 0x80 as two upper-case hex digits (`Ärger` gives `C384rger`), so distinct
non-Latin names get distinct frame names. Whether two names are the *same* name is decided apart
from the slug, by `Registry:FindByName` on `Util.FoldName` (ASCII plus a UTF-8 case fold for
Latin-1, Latin Extended-A, Greek and Cyrillic), so `Übersicht` and `übersicht` are one panel.

The frame name is **identity, like the id** — `Registry.FrameName` reads the stored field and never
recomputes it. `R:Reset` preserves it alongside `id` and `name`; `COPY_EXCLUDED` keeps `CopyFrom`
from smearing one panel's global onto another; and `R:Rename` does not touch it at all.

Three consequences follow, and all are load-bearing:

- **A rename is a relabel.** The panel keeps the frame it already had, so nothing anchored to it
  moves and no frame is abandoned. This is the fix for the pair of bugs (#6, #7) that the derived
  frame name caused: a frame's name is immutable after `CreateFrame`, so recomputing it meant a
  rename had to retire the old frame and stand up a new one — silently orphaning every external
  anchor, with no migration possible, and leaking one frame per distinct name typed.
- **Frame names must be unique on create, and only on create.** "Chat BG" and "Chat-BG" are two
  legal panel names wanting one frame name, and two frames cannot share a global. `Registry` refuses
  the second at create. It does **not** check on rename, because a rename claims no new global. A
  name that looks free can still be refused: a panel created as "Alpha" and later renamed still
  holds `PanelMaster_Panel_Alpha`, and the refusal names it.
- **The pool is keyed by frame name, not a flat stack.** A released frame can only be reused by a
  panel wanting that same name. Delete a panel and re-create it with the same name and you get the
  same frame back.

Frames are pooled rather than leaked (`hard rule #14`) — a user with thirty panels toggling the
master switch twice would otherwise leak sixty frames permanently — and the bound is now "one frame
per distinct frame name used this session", which renaming no longer grows.

The trade this buys, stated plainly: after a rename the frame name no longer matches the panel's
name and stops being derivable from it. Predictability at create was judged the lesser half of the
contract — you look the name up once, when you wire something to the panel, and the settings page's
name-box tooltip is where. Anchors that silently stop tracking, days later, are the worse failure.

The alternative considered and rejected: anonymous pooled frames plus `_G` aliases. It keeps a flat
pool, but hands out frames whose `GetName()` is `nil`, which breaks every consumer expecting a real
named frame.

`NS.SCHEMA_VERSION` is **3**. The v1 → v2 migration stamps `frameName` onto every panel by
deriving it from the name, which reproduces exactly the global that build already gave the frame, so
the upgrade moves nobody's anchors. `R.Sanitize` fills the field the same way for a record arriving
by another route (an imported profile, a test), which is what covers profiles other than the one
active when the migration ran. The v2 → v3 migration (R3-FRIZ) moves every stored string naming
`Ka0s Friz Quadrata TT`, which LibKa0s v1.85.0 deleted, to `Ka0s Ubuntu` in every stored profile
(`NS.RetireFonts`); Blizzard's own `Friz Quadrata TT` stays.

**Leftover sample panels.** Older builds had a test mode that wrote three sample panels into the
registry as real records, each marked `rec[C.PREVIEW_FIELD]` (`preview = true`). It is gone:
unlocking already shows every panel with its outline and name, so `options-ui-§15` (standard
v2.49.0) exempts this addon from a separate test mode and *Lock frame* is its switch. A profile an
older build saved mid-preview can still hold marked records, so `NS:SweepPreviewPanels()` stays. It
walks `db.profile.panels` backwards, removes every marked record and returns the count. It runs
from `NS:InitDB` — after `NS:RunMigrations`, before `NS:RegisterProfileCallbacks`, therefore before
`Canvas:Enable` and the first `RenderAll`, so a leftover is never drawn — and again on the
profile-reload path, since a copied profile can carry someone else's. It is idempotent. The marker
constant is all that is left of the machinery, and it is deliberately **not** in
`PANEL_FIELD_TYPE`, `PANEL_FIELD_ORDER` or `PANEL_TEMPLATE`, so the CLI cannot set it and a
normally-created panel never has it.

Panels are **non-secure** frames, so the render path is not combat-gated at all: creating, moving,
recoloring and hiding a plain backdrop frame is legal in combat, and gating it would mean a panel
that visibly failed to follow a settings change mid-pull. That is also what lets the combat
transition itself drive a repaint — `Canvas:RenderForCombat` runs on both regen events and repaints
**only** when a rule reads combat, since `Always` and `Never` answer the same thing either side of a
pull: every panel when `settings.visibility` is `inCombat` or `outOfCombat`, else only the panels whose
own `visibility` is. The common case is meant to cost one table read per panel and paint nothing.
Each handler passes the transition's own truth (`true` entering, `false` leaving) rather than letting
the render re-ask: `PLAYER_REGEN_DISABLED` fires before lockdown begins, so a render that asked then
drew the out-of-combat look for the whole fight. Every other render reads `Compat.InCombat()`, which
prefers the combat flag `UnitAffectingCombat("player")` over `InCombatLockdown` (`events-frames-taint-§2`).

Two things are gated, in the two different shapes the standard defines:

- **Unlock defers** (`events-frames-taint-§2`). Unlocking hands the user draggable frames, which is a
  bad thing to do mid-pull. `/pm unlock` in combat queues, prints a gray notice, and is replayed a
  frame after `PLAYER_REGEN_ENABLED` (a new pull in between keeps it queued). **Locking is never deferred** — it only makes the UI quieter, so refusing
  it would be the one case where the gate made things worse. An explicit lock also clears a queued
  unlock, or the queue would undo the user's own decision the moment combat ended. Per-panel unlocks
  queue and replay the same way, and a panel deleted mid-combat is dropped from the queue rather
  than resurrecting an unlock entry for a record that has gone. Nothing bypasses the gate. **An
  unlock already up when the pull starts is put away** (`Unlock:LockForCombat()` from
  `PLAYER_REGEN_DISABLED`, a gray notice): each global or per-panel unlock moves onto the same queue
  and is replayed at the combat exit, and a lock in combat drops it like any held request. **A
  stand-down drops the queue** (`NS.StandDown` calls `Unlock:DropPending("stood down")`):
  `PLAYER_REGEN_ENABLED` goes down with the rest, so a held request could only fire at some later
  combat exit after a re-enable. While the addon is down the gate stands aside and an unlock applies
  at once, since there are no frames to hand the player and nothing to replay it.
- **The options panel refuses** (`options-ui-§2`). `Settings.OpenToCategory` is protected, so
  `/pm config` in combat prints a gray notice and returns. It does **not** replay: a panel that pops
  itself open the instant combat drops steals focus during recovery. A page that is already on
  screen when combat starts, or is reached in combat through Blizzard's AddOns sidebar, is held by
  the library's **combat lock** (LibKa0s v1.46.1, `LibKa0s-Options-1.0` minor 22): it is covered
  with a gray *"Settings are locked during combat."*, every write through the options surface is
  refused with one gray chat notice per combat, and `PLAYER_REGEN_ENABLED` redraws it from current
  state. Nothing closes or re-opens the settings window from addon code.

| Event | Handler | Why |
|---|---|---|
| `PLAYER_ENTERING_WORLD` | `NS.ArmSkinPicker()`, and `Canvas:RenderAll()` a frame later (`NS.NextFrame`) | Panels are drawn here, not at `OnEnable`: every panel is anchored to `UIParent`, and `UIParent`'s final size and the frame anchors are settled by this event, not that early. (Off-screen recovery is on demand only, `/pm recover`.) The first-run skin picker's login start is armed here, once per session, two seconds in (`core/SkinSetup.lua`). |
| `PLAYER_REGEN_ENABLED` | `Canvas:RenderForCombat(false)`, then `Unlock:ResumePending()` a frame later (`NS.NextFrame`) | Replays a combat-deferred unlock, and repaints for the visibility rules that read combat: the general one, else the panels' own. |
| `PLAYER_REGEN_DISABLED` | `Unlock:LockForCombat()`, then `Canvas:RenderForCombat(true)` | Puts away an unlock made before the pull, held for the combat exit; then the entering-combat half of the same rules. |
| `ADDON_LOADED` | `PanelAttach.Settle()` | A panel attached to a frame that did not exist yet ([#13](https://github.com/tusharsaxena/PanelMaster/issues/13)) looks again: the frame may belong to the addon that just loaded. Only panels already drawn are retried, so nothing paints before the first `PLAYER_ENTERING_WORLD`. |
| `PLAYER_LOGIN` | `Panel:Register()` | A second **eager** attempt at settings-category registration, for the load order where `Settings`/AceGUI were not there yet in `OnInitialize`. `Register` is idempotent, so it is a no-op on a normal login. Not a deferral to first `/pm config` (anti-pattern #22). Subscribed from `OnInitialize`, not `OnEnable`: AceAddon runs `OnEnable` from inside its own `PLAYER_LOGIN` handler, and subscribing mid-dispatch misses that firing — the only one a non-LoD addon gets. |
