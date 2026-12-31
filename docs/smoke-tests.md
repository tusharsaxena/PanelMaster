# Smoke tests — Ka0s Panel Master

In-client checks for what the headless suite ([`testing.md`](testing.md)) cannot reach: how a panel
actually looks, dragging with a real mouse, layering against other addons' frames, the settings
window, the debug console, combat, a second character and a missing library. The unit suites cover
the logic; this page covers the pixels. Run it before tagging a release, after any change to
`modules/Canvas.lua`, `modules/CanvasMouseover.lua`, `modules/Artwork.lua`, `modules/ArtworkGeometry.lua`, `modules/Unlock.lua`,
`settings/Panel.lua`, `settings/PanelEditor.lua` or `settings/PanelEditorTabs.lua`, and whenever the
`## Interface:` is bumped. Start from the state in **Before you start**, turn debug logging on where a
step says so, and record each check on its `Result:` line (date, PASS or FAIL, who, and what you saw
when it failed). Check IDs are `<THEME>-<n>`; an ID is never reused or renumbered, and a new check
takes the next free number in its theme. The **Non-English client** section needs a deDE or frFR
client and is run when one is available, not per release.

## Index

| IDs | Theme | What it covers |
|---|---|---|
| INSTALL-1 to 10 | Install and load | First login, version, standalone, raw string keys, the old test-mode sweep, the `[Init]` version, a clean load with the LibKa0s v1.75.0 majors, a clean load and `/reload` on both clients |
| SLASH-1 to 10 | Slash commands | Bare `/pm`, help and the landing list, unknown verbs, `set` clamps and refusals, `/pm list`, the `/pm panels` and `/pm panel <name>` reports in the debug console |
| FRAME-1 to 40 | Panels | Create, drag, lock, click-through, snapping, default sizes, master scale, recovery, frame names, rename, copy, reset, delete, layering (unlock outline, popups over high panels, above-all art); many panels repainted over a few frames, few panels and the loading screen in one; the loading screen's repaint a frame after it |
| LOOK-1 to 34 | Appearance | Colors, borders, textures, color pickers, border offset, class color, mouseover fade, fading down on lock, each panel at its own speed |
| FADE-1 to 14 | Fade | The General > Window tab (LibKa0s#98): panels and the debug console fading in and out, a reversal by a double toggle, 0 s and the switch off instant, the unlock view, a delete, a combat edge; an unlock mid fade-out turning it round, and an unlocked faded panel fading in to full; Tool window scale and a composed row's default sentence (RV-PM, LibKa0s v1.148.0); the windows Tool window scale's tooltip names (FADE-14, R2-PM, LibKa0s v1.149.0) |
| ACCENT-1 to 14 | Accent bar | The BenikUI-style strip: edges, size, color, texture, its border, opacity |
| LABEL-1 to 13 | Text label | A panel's own line of text (#2): the Label tab, font block, color, position, truncation, layering, click-through, the CLI, copy and delete, a missing font, non-ASCII text; the Label text save box |
| ATTACH-1 to 18 | Attach to a frame | A panel sized and placed by a target frame with per-side padding (#13): by name and by picker, padding, following moves and resizes, hiding with the target, a missing target found later, detach, panel-to-panel and the loop guard, the drag refusal, chat, combat, reload, diagnostics, copy and disable, a frame that refuses the anchor; under the unlock view, a hidden target, the overlay name's attach state and a waiting panel's drag; a label following a resized target; the panel fading out after its target and in with it; the Target frame save box |
| ART-1 to 31 | Artwork | The bundled catalog, fills, layers, color, custom paths, Sunn Viewport Art packs; the Custom texture path save box |
| PANEL-1 to 56 | Settings panel | General tabs, Master controls and its words, resets, the Panels page band and editor, dropdowns, the tab strip, panel writes through the schema seam, both resets sweeping the session-only rows, the scroll offset kept across a re-render, the strata and level tooltips, the item 020 layout of both settings pages, the editor's headings and the Panels band drawn by the library, the geometry sliders' live preview and its one write per gesture; the Panels page's first open (band first, editor next frame), kept tabs on a click back, a picker change and a skin switch rebuilding them, the Artwork list after an art pack change; a General tab's first visit drawn above the fold first; the New panel and Panel name save boxes, and unsaved text through a redraw and a profile switch; units, defaults and grayed rows, the two anchor points, one panel's own visibility and its hover fade durations |
| PROFILE-1 to 18 | Profiles | The shared Default, the Profiles page, session state across a switch, the `/pm profile` verb |
| STATE-1 to 8 | Enable and disable | The master switch, live and refused verbs while disabled, the total stand-down, a disable during a stepped repaint |
| COMBAT-1 to 11 | Combat | Queued unlocks, a stand-down dropping them, the settings lockout, General visibility, an unlock made before the pull put away for it, a settings confirmation refused in combat; a held unlock replayed a frame after combat, and kept by a quick second pull; a pull while a panel with its own visibility is unlocked |
| DIAG-1 to 38 | Debug console and diagnostics | Console chrome, log lines, copy and clear, the minimize mark and fold, the diagnostics report, resizing the console and its copy window, the copy window's close-only title bar, the Diagnostics link, the report turning logging on, the library's own refusal, edge and at-enable lines; the timing section and the long-frame watch, a long report filling a step at a time; `/pm diagnostics` filling a step at a time, the console's title bounded against its marks; why a panel is hidden and what became of its target frame; refusals, a canceled frame pick, the skin picker and missing artwork in the log |
| LAUNCH-1 to 12 | Launcher | Minimap button, its menu and tooltip, the account-wide button state, broker rows |
| DEGRADED-1 to 14 | Library-absent install | What still works and what explains itself without `libs/LibKa0s` |
| LOC-1 to 5 | Non-English client | Panel names with non-ASCII letters: slugs, case folding, sort, round trip |
| NUM-1 to 3 | Non-finite numbers | `nan`, `inf` and `1e999` refused by the panel CLI; one `/pm recover` repairs a stored one |
| FOREVER-1 to 19 | WoW Forever | The checks re-run on a live WoW Forever client: the AddOns list, a clean load, creating, moving and resizing panels, colors, artwork, strata locked and unlocked (the strata guard), profiles across a full restart, the default skin per client, the launcher, diagnostics, enable and disable, the live geometry preview, the text label, attaching to a frame, the animated fade and the unlock name, the show and hide fade, and its edges (a delete, combat, the unlock view, an attached panel); the stepped diagnostics report and the bounded console title |
| SKIN-1 to 50 | Skins | The skinning rollout's checks: Ka0s Default as before (no HUD reset here), the Skin tab, each skin live on the settings pages, the Scope, the panels left the player's, the unlock overlay, fonts and the overrides, the console, EllesmereUI on and off, the copy, profiles, combat, the first-run skin picker, tooltips, popups and chat; then LibKa0s v1.82.0's: the Font outline, no font settings of the addon's own, `/pm skin`, the new faces, equal widths across skins, and the overrides reset on a skin change; the picker's rows, and a clean load after the dead-export removal; then a clean load on LibKa0s v1.84.0, and the one media picker; then a clean load on LibKa0s v1.85.0, tooltip emphasis, editor headings and the delete profile confirmation; a stored pick of the deleted Friz; then LibKa0s v1.108.0: no skin companion in the panel editor, and the panels kept through a skin switch; then the one-time skin notice, account-wide, and its combat retry on LibKa0s v1.129.0; then the fonts and the picker's faces loading in idle time; a first-run picker held by combat |

## Before you start

- **Clients (clients-§6).** The addon serves Retail and WoW Forever. Every check outside the WoW
  Forever section runs on **Retail**, where its recorded result was taken. The **WoW Forever** section
  names the checks to re-run on a live **Forever** client; nothing in this addon is absent on either
  client, so there is no absence check.
- `/console scriptErrors 1`, then `/reload`, then `/pm resetall` and confirm. That is a **profile
  reset**: the settings and the panels on the current profile both go, so no separate panel wipe is
  needed.
- **Labels renamed on 2026-10-24 (settings layout, item 020).** A check written before that date may
  quote an old label; read the new one in its place, because only the words moved and the behavior
  did not: *Editing* → **Moving panels**, *Position and size* → **Size and position**, *Create new
  panel* → **New panel**, *Enabled* → **Enable this panel**, *Unlock* (on a panel) → **Unlock this
  panel**, *Reset* / *Delete* (in the editor) → **Reset panel…** / **Delete panel…**, *Anchor* →
  **Screen anchor point**, *Show on mouseover only* → **Fade unless hovered**, the Artwork heading
  *Appearance* → **Color and blending**, and the Accent bar heading *Bar* is gone. **Recover panels**
  moved from the old *Editing* tab to **Master controls**.
- **Labels renamed on 2026-12-31 (settings review, `docs/settings/2026-12-30/`).** The same applies: read the
  new label where an older check quotes the old one. A size, thickness, offset or padding says its unit, so
  *Grid size* → **Grid size (px)**, *Width* → **Width (px)**, *Bar thickness* → **Bar thickness (px)** and so
  on (a panel's own **X offset** and **Y offset** keep their names); *Screen anchor point* → **Anchor point**,
  with a second row now carrying the old name; *Artwork position* → **Artwork anchor point**; *Label
  position* → **Label anchor point**; the Label tab's *Font outline* → **Font flags**. Opacities read as a
  percent. A row that does nothing right now is gray, so turn on what it needs first (**Enable accent
  bar**, **Enable label**, an artwork, a target frame).
- `<name>` in a step means any panel you have made. `/pm panel <name> ...` reads only the first
  word as the name, so use a one-word panel for those steps (FRAME-1's `Chat BG` cannot be addressed
  there). Several themes need two or three panels; make them with `/pm new <name>`.
- COMBAT and several other checks need a training dummy. PROFILE-1 needs a second character, and
  LOOK-23 a character of a different class.
- Optional, each only for the checks that name it: another Ka0s addon with a settings page and a debug
  console (DIAG-1, DIAG-23, PANEL-3, PANEL-4, PANEL-12, DEGRADED-13), KickCD for its Icons page (PANEL-14),
  KickCD, AbsorbTracker, ConsumableMaster and MultiMeters together (LOOK-10), a UI skin
  such as ElvUI (INSTALL-6), another addon that registers an LSM texture, such as ElvUI, WeakAuras,
  Details or SharedMedia (LOOK-13), Titan Panel, ElvUI or Bazooka (LAUNCH-12), Sunn - Viewport Art and
  at least one of its packs (ART-14 to ART-30; ART-13 is the check with no Sunn folder installed),
  and a deDE or frFR client (LOC), EllesmereUI with its third-party skinning on (SKIN-9 to SKIN-11),
  and another Ka0s addon that uses skins, such as Loot History (SKIN-12, SKIN-18).

## INSTALL

- **INSTALL-1. First login.** On a fresh install, log in → no Lua error, and nothing at all on screen:
  a fresh install draws no panels. Result: pass (owner-marked 2026-10-10)
- **INSTALL-2. Version.** `/pm version` → `[PM] v` followed by the TOC's `## Version`, e.g. `[PM] v2.2.0`. Result: pass (owner-marked 2026-10-10)
- **INSTALL-3. Empty panel list.** `/pm panels` on a fresh profile → "No panels yet", suggesting
  `/pm new`. Result: pass (owner-marked 2026-10-10)
- **INSTALL-4. No raw string keys on any surface.** Walk `/pm config` (landing page, **General**,
  **Panels**, **Profiles**: every label, tooltip, heading, the breadcrumb and the **Defaults**
  button), the `/pm debug` console (title `Panel Master — Debug`, the `Debug: OFF` toggle, the
  `N / 3000 lines` counter, and the copy window's title `Copy log — Ctrl+C, then Esc`), and `/pm help`,
  `/pm list`, `/pm version` in chat → not one `SCREAMING_SNAKE_CASE` string anywhere. **Fail:**
  anything reading `DEBUG_ON`, `COPY_TITLE`, `LINES`, `LIST_HEADER`, `DEFAULTS_LABEL` or similar,
  which means a library descriptor was handed `NS.L` and every key renders as itself at once. Result: pass (owner-marked 2026-10-10)
- **INSTALL-5. Standalone.** Disable every addon except PanelMaster and its libraries, `/reload` → it
  loads and behaves identically; no other addon is a dependency. Result: pass (owner-marked 2026-10-10)
- **INSTALL-6. Skinned Defaults button.** With a UI skin (ElvUI or similar) enabled, open
  `/pm config` → the **Defaults** button is skinned like the other AceGUI widgets, not left on stock
  red art. Result: pass (owner-marked 2026-10-10)
- **INSTALL-7. Old test-mode samples are swept.** Only with SavedVariables from a build that still had
  test mode, saved with it on: log in → `/pm panels` lists no `Preview: *` panels. The sweep runs at
  load, before `/pm debug on` can be typed, and logging is session-only (DIAG-12), so there is no
  `[Preview]` line to look for. Result: pass (owner-marked 2026-10-10)
- **INSTALL-8. The `[Init]` line reports the packaged version.** In the **installed** copy under
  `Interface/AddOns/PanelMaster/` (never the repo), set `PanelMaster.toc`'s `## Version:` to
  `2.2.0-smoke`. Log in, `/pm debug on`, read the `[Init]` line in the console (it is not echoed
  to chat), then `/pm version`; afterwards restore the TOC and `/reload` → the `[Init]` line reads
  `PanelMaster v2.2.0-smoke, schema v3, profile '<yours>', N panels` and `/pm version` reads
  `[PM] v2.2.0-smoke`. **Fail:** an `[Init]` line reading `v2.2.0` while `/pm version` reads
  `v2.2.0-smoke`: the manifest read had not resolved when the line was built, and that line is the
  one a user pastes into a bug report. `tests/test_database.lua` proves the line's content against a
  mock; only the client can witness the timing. Result: not run (re-opened by R3-FRIZ: schema v3)
- **INSTALL-9. A clean load with the LibKa0s v1.75.0 payload.** Enable only PanelMaster and its
  libraries, log in, then type `/pm` → no Lua error at load or on the first `/pm`. Repeat with every
  Ka0s addon enabled. The re-vendor added two majors this addon never calls,
  `LibKa0s-Glow-1.0` and `LibKa0s-Sim-1.0` (with `SimTimeline.lua` and `SimPanel.lua`), and they
  load through `libs/LibKa0s/LibKa0s.xml` all the same. **Fail:** any error naming `Glow.lua`,
  `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua` or another LibKa0s file. Result: pass (owner-marked 2026-10-23)
- **INSTALL-10. A clean load and `/reload` on both clients (LibKa0s v1.142.0, standard v2.138.0).**
  On **Retail**, enable PanelMaster with its libraries, log in, then `/reload` → no Lua error at login
  or after the reload, and `/pm version` answers. Repeat on **WoW Forever**: log in, then `/reload` →
  no Lua error at either point, and `/pm version` answers. **Fail:** any Lua error on either client,
  at login or after the reload, naming a PanelMaster or LibKa0s file.
  Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)

## SLASH

- **SLASH-1. Bare `/pm`.** `/pm` → the settings window opens on the **Ka0s Panel Master** landing
  page, not a sub-page, and nothing prints. Result: pass (owner-marked 2026-10-10)
- **SLASH-2. Help index.** `/pm help` → a header `v<the TOC's ## Version> — slash commands (/panelmaster is an
  alias for /pm)`, e.g. `v2.2.0 — slash commands (...)`, then one row per command indented two spaces, every line prefixed with a cyan `[PM]`,
  no trailing colons, and a `profile` row reading *List profiles, or switch to one: profile
  <name>*. Result: pass (owner-marked 2026-10-10)
- **SLASH-3. Landing list matches help.** `/pm config` → the landing page shows the logo, the tagline
  and the command list. Each row reads like `/pm config — Open settings`, one space either side of a
  gold-to-white dash, and the list is **identical** to `/pm help`'s rows minus their indent. Compare
  them directly. Result: pass (owner-marked 2026-10-10)
- **SLASH-4. `test` is not a verb.** `/pm test` → an unknown-command answer and nothing on screen.
  `/pm config` → **General ▸ Master controls** has no **Test mode** row. Unlocking is this addon's
  test mode (`options-ui-§15`). Result: pass (owner-marked 2026-10-10)
- **SLASH-5. Out-of-range numbers clamp.** `/pm set settings.gridSize 99999` → it clamps to `64 px`
  and the echo reports the clamped value. `/pm reset settings.gridSize` afterwards. Result: pass (owner-marked 2026-10-10)
- **SLASH-6. A bad value explains itself.** `/pm set settings.snapToGrid banana` → two lines:
  `Invalid value for settings.snapToGrid`, then the reason indented beneath it. Nothing is
  written. Result: pass (owner-marked 2026-10-10)
- **SLASH-7. `/pm list`.** `/pm list` → a green header, azure `[group]` headings in tab order
  (`Master controls`, `Moving panels`, `New panels`), four-space-indented rows, and grid size reading
  `4 px`. Under `Moving panels` the rows read in the tab's order: show names, unlock outline
  thickness, snap to grid, grid size. Result: pass (owner, 2026-10-24)
- **SLASH-8. `/pm panels` is a report.** With at least two panels, the debug console closed and
  logging off (`Debug: OFF`), type `/pm panels` → chat shows exactly one line, `[PM] panels: N lines
  written to the debug console. Use Copy to share it.`, and the console opens. Its last lines are a
  `/pm panels` header, then `Panels (N)` and one row per panel (name, `(id N)`, size, anchor), all under
  `[Report]`; a disabled panel is listed in gray. Logging is still `Debug: OFF`. Press Copy → the
  pasted text has no `|cff` color codes. Result: owner reported pass (2026-12-25)
- **SLASH-9. `/pm panel <name>` is a report.** Close the console, then `/pm panel <one of your
  panels>` → one chat pointer, `[PM] panel <name>: N lines written to the debug console. Use Copy to
  share it.`, and the console opens with a `/pm panel <name>` header, the `Panel <name> (id N)` line
  and one `key = value` line per field, `name` first. `/pm panel <name> width` → that one field
  answers **in chat** and the console gains nothing. Result: owner reported pass (2026-12-25)
- **SLASH-10. Short answers and refusals stay in chat.** Close the console. `/pm panel Nobody` → one
  chat line saying there is no panel called `Nobody`, and the console stays closed. On a character
  (or profile) with no panels, `/pm panels` → one chat line, `No panels yet — make one with /pm new
  <name>`, and the console stays closed. Result: owner reported pass (2026-12-25)

## FRAME

- **FRAME-1. Create.** `/pm new Chat BG` → a confirmation naming the panel and suggesting
  `/pm unlock`. Result: pass (owner-marked 2026-10-10)
- **FRAME-2. Unlock and drag.** `/pm unlock` → the panel appears with a gold outline and its name in
  the middle. Drag it behind your chat frame → it follows the mouse smoothly and stays where you drop
  it. Result: pass (owner-marked 2026-10-10)
- **FRAME-3. Lock and click-through.** `/pm lock` → the outline and label vanish, leaving a plain
  block. Click something in the chat frame behind it → the click lands on the chat frame; a locked
  panel is completely mouse-transparent. Result: pass (owner-marked 2026-10-10)
- **FRAME-4. Behind the action bars.** Place a panel behind your action bars, `/pm panel <name> strata
  BACKGROUND`, `/pm lock` → the bars are fully visible and usable on top of it; the panel never takes
  a click, a keybind or a tooltip. Result: pass (owner-marked 2026-10-10)
- **FRAME-5. Position persists, unlock does not.** After FRAME-2, `/reload` → the panel is exactly
  where you left it and panels are **locked** again (unlock is session-only). Result: pass (owner-marked 2026-10-10)
- **FRAME-6. Snapping.** `/pm set settings.gridSize 32`, `/pm set settings.snapToGrid true`,
  `/pm unlock`, drag a panel slowly → on release it jumps to a 32-unit multiple, and
  `/pm panel <name> x` prints a value divisible by 32. `/pm set settings.snapToGrid false`, drag
  again → it lands wherever you dropped it. `/pm reset settings.gridSize` and
  `/pm reset settings.snapToGrid` afterwards. Result: pass (owner-marked 2026-10-10)
- **FRAME-7. Unlock outline thickness.** On a fresh profile `/pm get settings.unlockOutlineSize` →
  `2 px`, and `/pm unlock` draws the usual hairline. `/pm set settings.unlockOutlineSize 8` **while
  unlocked** → every unlocked outline thickens at once, with no `/reload` and no re-unlock.
  `/pm reset settings.unlockOutlineSize` → back to `2 px`. Result: pass (owner-marked 2026-10-10)
- **FRAME-8. The outline is never invisible.** `/pm set settings.unlockOutlineSize 0` → clamps to
  `1 px` (and `400` to `12 px`); an outline of 0 is never stored. Then hand-edit
  `unlockOutlineSize = 0` into `PanelMaster.lua` under `WTF/.../SavedVariables`, log in and
  `/pm unlock` → the outline is drawn at **1**, not 0: the value is clamped on the way out as well.
  Reset it afterwards. Result: pass (owner-marked 2026-10-10)
- **FRAME-9. Default size of a new panel.** `/pm get settings.defaultWidth` and
  `settings.defaultHeight` → `240 px` and `120 px`; a new panel is that size. `/pm set
  settings.defaultWidth 500`, `/pm set settings.defaultHeight 60`, `/pm new Wide` → a 500x60 panel,
  and **every existing panel is untouched**. Widen it, then press **Reset** on its **General** tab on
  the Panels page → back at **500x60**, not 240x120: a reset panel and a new one land on the same
  state. Reset both settings afterwards. Result: pass (owner-marked 2026-10-10)
- **FRAME-10. One panel disabled.** `/pm panel <name> enabled false` → it vanishes but is still
  listed, dimmed, in `/pm panels`. `/pm unlock` → it is **shown anyway** with its outline and label,
  since you cannot move what you cannot see. `/pm lock` → it disappears again. Result: pass (owner-marked 2026-10-10)
- **FRAME-11. The unlock overlay draws on top.** On a panel with the default background and
  **Artwork** set to **None**, and two more panels in different colors, `/pm unlock` → every panel
  shows its gold outline and name clearly **on top of** its fill. **Fail:** a dim or invisible
  outline, which means the overlay fell behind the fill. Result: pass (owner-marked 2026-10-10)
- **FRAME-12. Level stride.** Two overlapping panels in the same strata. On **Panels**, select the
  first and set **Position and size ▸ Frame level** to 0, then the second to 1 (or, from chat,
  `/pm panel <first> level 0` and `/pm panel <second> level 1`) → the level-1 panel draws entirely in
  front, covering the other's accent bar and border, not just part of them. Set the second to 3 → the
  same. **Fail:** interleaved layers. Result: pass (owner, 2026-10-02)
- **FRAME-13. Master scale and alpha.** **General ▸ Master controls ▸ Master scale** to 1.5 → every
  panel grows together, border, accent bars and artwork included, and each panel's own **Panel
  scale** on the Panels page still reads what you set: the two multiply. **Master alpha** to 0.4 →
  every panel fades on top of its own opacity. Put both back to 1. Result: pass (owner-marked 2026-10-10)
- **FRAME-14. Reset position.** **Master controls ▸ Reset position** → every panel jumps to the middle
  of the screen, a chat line says how many moved, and nothing else about any panel changes (size,
  colors, artwork). Result: pass (owner-marked 2026-10-10)
- **FRAME-15. Off-screen recovery.** `/pm panel <name> x 9000` → the panel disappears off the right
  edge. `/pm recover` → "moved 1 panel back on screen" and it reappears. `/pm recover` again →
  "every panel is already on screen". Result: pass (owner-marked 2026-10-10)
- **FRAME-16. Recovery never runs by itself.** Park a panel half off-screen, `/reload` → it is still
  where you put it. Result: pass (owner-marked 2026-10-10)
- **FRAME-17. Recovery measures in scaled units.** Master scale 0.5, drag a panel into the far right
  half of the screen, `/pm recover` → "every panel is already on screen" and it does not move. Master
  scale 2, `/pm panel <name> x 1500` on a TOPLEFT-anchored panel, `/pm recover` → "moved 1 panel back
  on screen" and it comes into view. Master scale back to 1. Result: pass (owner-marked 2026-10-10)
- **FRAME-18. The frame name exists.** Create **Chat BG**, open **Panels**, and hover the **Panel
  name** box → its tooltip includes `Frame name: PanelMaster_Panel_Chat_BG`. `/run
  print(PanelMaster_Panel_Chat_BG:GetWidth())` → the panel's width. This name is the addon's public
  contract. Result: pass (owner-marked 2026-10-10)
- **FRAME-19. Anchoring to it.**
  `/run local f=CreateFrame("Frame",nil,UIParent);f:SetSize(20,20);local t=f:CreateTexture();t:SetAllPoints();t:SetColorTexture(1,0,0);f:SetPoint("TOPLEFT","PanelMaster_Panel_Chat_BG","TOPLEFT",0,0)`
  → a red square at the panel's top-left corner that **follows it** when you unlock and drag the
  panel. Result: pass (owner-marked 2026-10-10)
- **FRAME-20. A colliding slug is refused.** `/pm new Chat-BG` → refused, with a message naming the
  frame name it would have collided on. Result: pass (owner-marked 2026-10-10)
- **FRAME-21. Rename keeps the frame name.** On **Panels**, change **Panel name** from **Chat BG** to
  **Chat Backdrop** and press Enter → the picker entry updates, the tooltip still reads
  `PanelMaster_Panel_Chat_BG`, and FRAME-19's red square keeps following the panel. Result: pass (owner-marked 2026-10-10)
- **FRAME-22. Rename to a taken name.** Rename a panel to another panel's exact name → a cyan-tagged
  error, and the box reverts to the old name. Renaming to a name that only **slugs** like another
  (`Chat-BG` while `Chat BG` exists) is allowed, since no frame name is claimed. Result: pass (owner-marked 2026-10-10)
- **FRAME-23. Renames abandon no frames.** Rename a panel back and forth several times, then
  `/pm diagnostics` → the pooled count on the `frames:` line has not grown. Result: pass (owner-marked 2026-10-10)
- **FRAME-24. A freed name stays claimed.** After FRAME-21, `/pm new Chat BG` → refused, naming
  **Chat Backdrop** as the panel still holding `PanelMaster_Panel_Chat_BG`. Result: pass (owner-marked 2026-10-10)
- **FRAME-25. The frame name is stored.** `/reload` and repeat FRAME-18's `/run` → the same name
  answers; it is persisted on the record, not recomputed. Result: pass (owner-marked 2026-10-10)
- **FRAME-26. Copy settings from another panel.** Make two panels; style the first heavily (size,
  textures, both colors, border, accent bar, artwork) and move the second somewhere else. On the
  second, pick the first in **Copy settings from panel** (the **General** tab's first row) → the
  second takes the first's whole appearance, artwork **and size**, and a cyan-tagged line names the
  source. It does **not** move, its name and frame name are unchanged, and the dropdown snaps back to
  empty. Change a color on the first → the second does not follow (a snapshot, not a link). Result: pass (owner-marked 2026-10-10)
- **FRAME-27. Copy with a lone panel.** Delete all but one panel → **Copy settings from panel** is
  disabled, with a tooltip saying to make another panel first. Result: pass (owner-marked 2026-10-10)
- **FRAME-28. Reset one panel.** Resize, move, retexture, recolor and set a panel to mouseover, then
  press **Reset** on its **General** tab → a confirm popup naming the panel; **No** keeps every
  change. Press **Reset** again and **Yes** → it returns to a new panel's look **and position** (the
  middle of the screen), every editor control re-reads, the name and frame name are unchanged, anything
  anchored to it stays anchored, and other panels are untouched. Result: pass (owner-marked 2026-10-10)
- **FRAME-29. Delete-all asks first, from both entry points.** `/pm new GuardA`, `/pm new GuardB`.
  `/pm panel deleteall` → a confirm popup that names your current profile (e.g. `"Default"`) and says
  every character using it loses its panels, never "this character"; **No** → both survive. **Panels ▸ Defaults** → the same
  popup; **No** → both survive. **Yes** from either → both gone, and chat says `deleted 2 panels.`
  Result: pass (owner-marked 2026-10-10)
- **FRAME-30. A low panel's outline shows over the HUD while unlocked.** Put a panel at strata `LOW`
  (the default) behind an action bar, then `/pm unlock` → the gold outline and the name draw **over**
  the action bar, while the panel's own fill stays behind it. `/fstack` over the outline names the
  overlay frame at `HIGH`. `/pm lock` → the outline goes and the bar is untouched. **Fail:** the
  outline is hidden under the bar, or the panel's fill jumps over the bar. Grabbing the panel where
  the bar covers it is not expected to work (the drag target is the panel). Result: pass (owner, 2026-10-24)
- **FRAME-31. A high panel's outline is never buried under itself.** `/pm panel <name> strata
  FULLSCREEN`, `/pm unlock` → the outline and name draw over the panel's own fill and artwork. Change
  **Frame strata** to `BACKGROUND` and back to `TOOLTIP` while unlocked → the outline follows every
  change at once. **Fail:** at any strata the outline is missing or drawn under the fill. Result: pass (owner, 2026-10-24)
- **FRAME-32. A confirmation stays answerable over a high unlocked panel.** Make a panel large enough
  to cover the middle of the screen, set its strata to `FULLSCREEN`, `/pm unlock`. Open **Panels**,
  pick another panel and click **Delete** → the popup may draw under the high panel, but **No** and
  **Yes** both take the click (try **No** first). After the popup closes, the high panel drags again.
  Repeat with `/pm panel deleteall` and **No**. **Fail:** a click on the popup lands on the panel (it
  starts dragging), or the panel cannot be dragged after the popup closes. Result: pass (owner, 2026-10-24)
- **FRAME-33. Above-all artwork covers the accent bar.** On a panel with an accent bar (its 1px
  border on, the default), set **Bar offset** to a negative value so the bar sits over the panel,
  pick an artwork and set its layer to **Above border and accent** → the art draws over the bar and
  its border where they overlap, on every `/reload` and after a profile switch and back. Then
  `/pm unlock` → the gold outline draws over the bar's black border. **Fail:** the bar shows through
  the art, or the bar's border cuts across the outline. Result: pass (owner, 2026-10-24)
- **FRAME-34. Unlocking with no panels says how to make one.** On a new profile with no panels
  (`/pm profile` to a fresh name, and close the skin picker if it opens), `/pm unlock` → the
  `state.locked = false` echo and one more line, `No panels yet — make one with /pm new <name>`, in
  the same words as `/pm panels`. `/pm lock`, then tick and untick **Lock frame** on the General
  page and the launcher's **Locked** entry → the line again on each unlock, never on a lock. Open
  the skin picker from the launcher → no line as it opens; press its eye twice → the line once, on
  the unlock. `/pm new Test`, `/pm unlock` → no such line. Retail and WoW Forever. **Fail:** an
  empty unlock prints nothing beyond the echo, or the line prints on a lock, while a panel exists,
  or as the picker opens. Result: pass (owner-marked 2026-12-10)
- **FRAME-35. Unlocking shows panels General visibility hides.** With two or more panels,
  `/pm set settings.visibility never` → every panel goes. `/pm unlock` → every panel shows, each with
  its outline and name, and each drags. `/pm lock` → all of them go again. `/pm set
  settings.visibility always` → they return. Retail and WoW Forever. **Fail:** a panel stays hidden
  while unlocked, or stays on screen after the lock. Result: pass (owner-marked 2026-12-10)
- **FRAME-36. Show names while unlocked.** `/pm unlock`, then untick **Show names while unlocked**
  (General page, *Moving panels*) → the outlines stay and every name goes. Tick it → every name
  returns, on the right panel. `/pm lock`. Retail and WoW Forever. **Fail:** a name stays up with the
  box unticked, or a name does not come back. Result: pass (owner-marked 2026-12-10)
- **FRAME-37. A long or non-ASCII name on a small panel's overlay.** `/pm new
  AbcdefghijklmnopqrstuvwxyzAbcd` (30 letters) and `/pm new Übersicht`, set both to 8 x 8 (**Size and
  position**, or `/pm panel <name> width 8` and `height 8`), `/pm unlock` → each name is readable and
  centered on its panel; spilling past a small outline is expected. The `Ü` draws as itself. Retail
  and WoW Forever. **Fail:** a name is cut off, off-center or unreadable, or shows `?` or mojibake.
  Result: pass (owner-marked 2026-12-10)
- **FRAME-38. Many panels repaint over a few frames (PL-R-PanelMaster fix 5).** Make 20 panels
  (`/pm new P01` to `/pm new P20`), give a few of them artwork, and `/pm debug on`. `/pm unlock` → every
  outline appears within a blink, none missing, no hitch you can feel; the console shows one
  `[TIMING] PanelMaster repaint: <n> steps, ...` line (about 3 steps for 20 panels). `/pm lock`, then
  switch to another profile and back on the Profiles page → the panels of each profile appear, each
  once, with no stray panel left from the other profile. **Fail:** a panel missing until the next
  `/reload`, a duplicate or orphaned panel after the switch, or a hitch on the unlock or the switch.
  Result: owner reported pass (2026-12-25)
- **FRAME-39. Few panels and the loading screen stay one frame (PL-R-PanelMaster fix 5).** With 15
  panels or fewer, `/pm debug on`, `/pm unlock` → no `PanelMaster repaint` TIMING line (the repaint is
  one frame). With 20 panels, zone through a loading screen → every panel is drawn when the screen
  lifts, with no `PanelMaster repaint` line for it. **Fail:** a repaint line at 15 panels or fewer, or
  panels popping in after the loading screen. Result: owner reported pass (2026-12-25)
- **FRAME-40. The loading screen's repaint starts a frame later (PM-069).** With several panels, one of
  them faded unless hovered, log in, `/reload`, then zone through a loading screen → every panel is in
  place when the screen lifts, none blank or popping in. Then `/pm disable`, zone again → no panel;
  `/pm enable` → they all come back at once. **Fail:** a panel missing or appearing late, or one drawn
  while the addon is disabled. Result:

## LOOK

- **LOOK-1. Background color.** `/pm panel <name> bgColor 1,0,0,0.5` → translucent red at once.
  Result: pass (owner-marked 2026-10-10)
- **LOOK-2. Byte colors with a fractional alpha.** `/pm panel <name> bgColor 255,0,0,0.5` → the
  identical translucent red as LOOK-1, echoing `1.00,0.00,0.00,0.50`. `/pm panel <name> bgColor
  255,0,0,1` → the same red, **fully opaque**, echoing `1.00,0.00,0.00,1.00`. `/pm panel <name>
  bgColor 255,0,0,128` → half-transparent, echoing `0.50`. **Fail:** the alpha-1 form leaves the panel
  invisible, the old bug where the byte scale chosen from R, G and B was applied to alpha too. Result: pass (owner-marked 2026-10-10)
- **LOOK-3. Border.** `/pm panel <name> borderSize 6`, `/pm panel <name> borderColor 0,1,0,1` → a
  thick green border whose four edges meet cleanly at the corners, with no darker overlap squares.
  `/pm panel <name> borderSize 0` → the border disappears, leaving a plain fill. Result: pass (owner-marked 2026-10-10)
- **LOOK-4. Opacity clamps.** `/pm panel <name> alpha 0.2` → it fades. `/pm panel <name> alpha 9` →
  the echo reads `1.00`. Result: pass (owner-marked 2026-10-10)
- **LOOK-5. Strata.** `/pm panel <name> strata HIGH` → it covers UI it sat behind before.
  `strata BACKGROUND` → it drops behind again. Result: pass (owner-marked 2026-10-10)
- **LOOK-6. Shared media is registered.** With PanelMaster the only Ka0s addon enabled (the names
  live in the shared LibSharedMedia, so any other Ka0s addon registers them too), the **Accent bar**
  tab's **Bar texture** dropdown lists `Ka0s Gradient`, `Ka0s Underline 1`, `2`, `4` and `Ka0s
  Overline 1`, `2`, `4`, and nothing you had chosen moved. PanelMaster has no font dropdown, so
  `/dump LibStub("LibSharedMedia-3.0"):IsValid("font", "JetBrains Mono")` → `true`. **Fail:** a
  name absent on a complete install: `core/MediaSetup.lua` never reached `Media.RegisterLSM`.
  Result: pass (owner-marked 2026-10-10)
- **LOOK-7. Background texture.** **Panels ▸ Background and border ▸ Background texture** → a list
  with a preview swatch per entry, `Solid` among them, plus textures other addons registered. Pick
  `Blizzard Parchment` → the panel fills with it at once, tinted by its background color. Reopen the
  dropdown → it still reads your pick. **Fail:** it reverted while the panel changed. Result: owner reported pass (2026-12-25)
- **LOOK-8. Border style.** **Border style** → `Blizzard Tooltip` → a decorative edge with correct
  corners, not four flat bars. **Border thickness (px)** to 8 and back to 1 → the edge scales.
  **Border style** → `None` → the border disappears while the thickness stays; set it back and the
  border returns. Result: pass (owner-marked 2026-10-10)
- **LOOK-9. The Border dropdown sits flush.** With PanelMaster alone, the closed **Border style**
  dropdown is flush with the controls stacked with it, with no ~42px gap on its left. **Fail:** a
  gap. Result: owner reported pass (2026-12-25)
- **LOOK-10. Retired (M3-MEDIA, LibKa0s#73).** It walked the shared `LSM30_Border` slot across five
  addons and load orders. No Ka0s row draws that type now, so the load order has nothing to change.
  The ID is not reused.
- **LOOK-11. No background texture.** **Background texture** → `None` → the fill disappears and the
  border stays. Result: pass (owner-marked 2026-10-10)
- **LOOK-12. Appearance persists.** Set textures, both colors, a border offset and accent settings on
  a panel, `/reload` → every choice survived. Result: pass (owner-marked 2026-10-10)
- **LOOK-13. A texture whose addon is gone.** Pick a texture another addon supplies, disable that
  addon, `/reload` → the panel renders **plain** (not invisible, no error). Re-enable the addon →
  the texture comes straight back; the choice was never overwritten. Result: pass (owner-marked 2026-10-10)
- **LOOK-14. Color pickers apply without the opacity slider.** Click the **Background color** swatch,
  pick bright green **without touching the opacity slider**, and click **OK** → the swatch **and** the
  panel are green. Drag inside the color wheel before OK → the panel updates live. Repeat for
  **Border color** with a thickness of 4 or more → the border takes the color. **Fail:** a green
  swatch over an unchanged panel (the picker bound only `OnValueConfirmed`). The headless suite
  stubs AceGUI, so no unit test covers this. Result: pass (owner-marked 2026-10-10)
- **LOOK-15. Picker Cancel.** Open a picker, change the color, press **Cancel** → the panel returns to
  its previous color. Result: pass (owner-marked 2026-10-10)
- **LOOK-16. Picker opacity multiplies.** Change a color and drag the picker's opacity slider → both
  apply, and the panel's opacity is the picker alpha times **Panel opacity** (on **Opacity and
  fade**). Result: pass (owner-marked 2026-10-10)
- **LOOK-17. Border offset.** With a 2 to 4px border, drag **Border offset** positive → the border
  moves outward, leaving a gap (a halo); negative → inward over the fill (an inset); 0 → exactly on
  the edge. With a non-zero offset, drag the panel and change **Frame strata** → the border keeps its
  offset and stays with the panel. Result: pass (owner-marked 2026-10-10)
- **LOOK-18. Class color on the background.** Tick **Use class color** next to **Background color** →
  the panel takes your class color, its opacity is unchanged, and **Panel opacity** still works. The
  picker stays **enabled**, its label stays **Background color** with no `(opacity)` suffix, and its
  tooltip ends with *not read while Use class color is on, except for its opacity, which always
  applies*. Result: pass (owner-marked 2026-10-10)
- **LOOK-19. Class color is per control and reversible.** Also tick it next to **Border color**, then
  untick the background one → the border stays class-colored. Untick both → the original colors
  return exactly; they were never overwritten. Result: pass (owner-marked 2026-10-10)
- **LOOK-20. The picker still sets opacity under class color.** With **Use class color** ticked, all
  five swatches (**Background color**, **Border color** twice, **Bar color**, **Artwork color**) stay
  enabled with their plain label and a tooltip saying the opacity still applies. Open one and drag
  its opacity slider → the class-colored fill or border gets more or less solid. Result: pass (owner-marked 2026-10-10)
- **LOOK-21. The composed blocks.** On **Background and border**, and on **Accent bar** for the bar
  and its border, work every control: pick a style or texture, drag the thickness, pick a color,
  tick and untick **Use class color**, drag the offset (and **Bar opacity**, **Bar thickness**,
  **Bar offset**) → each applies at once, a new style or texture name shows in its dropdown straight
  away, **Border thickness (px)** reaches **32**, **Bar opacity** reads as 0 to 1 (not a
  percentage), and each control keeps its tooltip. `/reload` → every value persisted. Result: pass (owner-marked 2026-10-10)
- **LOOK-22. Border definition.** Compare a 1px border in a picked bright color against your class
  color at the same opacity and size → any softness tracks contrast (a darker class color can look
  softer). **Fail:** a visible difference at matched luminance. At **Border thickness (px)** 2 any
  color is crisp regardless of UI scale. Result: pass (owner-marked 2026-10-10)
- **LOOK-23. Another class.** Log in on a character of a different class → its class-colored panels
  show that class's color. Result: pass (owner-marked 2026-10-10)
- **LOOK-24. Mouseover fade.** On **General**, under **Visibility**, tick **Fade unless hovered** with
  **Faded opacity** `0`. Move the cursor away → the panel disappears. Move over where it was → it appears at
  its normal opacity within about a tenth of a second, without stutter. Result: pass (owner-marked 2026-10-10)
- **LOOK-25. Faded in, still click-through.** With the cursor over the faded-in panel, click
  something behind it → the click lands on the frame underneath. Result: pass (owner-marked 2026-10-10)
- **LOOK-26. Faded opacity bounds.** **Faded opacity** `0.3` → it rests dim, not invisible. Set it
  above **Panel opacity** → clamped; the panel never fades *out* on mouseover. Result: pass (owner-marked 2026-10-10)
- **LOOK-27. Unlocked panels ignore the fade.** Tick **Unlock** on that panel → it stays fully
  visible regardless of the cursor; untick and the fade resumes. Result: pass (owner-marked 2026-10-10)
- **LOOK-28. Many faders are cheap.** Make half a dozen mouseover panels → no measurable frame-rate
  change (one shared 10Hz ticker drives them all). Result: pass (owner-marked 2026-10-10)
- **LOOK-29. The fade ticker comes back.** Untick **Show on mouseover only** on **every** panel that
  has it (the last one takes the `OnUpdate` off the shared driver), then tick it on one panel and
  hover → the fade works as in LOOK-24. **Fail:** the panel stays at one opacity for the rest of the
  session. Headless cases call `Canvas.__updateMouseover` directly and never go through the script
  slot, so only the client sees this. Result: pass (owner-marked 2026-10-10)
- **LOOK-30. The fade is animated (#8).** A panel with **Fade unless hovered** and **Faded opacity**
  `0`. Move the cursor onto it → it fades in over about 0.15 s; move off → it fades out over about
  0.3 s, slower than it came in. **Fail:** it pops in or out in one step, or stutters (visible
  steps rather than a smooth ramp). Result: pass (owner-marked 2026-12-16)
- **LOOK-31. A reversal does not jump.** Move onto the faded panel and straight off again before it
  has fully appeared → it turns round from the opacity it had reached and fades back out. Do the
  same the other way (leave, then return mid fade-out). **Fail:** a flash to full or to nothing, or
  the fade restarting from one end. Result: pass (owner-marked 2026-12-16)
- **LOOK-32. A still cursor survives a re-render.** Hover a faded panel until it is fully visible,
  keep the cursor still and enter combat (or change zone) → it stays fully visible, with no flash
  out and back. With **Visibility** set so the panel stays shown through the change. Result: pass (owner-marked 2026-12-16)
- **LOOK-33. Locking fades a faded panel down.** A panel with **Fade unless hovered** and **Faded
  opacity** `0`. `/pm unlock` → it shows fully, with its outline. Move the cursor away from it, then
  `/pm lock` → it fades out over about 0.3 s, as in LOOK-30, rather than vanishing at once.
  **Fail:** it disappears in one step on lock. Result: pass (owner-marked 2026-12-16)
- **LOOK-34. Each panel leaves the unlock view at its own speed.** Retail and WoW Forever. Two panels with
  **Fade unless hovered** and **Faded opacity** 0%, one with **Hover fade-out duration (seconds)** 1 and one
  with 0. `/pm unlock` → both show fully and stay up. Keep the cursor off them and `/pm lock` → the first
  dissolves over about a second, the second goes at once. **Fail:** both leave at the same speed, or the
  second is missing while unlocked. Result:

## FADE

Every panel, and the debug console, fades in when it shows and out when it hides (LibKa0s#98,
LibKa0s v1.134.0; FF-2 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`). The
General page's **Window** tab sets it. Start each check from the defaults (fade on, 0.2 s each way)
with one panel, `FadeTest`, at **Panel opacity** `0.5`, locked. FADE-7, FADE-10 and FADE-11 walk the
unlock view through the fader (`docs/rendering.md`, *Showing and hiding*).

- **FADE-1. The Window tab.** `/pm config` → General → the strip reads Master controls, Moving
  panels, New panels, **Window**, Skin. Window holds **Fade windows and displays** (ticked), **Fade-in
  duration (s)** and **Fade-out duration (s)** (both 0.20, 0 to 1 in 0.05 steps), with the library's
  tooltips. Untick the fade → both sliders gray out; tick it → they come back. `/pm set
  settings.fadeIn 5` → refused, nothing stored. **Fail:** the tab missing or out of place, a slider
  that stays live with the fade off, or a 5 s fade accepted. Result: pass (owner-marked 2026-12-16)
- **FADE-2. A panel fades in.** Untick **Enabled** on FadeTest's General tab, then tick it → the panel
  rises from nothing to its half opacity over about 0.2 s, and stays at half, never full. **Fail:** it
  pops in, or ends at full opacity. Result: pass (owner-marked 2026-12-16)
- **FADE-3. A panel fades out.** Untick **Enabled** → the panel sinks to nothing over about 0.2 s and
  is gone. Tick it again → it comes back at half opacity, not invisible. **Fail:** it vanishes in one
  step, or comes back invisible or at full. Result: pass (owner-marked 2026-12-16)
- **FADE-4. A double toggle reverses.** Set **Fade-out duration** to 1. Untick **Enabled** and, while
  the panel is still fading out, tick it again → it turns round from where it was and fades back to
  half opacity; it never disappears. Then `/pm disable` and straight `/pm enable` → the same for every
  panel. **Fail:** a flash to full or to nothing, the fade restarting from zero, or the panel ending
  hidden. Result: pass (owner-marked 2026-12-16)
- **FADE-5. 0 s is instant.** Set both durations to 0 → untick and tick **Enabled** → the panel goes
  and comes back at once, at half opacity, with no ramp. **Fail:** any visible fade. Result: pass (owner-marked 2026-12-16)
- **FADE-6. The fade switched off.** Untick **Fade windows and displays** (durations back at 0.20) →
  **Enabled** off and on hides and shows the panel at once; `/pm debug` opens the console at once and
  its close mark closes it at once. Tick the fade again → both fade again. **Fail:** a fade with the
  switch off, or none after it is back on. Result: pass (owner-marked 2026-12-16)
- **FADE-7. Unlocking and locking.** Untick **Enabled** on FadeTest, then `/pm unlock` → the panel
  fades in with its outline and name; `/pm lock` → it fades out again. A panel with **Fade unless
  hovered** and **Faded opacity** `0.2`: `/pm unlock`, move the cursor away, `/pm lock` → it fades
  down to its faded opacity (LOOK-33), with no flash to nothing or to full. **Fail:** the disabled
  panel popping in on unlock, or a jump at the end of either fade. Result: pass (owner-marked 2026-12-16)
- **FADE-8. The debug console fades.** `/pm debug` → the console fades in; its close mark → it fades
  out. Escape with it open → it closes at once (the client's own close, no fade). Open it and close it
  twice quickly → it ends in the state of the last press. **Fail:** a pop in or out from the commands,
  or a console left open or closed against the last press. Result: pass (owner-marked 2026-12-16)
- **FADE-9. A delete goes at once; a combat edge fades.** **Delete panel…** on FadeTest → it is gone at
  once, with no fade of an empty frame. Make a second panel and set **General visibility** to
  **Only out of combat**; pull a training dummy → the panel fades out as combat starts; leave combat →
  it fades back in. **Fail:** a fading empty frame on delete, a Lua error at the pull, or a panel left
  showing in combat. Result: pass (owner-marked 2026-12-16)
- **FADE-10. Unlocking mid fade-out turns it round.** Set **Fade-out duration** to 1. Untick
  **Enabled** on FadeTest and, while it is still fading out, `/pm unlock` → it turns round from where
  it was and fades back in to half opacity with its outline and name, and stays. `/pm lock` → it fades
  out and is gone. **Fail:** the panel vanishing at the end of the old fade-out under the unlock view,
  a flash to full or to nothing, or an outline left over nothing. Result: pass (owner-marked 2026-12-17)
- **FADE-11. Unlocking a faded hidden panel shows it at full.** On FadeTest tick **Fade unless
  hovered** with **Faded opacity** `0` and **Panel opacity** `1`, move the cursor away so it rests
  faded, then untick **Enabled**. `/pm unlock` → the panel fades in to full opacity with its outline,
  never to nothing. `/pm lock` → it fades out. Then the editor's per-panel unlock on FadeTest → the
  same: it fades in to full; lock it again → it goes. **Fail:** an outline around an invisible panel,
  or a panel that ends at its faded opacity under either unlock. Result: pass (owner-marked 2026-12-17)
- **FADE-12. Tool window scale (RV-PM, LibKa0s#167).** Both clients. General → **Window** → a fourth row,
  **Tool window scale**, 0.50 to 2, at 1. Set it to 1.5 with the debug console open (`/pm debug`) → the
  console grows around its own center. Open the copy window (the console's Copy) and the skin picker
  (`/pm skin`) → both are larger, and each opens where it did before. No panel changes size. Fold the
  console → its title bar stays put. `/pm get settings.toolScale` → `1.50`, with no `s`. Set the row back
  to 1 → every open window returns to its size. **Fail:** a window that jumps, one that opens somewhere
  else or off screen, a panel that changes size, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **FADE-13. A composed row's tooltip says its default (RV-PM, LibKa0s#168).** Both clients. Hover three rows
  the library composes: General → Master controls → **Master scale**, General → Window → **Fade-in duration
  (s)** and **Tool window scale**. Each tooltip gives the default once (`Default: 1.`, `Default: 0.2
  seconds.` and `Default: 1.`), before any "Needs ..." line. Then Panels → Background and border →
  **Border style** → `Default: Solid.`, and Accent bar → **Bar texture** → `Default: Blizzard.`: what a new
  panel opens on. **Fail:** no default, the default twice, a default a new
  panel does not open on, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **FADE-14. Tool window scale names this addon's windows (R2-PM, LibKa0s#179).** Both clients. General →
  **Window** → hover **Tool window scale** → "Scales this addon's debug console, copy and skin picker windows.
  Separate from Master scale.", then "Default: 1." Open each: `/pm debug`, the console's Copy and `/pm skin`.
  **Fail:** an export, simulator, performance or icon window named, one of the three missing, or a Lua
  error. Result:

## ACCENT

All per panel, on the **Accent bar** tab of the Panels page.

- **ACCENT-1. The shipped look.** On a new panel → **Enable accent bar** is ticked and a bar runs the
  full width of the **top** edge only: 5px thick, flush against the panel, the **Blizzard** status-bar
  texture, your class color, a 1px black outline. The panel's own border starts at **0**. Result: pass (owner-marked 2026-10-10)
- **ACCENT-2. The enable switch.** Untick **Enable accent bar** → the strip vanishes; tick it → it
  returns exactly as before. Result: pass (owner-marked 2026-10-10)
- **ACCENT-3. Drawn over the border.** Give the panel a contrasting border of 4 or more → the bar
  draws **over** the border where they meet, and still does after a **Frame strata** change.
  Result: pass (owner-marked 2026-10-10)
- **ACCENT-4. Edges.** Tick **Bottom**, **Left** and **Right** in turn → each edge gains a bar
  spanning it in full; all four read as a detached outline. Untick every edge → no bars, and the
  enable switch stays **on** (Top is not re-ticked). Result: pass (owner-marked 2026-10-10)
- **ACCENT-5. Bars track a resize.** Drag the Width and Height sliders → every bar still spans its
  whole edge with no gap at either end. Result: pass (owner-marked 2026-10-10)
- **ACCENT-6. Thickness and offset.** Raise **Bar thickness** → top and bottom bars get taller, left
  and right wider. **Bar offset** positive → the bars move away from the panel on all sides; 0 →
  flush; negative → they overlap the panel. Result: pass (owner-marked 2026-10-10)
- **ACCENT-7. Bar color.** Untick **Use class color** next to **Bar color** → the stored white; pick a
  color → it applies (the same picker as LOOK-14). Result: pass (owner-marked 2026-10-10)
- **ACCENT-8. Bar texture.** **Bar texture** → a gradient status-bar texture → it renders tinted by
  the bar color. The list holds **status-bar** textures, not backgrounds. Result: pass (owner-marked 2026-10-10)
- **ACCENT-9. The bar's own border.** Under the tab's **Border** heading, **Border thickness (px)**
  to 3 → an outline around each bar. **Border style**, **Border color** and its **Use class color**
  behave like the panel's; **Border offset** works both ways; thickness 0 → the outline goes
  completely. Result: pass (owner-marked 2026-10-10)
- **ACCENT-10. Bar opacity.** **Bar opacity** to 0.3 → the bars get see-through while the panel's
  background and border do not. Back to 1 → exactly the solidity the bar color's own alpha gives.
  Result: pass (owner-marked 2026-10-10)
- **ACCENT-11. Bars belong to the panel.** **Panel opacity** 0.3 → the bars fade with the panel.
  **Frame strata** change → they move with it. **Show on mouseover only** with **Faded opacity** 0
  → they vanish and reappear with it. Result: pass (owner-marked 2026-10-10)
- **ACCENT-12. Bars are click-through.** Click where a bar is drawn → the click lands on whatever is
  behind. Result: pass (owner-marked 2026-10-10)
- **ACCENT-13. Deleting leaves nothing behind.** Delete a panel that had bars → no colored strips
  float where it was (they are anchored outside the panel's bounds). Result: pass (owner-marked 2026-10-10)
- **ACCENT-14. Edges from the command line.** `/pm panel <name> accentEdges top,left`, then
  `accentEdges none`, then `accentEdges middle` → the first two apply; the third is refused with
  the valid list. Result: pass (owner-marked 2026-10-10)

## LABEL

All per panel, on the **Label** tab of the Panels page (#2). Use one panel of about 240x120 with the
shipped look, and a second panel for LABEL-10.

- **LABEL-1. The tab and its defaults.** Open **Panels** → the strip has six tabs, **Label** last.
  On **Label** → *Enable label* leads unticked with no heading; then **Text** (*Label text*, empty,
  full width), **Font** (*Font | Font size*, *Font color | Use class color*, *Font outline | Font
  shadow*: Friz Quadrata TT, 14, white, Outline, shadow off) and **Position** (*Label position*
  CENTER, then *Label X offset | Label Y offset* at 0). No *Use the skin's* row anywhere on the tab.
  The panel shows no text. Result: pass (owner-marked 2026-12-16)
- **LABEL-2. Switching it on.** Tick **Enable label** with the text still empty → nothing draws.
  Type `Damage Meter` in **Label text** and press Enter → white, outlined text appears centered on the
  panel. Untick **Enable label** → it goes; tick it → it is back, unchanged. Result: pass (owner-marked 2026-12-16)
- **LABEL-3. The font block.** Pick another font in **Font** (the picker previews each face) → the
  label redraws in it. Drag **Font size** to 6 and to 48 → it shrinks and grows. Set **Font outline**
  to None, Outline and Thick outline in turn, and tick **Font shadow** → each shows at once. Result: pass (owner-marked 2026-12-16)
- **LABEL-4. Color and class color.** Pick a red at half opacity → the label turns half-transparent
  red. Tick **Use class color** → your class color at the same half opacity. Untick it → the red is
  back. Result: pass (owner-marked 2026-12-16)
- **LABEL-5. Position.** Step **Label position** through all nine points → the text pins to that
  corner, edge or the middle, reading from the left edge at the left points and ending on the right
  edge at the right points. At TOPLEFT, set X 8 and Y -6 → the text sits 8 in and 6 down from the
  corner. Result: pass (owner-marked 2026-12-16)
- **LABEL-6. Long text stays on one line.** Type a label far wider than the panel → it stays on one
  line and ends in `...` at the panel's edge rather than wrapping or running past it. Narrow the panel
  on **Size and position** → it truncates earlier. Result: pass (owner-marked 2026-12-16)
- **LABEL-7. Layering.** Set the panel's artwork to a bundled piece with **Draw layer** *Above border
  and accent*, and an accent bar under the text → the label draws over both. `/pm unlock` → the gold
  unlock name draws over the label (temporary chrome); `/pm lock` → the label is back on top. Tick
  **Fade unless hovered** with **Faded opacity** 0 → the label fades with the panel and returns on
  hover. Result: pass (owner-marked 2026-12-16)
- **LABEL-8. Click-through.** With the panels locked, click on the label's text → the click lands on
  whatever is behind the panel. Result: pass (owner-marked 2026-12-16)
- **LABEL-9. From chat.** `/pm panel <name> labelText Raid Frames` → the label reads `Raid Frames`
  (everything after the field name, no quotes). `/pm panel <name> labelOutline thickoutline` and
  `labelPoint topleft` → both apply. `/pm panel <name> labelFont Comic Sans` → refused, naming the
  fonts that exist. `/pm panel <name>` → the dump lists the eleven `label*` fields after the artwork
  fields. Result: pass (owner-marked 2026-12-16)
- **LABEL-10. Copy, delete and profiles.** On a second panel, **Copy settings from panel** the first
  → it gains the same label. Delete the first panel → no text is left floating where it was.
  `/reload` → the second panel's label is unchanged. Result: pass (owner-marked 2026-12-16)
- **LABEL-11. A font that is no longer installed.** Pick a font another addon supplies, then disable
  that addon and `/reload` → the label draws in the game's standard face with no Lua error, and
  `/pm debug` shows one line naming the missing font. The **Font** picker still names the stored
  font. Result: pass (owner-marked 2026-12-16)
- **LABEL-12. Non-ASCII text.** Set the label text to `Übersicht · Dégâts` with **Font** `Friz
  Quadrata TT` → every letter draws, the accents and the middle dot included, with no `?` or empty
  box. Narrow the panel (**Width**) until the text no longer fits → it ends in `...`, with no broken
  or half-drawn character before it. Result: pass (owner-marked 2026-12-16)
- **LABEL-13. Label text is a save box (SB-PM, LibKa0s v1.151.0).** Both clients. **Label** tab, tick
  **Enable label**, save `Damage`, wait two seconds → plain edge, check mark and **Saved** in the box. Type
  `Damage Meter` → orange edge, lit **Save**, the panel still reads `Damage`. Click elsewhere, click another
  tab and back, close and open the window → still there, still orange. **Enter** → green edge for two
  seconds, **Saved**, and the panel reads it. Change it and click **Save** → the same. Change it and press
  **Escape** → the saved text is back. Empty it and save → the label goes and the button is a muted **Save**.
  **Fail:** text stored or lost by clicking away, a state whose edge and word disagree, or a Lua error. Result:

## ATTACH

Attaching a panel to a target frame, on the **Size and position** tab of the Panels page (#13). Use a
panel with the shipped look, the chat window (`ChatFrame1`) as the main target, and a second panel
for ATTACH-9. Have `/pm debug` open for ATTACH-11.

- **ATTACH-1. The block and its defaults.** On **Panels ▸ Size and position** → the first heading is
  **Attach to a frame**: *Target frame* (empty, full width), *Pick a frame | Detach* (Detach
  disabled), a status line *Not attached: the panel uses the size and position below.*, then *Left
  padding | Right padding* and *Top padding | Bottom padding*, all 0. Below it **Size**, **Position**
  and **Layer** are as before and enabled. Result: pass (owner-marked 2026-12-16)
- **ATTACH-2. Attach by name.** Type `ChatFrame1` into **Target frame** and press Enter → the panel
  jumps to exactly cover the chat window; the status line reads *Attached to ChatFrame1 ...*;
  **Width**, **Height**, **Screen anchor point** and **X / Y offset** are disabled; **Detach** is
  enabled. No Lua error. Result: pass (owner-marked 2026-12-16)
- **ATTACH-3. Padding.** Drag **Left padding** to 10 → the panel's left edge moves out 10 while you
  drag (live), and one `[Set]` line is written on release. Set Right 10, Top 20, Bottom 5 → each side
  reaches past the chat window by that much. Set Top to -20 → the top edge pulls inside the window.
  Result: pass (owner-marked 2026-12-16)
- **ATTACH-4. It follows the target.** Unlock the chat window (right-click its tab) and drag it
  somewhere else, then resize it from its corner → the panel moves and resizes with it at once, with
  the paddings kept. Result: pass (owner-marked 2026-12-16)
- **ATTACH-5. It hides with the target.** Attach a panel to a frame you can close, for example
  `CharacterFrame` (open it with C first, then type the name). Close the character window → the panel
  hides; open it → the panel comes back. Result: pass (owner-marked 2026-12-16)
- **ATTACH-6. Pick a frame.** Detach, then press **Pick a frame** → an outline follows the frame
  under the cursor with its name beside it and the hint *Left-click to pick, right-click to cancel*.
  Left-click the chat window → the panel attaches and chat prints *'<panel>' is attached to
  ChatFrame1.* (or the name of the chat frame you clicked). Press **Pick a frame** again and
  right-click → it cancels with nothing changed; again with Escape → same, and Escape does not also
  close the settings window. Result: pass (owner-marked 2026-12-16)
- **ATTACH-7. A missing target, then found.** `/pm panel <name> attachTo NoSuchFrame` → the panel
  stays at its own size and position (not hidden), and the status line reads *Waiting for
  NoSuchFrame: ...*. Then attach to the frame of an addon that is installed but **load on demand**
  and not loaded yet (for example `/pm panel <name> attachTo EncounterJournal` before opening the
  Adventure Guide), and open it (Shift-J) → the panel attaches as soon as the addon loads, with no
  `/reload`. Result: pass (owner-marked 2026-12-16)
- **ATTACH-8. Detach.** Press **Detach** (or `/pm panel <name> attachTo none`) → the panel goes back
  to exactly where it was before ATTACH-2, at its old size; the geometry controls are enabled again.
  Result: pass (owner-marked 2026-12-16)
- **ATTACH-9. Another panel, and the loop guard.** Attach panel A to panel B by B's frame name (its
  **Panel name** tooltip shows it, `PanelMaster_Panel_<name>`) → A covers B, with the paddings. Move
  B (unlock and drag it) → A follows. Untick B's **Enable this panel** → A hides too. Now try to
  attach B to A → refused in chat: *'A' is attached to this panel, so this panel cannot be attached to
  it*. Try to attach A to its own frame name → refused: *a panel cannot be attached to itself*. With
  the panels unlocked, **Pick a frame** on B and point at A → A is not offered (the outline skips to
  a frame behind it). Result: pass (owner-marked 2026-12-16)
- **ATTACH-10. Unlocked, it cannot be dragged.** With A attached, `/pm unlock` → A shows its outline
  and its name followed by `(attached to <B's frame name>)` (ATTACH-15); try to drag it → it does not move, and chat explains it is attached and how to detach.
  `/pm lock` → A is still click-through: a click on it lands on whatever is behind it. Result: pass (owner-marked 2026-12-16)
- **ATTACH-11. From chat, combat, reload and diagnostics.** `/pm panel <name> pickframe` → the
  picker starts. In combat, press **Pick a frame** → refused with *Can't pick a frame in combat.*; a
  pick in progress when a pull starts ends by itself. While attached, enter combat and close/open the
  target (for example a bag) → the panel still hides and shows with it, with no taint warning.
  `/reload` → the panel is attached again with its paddings. `/pm diagnostics` → the panel's block
  has an `attach:` line naming the target with `found=yes target shown=yes attached=yes`. `/pm panel <name>` → the
  dump lists `attachTo` and the four paddings after `y`. Result: pass (owner-marked 2026-12-16)
- **ATTACH-12. Copy settings and disable.** On a third panel, **Copy settings from panel** A → it
  gains A's paddings but is **not** attached (the target is position, which a copy keeps). `/pm
  disable` → every panel goes, attached ones included, and closing or opening a target brings none
  back; `/pm enable` → they return, attached. Result: pass (owner-marked 2026-12-16)
- **ATTACH-13. A frame that will not take the anchor (Retail).** Try to attach to a frame that only
  accepts trusted anchors, for example an aura container from another addon, or Blizzard's
  `BuffFrame` → either it attaches, or the panel stays at its own size and position with the status
  line *Waiting for ...* and `/pm diagnostics` shows `found=yes target shown=yes attached=NO`; either way no Lua error.
  Note which happened. Result: pass (owner-marked 2026-12-16)
- **ATTACH-14. Unlocked over a hidden target, hidden again on lock.** Attach a panel to
  `CharacterFrame` (open it with C first, then type the name) and close the character window → the
  panel hides (ATTACH-5). `/pm unlock` → the panel shows where the character window sits, with its
  outline. `/pm lock` → it is gone. Press C → it is back with the window. Result: pass (owner-marked 2026-12-16)
- **ATTACH-15. The unlock name says the attach state.** Attach panel A to `ChatFrame1`, panel B to
  `CharacterFrame` (open it with C first, then type the name), and `/pm panel <C> attachTo
  NoSuchFrame` on a third panel; keep a fourth panel free. Close the character window, then `/pm
  unlock` → A's name reads `A (attached to ChatFrame1)`, B shows where the character window sits and
  reads `B (attached to CharacterFrame, which is hidden)`, the third reads `<C> (waiting for
  NoSuchFrame)`, and the free panel reads its bare name. Press C → B's words drop `, which is
  hidden` at once; close it → they come back. Drag the waiting panel → it moves (a waiting panel is
  not attached), and after `/pm lock` and `/reload` it is where you dropped it. Untick **Show names
  while unlocked** → every name goes with its words. Note how the longer name reads over a small
  panel or a CENTER label. Result: pass (owner-marked 2026-12-16)
- **ATTACH-16. The label follows a resized target (Retail).** Attach a panel to `ChatFrame1` and give
  it a CENTER label longer than the chat window is wide. Unlock the chat window (right-click its tab)
  and drag its corner narrower, then wider → the label stays centered on the panel and truncates at
  the new width as you drag, and shows more of the text again as the window widens, with no
  `/reload`. Result: pass (owner-marked 2026-12-16)
- **ATTACH-17. It fades after its target (Retail).** With the fade at its defaults (General ▸
  **Window**: on, 0.20 s each way), attach a panel to `CharacterFrame` (open it with C first, then
  type the name). Close the character window → the window is gone at once and the panel fades out
  over about 0.2 s after it; press C → the panel fades in with the window. Untick **Fade windows and
  displays** → closing and opening the window take the panel at once. Tick it again afterwards.
  **Fail:** a panel left over nothing, a pop with the fade on, or a fade with it off. Result: pass (owner-marked 2026-12-17)
- **ATTACH-18. Target frame is a save box (SB-PM, LibKa0s v1.151.0).** Both clients. **Size and position** →
  save `ChatFrame1` in **Target frame**, then type `Minimap` → orange edge, lit **Save**, and the panel stays
  on the chat window. Click elsewhere, close and open the window → still there, still orange. Press
  **Escape** → `ChatFrame1` is back. Type `Minimap` again and press **Enter** → green, then **Saved**, and the panel
  moves behind the minimap; go back to `ChatFrame1` with the **Save** button. Type the panel's own frame name
  and save → the reason in chat, and the name stays, still orange. Empty the box and save → detached.
  **Fail:** the panel moving before a save, a refused name replaced by the old one, or a Lua error. Result:

## ART

Run ART-1 first: a malformed `.tga` renders as nothing with no Lua error, which looks the same as
**None**, so every other ART check is meaningless until it passes.

- **ART-1. The catalog loads.** Size a panel around 300x300, open **Artwork**, pick `Class: Death
  Knight` → the emblem appears. Step through every catalog entry → each one draws (the headless
  suite proves a file exists, never that the client decodes it). **None** → a plain block again.
  Result: pass (owner-marked 2026-10-10)
- **ART-2. Fill types under resize.** With art on, drag **Width** from minimum to maximum, then
  **Height**, at each fill → **Fit (contain)**: the whole emblem visible, never cropped or distorted.
  **Fill (crop)**: edge to edge, never distorted, overflow cropped evenly. **Stretch**: distorts to
  match (it is meant to). **Native size**: the emblem's size never changes. **Tile**: more copies as
  the panel grows, each the same size. Result: pass (owner-marked 2026-10-10)
- **ART-3. Rotation keeps proportions.** **Rotation** `90`, repeat ART-2's width drag at **Fit**,
  **Fill**, **Native size** and **Tile** → turned a quarter-turn, otherwise unchanged. **Fail:** a
  squashed or stretched emblem (the axis transpose regressed). Result: pass (owner-marked 2026-10-10)
- **ART-4. Draw layers.** On a panel with a solid opaque background and a thick border: **Draw layer
  → Behind background** → hidden behind the fill (shows through when you lower the background's
  alpha). **Above background** → on the fill, under the border and accent bar. **Above border and
  accent** → covers both. Result: pass (owner-marked 2026-10-10)
- **ART-5. Clipping.** **Fill type** `Native size`, **Scale** `4`, drag **X** and **Y** → the art is
  cut off exactly at the panel's edges. The **accent bar still hangs outside** the panel; it is
  deliberately unclipped. Result: pass (owner-marked 2026-10-10)
- **ART-6. Blend mode.** **Glow** → the art brightens what is behind it and never darkens anything
  (strongest over a dark panel). **Normal** → it paints over obeying its own transparency. Only these
  two are offered. Result: pass (owner-marked 2026-10-10)
- **ART-7. Artwork color.** Change **Artwork color** → the art takes it. **Use class color** → your
  class color. Lower **Opacity** → the art fades independently of the background. Result: pass (owner-marked 2026-10-10)
- **ART-8. The color controls stay put.** Page through the artwork dropdown → **Artwork color** and
  **Use class color** are present for **every** piece, and no row below them jumps. Result: pass (owner-marked 2026-10-10)
- **ART-9. Desaturate.** On a full-color piece with a strong tint, tick **Desaturate** → the muddy
  average becomes a clean version of your color; untick → the mud returns. On a white-on-black piece
  it makes no visible difference. Result: pass (owner-marked 2026-10-10)
- **ART-10. Custom path.** **Artwork** → `Custom path…`, enter
  `Interface\Icons\INV_Misc_QuestionMark` → the question-mark icon renders under the current fill.
  Enter nonsense → nothing draws and **no Lua error**. Clear the box → nothing draws. Result: pass (owner-marked 2026-10-10)
- **ART-11. Artwork persists.** Set artwork, a tint, a rotation, a flip and an offset, `/reload` →
  every one survives exactly. Result: pass (owner-marked 2026-10-10)
- **ART-12. Artwork from the command line.** `/pm panel <name>` → the `art*` fields print.
  `/pm panel <name> artFill SQUISH` → `error: expected one of: STATIC, STRETCH, FILL, FIT, TILE`, and
  nothing stored. Result: pass (owner-marked 2026-10-10)

ART-13 needs no Sunn folder installed at all. ART-14 to ART-30 need Sunn - Viewport Art (SunnArt)
and at least one art pack; skip those without it.

- **ART-13. No Sunn, no Sunn entries.** With **no** Sunn folder installed, **Panels ▸ Artwork** → no
  `Sunn ->` entries anywhere. Result: pass (owner-marked 2026-10-10)
- **ART-14. One entry per theme.** Enable SunnArt and a pack, `/reload` → entries grouped under
  `Sunn -> Art Pack 2` (or `Sunn -> Built in`), one per theme under its plain name, and no `(left)`,
  `(middle)` or `(right)` entries. Result: pass (owner-marked 2026-10-10)
- **ART-15. The composite draws.** Pick a theme, **Fill** → **Stretch**, panel about 800 x 140 →
  every section draws edge to edge, in order, as one continuous bar. **Fail:** nothing drawn (the
  path does not resolve) or one section stretched across the panel (the composite path did not
  run). Result: pass (owner-marked 2026-10-10)
- **ART-16. Seams.** Look where sections meet → no bright line, dark gap or doubled pixel. Result: pass (owner-marked 2026-10-10)
- **ART-17. Fit to artwork.** Press **Fit to artwork** → the panel becomes the bar's exact size
  (1536 x 256 for a typical three-section theme) and chat reports both numbers. Drag the panel smaller
  → it does **not** snap back; press the button again → it returns to the art's size. Result: pass (owner-marked 2026-10-10)
- **ART-18. Fit follows rotation and scale.** **Rotation** 90°, **Fit to artwork** → 256 x 1536.
  **Scale** `0.5`, press again → every number halves. Result: pass (owner-marked 2026-10-10)
- **ART-19. Crop drops whole sections.** **Fill** → **Fill (crop)**, panel much taller than wide →
  the bar covers the panel and the outer sections are cropped away entirely (at a third of the aspect,
  only the middle remains), never thinned to a hairline. Result: pass (owner-marked 2026-10-10)
- **ART-20. Rotated sections stack.** **Rotation** 90° → sections stack vertically, section 1 on top,
  and the bar still covers the panel. Result: pass (owner-marked 2026-10-10)
- **ART-21. Flip.** Back to 0°, **Flip horizontally** → the section order reverses and each section is
  mirrored. Result: pass (owner-marked 2026-10-10)
- **ART-22. Tile repeats the bar.** **Fill** → **Tile**, shrink **Scale** → the whole bar repeats,
  not each section in its own slot; past the cap the repeats stop shrinking. The panel never shows a
  bare strip. Result: pass (owner-marked 2026-10-10)
- **ART-23. Tint is even.** Set a **Color** and tick **Desaturate** → every section takes the tint
  equally. Result: pass (owner-marked 2026-10-10)
- **ART-24. Back to a single piece.** Switch the panel to a bundled piece → exactly one image, no
  leftover section. Result: pass (owner-marked 2026-10-10)
- **ART-25. The transparent strip is trimmed.** A theme with a transparent strip along its top, **Fit
  to artwork** → the art sits flush with no empty band above it. **Tile** → the gaps reappear between
  repeats, which is expected. Result: pass (owner-marked 2026-10-10)
- **ART-26. A pack goes away.** Disable the pack addon but not SunnArt, `/reload` → that panel draws no
  artwork, raises no error, and keeps its size. Result: pass (owner-marked 2026-10-10)
- **ART-27. SunnArt disabled, packs installed.** Disable **Sunn - Viewport Art** itself, leave the pack
  folders, `/reload` → the official packs' themes are still listed under `Sunn ->` and still draw
  (`modules/SunnArtPacks.lua`'s manifest). **Fail:** an empty dropdown: the folder roster or the
  manifest is not being read. Result: pass (owner-marked 2026-10-10)
- **ART-28. Measured, not assumed.** Still with SunnArt disabled, pick **Sunn -> Art Pack 6: Fractal**
  (or Pack 9's **Wrath**), **Fit to artwork** → 1536 x 512 (square sections). A Pack 2 theme still
  fits to 2:1. Result: pass (owner-marked 2026-10-10)
- **ART-29. Live names win.** Re-enable SunnArt, `/reload`, and look at a theme you renamed in
  SunnArt's own options → your name, not the manifest's. Result: pass (owner-marked 2026-10-10)
- **ART-30. Only installed packs are listed.** Count the `Sunn ->` groups against the `SunnArt*`
  folders in `Interface/AddOns` → they match. Delete or rename one pack folder, `/reload` → that
  group is gone and the rest are untouched, even if SunnArt still remembers the pack. Result: pass (owner-marked 2026-10-10)
- **ART-31. Custom texture path is a save box (SB-PM, LibKa0s v1.151.0).** Both clients. **Artwork** → pick
  **Custom path…**, save `Interface\DialogFrame\UI-DialogBox-Gold-Dragon`, then change the text → orange edge, lit
  **Save**, the art unchanged. Click elsewhere, close and open the window → still there, still orange.
  **Escape** → the saved path is back. Change it and press **Enter** → green, then **Saved**, and the art
  changes; change it back with the **Save** button. Pick another artwork → the box and its button are
  grayed out and a click on the button does nothing. **Fail:** the art changing before a save, a grayed box
  that saves, or a Lua error. Result:

## PANEL

- **PANEL-1. The General page.** `/pm config` → **General** → a tab strip pinned at the top reading
  **Master controls | Moving panels | New panels**, the first tab active (drawn as a disabled
  button), a two-column grid with no section headings under it, and a **Defaults** button top-right
  in the dark and gold style, not Blizzard's red stone button (a red one was created too early;
  `options-ui-§5`). Since the skinning rollout the strip has a fourth tab, **Skin**, last (SKIN-2),
  and no empty **Panel** tab. (Amended by PM-01, 2026-10-29.) Result: pass (owner-marked 2026-10-30)
- **PANEL-2. The General tabs.** Click each tab → only that tab's controls show, the strip stays put,
  and clicking the active tab does nothing. **Master controls** has 7 rows, then a **Recover panels**
  button alone on its own line, then a **Reset position | Reset all settings** button pair; **Moving
  panels** has 4 rows, two per line (**Show names while unlocked | Unlock outline thickness**, then
  **Snap to grid | Grid size**), and no button; **New panels** has 4. Result: pass (owner, 2026-10-24)
- **PANEL-3. Master controls in the canonical order.** Two per line: **Enable Ka0s Panel Master |
  General visibility**, **Master scale | Master opacity**, **Lock frame | Debug console**, then
  **Minimap button** alone on a fourth line (PanelMaster has no **Test mode** to pair beside it), then
  **Recover panels** alone on its own line, then the button pair, with nothing else on the tab
  (`options-ui-§15`). Compare against another Ka0s addon → the same rows in the same order, except
  that an addon with a Test mode pairs it beside **Minimap button** and an addon with no act of its
  own has no lone button above the pair. Result: pass (owner, 2026-10-24)
- **PANEL-4. General page chrome.** The row spacing, the header, the gold divider and the breadcrumb
  `Ka0s Panel Master ▸ General` match the other Ka0s addons' pages. Result: pass (owner-marked 2026-10-10)
- **PANEL-5. The scrollbar.** On a page that fits, the scrollbar is **present but grayed out**, and
  the body does not change width as you move between pages and tabs. Result: pass (owner-marked 2026-10-10)
- **PANEL-6. Lock frame.** Untick **Lock frame** → the panels unlock exactly as `/pm unlock` does;
  tick it → they lock. It ships ticked and is ticked again after every `/reload`. Result: pass (owner-marked 2026-10-10)
- **PANEL-7. The Reset all settings tooltip.** Hover **Reset all settings** → *"Reset the current
  profile to its defaults — the same thing Profiles -> Reset Profile does. Your other profiles are
  not affected."* **Fail:** *"Restore every setting in this addon to its default."* (the Options
  descriptor lost `resetProfile` or `profilesPage`). Result: pass (owner-marked 2026-10-10)
- **PANEL-8. Reset all is a profile reset, from all three entry points.** **Reset all settings**, the
  General page's **Defaults** button, and `/pm resetall` each raise the same popup, word for word:
  *"Reset this profile to the addon's defaults? Everything you have configured or added in it is
  discarded — your other profiles are not affected."* **No** → nothing changes. **Yes** → every setting
  is back to shipped **and the panels are gone**, and chat says `this profile reset to defaults` (not
  `All settings reset to defaults`, and not *"your panels are untouched"*). Result: pass (owner-marked 2026-10-10)
- **PANEL-9. Defaults button tooltips.** Hover **Defaults** on **General** → exactly the tooltip
  **Reset all settings** on Master controls shows, *Reset the current profile to its defaults — the
  same thing Profiles -> Reset Profile does. Your other profiles are not affected.* On **Panels** →
  *Delete every panel. This cannot be undone.* Result: pass (owner-marked 2026-12-10)
- **PANEL-10. The Panels page band.** Click **Panels** → a six-tab strip (**General | Size and
  position | Background and border | Accent bar | Artwork | Label**) with **General**
  active, and above it, in the page's chrome band, a **single row**: the **Panel** picker on the left
  and **New panel** on the right, separated from the strip by a hairline rule. Neither is a tab or
  in the scroll area, they stay put on every tab, and no second box is drawn around them. **Fail:** a
  band two or three rows deep (`options-ui-§14`). Result: pass (owner-marked 2026-12-16)
- **PANEL-11. Panels opened first.** On a fresh login, `/pm config` and click **Panels** before any
  other page → the band holds its one row, and the picker and the create box each take **half the
  band's width**, not a fixed 150 pixels. Resize the Settings window → both follow. Result: pass (owner-marked 2026-10-10)
- **PANEL-12. Panels opened after another addon.** On a fresh login, open another addon's settings
  first (for example **AuraMaster ▸ Containers**) and switch a few of its tabs, then open **Panel
  Master ▸ Panels** → the picker and the create box are **visible**, each half the band. **Fail:** a
  band of the right height with nothing in it (a pooled, hidden `SimpleGroup` nobody showed).
  Result: pass (owner-marked 2026-10-10)
- **PANEL-13. The empty state.** Delete every panel → the strip and the band stay, at the same height;
  the page reads "No panels yet…"; the create box stays usable; the picker is **grayed out, not gone**;
  and the six acts on the **General** tab are absent. **Fail:** a band that shrinks or loses its row,
  or a page without its strip. Result: pass (owner-marked 2026-10-10)
- **PANEL-14. Editor layout.** The picker carries its label and sits beside the create box, with no
  heading naming the selected panel. On **General**, the rows keep to their own lines, each
  control is half width, and **Delete panel…**'s right border clears the page edge. No boxed border
  around the editor, and no two unrelated controls share a line. Subsection headings (the landing
  page's divider-flanked style): **Size / Position / Layer** on *Size and position*, **Background /
  Border** on *Background and border*, **Edges / Fill / Border** on *Accent bar* (with **Enable accent
  bar** above the first, unheaded), **Image / Layout / Orientation / Color and blending** on
  *Artwork*. Under **General**'s **Visibility** heading, **Panel opacity** and **Faded opacity** share
  the first row and **Fade unless hovered** sits alone on the next. Compare against KickCD's Icons page. Result: pass (owner, 2026-10-24)
- **PANEL-15. An open dropdown closes when the page scrolls.** Open any dropdown (the panel picker,
  Anchor, Frame strata, a texture picker, or **General**'s **Default frame strata**) and, without
  closing it, scroll the page with the mouse wheel, then with the scrollbar drag → the list closes
  both times and never floats over or outside the window. Reopen it → one click opens it. Result: pass (owner-marked 2026-10-10)
- **PANEL-16. The General tab's acts.** **Panels** opens on **General**, whose rows of two include
  **Panel name** and **Copy settings from panel**, **Enable this panel** and **Unlock this panel**,
  and, last, **Reset panel…** and **Delete panel…**. Walk the other four tabs → none of the six follows you. Back
  on **General**, with a panel picked: tick and untick **Enable this panel** (the panel goes and
  returns), tick **Unlock this panel** (only that panel grows a handle), press **Reset panel…**, then
  **Delete panel…**, answering **Yes** to each confirm → each acts on the panel the picker shows, and
  each confirm names it.
  Pick another panel → the six rebuild against it. **Fail:** an act landing on the previously picked
  panel. The frame name is only on the **Panel name** tooltip, not a label of its own. Result: pass (owner, 2026-10-24)
- **PANEL-17. The rename box keeps what you type.** Pick a panel, type into **Panel name** without
  pressing Enter, then run `/pm new Interloper` from chat → the new panel appears in the picker and
  your text is still in the box. With nothing typed, `/pm rename <selected panel> Renamed` (a one-word
  old name; the CLI reads the first word) → the box follows to the new name. Result: pass (owner-marked 2026-10-10)
- **PANEL-18. The create box.** Type a name and click away without Enter → **nothing is created**.
  Type a name and press **Enter** (or the **Okay** button) → the panel appears in the middle of the
  screen, the box clears, and the editor jumps to it. Result: pass (owner-marked 2026-10-10)
- **PANEL-19. Creating a duplicate name.** Type an existing name and press Enter → a cyan-tagged error
  and the text stays in the box for correction. Result: pass (owner-marked 2026-10-10)
- **PANEL-20. One editor at a time.** With three panels, switch with the **Panel** picker → exactly
  one editor shows, and the page does not grow as panels are added. Result: pass (owner-marked 2026-10-10)
- **PANEL-21. Disabled panels in the picker.** Disable a panel, reopen the picker → it reads
  `<name> (disabled)`. Result: pass (owner-marked 2026-10-10)
- **PANEL-22. Controls apply on release.** Drag a panel's **Frame level** or **Panel opacity** slider
  and pick a color → the panel updates as you release. (The geometry sliders follow the drag instead
  since #5: PANEL-41.) Result: pass (owner-marked 2026-12-16)
- **PANEL-23. Per-panel Unlock.** Tick **Unlock** on the selected panel → only that panel grows an
  outline and drag handle; drag it, untick. With a panel open on **Panels**, untick **General ▸ Lock
  frame** → back on **Panels**, **Unlock** shows ticked and grayed; tick **Lock frame** → unticked and
  enabled again. Result: pass (owner-marked 2026-10-10)
- **PANEL-24. Delete and Reset in the editor ask first.** Click **Delete** → a popup reads
  *Delete the panel "<name>"? This cannot be undone.*; **No** → the panel stays. Click **Delete**
  again, **Yes** → the panel leaves the screen and the picker, and the editor falls back to another
  panel rather than going blank. Widen and recolor a panel, click **Reset** → a popup naming it and
  saying its size, position, textures and colors are lost and its name is kept; **No** → the size and
  colors stay; **Yes** → it is back to a new panel's look with the same name and frame name. Hover
  **Reset** and **Delete** → each tooltip says it asks first. Result: pass (owner-marked 2026-10-10)
- **PANEL-25. The picker rebuilds on show.** Close the options window, `/pm new Offscreen`, reopen
  **Panels** → the new panel is in the picker. Result: pass (owner-marked 2026-10-10)
- **PANEL-26. The tab strip survives pooling.** `/pm` → **Panels**, and cycle every tab three times,
  ending on the first. On each pass the label is that tab's own, the selected tab is the one you
  pressed, and the band height does not move. Then `Esc`, `/pm` again, and cycle once more →
  everything still named and selected correctly. **Fail:** a label carried over from another tab, a
  highlight on the wrong button, a body under the wrong tab, or a band that changes height: the
  per-`ctx` pool handed back a frame it did not finish dressing. The headless mock answers
  `GetHeight` with 0, so no automated check sees this. Result: pass (owner-marked 2026-10-10)
- **PANEL-27. The Frame level slider.** Two overlapping panels in the same strata, with one-word
  names. `/pm panel <first> level 7`, then open **Panels**, select it and go to **Size and
  position** → under the **Layer** heading, **Frame level** sits beside **Frame strata** on one line
  and reads **7**; its tooltip says strata decides first and level orders panels within one strata.
  Drag the second panel's **Frame level** above 7 → it moves in front of the first live, as you
  release, and back below 7 → behind again. `/pm panel <second> level 150` → the slider reads
  **100**. Result: pass (owner, 2026-10-24)
- **PANEL-28. Every editor control still repaints live.** Select a panel and visit each of the five
  editor tabs (**General**, **Size and position**, **Background and border**, **Accent bar**,
  **Artwork**). Change every control once: each slider on release, each
  dropdown, each checkbox, each color swatch → the panel changes on screen at once, and the control
  reads back what you set when you leave the tab and come back. No Lua error. Result: pass (owner, 2026-10-02)
- **PANEL-29. A drag persists.** Unlock, drag a panel into the top-left corner (the frame re-anchors to
  the corner it ends nearest), lock, `/reload` → the panel is exactly where you left it, and
  `/pm panel <name>` shows the new `point`, `relPoint`, `x` and `y`. Result: pass (owner, 2026-10-02)
- **PANEL-30. One `[Set]` line per panel write.** `/pm debug on`, open the console. Drag a panel's
  **Width** slider and release → exactly one line, `[Set] panel.width = <n> on '<name>'`, and no
  `[Panel]` line for it. Drag the panel in unlock mode → four `[Set] panel.…` lines (point,
  relPoint, x, y) naming it. Then press **Reset** on the General tab → one
  `[Set] reset '<name>': N rows`; **Copy from** another panel → one `[Set] copy from '<a>' to '<b>':
  N rows`; `/pm recover` with a panel off-screen → one `[Set] recover positions: N rows`; **Master
  controls ▸ Reset position** → one `[Set] reset positions: N rows`. Result: pass (owner, 2026-10-02)
- **PANEL-31. Panel fields are not profile settings.** `/pm list` → no `panel.` row anywhere in the
  listing, and **General** has no extra tab. `/pm set panel.width 500` → refused as an unknown
  setting, and no panel changes. `/pm panel <name> width 500` → that panel takes it. Result: pass (owner, 2026-10-02)
- **PANEL-32. The panel still opens with the folder name on its descriptor.** `/reload`, then
  `/pm config` → no Lua error on load or on open, and the General, Panels and Profiles pages each
  render exactly as before. No list on these pages carries help marks, so there is no art to check:
  `settings/OptionsSetup.lua` now passes `addonName = addonName,` to the Options descriptor
  (LibKa0s#42), which is latent until a list here gains a help line. Result: pass (owner-marked 2026-10-10)
- **PANEL-33. Both resets sweep the session-only rows.** Untick **Lock frame**, open the debug console
  (**Debug console** ticked), make sure a second profile exists under **Profiles**, then **Reset all
  settings** → **Yes**. The panels lock (no drag handles or name labels), **Lock frame** reads ticked,
  the console closes, the **Profiles** list is unchanged with the same profile active, and a panel
  created afterwards is locked. Then unlock and open the console again and use **Profiles → Reset
  Profile** instead: the same thing happens (the two resets are the same act). **Fail:** panels still
  draggable or the console still open after either reset (that reset skipped its session-only
  sweep). Result: pass (owner-marked 2026-10-10)
- **PANEL-34. A re-render keeps the scroll offset.** `/pm config` → **Panels**, pick a panel, scroll
  the page down until the edge checkboxes are near the bottom of the view, then tick or untick one
  → the page re-renders where it was and does not jump to the top (LibKa0s Options minor 29). Then
  click another editor tab → that page starts at the top, because a tab click is a change of
  subject. **Fail:** the page snaps to the top after the checkbox, or a tab click opens part-way down.
  Result: pass (owner-marked 2026-10-23)
- **PANEL-35. The strata and level tooltips.** Hover **General ▸ New panels ▸ Default frame strata**
  → one sentence about new panels, then the library's strata text: Background and Low under most of
  the interface, Medium the default for displays, High over other windows; then that Dialog and above
  also cover confirmation dialogs, the debug console and the Settings window; then that Fullscreen
  Dialog and Tooltip also cover dropdown menus and tooltips. On **Panels ▸ Size and position**, hover
  **Frame strata** → the same library text. Hover **Frame level** → it says panels on the same strata
  and level can interleave and to give overlapping panels different levels. **Fail:** either strata
  tooltip still reads "DIALOG and above cover normal UI", or the level tooltip says "no guaranteed
  order". Result: pass (owner, 2026-10-24)
- **PANEL-36. The General page after item 020 (SM-PM-LY).** `/pm config` → **General**. On
  **Master controls**, **Recover panels** sits alone on its own line directly above **Reset
  position | Reset all settings**; hover it → the tooltip ends *"Unlike Reset position below, panels
  that are on screen stay where they are."* On **Moving panels**, the lines read **Show names while
  unlocked | Unlock outline thickness**, then **Snap to grid | Grid size**; hover each of the four →
  each tooltip ends *"These only matter while panels are unlocked: untick Lock frame on the General
  page > Master controls, or tick Unlock this panel on Panels > General."* On **New panels**, hover
  each of the four → each tooltip says *"Panels are made on the Panels page."*, and **Default frame
  strata** still ends on the library's strata tiers, stated once. Note every value on the page, then
  `/reload` → every value is as you left it, and `/pm list` shows the same paths and values as
  before the pass (no setting lost, no key moved, no default changed). Click **Recover panels** with a
  panel dragged half off-screen → it comes back, and a panel on screen does not move. Result: pass (owner, 2026-10-24)
- **PANEL-37. The Panels page after item 020 (SM-PM-LY) and the 2026-12-09 settings rework.**
  `/pm config` → **Panels**, with two panels. The band reads **Panel | New panel**; hover **New
  panel** → the tooltip ends *"New panels start at the size, layer and opacity set on the General
  page > New panels."* The strip is six tabs (**Label** last, since #2), with no *Opacity and fade*. Walk them and compare,
  line by line: **General** — **Panel**: *Panel name | Copy settings from panel*, *Enable this
  panel | Unlock this panel*; **Visibility**: *Panel opacity | Faded opacity*, *Fade unless
  hovered*; then, with no heading and a clear gap above it so it does not read as part of
  Visibility, *Reset panel… | Delete panel…*; **Size and position** — **Attach to a frame** (#13):
  *Target frame*, *Pick a frame | Detach*, the status line, *Left padding | Right padding*, *Top
  padding | Bottom padding*; **Size**:
  *Width | Height*, *Panel scale* (full width); **Position**: *Screen anchor point* (alone), *X offset
  | Y offset*; **Layer**: *Frame strata | Frame level*; **Background and border** — unchanged;
  **Accent bar** — *Enable accent bar* (unheaded), **Edges**: the four edge ticks, **Fill**: *Bar
  texture | Bar opacity*, *Bar color | Use class color*, *Bar thickness | Bar offset*, **Border**: the
  bar's border block; **Artwork** — **Image**: *Artwork*, *Custom texture path | Fit to artwork*;
  **Layout**: *Fill | Artwork scale*, *Artwork position | Draw layer*, *Artwork X offset | Artwork Y
  offset*; **Orientation**: *Rotation*, *Flip horizontal | Flip vertical*; **Color and blending**:
  *Artwork opacity | Blend mode*, *Artwork color | Use class color*, *Desaturate*. Hover these →
  **Copy settings from panel** lists what is copied (everything but the name and the position); **Reset panel…** ends on
  the General page > New panels pointer; **Enable accent bar** ends *"Everything below on this tab
  applies only while this is ticked."*; **Bar thickness** says *UI units*; **Fit to artwork** opens
  *"Overwrites this panel's Width and Height (Panels > Size and position) with …"*; **Panel scale**
  ends *"Multiplied by Master scale on the General page > Master controls."*; **Panel opacity** opens
  *"How visible the whole panel is: background, border, accent bars and artwork together."* and ends
  *"Multiplied by Master opacity on the General page > Master controls."*; **Faded opacity** ends
  *"Needs Fade unless hovered."* Change one control on each tab, `/reload` → every change is still
  there, and every other value is what it was before the pass. Result: pass (owner-marked 2026-12-16)
- **PANEL-38. Master controls words (settings rework 2026-12-09, S1).** On **General › Master
  controls**, hover each row. **Lock frame** opens *"Stop the frame being dragged. While it is
  unlocked the display shows placeholder content, or your own content, so it can be seen and placed;
  this is the addon's test mode."* (LibKa0s v1.132.0's sentence, LibKa0s#135 S-2) and ends on the session-only and combat note. **Enable Ka0s Panel Master** opens *"Turn
  the addon off without unloading it."* and then says it stands the addon down. **Master scale** and
  **Master opacity** each end by saying they multiply each panel's own value. **General visibility**
  and **Debug console** show the library's sentence alone. **Reset position** reads *"Move every
  panel back to the middle of the screen."* On **Panels › Background and border** and **Accent bar**,
  every border and bar control's tooltip reads as before. Result: pass (owner-marked 2026-12-16)
- **PANEL-39. The editor's headings are the library's (LibKa0s v1.130.0, `O.Section`).** Open
  **Panels** with a panel selected and visit each of the six tabs. Every subsection heading
  (*Panel*, *Visibility*, *Size*, *Position*, *Layer*, *Background*, *Border*, *Edges*, *Fill*,
  *Image*, *Layout*, *Orientation*, *Color and blending*, and on **Label** *Text*, *Font* and
  *Position*) looks exactly like a heading on the
  **General** page: the same face, size and side rules, now with the General page's small gap under
  it before the first control. Switch skins on the **Skin** tab and look again → the headings follow
  the skin. Switch tabs and panels several times → no heading is doubled, lost or left behind on
  another tab. Result: pass (owner-marked 2026-12-16)
- **PANEL-40. The Panels band on the library's group (LibKa0s v1.130.0, `O.PageHeader{ layout }`).**
  `/reload`, open another addon's settings page with rows first (or switch General tabs a few times),
  then open **Panels** → the band above the tab strip shows the **Panel** picker and the **New panel**
  box side by side, each half the band's width. Drag the Settings window wider and narrower → the two
  controls stay half each. Type a name in **New panel** and press Enter → the panel is made, the picker
  selects it, and the box is still there and empty. Result: pass (owner-marked 2026-12-10)
- **PANEL-41. The geometry sliders preview live (#5).** On **Panels ▸ Size and position**, drag
  **Width** slowly back and forth → the panel resizes as the thumb moves, not on release, and its
  border, accent bars and artwork follow the new size while you drag. Do the same with **Height**,
  **Panel scale**, **X offset** and **Y offset** → each moves or resizes the panel live. Release → the
  panel stays where the slider says, and `/pm panel <name>` reports the released value. Repeat once
  with the panel unlocked (`/pm unlock`) → the outline and name label follow the drag too. **Fail:**
  the panel only moves on release, jumps back to the old value during the drag, or the art or bars
  lag behind the frame. Result: pass (owner-marked 2026-12-16)
- **PANEL-42. One write per drag (#5).** `/pm debug on`, then drag **Width** across a wide range in
  one gesture and release → the debug console shows exactly one `[Set]` line for `width`, printed on
  release, and none while dragging. Hold the thumb still mid-drag for a second before releasing →
  still one line, on release. **Fail:** a `[Set]` line per step, or one printed while the button is
  still down. Result: pass (owner-marked 2026-12-16)
- **PANEL-43. A mouse-wheel nudge is stored (#5).** Click once on the **X offset** slider (so it takes
  the wheel), then roll the mouse wheel a few clicks over it without pressing a button → the panel
  moves with each click, and a moment after the last one the debug console shows one `[Set]` line
  for `x`. Switch to another tab and back, or `/reload` → the slider and the panel keep the nudged
  value. **Fail:** the slider and the panel move but the value is lost on a rebuild or a reload (the
  defect before #5). Result: pass (owner-marked 2026-12-16)
- **PANEL-44. The Panels page's first open: band first, editor next frame (PL-R-PanelMaster fix 4).**
  `/reload`, `/pm debug on`, then `/pm config` → **Panels** → the picker, the New panel box and the tab
  strip show at once and the General tab's controls follow at once to the eye (a "Loading..." line
  under the strip may flash for one frame). The console shows `[TIMING] Panels page (first): <ms> ms
  (band ..., fill ...)` and `[TIMING] Panels page fill (first): <ms> ms`, neither saying "over the ...
  ms budget" on a normal machine. **Fail:** the page stays on "Loading...", an empty editor under the
  strip, or either line over its budget. Result: owner reported pass (2026-12-25)
- **PANEL-45. A tab clicked back is the same controls, values current (PL-R-PanelMaster fix 2).** On
  **Panels**, with logging on, click **Size and position**, then **Artwork**, then **Size and position**
  again → the console's `[TIMING] Panels tab: Size and position` line ends `built` the first time and
  `kept` the second. Now on **General**, type `/pm panel <name> width 333`, click **Size and position**
  → **Width** reads 333 and the panel is 333 wide. Drag a slider, click another tab and back → the
  slider shows the value you left. **Fail:** a stale value after the click back, a control that no
  longer writes, or two copies of a tab's controls on screen. Result: owner reported pass (2026-12-25)
- **PANEL-46. A picker change or a skin switch rebuilds the kept tabs (PL-R-PanelMaster fix 2).** Visit
  every tab on panel A, pick panel B in the band → each tab shows B's values (`built` the first time
  per tab). Visit a few tabs, then switch the skin on **General ▸ Skin** and come back to **Panels** →
  every tab you click wears the new skin. **Fail:** a tab showing panel A's values on B, or a tab still
  in the old skin. Result: owner reported pass (2026-12-25)
- **PANEL-47. The Artwork list after an art pack change (PL-R-PanelMaster fix 3).** With a Sunn
  Viewport Art pack installed, open **Panels ▸ Artwork** → the Sunn rows are listed as before. Disable
  the pack, `/reload`, open the list → its rows are gone; re-enable, `/reload` → back. **Fail:** a
  stale list (a pack's rows still offered after it was disabled, or missing after it was enabled).
  Result: owner reported pass (2026-12-25)
- **PANEL-48. A General tab's first visit is drawn above the fold first (IR-R-PanelMaster,
  LibKa0s#160, v1.138.0).** `/reload`, `/pm config` → **General**, then click each of its tabs
  (**Master controls**, **Moving panels**, **New panels**, **Window**, **Skin**) for the first time this session → the
  rows in view show at once and the rows below follow within a frame or two; scroll to the bottom
  straight after a first click → the rows under the view are there, in order, with no gap or double
  row. Click a tab you visited, then `/pm profile` to another profile and back with the page shown →
  every row reads the profile's values. **Fail:** a blank strip below the first rows that never
  fills, a row drawn twice or out of order, a stale value after the profile switch, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **PANEL-49. New panel is a save box (SB-PM, LibKa0s v1.151.0).** Both clients. **Panels** → the empty box has
  a plain edge and a muted **Save**. Type a name → orange edge, lit **Save**. Click elsewhere, click a tab,
  close and open the window → no panel is made, the name is still there, still orange. **Escape** → empty.
  Type a name and press **Enter** → the panel is made and picked, the box is empty with a green edge and
  **Saved** for two seconds, then the muted **Save** again. Make another with the **Save** button. Type a name in use and
  save → the reason in chat, and the name stays, still orange. The box replaces PANEL-18's **Okay** button.
  **Fail:** a panel made by clicking away, a used name left in the box, or a Lua error. Result:
- **PANEL-50. Panel name is a save box (SB-PM, LibKa0s v1.151.0).** Both clients. **General** tab: the box
  reads the name with a check mark and **Saved**. Type another → orange edge, lit **Save**, the picker unchanged. Click
  elsewhere, close and open the window → still there, still orange. **Escape** → the name is back. Type again
  and press **Enter** → the picker follows, and the box shows the green edge and **Saved**, although the page is
  drawn again. Rename it back with the **Save** button. Type another panel's name, then nothing at all, and
  save each → the reason in chat, and what you typed stays, still orange.
  **Fail:** the old name put back over a refused one, or a Lua error. Result:
- **PANEL-51. Unsaved text through a redraw and a profile switch (SB-PM, LibKa0s v1.151.0).** Both clients.
  This addon has no text row the library draws by itself, so this checks the library's text handling on the
  Panels page. With two panels, type in **Panel name** and **Label text** of the first and save neither. Pick the
  second panel → its own values, not orange. Pick the first → both texts back, orange. `/pm new Other`, then
  `/pm panel <first> width 300` → both still there. Now `/pm profile` to another profile whose first panel is open on
  the page, and back → every box reads what is stored, none is orange, and the names in
  both profiles are unchanged. Type again without saving, then use **Profiles → Reset Profile** on a spare profile →
  the page holds none of it. Last, type again and `/reload` → it is gone. **Fail:** text shown on another
  panel or carried into another profile, or a Lua error. Result:
- **PANEL-52. Moving panels and New panels state unit and default (settings review, D-5 and D-6).** Both
  clients. **General › Moving panels** → the lines read **Show names while unlocked | Unlock outline
  thickness (px)** and **Snap to grid | Grid size (px)**. Untick **Snap to grid** → **Grid size (px)** goes
  gray at once; tick it → it is live again at the value it had. Hover each of the four → the tooltip says
  its default (on, 2 px, on, 4 px), and Grid size's ends *"Needs Snap to grid."* **New panels** → **Default
  width (px)**, **Default height (px)**, **Default frame strata**, **Default opacity**, the last read as a
  percent; each tooltip says its default (240 px, 120 px, LOW, 100%). Set the opacity to 50% and make a
  panel → it is half see-through, and `/pm get settings.defaultAlpha` says 0.50. **Fail:** a slider still
  live under its switch, a missing default, or a Lua error. Result:
- **PANEL-53. The two anchor points (settings review, D-1).** Both clients. **Panels › Size and position ›
  Position** on a new panel → **Anchor point | Screen anchor point**, both CENTER, above **X offset | Y
  offset**. Set both to TOPLEFT, X offset 20 and Y offset -20 → the panel sits just inside the top left corner
  of the screen. Put **Anchor point** back to CENTER → the panel's middle is on that spot, and Screen anchor
  point still reads TOPLEFT. `/reload` → the panel is where you left it. A panel made before this change is
  where it was. **Fail:** one row moving the other, a panel that jumped on the update, or a Lua error. Result:
- **PANEL-54. Gray rows and default sentences on the Panels page (settings review, D-7 to D-12).** Both
  clients. **General** → **Fade unless hovered** leads its line; **Faded opacity** beside it is gray until you
  tick it. **Size and position** → the four paddings are gray; attach the panel to `ChatFrame1` → they come
  live and the size, both anchor points and the offsets go gray; **Detach** → the other way round.
  **Accent bar** → untick **Enable accent bar** → everything below is gray, the color swatches included, and
  every value is back when you tick it. **Artwork** → with None, everything below is gray, **Fit to
  artwork** included; pick a piece → live; **Fill** Stretch → the scale, the anchor point and the offsets are
  gray; Tile → the scale is live again; Fit → all of it. **Label** → gray below **Enable label** until it
  is ticked. Hover a few rows on each tab → each says *"Default: …"*, and a row that needs another says so last
  (*"Needs Enable accent bar."*). Every opacity reads as a percent. **Fail:** a gray row that stays gray, a
  live row that does nothing, a missing default, or a Lua error. Result:
- **PANEL-55. One panel shown only in combat (settings review, D-2).** Both clients. Two panels, **Fight** and
  **Calm**, beside a third left alone. **General › Visibility › Panel visibility** → **Only in combat** on
  Fight (it goes at once), **Only out of combat** on Calm. Pull a training dummy → Fight fades in, Calm fades
  out, the third does not move; leave combat → the other way round. `/pm unlock` out of combat → Fight shows
  with its outline and name; `/pm lock` → it goes. On the General page set **General visibility** to
  **Never** → all three are hidden, in combat too; back to **Always**. `/reload` → both choices kept.
  `/pm panel Fight visibility always` → it stays up. **Fail:** a panel that misses the pull or stays after
  it, a flicker on the third panel, or a Lua error. Result:
- **PANEL-56. How fast the hover fade runs (settings review, D-3).** Both clients. A panel with **Fade unless
  hovered** and **Faded opacity** 0% → **Hover fade-in duration (seconds)** 0.15 and **Hover fade-out
  duration (seconds)** 0.3, and hovering looks as in LOOK-30. Set both to 1 → a slow, smooth dissolve each way,
  and leaving halfway turns round with no jump. Set both to 0 → the panel appears and goes at once. Untick
  **Fade unless hovered** → **Faded opacity** and both durations go gray and keep their values. A second fading
  panel left at the defaults keeps its own speed throughout. `/reload` → kept. **Fail:** a stutter, a panel
  stuck halfway, one panel's speed changing another's, or a Lua error. Result:

## PROFILE

- **PROFILE-1. Every character starts on the shared Default.** Create a couple of panels, log in on an
  alt → the **same** panels (the `true` third argument to `AceDB:New`). Back on the first character →
  the panels are exactly as you left them. Result: pass (owner-marked 2026-10-10)
- **PROFILE-2. The Profiles page.** `/pm config` → **Profiles** → Ace's standard profile UI (Reset
  Profile, the current profile, New and Existing Profiles, Copy From, Delete a Profile), and **no
  Defaults** button in the header. Result: pass (owner-marked 2026-10-10)
- **PROFILE-3. A new profile clears the screen.** Type a new profile name and press Enter → it is
  created and switched to, and the screen clears of panels **at once**. **Fail:** the old panels stay
  (the profile callbacks did not run). Result: pass (owner-marked 2026-10-10)
- **PROFILE-4. Switching back.** Make a panel on the new profile, then switch back via **Existing
  Profiles** → the original panels return and the new profile's panel disappears, at once, with every
  setting and artwork choice intact. Result: pass (owner-marked 2026-10-10)
- **PROFILE-5. Copy From.** **Copy From** the other profile → its panels appear immediately. Result: pass (owner-marked 2026-10-10)
- **PROFILE-6. Reset Profile.** Press **Reset Profile** → every panel on this profile goes. Result: pass (owner-marked 2026-10-10)
- **PROFILE-7. The profile persists.** Switch to a profile, `/reload` → still on it, with its panels.
  Result: pass (owner-marked 2026-10-10)
- **PROFILE-8. The Panels page follows a switch.** Open **Panels**, switch profile on the Profiles
  page, come back → the picker **and** **Copy settings from panel** list the new profile's panels, and
  the editor shows one of them, not a panel you never chose. Result: pass (owner-marked 2026-10-10)
- **PROFILE-9. A per-panel unlock does not cross a switch.** Unlock one panel with its **Unlock**
  control, switch profile → none of the incoming profile's panels is unlocked (panel ids restart per
  profile). Result: pass (owner-marked 2026-10-10)
- **PROFILE-10. Swapped names leave no orphans.** On profile A create `Alpha` then `Xray`; on profile
  B create `Xray` then `Alpha`. Switch between them five times, `/pm diagnostics` → the `frames: N
  active, M pooled, 0 orphaned` line shows no orphans, and `/framestack` over each panel names the
  expected `PanelMaster_Panel_<slug>`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-11. `/pm profile` lists the profiles.** With two or three profiles, `/pm profile` → a
  green `Profiles` header, one row per profile indented two spaces and sorted without regard to case,
  the current one suffixed `(current)`, then `/pm profile <name> switches profile`. Every line is
  `[PM]`-tagged and none ends in a colon. Result: pass (owner-marked 2026-10-10)
- **PROFILE-12. `/pm profile <name>` switches.** `/pm debug on`, then `/pm profile <another profile>`
  → `Switched to profile '<name>'.`, the panels change at once exactly as a Profiles-page switch does,
  and the console gets one `[Profile] switched to '<name>', N panels` line. `/pm profile <that same
  name>` again → `Already on profile '<name>'.` and nothing changes. Result: pass (owner-marked 2026-10-10)
- **PROFILE-13. An unknown name is refused.** `/pm profile Nope` → `No profile named 'Nope'.` followed
  by the list, and no `Nope` appears in the Profiles page's **Existing Profiles**. `/pm profile
  default` (wrong case) → refused the same way, with `Did you mean 'Default'?` before the list.
  Result: pass (owner-marked 2026-10-10)
- **PROFILE-14. Quotes and spaces.** Create a profile named `Raid Night` on the Profiles page, switch
  away, then `/pm profile "Raid Night"` → it switches. `/pm profile Default`, then `/pm profile 'Raid
  Night'` → it switches too. `/pm profile raid night` → refused, with `Did you mean 'Raid Night'?`.
  Result: pass (owner-marked 2026-10-10)
- **PROFILE-15. Profiles switch while disabled.** Make profile B with the addon enabled, then on
  profile A `/pm disable`. `/pm profile` → the list, not the disabled line. `/pm profile B` → the
  panels come up without touching a checkbox or a verb; `/pm profile A` → they go down again. Repeat
  the pair from the Profiles page → the same. Result: pass (owner-marked 2026-10-10)
- **PROFILE-16. No switch in combat.** Pull a training dummy, `/pm profile <another profile>` →
  `Can't switch profiles in combat.` and nothing changes. Bare `/pm profile` still lists. After
  combat the same command switches. Result: pass (owner-marked 2026-10-10)
- **PROFILE-17. An open General page refreshes.** Give two profiles different **Master scale**
  values. Open **General ▸ Master controls**, then `/pm profile <the other>` from chat with the window
  still open → the slider shows the new profile's value without reopening the page. Result: pass (owner-marked 2026-10-10)
- **PROFILE-18. The Profiles page lines up with its header.** `/pm config` → **Profiles** → the left
  edge of Ace's profile controls (the **Reset Profile** button, the **Current Profile** label) sits in
  line with the left end of the gold divider and the page title, and the right edge of the widest
  control stops in line with the right end of the divider. There is no horizontal scrollbar and
  nothing is clipped at either edge. Compare with **General**: its body starts on the same vertical
  line as the Profiles controls. Result: pass (owner-marked 2026-10-10)

## STATE

- **STATE-1. One master switch.** `/pm set settings.enabled false` → every panel vanishes; `true` →
  they return. `/pm disable` → the same, with the same `settings.enabled = false` echo; `/pm enable`
  → back (`slash-commands-§2`). Result: pass (owner-marked 2026-10-10)
- **STATE-2. Checkbox and verbs agree.** Untick and re-tick **General ▸ Master controls ▸ Enable Ka0s
  Panel Master**, mixing in `/pm disable` and `/pm enable` → the checkbox always agrees with whichever
  you used last. Result: pass (owner-marked 2026-10-10)
- **STATE-3. Live verbs answer while disabled.** `/pm disable`, then run `/pm help`, `/pm version`,
  `/pm list`, `/pm get settings.gridSize`, `/pm set settings.gridSize 8`, `/pm reset
  settings.gridSize`, `/pm debug`, `/pm config` and a bare `/pm` → every one answers normally, the
  `set` really writes, and `/pm config` and the bare `/pm` open the settings panel. `/pm help` prints
  the whole index, with the disabled line straight under its version header. `/pm enable` → the
  panels return. Result: pass (owner-marked 2026-10-10)
- **STATE-4. Feature verbs are refused and inert.** While disabled, `/pm new Ghost` → exactly one line,
  `[PM] Ka0s Panel Master is disabled — enable it with /pm enable`, and no panel: confirm with
  `/pm enable` then `/pm panels`. Disable again, `/pm unlock` → the same line, and the panels stay
  locked. **Fail:** the line prints and the verb acts anyway, or the wording differs by a word or a
  color from the line every Ka0s addon prints (`slash-commands-§7`). Result: pass (owner-marked 2026-10-10)
- **STATE-5. A typo is a typo while disabled.** While disabled, `/pm nwe Ghost` → `unknown command
  'nwe'` and the help index, not the disabled line (`slash-commands-§3`). Result: pass (owner-marked 2026-10-10)
- **STATE-6. The stand-down is total.** First, on the Profiles page, make a profile `Idle`, run
  `/pm disable` on it, and switch back to your own. With a **Show on mouseover only** panel,
  `/pm disable`, then enter and leave combat, change zones, and on the **Profiles page** switch to
  `Idle` and back (not with `/pm profile`, which answers in chat; PROFILE-15 owns that route) →
  nothing is drawn and **nothing is printed**. `/pm enable` → exactly the panels and settings as
  they are **now**, including anything changed while off. **Fail:** any chat line from a combat or
  zone change while disabled, which means a registration survived the stand-down. Result: pass (owner-marked 2026-10-10)
- **STATE-7. Unlock does not beat the stand-down.** With two panels, `/pm unlock`, then `/pm disable`
  → no outline, panel or label, and dragging the empty spot moves nothing. While disabled, untick
  **Master controls ▸ Lock frame** and tick a panel's **Unlock** on the Panels page → still nothing
  drawn. `/pm enable` → the outlines return and the panels drag. **Fail:** any outline or draggable
  panel while disabled. Result: pass (owner-marked 2026-10-10)
- **STATE-8. A disable during a stepped repaint (PL-R-PanelMaster fix 5).** With 20 panels, make a
  macro of two lines, `/pm unlock` then `/pm disable`, and click it (the disable lands while the
  unlock repaint is still stepping) → no outline and no panel stays drawn. `/pm enable` → the panels return, locked or unlocked as the
  state says. **Fail:** a panel or outline left on screen while disabled. Result: owner reported pass (2026-12-25)

## COMBAT

- **COMBAT-1. Panels are inert in combat.** With FRAME-4's panel behind the action bars, pull a
  training dummy → the panel is unchanged and action buttons work normally. Result: pass (owner-marked 2026-10-10)
- **COMBAT-2. Unlock waits for combat to end.** `/pm unlock` in combat → a gray "unlock queued"
  notice, and the panels stay locked. Leave combat → they unlock by themselves and print "panels
  unlocked". Result: pass (owner-marked 2026-10-10)
- **COMBAT-3. Lock clears the queue.** In combat, `/pm unlock`, then `/pm lock`, then leave combat →
  the panels stay **locked**. Result: pass (owner-marked 2026-10-10)
- **COMBAT-4. No settings in combat.** `/pm config` in combat → `cannot open settings during combat
  — Blizzard's category-switch is protected`, word for word, in light gray, and no panel opens. Leave
  combat → the options panel does not open by itself; `/pm config` then opens it. Result: pass (owner-marked 2026-10-10)
- **COMBAT-5. An open settings window locks.** Open `/pm config` out of combat, then pull with it open
  → every page, tab strip included, is covered by a gray *"Settings are locked during combat."*;
  controls, **Defaults** and tabs do nothing; switching category in the sidebar raises no Lua error
  and the window stays open; exactly **one** gray chat notice per combat. Leave combat → the cover
  lifts and the page shows current values. Result: pass (owner-marked 2026-10-10)
- **COMBAT-6. General visibility.** **Master controls ▸ General visibility** → `Only in combat` →
  panels hidden out of combat; pull → they appear on the first swing; leave → they hide. `Only out of
  combat` → the reverse, the instant combat starts and ends. `Never` → nothing draws at all. Back to
  `Always`. Result: pass (owner-marked 2026-10-10)
- **COMBAT-7. A stand-down drops the queue.** On a target dummy, untick **Lock frame** (the gray
  "unlock queued" notice), then `/pm disable`, `/pm enable`, and leave combat → the panels stay
  **locked**. Repeat without disabling → they unlock on leaving combat, as COMBAT-2. Result: pass (owner-marked 2026-10-10)
- **COMBAT-8. An unlock made before the pull is put away for it.** Out of combat, `/pm unlock`, then
  pull a training dummy → the outlines and names go at once, a gray "panels locked for combat" notice
  prints, and no panel can be dragged or hovered for the whole fight. Leave combat → the panels unlock
  by themselves and print "panels unlocked". Repeat with one panel unlocked on its own (**Unlock this
  panel** on the **Panels** page) → the same, for that panel alone. Repeat and `/pm lock` mid-fight →
  they stay **locked** after combat (PM-063). Result: owner reported pass (2026-12-25)
- **COMBAT-9. A settings confirmation is refused in combat.** Make a panel. On the **Panels** page,
  click **Delete panel…** and leave the popup open, then pull a training dummy and click **Yes** → the
  panel is still there, and at most one gray *"settings are locked during combat — changes are refused
  until it ends"* prints for the fight. Repeat with **Reset panel…**, the Panels page **Defaults**
  and **Master controls ▸ Reset all settings** → each accept in combat changes nothing. Then, in
  combat, type `/pm resetall` and accept → the slash reset still runs (a slash verb keeps its own
  rule), so do this last. Result: pass (owner-marked 2026-12-10)
- **COMBAT-10. The held unlock comes back a frame after combat (PM-069).** `/pm unlock`, pull a
  training dummy, leave combat → the panels unlock by themselves and print "panels unlocked", as
  COMBAT-8. Repeat, and pull again as soon as combat ends → the panels are locked for the second fight
  and unlock after it. Set **General visibility** to `Only out of combat` and pull → panels hide when
  the fight starts and return the instant it ends. Back to `Always`. **Fail:** panels draggable in a
  fight, an unlock lost between two pulls, or panels returning late. Result:
- **COMBAT-11. A pull while a panel with its own visibility is unlocked.** Retail and WoW Forever. Two
  panels: **Fight** on **Panel visibility** `Only in combat`, **Calm** on `Only out of combat`, and
  General visibility on `Always`. `/pm unlock` → both show with their outlines and names. Pull a training
  dummy → both outlines go, Fight stays, Calm fades out, and neither can be dragged. Leave combat → both
  show again with their outlines. `/pm lock` → Fight fades out and Calm stays. Repeat with only Fight unlocked
  (**Unlock this panel**) → the same for it. **Fail:** Fight missing in the fight, Calm left up in it, a panel
  that can be dragged in combat, or either one missing when the unlock comes back. Result:

## DIAG

- **DIAG-1. The console window.** `/pm debug` → the console opens: monospace, timestamped, a red
  `Debug: OFF` toggle at the left of the title bar, a scrollbar on the right, `0 / 3000 lines`
  bottom-right. It wears the Ka0s window edge (a 1px black outer border with a 1px light-gray
  highlight inside it), a **gold** title and no line under the title bar, and reads as one
  suite beside another Ka0s addon's console. Result: not run (re-opened by R4-SEP)
- **DIAG-2. Title-bar controls.** At the right end of the title bar → three small square controls of
  one size, evenly spaced: a copy mark, a clear mark and a close mark, gray, each turning white (the
  close mark red) under the pointer. No words and no tooltips. **Fail:** the words *Copy* and *Clear*
  and a multiplication sign instead of the close mark, with a wider strip: the addon folder name
  stopped reaching `core/DebugLogSetup.lua`'s descriptor. **Fail:** blank squares where the marks
  should be: `libs/LibKa0s/media/icons/` did not survive a re-vendor, or the `LibKa0s icons:`
  declaration lost close/copy/clear and the prune removed them. Result: pass (owner-marked 2026-10-23)
- **DIAG-3. Monospace columns.** The `<HH:MM:SS> | [Tag]` prefixes line up down the window.
  **Fail:** proportional text with ragged columns on a complete install (`NS.MediaFont` answered
  nil). Result: pass (owner-marked 2026-10-10)
- **DIAG-4. Logging on.** `/pm debug on` → a cyan-tagged chat ack with **ON** in green; the console
  shows `[Debug] logging enabled`, then an `[Init]` line naming the addon, version, schema and
  profile. Result: pass (owner-marked 2026-10-10)
- **DIAG-5. One line per act.** Create, drag and recolor a panel → one `[Panel]` line per action, and
  the counter climbs. Change one setting → exactly **one** `[Set]` line. Result: pass (owner-marked 2026-10-10)
- **DIAG-6. Bulk acts log once.** Widen a panel and press its **Reset** → one `[Set] reset '<name>': N
  rows` line and no `[Panel]` line; again → `…: 0 rows`. Copy settings from another panel, press
  **Reset position**, and **Recover panels** → one `[Set]` line each, with a count (`copy from '…' to
  '…': N rows`, `reset positions: N rows`, `recover positions: N rows`). `/pm resetall`, confirmed →
  exactly one `[Set] reset profile '<name>' to defaults (N rows)` and no `[Profile] switched` line.
  `[Canvas]` repaint lines after a `[Set]` line are expected (`debug-logging-§10`). Result: pass (owner-marked 2026-10-10)
- **DIAG-7. Scrolling.** Drag the scrollbar → the log scrolls. Wheel-scroll the log → the thumb
  follows. No Lua error. Result: pass (owner-marked 2026-10-10)
- **DIAG-8. Copy.** Click the copy mark → a selectable window with the same lines, no color codes,
  and its own close mark in the same art. Ctrl+C, Esc. Result: pass (owner-marked 2026-10-10)
- **DIAG-9. Clear.** Click the clear mark → an empty log and `0 / 3000 lines`. Result: pass (owner-marked 2026-10-10)
- **DIAG-10. The toggle button.** Click `Debug: ON` → it flips to red `OFF` and prints the matching
  chat ack. Result: pass (owner-marked 2026-10-10)
- **DIAG-11. Esc closes it, and the checkbox follows.** Tick **General ▸ Master controls ▸ Debug
  console**, focus the console, press **Esc** → it closes (`UISpecialFrames`), and back on General the
  checkbox is **unticked**. Result: pass (owner-marked 2026-10-10)
- **DIAG-12. Logging is session-only.** `/reload` → logging is off and the console closed. Result: pass (owner-marked 2026-10-10)
- **DIAG-13. The diagnostics report.** `/pm diagnostics` → a report appended below the log, from
  `==== Ka0s Panel Master diagnostics begin ====` to `==== Ka0s Panel Master diagnostics end: N
  line(s) ====`, every line tagged `[Diag]`, sections in order (state, master, unlock queue,
  settings, screen, panels, frames, mouseover, artwork, events), each panel with `frame=yes`, and
  `0 orphaned`; one chat line says *Diagnostic report written to the debug console: N lines. Use Copy
  to share it.* **Fail:** any `frame=NO` or a non-zero orphan count. Result: pass (owner-marked 2026-10-10)
- **DIAG-14. The report keeps the trace.** `/pm debug on`, drag a panel, `/pm diagnostics` → the
  `[Panel]` lines stay above the begin marker. Copy and paste into an editor → the trace, both
  branded markers, and no `|c` escapes. Result: pass (owner-marked 2026-10-10)
- **DIAG-15. The report lands with logging off.** `/pm debug off`, `/pm diagnostics` → the full
  report lands, begin marker to end marker, none of it held back by the flag. What the run does to
  the flag is DIAG-27. Result: pass (owner-marked 2026-10-10)
- **DIAG-16. The report while disabled.** `/pm disable`, then `/pm diagnostics` and `/pm debug
  diagnostics` → each writes a full report; `state` reads `enabled (stored)=false stood down=true`
  with its lifecycle hold, and each panel's renderer line reads `renderer: stood down`. `/pm enable`
  afterwards. Result: pass (owner-marked 2026-10-10)
- **DIAG-17. The report in combat.** Queue `/pm unlock` in combat and run `/pm diagnostics` before
  combat ends → no Lua error, the `unlock queue` section shows `global=true`, and the unlock still
  happens when combat ends. An unreadable number prints `match=unknown` or `<secret>`. Result: pass (owner-marked 2026-10-10)
- **DIAG-18. No aliases.** `/pm debug dump`, then `/pm debug diag` → neither runs the report; each
  toggles the console, as any unknown `debug` word does. `/pm diag` → an unknown verb. Result: pass (owner-marked 2026-10-10)
- **DIAG-19. The line cap.** With logging on, fill past 3000 lines (drag panels, or repeat
  `/pm diagnostics`) → the counter pins at `3000 / 3000 lines`, and the copy mark opens its window
  without a noticeable hitch. Result: pass (owner-marked 2026-10-10)
- **DIAG-20. The console resizes.** `/pm debug` → a small grip sits in the console's bottom-right
  corner, clear of the `0 / 3000 lines` counter. Drag it out on both axes → the log, the scrollbar
  and the counter follow the new edges, the title-bar controls stay at the right end, and the lines
  and the scroll position are kept. Wheel-scroll and drag the scrollbar → both still work at the new
  size. Result: pass (owner-marked 2026-10-10)
- **DIAG-21. The console's minimum holds.** Drag the grip as far in as it goes → it stops while the
  `Debug:` toggle, the orange **Diagnostics** link, the gold title and the three title-bar controls
  still fit without overlapping, and a few log lines still show between the title bar and the status
  bar. Result: pass (owner-marked 2026-10-10)
- **DIAG-22. The console keeps its size for the session.** Resize the console, close it with its
  close mark, `/pm debug` → it reopens at the size you left. Close it with **Esc** and reopen → the
  same. `/reload`, `/pm debug` → it opens at the default 700 × 344 again. **Fail:** the resized size
  survives the `/reload` (the size reached the client's layout cache; debug-logging-§1 keeps it on
  the window for the session only). Result: pass (owner-marked 2026-10-10)
- **DIAG-23. Another addon's console is its own.** With another Ka0s addon installed, resize this
  console, then open the other addon's console → it opens at its own size, unchanged; resize it →
  this one is unchanged. Result: pass (owner-marked 2026-10-10)
- **DIAG-24. The copy window resizes.** Click the copy mark → its window has a grip in the
  bottom-right corner, and the scroll bar's down button sits above the grip and takes a click on
  its whole face. Drag the grip out on both axes → the text area widens and deepens with it and the
  lines rewrap to the new width; drag it in → it stops at a minimum that still shows the close mark
  and some text. Result: pass (owner-marked 2026-10-10)
- **DIAG-25. The copy window keeps its size for the session.** Resize the copy window, close it,
  click the copy mark again → it reopens at the size you left, and resizing it did not change the
  console's size. `/reload`, open the console and the copy window → both at their defaults. Result: pass (owner-marked 2026-10-10)
- **DIAG-26. The Diagnostics link.** `/pm debug` → just right of the `Debug: OFF` toggle, after a
  small gap, the word **Diagnostics** in **orange**: plain text like the toggle, with no button frame,
  border or background, turning brighter under the pointer. Click the toggle so it reads `Debug: ON`
  → the link moves with the longer word and keeps the same gap. Click **Diagnostics** → a report is
  written into the console exactly as `/pm diagnostics` writes it (DIAG-13), with the same chat line.
  **Fail:** a framed or gold button, the link overlapping the toggle, or a click that writes nothing.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-27. Diagnostics turns logging on for the session.** `/reload` (logging off, DIAG-12),
  `/pm diagnostics` → above the begin marker the console shows `[Debug] logging enabled` and the
  `[Init]` line, and the title bar reads `Debug: ON`; drag a panel → a `[Panel]` line lands.
  `/pm diagnostics` again → a second report, and no second `logging enabled` line. `/reload`,
  `/pm debug` → `Debug: OFF`, and dragging a panel logs nothing. Repeat from a fresh `/reload` with
  the console's **Diagnostics** link, then with `/pm debug diagnostics` → the same each time.
  **Fail:** `Debug: OFF` after a report, the enable line below the report, or logging still on after
  the `/reload`. Result: pass (owner-marked 2026-10-10)
- **DIAG-28. A slash refusal shows in the console.** `/pm debug on`, open the console, then type
  `/pm notaverb` → chat says the command is unknown and prints the help index, and the console
  gains exactly one `[Cmd] refused notaverb: unknown verb` line. `/pm disable`, `/pm new Refused` →
  chat prints the one *is disabled — enable it with /pm enable* line, and the console gains exactly
  one `[Cmd] refused new: disabled` line and no `[Panel]` line. `/pm enable` afterwards. **Fail:** no
  `[Cmd]` line (the Slash descriptor lost its `debug`), or two lines for one refusal. Result: pass (owner-marked 2026-10-10)
- **DIAG-29. A stand-down edge shows in the console.** `/pm debug on`, then `/pm disable` → the
  console shows exactly one `[Lifecycle] stood down: added disabled (holds: disabled)` line. `/pm
  disable` again → no second `[Lifecycle]` line. `/pm enable` → exactly one `[Lifecycle] stood up:
  released disabled (holds: none)` line. **Fail:** no `[Lifecycle]` line, the old `stood down
  (disabled)` wording, or two lines for one edge. Result: pass (owner-marked 2026-10-10)
- **DIAG-30. The launcher's registration lands at enable.** `/reload` (logging off), then `/pm debug
  on` → below the `[Debug] logging enabled` and `[Init]` lines the console shows `[Launcher]
  registered` and `[Artwork] Sunn adapter: N themes, M rows`, once each. `/pm debug off`, `/pm debug
  on` → neither is written a second time. **Fail:** neither line after the `[Init]` line (the lines
  were gated off at OnEnable). Result: pass (owner-marked 2026-10-10)
- **DIAG-31. The copy window is a companion: close only (FB-PM-01, LibKa0s v1.112.0;
  standalone-windows *A companion window carries no settings mark*, standard v2.119.0).** Update
  and `/reload` with BugSack on → no Lua error naming a file under `libs/LibKa0s/`. `/pm debug`,
  then its Copy mark → the copy window's title bar carries the close mark alone, no gear; the
  console behind it keeps its gear. The close mark closes the copy window and leaves the console
  up. Fail: a load error, a blank mark, or a gear on the copy window. Result: owner reported pass (2026-12-25)
- **DIAG-32. The console folds to its title bar (LibKa0s#139, LibKa0s v1.133.0; standalone-windows,
  standard v2.132.0).** `/pm debug` → the title bar's right end reads Copy, Clear, a minimize mark
  (a dash), the settings gear and the close mark, left to right, one size, evenly spaced. Click the
  minimize mark → the window folds to its title bar where it stands (the bar does not jump): the log,
  the scrollbar, the footer and the resize grip hide, and the mark turns to an expand mark (a plus).
  Click it again → the window comes back at the height it had, a size the grip set included, and
  the width never moved. Fold it, close it with the close mark and `/pm debug` again → it reopens
  folded; `/reload` → it opens expanded. Fail: a blank square where the minimize or expand mark
  should be (the `LibKa0s icons:` line lost the mark's two icon names and the prune removed them), the
  window jumping when it folds, or a height lost across a fold. Result: pass (owner-marked 2026-12-16)
- **DIAG-33. Timing in the console and in diagnostics (PL-R-PanelMaster, LibKa0s#149).** `/pm debug
  on`, open **Panels** and click two tabs, then `/pm diagnostics` → the report ends with a `timing`
  section listing `Panels page`, `Panels page fill` and each `Panels tab: <name>` label clicked, with
  a count and first, last and largest ms. With logging on, any frame over 100 ms may write a
  `long frame:` line; with logging off, none. **Fail:** no timing section, or `long frame:` lines while logging is off. Result: owner reported pass (2026-12-25)
- **DIAG-34. A long report fills a step at a time (PL-R-PanelMaster fix 6, LibKa0s X-9).** Make 110
  panels with a macro (or as many as you can bear; over 100 lines is the point) and `/pm panels` → the
  chat pointer says `N lines going to the debug console, K still to write` and the console fills over
  a few frames without a hitch; Copy carries every line. `/pm disable` while it fills → one `... report
  line(s) not written: stopped` line. `/pm enable`. **Fail:** a hitch on the report, missing lines in
  the copy, or a fill that carries on after the disable. Result: owner reported pass (2026-12-25)
- **DIAG-35. `/pm diagnostics` fills a step at a time (IR-R-PanelMaster, LibKa0s#154, v1.138.0).**
  Make 40 panels (a macro, or as many as you can bear; the report passes 100 lines at about 10), open
  the console and type `/pm diagnostics` → chat reads `Diagnostics: N lines written, M to come` (M
  above 0) and the console fills over a few frames with no hitch on the command; the report ends with
  its `timing` section, every section in order, nothing missing. Click Copy while it fills → the copy
  carries the whole report. `/pm diagnostics` again with logging off and few panels (under 100 lines)
  → the usual one-line chat answer with no "to come". **Fail:** a hitch on the command, a section
  missing or out of order, or a copy short of lines. Result: owner reported pass (2026-12-25)
- **DIAG-36. The console's title stays clear of its marks (IR-R-PanelMaster, LibKa0s#140,
  v1.138.0).** `/pm debug` → the gold title sits centered in the title bar, clear of the `Debug:`
  toggle and the orange **Diagnostics** link on the left and the Copy, Clear, minimize, gear and close
  marks on the right. Drag the grip in to the console's minimum (DIAG-21) → while the title fits it
  stays centered; once it would touch either side it slides left and ends in an ellipsis before the
  marks, never under them. Fold the console (DIAG-32) and unfold it → the title stays where it was.
  Switch the skin on **General ▸ Skin** → the title is laid again, still clear. **Fail:** a title drawn
  over the link or a mark, clipped without an ellipsis, or off-center while the bar is wide. Result: owner reported pass (2026-12-25)
- **DIAG-37. The log says why a panel is hidden (DC-3 to DC-5, `docs/debug-coverage/2026-12-30/`).** Make
  two panels, attach one to a frame you can open and close, such as `PlayerSpellsFrame` or `FriendsFrame`,
  switch the other's **Enabled** off, and `/pm debug on`. Open the frame → `[Attach] '<panel>' attached
  to <frame>`. Close it → `[Attach] '<panel>' hidden with <frame> (later hides not logged)`. Open and
  close it ten more times → no further `[Attach]` line. With it closed, click **Grid size** to another
  value → the `[Canvas] rendered` line ends `; hidden: 1 switched off, 1 with its target`, and
  `/pm diagnostics` shows `target shown=NO` on that panel's `attach:` line. Then fight a training dummy
  for a minute → no `[Attach]` line repeats. **Fail:** a hidden panel with no reason, a line per open and
  close, `target shown=unknown` for a frame you can see, or a Lua error in combat. Result:
- **DIAG-38. The log carries what only chat said (DC-6 to DC-9, `docs/debug-coverage/2026-12-30/`).** With
  `/pm debug on` and one panel attached to a visible frame: `/pm new` with no name, `/pm unlock` and drag
  the attached panel, **Pick a frame** and cancel it with Escape, `/pm lock` → one line each: `[Cmd]
  refused new: usage`, `[Set] state.locked = false`, `[Unlock] drag of '<panel>' refused: attached to
  <frame>`, `[Attach] frame pick canceled`, `[Set] state.locked = true`, and no `[Unlock] panels unlocked`
  or `panels locked`. Then `/pm skin` and close the picker → `[Skin] picker shown (/pm skin)`, once, and
  `[Skin] picker closed`. With Sunn - Viewport Art installed, give a panel one of its bars, disable that
  addon, `/reload`, `/pm debug on` and change **Grid size** → `[Canvas] artwork '<id>' not found: drawn
  without it`, once. **Fail:** a line missing, or any of them twice for one act. Result:

## LAUNCH

Every step here fails silently in the client, so run the theme in full after any change to the icon or
the launcher seam.

- **LAUNCH-1. The logo.** Log in → a round minimap button wearing **this addon's logo** (not a
  Blizzard icon, not a blank square), and the same logo beside **Ka0s Panel Master** in Esc ▸ AddOns.
  **Fail:** a blank square: the `.tga` is missing or not uncompressed 32-bit. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-2. Left-click.** Left-click the button → the settings open on the landing page, and the
  panels do **not** unlock (`launcher-§2`). Result: pass (owner-marked 2026-10-10)
- **LAUNCH-3. Right-click Locked.** Right-click → a menu titled **Ka0s Panel Master** with exactly two
  ticks, in order: **Enabled** (ticked) and **Locked** (ticked while locked); no *Test mode* and no
  *Show window*. Click **Locked** → the menu closes, the panels unlock exactly as `/pm unlock` does,
  and chat shows the same `state.locked = false` line. Right-click → **Locked** is unticked; click it
  → they lock. **General ▸ Master controls ▸ Lock frame** agrees. In combat, clicking **Locked**
  unlocks nothing until combat ends. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-4. Right-click Enabled.** Click **Enabled** → the addon disables exactly as `/pm disable`
  does (panels go, `settings.enabled = false` in chat). Right-click → **Enabled** unticked and
  **Locked** grayed, reading `Locked (enable the addon first)`; clicking it does nothing and writes
  nothing. Left-click now → the settings open, no chat line. Click **Enabled** → back as with
  `/pm enable`. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-5. The tooltip.** Hover → `Ka0s Panel Master  v<the TOC version>`, `Enabled: Yes` (green),
  `Locked: Yes`, `Left-click: Open settings`, `Right-click: Options menu`, and no `Test mode` line
  (`launcher-§1`). Unlock and hover → `Locked: No` (red). `/pm disable` and hover → still shown, with
  `Enabled: No` (red) and the same hints. `/pm enable` afterwards. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-6. Its place persists.** Drag the button a third of the way around the ring, `/reload` →
  it is still there. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-7. It survives a profile switch.** Switch profile on the Profiles page → the button does
  not move or vanish (it is stored account-wide, `launcher-§3`). Result: pass (owner-marked 2026-10-10)
- **LAUNCH-8. No reset touches it.** Hide the button (untick **Master controls ▸ Minimap button**),
  then **Reset all settings** (confirm) → still hidden, checkbox still unticked. Then the General
  page's **Defaults** → the same. Neither reset may show a hidden button or hide a shown one
  (`launcher-§3`). **Fail:** the button returns or the checkbox re-ticks. Tick it back on. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-9. The Minimap button checkbox.** Untick **Minimap button** → the button goes at once;
  `/reload` → it stays gone. Tick it → it returns at the angle you dragged it to. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-10. The menu has no hide entry.** Right-click → no entry hides the button. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-11. The CLI path is `shown`.** With the button visible, `/pm get global.minimap.shown` →
  `global.minimap.shown = true`. `/pm set global.minimap.shown false` → the button goes at once.
  Bring it back, hide it with the checkbox, `/pm get global.minimap.shown` →
  `global.minimap.shown = false`; `/reload` → still hidden. `/pm get global.minimap.hide` →
  `Setting not found: global.minimap.hide` (the old path is not an alias). **Fail:** `get`
  answers `true` while hidden, or the old path answers. Show the button again. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-12. Broker rows.** Only with Titan Panel, ElvUI or Bazooka → a row labeled **Ka0s Panel
  Master** in plain text (not `PanelMaster`, no `|cff…` escapes) wearing the same logo, whose left and
  right clicks do what LAUNCH-2 and LAUNCH-3 do, with no enable setting of this addon's for the row.
  Result: pass (owner-marked 2026-10-10)

## DEGRADED

What a player sees when `libs/LibKa0s` is genuinely missing. The suite loads the addon without it and
asserts the wording; only the client can say the addon still works. Quit the client, rename
`Interface/AddOns/PanelMaster/libs/LibKa0s` to `libs/_LibKa0s`, and log in for DEGRADED-1 to 13.

- **DEGRADED-1. It loads and draws.** Log in with `scriptErrors` on → zero Lua errors, and your panels
  are drawn exactly as before. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-2. Panel verbs work.** `/pm panels` → a complete listing, every panel and field,
  **in chat**, with no `/pm panels` header and no "written to the debug console" pointer (there is
  no console to write to; amended for LibKa0s#79, SLASH-8).
  `/pm new SmokeTest`, then `/pm delete SmokeTest` → both work. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-3. The notice, once.** The first line the addon prints carries `[PM] The LibKa0s library
  is missing from this installation of Ka0s Panel Master (expected in libs/LibKa0s); running on
  reduced built-in fallbacks.`, once per session; later lines do not repeat it. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-4. The console is unavailable, logging is not.** `/pm debug` → `[PM] …(expected in
  libs/LibKa0s), so the debug console window is unavailable.`, said once; a second `/pm debug`
  repeats nothing. `/pm debug on` → still acknowledges, in plain words: `[PM] debug logging is on`.
  Result: pass (owner-marked 2026-10-10)
- **DEGRADED-5. Ka0s media is gone, harmlessly.** Before the rename, set one panel's **Bar texture**
  to a `Ka0s …` entry. Now, with PanelMaster the only Ka0s addon enabled (any other one registers
  the same names into the shared LibSharedMedia), `/dump
  LibStub("LibSharedMedia-3.0"):IsValid("statusbar", "Ka0s Gradient")` and `/dump
  LibStub("LibSharedMedia-3.0"):IsValid("font", "JetBrains Mono")` → `false` each. That panel's
  bars render **plain**, as in LOOK-13, and `/pm panel <name> accentTexture` still prints the stored
  name. Nothing raises, and nothing is overwritten (DEGRADED-14 shows the names come back). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-6. Diagnostics explain themselves.** `/pm diagnostics`, then `/pm debug diagnostics` →
  each prints `/pm diagnostics is unavailable: the LibKa0s library did not load.` and writes nothing.
  Result: pass (owner-marked 2026-10-10)
- **DEGRADED-7. The settings CLI and help.** `/pm list` → `…, so the settings CLI (list/get/set/reset)
  is unavailable.` `/pm help` → that line once, then one plain `/pm <cmd>  <desc>` row per verb (no
  colors, no em dash). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-8. Disable and enable still work.** `/pm disable`, then `/pm enable` → the panels go and
  return, each printing its `settings.enabled = false` or `= true` echo, with no Lua error. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-9. Unlock and lock explain themselves.** `/pm unlock` → `/pm unlock is unavailable: the
  LibKa0s library did not load.` and nothing moves; `/pm lock` → the same with its own verb. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-10. Reset all still works.** `/pm resetall` → the popup, and **Yes** resets the profile:
  it needs AceDB, not the library. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-11. Config answers every time.** `/pm config` three times → `…, so the settings panel is
  unavailable.` each time. A bare `/pm` → the same answer. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-12. The profile verb explains itself.** `/pm profile` and `/pm profile Default` → each
  prints `/pm profile is unavailable: the LibKa0s library did not load.` and nothing switches.
  Result: pass (owner-marked 2026-10-10)
- **DEGRADED-13. One cause clause.** Across DEGRADED-3, 4, 7 and 11, the cause clause is word for
  word the same, differing only after the closing parenthesis of `(expected in libs/LibKa0s)`, and
  matches another Ka0s addon on the same install. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-14. Restore.** Rename the folder back, `/reload` → normal operation returns: the **Bar
  texture** dropdown lists the seven `Ka0s …` bars again, both of DEGRADED-5's `/dump` lines answer
  `true`, and DEGRADED-5's panel draws its `Ka0s …` bars again instead of plain. Result: pass (owner-marked 2026-10-10)

## Non-English client

Run on a client set to **deDE or frFR**, the two the collection's other locale checks use
(`ConsumableMaster/docs/smoke-tests.md` LOC-1, `KickCD/docs/smoke-tests.md` LOC-1).

This addon reads almost nothing the client translates: no chat or tooltip `_G` constant, no tooltip
line parsed in place of an API return, no `subType` where a `classID` exists
(`grep -rn '_G\[' core modules settings` returned no lines when this section was last revised).
Recheck that grep rather than trusting this sentence. The exposure runs the other way, through the
panel names a player types, through two seams:

- **`Util.Slugify`** (`core/Util.lua`) keeps ASCII letters and digits, collapses each run of ASCII
  punctuation to one underscore, and writes every byte >= 0x80 as two upper-case hex digits:
  `Übersicht` slugs to `C39Cbersicht`, `Ärger` to `C384rger` and `Örger` to `C396rger`. That slug is
  the public contract `PanelMaster_Panel_<slug>` (FRAME-18 to FRAME-25). Before PM-R-01 (#26) Lua's
  ASCII-only `%w` dropped those bytes, so `Ärger` and `Örger` both slugged to `rger`.
- **Case folding.** `Registry:FindByName` folds with `Util.FoldName`: ASCII plus a UTF-8 case fold
  for Latin-1, Latin Extended-A, Greek and Cyrillic. The Panels list's sort
  (`settings/PanelEditor.lua`, `panelsByName`) still uses `string.lower`, which folds ASCII only (LOC-4).

Every label the addon prints is hardcoded English and stays English here; that is scope, not a
regression. Steps LOC-1 to LOC-4 can be provoked on an English client by typing the same letters into
`/pm new`, which is worth doing but is not the same test: it says nothing about the client's own
fonts, its text input, or what a player of that language types. `tests/test_util.lua` and
`tests/test_registry.lua` cover the slug and the fold headless for accented, Cyrillic and Han
names, but only as byte strings.

- **LOC-1. A panel named in the client's language.** `/pm new Übersicht` (or `Écran` on frFR), pick it
  on **Panels**, hover **Panel name** on its **General** tab for the frame name, then `/run
  print(PanelMaster_Panel_<the reported slug>:GetWidth())` → the panel is created, the name renders
  correctly in the band's **Panel** picker, the **Panel name** box and `/pm panels`, and the reported
  frame name resolves. **Fail:** `?` or mojibake anywhere, or a reported frame name that does not
  resolve. Write down the slug the tooltip reports: a player who cannot work the frame name out from
  the panel name in their own alphabet has no contract. Result: pass (owner-marked 2026-10-10)
- **LOC-2. Two names, two slugs.** `/pm new Ärger`, then `/pm new Örger` → two panels with two
  distinct frame names, `PanelMaster_Panel_C384rger` and `PanelMaster_Panel_C396rger`. Pasting two
  different Cyrillic or Han names likewise gives two panels. **Fail:** the second refused with a
  message naming a shared frame name. Record which happened; a refusal is a finding to file, not a
  step to re-run. Result: pass (owner-marked 2026-10-10)
- **LOC-3. Name lookup folds non-ASCII case.** With `Übersicht` created, `/pm panel übersicht`
  (lower-case `ü`) and another verb that takes a name → the panel resolves, the way `/pm panel wide`
  resolves a panel named `Wide`. **Fail:** `no panel called 'übersicht'`. Then `/pm new übersicht` →
  refused with `a panel named 'übersicht' already exists`. **Fail:** a second panel is created, or
  the refusal is the frame-name one instead. Result: pass (owner-marked 2026-10-10)
- **LOC-4. Sort order.** With three or four panels starting with accented and plain letters, open
  **Panels** → sorted the way a reader of the language expects. **Fail:** accented names clumped at
  one end; cosmetic, but worth knowing. Result: pass (owner-marked 2026-10-10)
- **LOC-5. The round trip.** `/reload`, check LOC-1 to LOC-4 again, then switch profiles and back
  (PROFILE-4) → names, frame names and anchors identical. **Fail:** a name that changed shape, meaning
  it was re-slugified or re-encoded on its way out of SavedVariables. Result: pass (owner-marked 2026-10-10)

## Non-finite numbers

Lua's `tonumber` reads `nan`, `inf`, `-inf` and `1e999` (which overflows) as numbers. Every panel
number field refuses them with `expected a number` (`Util.IsFinite` in `core/Util.lua`, used by
`COERCE.number` in `settings/PanelSchema.lua`), and `/pm recover` resets a non-finite stored offset to
`0` (PanelMaster-R-03). The headless suite covers the refusal and the recover; what it cannot see is
what the client writes to SavedVariables for such a value, which is why NUM-3 plants one by hand.

- **NUM-1. The CLI refuses a non-finite number.** On a panel you can see, `/pm panel <name> x nan`,
  `/pm panel <name> x inf` and `/pm panel <name> width 1e999` → each is refused with `expected a
  number`, and the panel does not move or resize. **Fail:** the panel vanishes, jumps, or the echo
  shows `nan` or `inf`. Result: pass (owner-marked 2026-10-10)
- **NUM-2. Nothing was stored.** After NUM-1, `/reload` → the panel is exactly where and as big as it
  was before NUM-1, and `/pm panel <name>` lists the old `x` and `width`. Result: pass (owner-marked 2026-10-10)
- **NUM-3. Recover repairs a stored non-finite value in one run.** Log out, edit
  `WTF/Account/<account>/SavedVariables/PanelMaster.lua` and set one panel's `["x"]` to `0/0`, log in,
  then `/pm recover` → `moved 1 panel back on screen`, and the panel's `x` is `0`. `/pm recover`
  again → every panel is already on screen. **Fail:** the second run still reports a move (the old
  `NaN ~= NaN` loop), or the login itself errors; record what the SavedVariables file held after the
  login, since how the client serializes a NaN is the open question. Result: pass (owner-marked 2026-10-10)

## SKIN

The skinning rollout's checks (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items PM-01
to PM-05; the decisions they cite are its `DECISIONS.md`, PanelMaster D1 to D8 and X1 to X13). Start
from a **fresh client start** with a few styled panels on the profile (a class-colored accent, a
border, one with artwork). Pick skins on `/pm config` → General → **Skin**. Every check also fails on
a Lua error or a taint warning.

- **SKIN-1. Ka0s Default looks as before (PM-01 to PM-04; D1, X5).** Log in on a profile made before
  this build, with the skin on **Ka0s Default** → every panel's fill, border, accent bars, accent
  border and artwork look exactly as before, because PanelMaster runs **no** one-time HUD style
  reset (D1: the panels are the player's, so O2's visible Ka0s Default change of X5 does not reach
  them). The settings pages look as before too, because **Ignore settings panel** is on. `/pm
  unlock` → the outline and the name label keep their gold; the label now reads in the Ka0s Default
  face (Oxanium until LibKa0s v1.82.0, Prototype since; see SKIN-24) instead of Friz Quadrata. The debug console (`/pm debug`) wears the Ka0s window
  look it always did; since LibKa0s v1.81.0 (PM-RV of the skin library follow-ups) the words on its
  title bar, the debug toggle and **Diagnostics**, read in that face too. Fail: any panel restyled, a changed color on the settings pages or the
  overlay, or the label clipped by the wider face. Result: pass (owner-marked 2026-10-30)
- **SKIN-2. The Skin tab (PM-01).** Settings → General → the strip reads **Master controls | Moving
  panels | New panels | Skin**, **Skin** last (there is no Keybindings tab here), and no empty
  **Panel** tab. **Skin** shows **Skin source**, the nine skins with their swatches under a **Look**
  heading, **Font and texture** (**Font** and **Texture**, both *Skin's default* on a new profile), the
  Scope (**Ignore settings panel** on, **Ignore fonts** off), **Copy to every Ka0s addon…** and the
  note. `/pm get skin.skin` → `ka0s`. Result: Owner reported pass, 2026-10-31
- **SKIN-3. Each skin, live, on the settings pages (PM-01, PM-02, PM-04).** Turn **Ignore settings
  panel** off, then pick each skin in turn: Obsidian, Azeroth, Glass, High Contrast, Ember, WoW
  Default, WoW Midnight, WoW Forever, then Ka0s Default → with **no reload** the landing page, the
  General page's rows and tab strip, the Panels page's band (the **Panel** picker and the **New
  panel** box), every editor tab's controls (check boxes, dropdowns, edit boxes, the slider, the
  color swatches, the heading) and the Profiles page's tree all repaint, and text stays readable.
  Back on **Ka0s Default** (still with the panel not ignored) → the tab strip and its content box
  keep the **Ka0s look**; the game's look is the **WoW Default** skin (R-2). Open the
  **Panel** picker with a disabled panel → its *(disabled)* marker is in the skin's
  disabled gray. The media pickers' pull-outs wear the skin, and the color picker window stays stock.
  Fail: a control that keeps the old skin until `/reload`, or the tab strip or its content box in the
  game's look under Ka0s Default. Result: owner reported pass (2026-12-25)
- **SKIN-4. The Scope's Ignore settings panel (PM-01, PM-04).** Under **Obsidian**, tick **Ignore
  settings panel** → every settings page goes back to the game's own look at once, the Panels band
  and the editor included, while the debug console and the unlock overlay still wear Obsidian. The
  **Panel** picker's *(disabled)* marker is the old mid gray, not Obsidian's. Untick it → the pages wear Obsidian again, live. Open another Ka0s addon's settings and another
  AceGUI addon's in between → neither takes PanelMaster's skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-5. The panels stay the player's (D1, D2).** Under every skin, look at the panels → no fill,
  border, accent bar, accent border, artwork or class color changes when the skin does. `/pm new
  SkinTest` under **Azeroth** → the new panel starts in the usual dark template with its
  class-colored strip, not in Azeroth's colors. Fail: any panel repainted by a skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-6. The unlock overlay follows the skin (PM-03; D3).** `/pm unlock`, then pick **Obsidian**,
  **Ember** and **High Contrast** in turn → each unlocked panel's outline takes the skin's accent,
  slightly transparent, and its name label the skin's accent color and face, live with no
  re-unlock. Lock one panel (untick **Unlock this panel**) and switch again → only the unlocked ones
  repaint. Back on **Ka0s Default** → gold outline and gold label. Result: Owner reported pass, 2026-10-31
- **SKIN-7. Fonts and the overrides (PM-01).** Under **Azeroth** the settings pages (with Ignore
  settings panel off), the console (its title-bar words included) and the unlock label read in
  Open Sans. Tick **Ignore fonts** → every string goes back to its own face, the console's title-bar
  words to the game's, and the colors stay the skin's. Untick it, then pick a
  **Font** override → the same strings take that font, live; set it back to *Skin's default*. A
  **Texture** override changes no panel (the panels' textures are the player's). Result: Owner reported pass, 2026-10-31
- **SKIN-8. The debug console follows the skin (PM-04).** Under **Azeroth**, `/pm debug` and its
  **Copy** window → both wear Azeroth: edge, title, log lines, scroll bar, the console's title-bar
  words in Open Sans, and both windows' resize grips (bottom right) tinted Azeroth's icon color. Switch
  to **Ka0s Default** with the console open → it recolors with no reload, and the grips are the
  game's own art again (Ka0s Default and WoW Default draw the client's grip). The log lines keep their monospace face under
  every skin. Result: Owner reported pass, 2026-10-31
- **SKIN-9. EllesmereUI on (library EUI).** With EllesmereUI loaded, its third-party skinning on and
  PanelMaster on in its Third-Party list → **Skin source** offers **EllesmereUI**; choosing it gives
  the settings pages (with Ignore settings panel off) and the console the EllesmereUI look, live.
  The panels do not change. Result: pass (owner-marked 2026-10-30)
- **SKIN-10. EllesmereUI off (library EUI).** Turn PanelMaster off in EllesmereUI's Third-Party list
  (or disable EllesmereUI) and `/reload` → the EllesmereUI choice is disabled, the failing condition
  and its fix are listed, and PanelMaster wears its Ka0s skin. Result: pass (owner-marked 2026-10-30)
- **SKIN-11. Back from EllesmereUI needs a reload (library EUI).** With EllesmereUI as the source,
  pick **Ka0s skins** → a reload is offered; after it the Ka0s skin shows. Result: pass (owner-marked 2026-10-30)
- **SKIN-12. Copy to every Ka0s addon (PM-01).** With no other Ka0s addon that uses skins loaded →
  the button is disabled with the hint *No other loaded Ka0s addon uses skins yet.* With Loot
  History loaded → a confirmation names it, and **Copy** gives Loot History PanelMaster's skin
  source, skin, Scope, font and texture, and changes nothing here. Result: pass (owner-marked 2026-10-30)
- **SKIN-13. Profiles (PM-01).** Give two profiles different skins, switch between them on the
  Profiles page, copy one into the other, then reset one → the skin follows the profile each time,
  with no reload; the reset profile is back on Ka0s Default with Ignore settings panel on. Result: pass (owner-marked 2026-10-30)
- **SKIN-14. Combat (PM-01).** Change the skin in combat (on a training dummy) → no Lua error and no
  taint warning; the settings page behaves as it does for any other setting in combat. Result: pass (owner-marked 2026-10-30)
- **SKIN-15. The skin picker on a fresh profile and at login (PM-04; O3; R6-PV).** Create a new profile
  on the Profiles page → a small window titled **Choose a skin** opens about three quarters of the
  way up the screen: **Ka0s Panel Master** on its own line, in full, above a dropdown showing the
  skin worn now, a **gear** button
  beside it and an **eye** (lit: the picker unlocked the panels, SKIN-43), an **Apply** button
  and a close mark. Close it, then reset the profile → it opens again. For a profile that has never
  run this build: log in → it opens about two seconds after the world loads, already in the
  profile's skin. Fail: a window on a profile that already closed it, no eye button, none on a new
  or reset profile, the addon's name in the title, or the name cut off. Result: owner reported pass (2026-12-25)
- **SKIN-16. The picker's preview, Apply, close and gear (PM-04).** On a fresh profile pick
  **Obsidian** in the picker's dropdown → the console and (with Ignore settings panel off) the
  settings pages repaint, the picker included, and nothing is saved yet: `/pm get skin.skin` →
  `ka0s`. Close the picker → Ka0s Default comes back and the picker does not return. On another
  fresh profile pick **Obsidian** and click **Apply** → `/pm get skin.skin` → `obsidian`. On a third,
  click the gear → the settings open on General → **Skin**, and the pick is saved. Result: pass (owner-marked 2026-10-30)
- **SKIN-17. The picker and the stand-down (PM-04).** With the picker open, `/pm disable` → it closes
  unseen and the old skin comes back; `/pm enable` and create a new profile → it opens again. On a
  fresh profile in combat (on a training dummy) → it waits and opens when combat ends. A profile
  with the addon switched off never shows it. Result: pass (owner-marked 2026-10-30)
- **SKIN-18. One picker across Ka0s addons, and Apply to all (PM-04).** With Loot History loaded on
  fresh profiles of both → one picker at a time, the second opening after the first closes; each
  carries **Apply to all Ka0s addons**, which gives both addons the pick. Result: pass (owner-marked 2026-10-30)
- **SKIN-19. A profile switch with a preview pending (PM-04).** Preview **Ember** in the picker,
  then switch to a profile that has closed the picker → the picker goes, and that profile's own
  skin is worn, not Ember. Result: pass (owner-marked 2026-10-30)
- **SKIN-20. Tooltips, popups, chat and the minimap button (X7, X8; rewritten by FS-PM-REC).** Under
  **Azeroth** and **High Contrast**, with **Ignore settings panel** on: hover an editor control with
  a tooltip → the tooltip frame is Blizzard's and its highlighted words stay yellow (SKIN-33 has
  them with the Scope cleared); `/pm resetall`, **Delete panel…** and **Reset panel…** raise stock
  popups (cancel each); chat lines keep the cyan `[PM]` tag and their colors. The minimap button
  stays as it was, but its tooltip's lines now follow the skin, Scope or no Scope: hover it under
  each skin → the frame is Blizzard's, and the text and the Yes/No words take the worn skin's colors.
  Result: Passed (owner, 2026-11-02)

### The skin fonts and feedback run (LibKa0s v1.82.0)

Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, item PM-01 (the re-vendor, the
outline setting and the `skin` verb; decisions D-06, D-07, D-08, D-10, D-11, D-16). Same start as
above: a fresh client start, a few styled panels, the Skin tab at `/pm config` → General → **Skin**.

- **SKIN-21. The Font outline setting (PM-01; D-06).** On a fresh profile, the Skin tab's Font and
  texture section shows **Font outline** set to **HUD text only** (the default since LibKa0s v1.83.0, D-10), under the
  Reset font / Reset texture row, and `/pm get skin.outline` → `hud`. With **Ignore settings panel**
  off, the settings pages' text, the debug console's title and buttons, the skin picker's text and
  the unlock overlay's panel names (`/pm unlock`) draw no outline: all of it is window text, and
  this addon draws no HUD text. Pick **All text** → all of them take the outline at once, with no
  reload, and a stored **All text** survives a `/reload`. Pick **Off** → no outline anywhere. `/pm set
  skin.outline all` → it comes back; `/pm set skin.outline thick` is refused. Switch profiles and
  reset one → each profile's own mode is worn; the reset one is back on HUD text only. Under **Ignore
  fonts** the dropdown is grayed out and the client's fonts are drawn. The console's log lines (the
  monospace face) are never outlined. Result: Owner reported pass, 2026-10-31
- **SKIN-22. No font settings of the addon's own, and From skin (PM-01; D-07).** Open every page of
  `/pm config` (General's four tabs, Panels with a panel selected, Profiles) → no setting stores a
  font face, size, color or font flags: the panels draw no text, so there is no flags dropdown and
  no **From skin** value to see here. The text the addon draws through the skin (the unlock
  overlay's names, the console chrome) follows SKIN-21's Font outline, which is what From skin
  resolves to. Fail: a font flags control anywhere on the pages. Result: Owner reported pass, 2026-10-31
- **SKIN-23. `/pm skin` opens the picker on demand (PM-01; D-16).** On a profile that has already
  closed the first-run picker, `/pm help` lists `skin` right after `config` as *Choose a skin: open
  the skin picker*. `/pm skin` → the **Choose a skin** window opens, as on a fresh profile, with the
  eye (R6-PV, SKIN-43). Pick **Glass** and close it → Ka0s Default comes back and nothing is saved; `/pm skin` again,
  pick **Glass** and **Apply** → `/pm get skin.skin` → `glass`. In combat (on a training dummy)
  `/pm skin` → a gray *cannot open the skin picker during combat* line on every try, and no window.
  `/pm disable`, then `/pm skin` → the one *is disabled — enable it with /pm enable* line and no
  window; `/pm enable` after. With Loot History's picker open, `/pm skin` → PanelMaster's waits
  until that one closes. Result: owner reported pass (2026-12-25)
- **SKIN-24. The faces (PM-F01, LibKa0s v1.83.0; D-01, D-05, D-06).** After a full client restart
  (new font files), on **Ka0s Default** the settings pages (Ignore settings panel off), the console
  chrome and the skin picker draw **Prototype**; on **WoW Default** Ka0s Ubuntu (R3-FRIZ; Ka0s Friz Quadrata TT before), visibly
  different from Prototype; on **Obsidian** Expressway; on **WoW Midnight** Segoe UI Semibold with
  Segoe UI Bold titles; on **Azeroth** Open Sans Semibold with Open Sans Bold titles; on **Ember**
  Emblem; on **High Contrast** Doris PP; on **Glass** Avant Garde; on **WoW Forever** Fira Sans
  Medium for body text and Fira Sans SemiBold for titles. The Skin tab's Font list starts with
  *Skin's default (the skin's face)* and holds the Ka0s faces, the older ones among them (Ka0s Inter,
  Ka0s Oxanium SemiBold, Ka0s Fira Sans), each row drawn in its own face. Result: not run (re-opened by R3-FRIZ)
- **SKIN-25. Equal widths across skins (PM-01; D-08).** With Ignore settings panel off and the
  outline on, open the debug console, the General page's Master controls tab, the Skin tab and the
  skin picker under each of the nine skins in turn → each window's text takes about the same width
  as under Ka0s Default: no label is cut off or wraps where it did not under Ka0s Default, the
  picker shows **Ka0s Panel Master** in full, and the console's title bar and buttons fit. With
  `/pm unlock`, a panel's centered name label fits inside a narrow panel as it does under Ka0s
  Default. Fail: truncated or overlapping text in any skin. Result: Owner reported pass, 2026-10-31
- **SKIN-26. The overrides reset on a skin change, and the Skin tab's layout (PM-01; D-10, D-11).**
  Pick a font override and a texture override on the Skin tab → **Reset font** and **Reset
  texture** sit side by side under the two dropdowns, each enabled only while its half is
  overridden; each puts its half back to the skin's default. Pick the overrides again, then pick another
  skin → both reset to the new skin's default (`/pm get skin.font` → empty). The Scope's two check boxes
  line up with the dropdowns above, and **Copy to every Ka0s addon** sits under its own heading,
  **Other Ka0s addons**. Result: Owner reported pass, 2026-10-31
- **SKIN-27. Every media picker previews (PM-F02, LibKa0s v1.83.0; options-ui-§23, D-08, D-09).**
  With **Ignore settings panel** off, on any skin but WoW Default, open the Skin tab's **Font** list
  → the leading row reads *Skin's default (the skin's face)* and every row is drawn in its own face,
  with none blank on the first open of the session. Open **Texture** → each row shows its bar, and
  the pull-out wears the skin. On the Panels page open **Background texture**, **Border style**,
  **Bar texture** and the accent bar's **Border style** → each row shows its art, the pull-outs
  wear the skin, and a pick lands, shows in the closed row and survives a `/reload`. Fail: a list of
  plain names anywhere, or a blank row. Result: owner reported pass (2026-12-25)
- **SKIN-28. The skin picker's rows (LibKa0s v1.83.0, LK-A3).** On a fresh profile, or with `/pm skin`
  → under the skin dropdown the window shows **Font** and **Texture**, each with a reset icon at its
  right, **Font outline**, and **Scope** with **Ignore settings panel** and **Ignore fonts** side by
  side. A change previews, **Apply** saves it (`/pm get skin.outline`), and closing the window puts
  it back. **Apply to all Ka0s addons** carries the scope, font, texture and outline along with the
  skin. Fail: a blank row, an icon that draws nothing, or a preview that survives the close. Result: owner reported pass (2026-12-25)
- **SKIN-29. A clean load without `NS.SkinColor` (FX-PM-DEAD).** The seam lost a member nothing
  called. Log in with `/console scriptErrors 1`, `/pm unlock` under **Obsidian** and open the **Panel**
  picker with a disabled panel → the overlay wears the skin, the *(disabled)* marker is the skin's
  gray, and no Lua error names `SkinColor`. Result: owner reported pass (2026-12-25)
- **SKIN-30. A clean load on LibKa0s v1.84.0 (XX-RV).** The library's files split and the settings pages
  draw through the moved flow engine, with no change meant for this addon. Log in with
  `/console scriptErrors 1`, open every Settings page and every Panels editor tab, then open the Skin
  tab and switch to **Obsidian** and back → each draws as before and no Lua error appears. The
  first-run skin picker (`/pm skin`) shows every skin row. The diagnostics report's library line
  names Charts between Toast and Media. Result: owner reported pass (2026-12-25)
- **SKIN-31. One media picker: a font and a border row (M3-MEDIA, LibKa0s#73).** The addon no longer
  vendors AceGUI-3.0-SharedMediaWidgets, so disable any standalone copy for this check. Log in with
  `/console scriptErrors 1`, with **Ignore settings panel** off, under **Obsidian**. On the Skin tab
  open **Font** → every row is drawn in its own face and the pull-out wears the skin. On **Panels** ▸
  **Background and border** open **Border style** → every row shows its edge beside its name, the
  closed row shows a swatch for the chosen border and sits flush with the controls stacked with it,
  and the pull-out wears the skin. Pick `Blizzard Tooltip` → the panel takes it and the closed row
  reads it. With the list open, scroll the page with the mouse wheel → the list closes and the page
  scrolls. Fail: a plain list of names, a stock pull-out under a skin, a list left floating, or any
  Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-32. A clean load on LibKa0s v1.85.0 (FS-PM-RV).** After a full client restart, since the
  re-vendor added icon files, log in with `/console scriptErrors 1`, open every Settings page and
  every Panels editor tab, then switch to **Obsidian** and back with **Ignore settings panel** on,
  then again with it off → no Lua error and no blank mark on any control or scroll bar, and with
  the Scope cleared a scroll bar's small arrows wear the skin. Your panels do not change under any
  skin (cause A8). Result: Passed (owner, 2026-11-02)
- **SKIN-33. Tooltip emphasis follows the skin (FS-PM-FIX, cause L5).** With **Ignore settings panel**
  off, under **Ka0s Default**: hover **Panels ▸ General ▸ Panel name** → the frame name is yellow.
  Switch to **Obsidian** and hover again → it takes the skin's emphasis color, not yellow; so do the
  words picked out on the **Artwork** tab's rows. Tick **Ignore settings panel** → yellow again. Fail:
  yellow under Obsidian with the Scope cleared, or a skin color with it ticked. Result: Passed (owner, 2026-11-02)
- **SKIN-34. Panels editor headings keep the skin's face (FS-PM-FIX, cause L4).** With **Ignore
  settings panel** off, under **Obsidian**: on **Panels ▸ Size and position**, the **Size**, **Position**
  and **Layer** headings draw in the same face as a General page section heading, at the size they had. Open
  another editor tab and come back → still that face. Tick **Ignore settings panel** → stock look,
  same size. Fail: a heading in the client's face with the Scope cleared. Result: Passed (owner, 2026-11-02)
- **SKIN-35. The delete profile confirmation (LibKa0s v1.85.0, cause A4).** With **Ignore settings
  panel** off, under **Obsidian**, make a second profile, then on **Profiles** click **Delete a
  Profile** and pick it → the confirmation box wears the skin; cancel. Tick **Ignore settings
  panel** and repeat → it is the client's stock box. Fail: a box that stays skinned for another
  addon's use of it afterwards. Result: Passed (owner, 2026-11-02)
- **SKIN-36. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, schema v3).** Before
  updating, set the Skin tab's **Font** to *Ka0s Friz Quadrata TT* in two profiles and log out. Update
  and fully restart the client (a new font file) → the settings chrome draws in Ubuntu and the Font row
  reads *Ka0s Ubuntu*; switch to the other profile → the same. Fail: the game's default face, or the
  row still naming Ka0s Friz Quadrata TT. Result: owner reported pass (2026-12-25)

### The owner's fourth smoke round (LibKa0s v1.85.0, second re-cut)

- **SKIN-37. The console's title band is the dark gold header (R4-RV2, R4-L2).** Under **Ka0s
  Default**, `/pm debug` → the title band is a dark gold gradient, lighter at the top and darker at
  the bottom (round 5 darkens both ends, SKIN-40), with the gold title on it; press **Copy** → the copy window's band
  is the same. `/pm skin` → the skin picker's second swatch on the Ka0s Default card is that header
  color. Switch to **Obsidian** and back → each band follows the skin and returns. Fail: a near-black
  band under Ka0s Default. Result: owner reported pass (2026-12-25)
- **SKIN-38. No line under any window's title (R4-SEP).** `/pm debug` → no line runs under the title
  band; the log starts straight below it. Press **Copy** → the copy window has no line under its
  title either. `/pm skin` → the skin picker has none. Repeat under **Obsidian**, **WoW Default** and
  **Glass**. PanelMaster has no other window: the panels are the player's and the unlock overlay is
  an outline, not a header. The settings pages keep their gold rule under the page title. Fail: a
  gray or skin-colored line under any window's title band. Result: owner reported pass (2026-12-25)
- **SKIN-39. The third re-cut changes nothing PanelMaster draws (R4-RV3, R4-L4).** LibKa0s's
  third round-4 re-cut moves only `S.IconBorder` (a HUD icon's edge stays black), and PanelMaster
  draws no icon through it. Update and `/reload` with BugSack on → no Lua error on load; under **Ka0s
  Default** `/pm debug`, **Copy** and `/pm skin` look as SKIN-37 and SKIN-38 describe, and `/pm`'s
  settings pages are unchanged. Fail: a load error, or any of those windows looking different. Result: owner reported pass (2026-12-25)

### The owner's fifth smoke round (LibKa0s v1.85.0, round 5 re-cut)

- **SKIN-40. The library windows' header is darker, flush and centered (R5-RV, R5-L1 to R5-L3).**
  PanelMaster has no window of its own; its three windows are the library's. Update and `/reload`
  with BugSack on → no Lua error on load. Under **Ka0s Default**, `/pm debug` → the title band is
  darker than round 4, sits flush inside the window edge with no strip of body color between the
  edge and the band, and the title and close button are both vertically centered on it. Press
  **Copy** → the copy window's band is the same, and so is `/pm skin`'s picker band; the picker's
  second swatch on the Ka0s Default card is the new, darker header color. Repeat under **Obsidian**,
  **WoW Default** and **Glass** → each window has one band, its children centered on it. Fail: a load
  error, a strip of body color under the edge, two bands, or a title or button sitting above or
  below the band's middle. Result: owner reported pass (2026-12-25)
- **SKIN-41. The skin list closes on an outside press (R5-RV, R5-L4).** `/pm skin`, open the skin
  list, then press the picker window's body → the list closes. Open it again and press the game
  world → it closes. Open it again and press the **Font** dropdown → the list closes and the Font
  pullout opens. Escape still closes the whole picker. Fail: a list that stays open after any of
  the three presses. Result: owner reported pass (2026-12-25)

### The owner's sixth smoke round (LibKa0s v1.85.0, round 6 re-cut)

- **SKIN-42. The round 6 re-cut loads clean (R6-RV, R6-L1).** The re-cut moves only the skin
  picker (`OptionsSkinPicker.lua` minor 11). Update and `/reload` with BugSack on → no Lua error on
  load; under **Ka0s Default** `/pm debug`, **Copy** and `/pm skin` look as SKIN-40 describes, and
  `/pm`'s settings pages are unchanged. Fail: a load error, or any of those windows looking
  different. Result: owner reported pass (2026-12-25)
- **SKIN-43. `/pm skin` with the panels locked: the unlock mode turns on; the eye toggles it; every
  close puts it back (R6-PV, R6-L1).** Have at least one panel; `/pm lock`. `/pm skin` → every panel
  shows its gold outline and name (unlocked), the picker stays in front of them, and its **eye** is
  lit; hover it → *Preview: the frames are unlocked. Click to lock them.* Click the eye → the
  panels lock, the eye dims and its tooltip reads *Preview: the frames are locked. Click to unlock
  them.*; click it again → unlocked and lit. The minimap button's tooltip and the General page's
  **Lock frame** box follow each click, and chat gets no `state.locked` line. Close the picker with
  its close mark → the panels are locked again. Repeat with **Escape**, **Apply**, **Apply to all
  Ka0s addons** and the **gear** → locked after each. Now `/pm unlock` first, then `/pm skin` → the
  panels stay unlocked and the eye is lit; click the eye (locked), close the picker → unlocked again.
  `/pm lock`, unlock one panel on its own from its editor, then `/pm skin` → every panel unlocks;
  close → only that one panel is still unlocked. Then, with that panel still unlocked on its own,
  `/pm skin`, `/pm lock` while the picker is up, close it; `/pm unlock`, `/pm skin`, click the eye
  (locked) → no panel is unlocked, that one included (R6-PV review). In combat (a training dummy) with the picker up and
  the eye dimmed, click the eye → a gray *no skin preview in combat — the panels stay locked* line,
  the panels stay locked, and nothing unlocks when combat ends. Unlock is session state here, not a
  stored setting: a `/reload` while the picker is up comes back with the panels locked. Fail: the
  panels left unlocked after any close, an unlock that lands after combat, a picker behind the
  panels' outlines, or an eye that does not light, dim or reword. Result: owner reported pass (2026-12-25)
- **SKIN-44. The sim checkbox re-cut loads clean and draws no Sim mode box here (R6-RV2, R6-SIM-L).**
  The re-cut moves only `OptionsCompose.lua` (minor 19). PanelMaster has no sim mode and passes no
  sim hooks. Update and `/reload` with BugSack on → no Lua error on load; `/pm config` → **Master
  controls** shows the same rows as before, in the same order, with **Minimap button** alone on its
  line and no **Sim mode** box anywhere; `/pm skin` and `/pm debug` look as SKIN-42 describes. Fail:
  a load error, a Sim mode box, or any Master controls row moved. Result: owner reported pass (2026-12-25)

### Every option default follows the skin (LibKa0s v1.108.0)

- **SKIN-45. The editor draws no skin companion on a panel (SD-RV-PM, SD-SK-PM, owner U-23).**
  LibKa0s v1.108.0 adds a *Use the skin's ...* box to every composed border and bar block unless
  the addon opts out, and a panel's look is the player's content. Update and `/reload` with BugSack
  on → no Lua error on load. `/pm new Smoke45`, then `/pm config` → **Panels**, pick **Smoke45**.
  **Background and border** → the rows read *Background texture*, *Background color* with *Use class
  color*, *Border style* with *Border thickness (px)*, *Border color* with *Use class color*, then
  *Border offset*, with no *Use the skin's border* or *Use the skin's color* box. **Accent bar** → the
  same holds for **Fill** (no *Use the skin's texture* or *Use the skin's color*) and its **Border**.
  Fail: a load error, or any *Use the skin's ...* box on either tab. Result: passed (owner, 2026-11-24)
- **SKIN-46. A skin switch leaves every panel as it was (SD-SK-PM, owner U-23).** Keep **Smoke45**
  and one panel you styled yourself on screen; `/pm unlock`. `/pm skin` → pick **WoW Midnight**,
  **Apply**; then **High Contrast**; then **Ka0s Default** again. After each: the panels' fill,
  border, accent bar (texture, color, its black hairline) and any artwork look exactly as before,
  **Smoke45** included, while the unlock outline and the name label change color with the skin.
  Then `/pm new Smoke46` under **WoW Midnight** → it arrives with the same dark fill and class-colored
  top bar as **Smoke45**, not the skin's colors. `/pm lock`, then `/pm delete Smoke45` and
  `/pm delete Smoke46`. Fail: any panel's look moving with the skin, a new panel born in the skin's
  colors, or the outline or label not following. Result: passed (owner, 2026-11-24)
- **SKIN-47. The one-time skin notice is account-wide and lands once (PM-057).** With the game
  closed, delete `skinNotice` from the `global` table of `PanelMasterDB` in this account's
  SavedVariables (and the same key of every other Ka0s addon, so none has seen it), then log in → the
  skin picker shows once, from whichever Ka0s addon claims the notice first; close it.
  `/dump PanelMasterDB.global.skinNotice` → `1`. `/reload`, then switch profiles on the Profiles page
  → the notice does not show again. Fail: the picker showing again after the reload or the switch,
  or the key still nil after the close. Result: owner reported pass (2026-12-25)
- **SKIN-48. The skin notice waits out combat, and a disable stops it (RV-PanelMaster, LibKa0s
  v1.129.0 `O.SkinNoticeArm`).** Delete `skinNotice` as SKIN-47 does, then log in and start a fight
  with a training dummy before the picker shows (within two seconds of the load screen) → no picker
  in combat. Leave combat → within about five seconds the skin picker shows once; close it. Repeat
  with the key deleted again, and in the fight type `/pm disable` → leave combat and wait ten
  seconds: no picker, and `/dump PanelMasterDB.global.skinNotice` → still `nil`. `/pm enable`.
  Fail: the picker in combat, no picker after the first fight, or a picker or a recorded key after
  the disable. Result: owner reported pass (2026-12-25)
- **SKIN-49. Fonts and the picker's faces load in idle time (PL-R-PanelMaster fix 6, LibKa0s X-7/X-8).**
  With several SharedMedia font packs installed, `/reload`, wait ten seconds out of combat, then
  open **Panels ▸ Label** and the font picker, and `/pm skin` (or the first-run picker) → no hitch on
  the tab, the picker or its list, and every face shows in its own font. Repeat right after a
  `/reload` (within two seconds) → still no long hitch on the tab; a face may paint a frame late.
  **Fail:** a hitch of a quarter second or more on the Label tab or the picker, or a face drawn in
  the wrong font after the list settles. Result: owner reported pass (2026-12-25)
- **SKIN-50. A first-run picker held by combat (PM-069).** `/pm profile` to a fresh name; when the skin
  picker opens, leave it open and `/reload`. Start a fight with a training dummy within two seconds of
  the load screen → no picker during the fight. Leave combat → the skin picker shows once; close it.
  **Fail:** the picker in combat, none after it, or two. Result:

## WoW Forever

**Client: WoW Forever** (1.60.1, interface 16001), every check here. The rest of this file is Retail's; these checks re-run its core on Forever, where the client draws its own frames and keeps its own `WTF`. Every Retail rule above holds: zero Lua errors, the cyan `[PM]` prefix, no taint warning.

**Code:** `PanelMaster.toc` (the two-number `## Interface:` line), `core/PanelMaster.lua`, `modules/Canvas.lua`, `modules/Unlock.lua` (`U.PanelStrata`, the strata guard), `core/SkinSetup.lua` (`NS.DEFAULT_SKIN`); the vendored Ace3 widgets and AceDB 40 under `libs/`.

**Setup.** Link the checkout into the Forever client once, from an elevated Windows prompt, then fully restart the client:
`mklink /d "G:\Games\Blizzard\World of Warcraft\_forever_\Interface\AddOns\PanelMaster" "D:\Profile\Users\Tushar\Documents\GIT\PanelMaster"`.
Forever's SavedVariables are `_forever_/WTF/Account/<ACCOUNT>/SavedVariables/PanelMaster.lua`. Props: none beyond the client; Sunn - Viewport Art and a pack only for the part of FOREVER-5 that names them.

- **FOREVER-1. The AddOns list.** At character select → **Ka0s Panel Master** is listed with its logo and is **not** marked *Out of date*, and "Load out of date AddOns" does not need to be ticked for it to load. Result: passed (owner, 2026-11-08)
- **FOREVER-2. A fresh install loads clean.** With no `PanelMaster.lua` in Forever's SavedVariables, log in → zero Lua errors and nothing on screen (a fresh install draws no panels, as INSTALL-1); `/pm version` → `[PM] v` followed by the TOC's `## Version`, e.g. `[PM] v2.2.0`. Result: passed (owner, 2026-11-08)
- **FOREVER-3. Create, move and resize.** `/pm new Forever`, `/pm unlock` → the panel appears at screen center with its outline and name. Drag it → it follows the mouse and stays where you drop it. On **Panels**, change **Width** and **Height** → it resizes at once. `/pm lock` → the outline and name go, and a click on the frame behind the panel lands there (FRAME-3). Result: passed (owner, 2026-11-08)
- **FOREVER-4. Colors and border.** On the panel's **Appearance** tab change the background color and opacity, the border texture and the border color → each takes effect at once with no error. Result: passed (owner, 2026-11-08)
- **FOREVER-5. Artwork.** On **Artwork**, pick `Class: Death Knight`, then step through several bundled entries → each draws (ART-1). If Sunn - Viewport Art and a pack are installed, its entries are listed and one draws (ART-14); if not, no Sunn entries appear and nothing errors (ART-13). Result: passed (owner, 2026-11-08)
- **FOREVER-6. Strata, locked.** `/pm panel Forever strata BACKGROUND`, then `HIGH`, then back to `LOW` → the panel drops behind UI and covers it again as on Retail (LOOK-5), with no Lua error. Result: passed (owner, 2026-11-08)
- **FOREVER-7. High stratas while unlocked (the strata guard).** `/pm unlock`, then set **Frame strata** on the panel to `BACKGROUND`, `LOW`, `HIGH`, `DIALOG`, `FULLSCREEN` and `TOOLTIP` in turn → at each the outline and name draw over the panel's own fill (FRAME-30, FRAME-31), and no Lua error mentions `STRATA_RANK` or a secret value. At `FULLSCREEN`, open **Panels**, pick another panel and click **Delete** → **No** takes the click and the high panel drags again after the popup closes (FRAME-32). `/pm lock` → no error. Result: passed (owner, 2026-11-08)
- **FOREVER-8. Profiles across a full restart.** Create profile `SmokeTest` on the Profiles page, make and place a panel there, then **exit the client completely** and start it again → the same profile is active and the panel is where you left it. The Profiles page names this character's profile key with no error. Switch back and delete `SmokeTest` afterwards. Result: passed (owner, 2026-11-08)
- **FOREVER-9. The default skin per client.** On a fresh Forever profile (create one on the Profiles page) → `/pm get skin.skin` reads `forever`, and the settings pages' Skin tab shows **WoW Forever** selected. On Retail, a fresh profile reads `ka0s` (Ka0s Default). Then pick Obsidian, then Ka0s Default, then WoW Forever on Forever → the unlock outline and the debug console repaint each time, with no error. Result: passed (owner, 2026-11-08)
- **FOREVER-10. The launcher.** The minimap button shows the logo; left-click → the settings open on the landing page and the panels stay locked (LAUNCH-2); right-click → the menu titled **Ka0s Panel Master** with **Enabled** and **Locked**, and **Locked** unlocks and locks the panels as `/pm unlock` and `/pm lock` do (LAUNCH-3). Result: passed (owner, 2026-11-08)
- **FOREVER-11. Diagnostics.** `/pm debug` → the console opens (DIAG-1); `/pm debug on`, drag a panel → lines print. `/pm diagnostics` → no Lua error, and the report's `client:` line reads `version=1.60.1` and `interface=16001`. Result: passed (owner, 2026-11-08)
- **FOREVER-12. Enable and disable.** `/pm disable` → every panel goes away; `/pm unlock` → the disabled line and the panels stay locked (STATE-4); `/pm enable` → they return, as on Retail (STATE-1). Result: passed (owner, 2026-11-08)
- **FOREVER-13. The live geometry preview (#5).** On the Forever client, run PANEL-41 and PANEL-42 on
  one panel → the panel follows the **Width** and **X offset** drags live, and a drag held still
  before release writes one `[Set]` line, on release. Result: pass (owner-marked 2026-12-16)
- **FOREVER-14. The text label (#2).** On the Forever client, run LABEL-2, LABEL-3 and LABEL-5 on
  one panel → the label draws, every font in the **Font** picker renders (none draws blank), the
  outline and shadow show, and the nine positions pin as on Retail, with no Lua error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-15. Attach to a frame (#13).** On the Forever client, run ATTACH-2, ATTACH-3, ATTACH-5,
  ATTACH-6 and ATTACH-8 on one panel, with `ChatFrame1` and, for ATTACH-5, the first bag
  (`ContainerFrame1`, opened with B before typing the name) → the panel covers, follows and hides with its target, the picker outlines and picks, and
  detach restores it, with no Lua error and no secret-value error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-16. The fade and the unlock name (#8, #13).** On the Forever client, run LOOK-30, LOOK-31
  and LOOK-33 on one panel, then ATTACH-15 with `ContainerFrame1` (the first bag, opened with B before
  typing the name) in place of `CharacterFrame` → the fade ramps in and out smoothly, turns round
  without a jump and fades down on lock, and the overlay names read the attach state as on Retail,
  with no Lua error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-17. The show and hide fade (LibKa0s#98).** On the Forever client, run FADE-1 to FADE-8
  → the Window tab draws, panels and the console fade in and out, reverse on a double toggle and go
  at once at 0 s and with the switch off, as on Retail, with no Lua error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-18. The fade at its edges (LibKa0s#98).** On the Forever client, run FADE-9 (a delete at
  once, the combat-edge fade), FADE-10, FADE-11, and ATTACH-17 with `ContainerFrame1` (the first bag,
  opened with B before typing the name) in place of `CharacterFrame` → a delete goes at once, the
  panel fades out at the pull and back in after it, an unlock mid fade-out turns it round, a faded
  hidden panel unlocks at full, and the attached panel fades after the bag closes and in with it, as
  on Retail, with no Lua error. Result: pass (owner-marked 2026-12-17)
- **FOREVER-19. The stepped diagnostics report and the bounded title (LibKa0s#154, #140, #160).** On
  the Forever client, run DIAG-35, DIAG-36 and PANEL-48 → the report fills a step at a time with the
  "to come" chat line, the console's title stays clear of its marks, and a General tab's first visit
  draws above the fold first, as on Retail, with no Lua error. Result: owner reported pass (2026-12-25)

## Pending sign-off

On 2026-10-10 the owner marked every check in this file as passed, recorded on its `Result:` line
as `pass (owner-marked 2026-10-10)`; a check that already carried a dated owner pass keeps it. A
check added or rewritten after that date is listed here until its `Result:` line records a pass.

On 2026-10-24 the owner reported that every check of the keybindings, settings layout and frame
layering run passed, recorded on each check's `Result:` line as `pass (owner, 2026-10-24)`.

On 2026-10-30 the owner reported that every check of the skinning rollout (PM-01 to PM-05,
Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`) and the skin library follow-ups (PM-RV
and PM-02, Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, LibKa0s v1.81.0)
passed: PANEL-1 and SKIN-1 to SKIN-20, each recorded on its `Result:` line as
`pass (owner-marked 2026-10-30)`. PanelMaster draws no HUD text, so Ignore fonts on the HUD and the
skins' new HUD faces have no check here.

On 2026-10-31 the owner reported that every check of the skin fonts and feedback run (PM-01,
Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, LibKa0s v1.82.0) and the font
pickers and skin faces run (PM-F01 and PM-F02, Ka0sAddonsCommonTasks
`docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`, LibKa0s v1.83.0) passed: SKIN-21 to SKIN-27, and
SKIN-2, SKIN-3, SKIN-6, SKIN-7 and SKIN-8, which v1.83.0's new faces and "Skin's default" had
re-opened. Each is recorded on its `Result:` line as `Owner reported pass, 2026-10-31`.

Pending: SKIN-28, SKIN-29, SKIN-30 and SKIN-31, added by the findings remediation
(Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/`), each with an empty `Result:` line.
That run's one media picker (M3-MEDIA) also rewrote LOOK-7, LOOK-9, SKIN-3 and SKIN-27 and retired
LOOK-10, so the first four are pending with their `Result:` lines emptied.

Owed by the full skinning run (FS-PM-RV and FS-PM-FIX, Ka0sAddonsCommonTasks
`docs/2026-11-01-FULL_SKINNING/`, LibKa0s v1.85.0): SKIN-32, SKIN-33, SKIN-34 and SKIN-35, new, and
SKIN-20, whose expected result changed and which lost its 2026-10-30 pass mark. The re-cut tag's
per-skin bar, icon, glow and cover values (FS-PM-GATE) changed no expected result here: the panels
stay the player's and no check names one of those values, so every other mark stands.

Pending from the owner's third smoke round (Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`, R3-FRIZ):
SKIN-36, new, and SKIN-24 and INSTALL-8, whose WoW Default face (Ka0s Ubuntu) and schema line (v3) changed
and which lost their pass marks.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: SKIN-20, SKIN-32, SKIN-33, SKIN-34 and SKIN-35.

Pending from the owner's fourth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`,
R4-RV2, R4-SEP and R4-RV3): SKIN-37, SKIN-38 and SKIN-39, new, and DIAG-1, whose console no longer has a line under
its title and which lost its pass mark.

Pending from the owner's fifth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`,
R5-RV): SKIN-40 and SKIN-41, new. SKIN-37 no longer quotes the round 4 hexes; its expected result is
unchanged apart from the darker shade SKIN-40 checks.

Pending from the owner's sixth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`,
R6-RV, R6-PV and R6-RV2): SKIN-42, SKIN-43 and SKIN-44, new, and SKIN-15 and SKIN-23, which described the picker
with no eye and lost their pass marks.

Owed by the WoW Forever port (W2-PM-01, Ka0sAddonsCommonTasks
`docs/2026-11-07-WOW_FOREVER_PORT_STEP5/03_WAVE2_PLAN.md`): FOREVER-1 to FOREVER-12, new, each with
its `Result:` line reading `owed`.

On 2026-11-08 the owner reported that every check of the WoW Forever port (W2-PM-01, Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT_STEP5/04_WAVE2_SMOKE.md`) passed, with a Retail sanity pass: FOREVER-1 to FOREVER-12, each recorded on its `Result:` line as `passed (owner, 2026-11-08)`.

Owed by the LibKa0s v1.105.0 adoption, wave D (AD-79-PM, Ka0sAddonsCommonTasks
`docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`): SLASH-8, SLASH-9 and SLASH-10, new, each with an empty
`Result:` line, and DEGRADED-2, whose expected result now says the listing stays in chat with no
pointer; its 2026-10-10 pass mark stands for the listing itself.

Owed by the run for LibKa0s#94, #97, #99 and #100 (SD-RV-PM and SD-SK-PM, Ka0sAddonsCommonTasks
`docs/2026-11-20-LIBKA0S_94_97_99_100/`, LibKa0s v1.108.0): SKIN-45 and SKIN-46, new, each with an
empty `Result:` line.

On 2026-11-24 the owner reported that both passed (run SKIN 11-20 of the owner's smoke sheet, a copy
of `Ka0sPendingSmoke-2026-11-23.csv`), recorded on the owner's word on each `Result:` line as
`passed (owner, 2026-11-24)`: SKIN-45 and SKIN-46.

Owed by the feedback batch (FB-PM-01, Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`,
LibKa0s v1.112.0): DIAG-31, new, with an empty `Result:` line.

Owed by the collection sweep (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, PM-063 and
PM-057): COMBAT-8 and SKIN-47, new, each with an empty `Result:` line. Owed by its re-vendor of
LibKa0s v1.129.0 (RV-PanelMaster, `O.SkinNoticeArm`): SKIN-48, new, with an empty `Result:` line.

Owed by the test and sim mode re-look (`docs/test-sim/2026-12-09/`, TS-1 to TS-4): FRAME-34 to
FRAME-37, new, each with an empty `Result:` line.

Owed by the re-vendor of LibKa0s v1.130.0 (`docs/revendor/2026-12-09-v1.130.0/`): COMBAT-9
(`O.RefuseInCombat`), PANEL-39 (`O.Section`) and PANEL-40 (`O.PageHeader{ layout }`), new, each with
an empty `Result:` line.

Owed by the re-vendor of LibKa0s v1.132.0 (RV-PM, Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`, `docs/revendor/2026-12-13-v1.132.0/`): PANEL-38, reopened with an empty
`Result:` line, because the Lock frame tooltip it quotes now says "placeholder content, or your own
content" (LibKa0s#135, PanelMaster S-2). Its 2026-12-10 pass covered the old sentence.

Owed by the live geometry preview (PM-5, PanelMaster#5, Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`): PANEL-41, PANEL-42, PANEL-43 and FOREVER-13, new, each with an empty
`Result:` line, and PANEL-22, reopened with an empty `Result:` line, because the width slider it named
now follows the drag; it now names the sliders that still apply on release.

Owed by the panel text label (PM-2, PanelMaster#2, Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`): LABEL-1 to LABEL-11 and FOREVER-14, new, each with an empty `Result:`
line, and PANEL-10 and PANEL-39, reopened with empty `Result:` lines, because the Panels strip they
describe is six tabs now, **Label** last (PANEL-37, which also names the count, was already owed).

Owed by attaching a panel to a frame (PM-13, PanelMaster#13, Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`): ATTACH-1 to ATTACH-13 and FOREVER-15, new, each with an empty
`Result:` line, and PANEL-37, reopened with an empty `Result:` line, because the **Size and
position** tab it walks line by line now opens with the **Attach to a frame** block.

Owed by the re-vendor of LibKa0s v1.133.0 (RV133-PM, Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`, `docs/revendor/2026-12-14-v1.133.0/`): DIAG-32,
new, with an empty `Result:` line. The console's title bar now carries the minimize mark between Clear
and settings, so DIAG-2's list of marks (written before the settings mark arrived) is short by two;
DIAG-32 checks the whole row.

Owed by the test and sim mode re-look of the 2026-12-13 batch features (`docs/test-sim/2026-12-14/`,
TS-1 to TS-10): LOOK-33, LABEL-12, ATTACH-14, ATTACH-15, ATTACH-16 and FOREVER-16, new, each with an
empty `Result:` line. ATTACH-10's expectation now names the overlay's attach words; its `Result:` was
already empty, so no sign-off is cleared.

Owed by the fade (FF-2, LibKa0s#98, Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`,
`docs/revendor/2026-12-15-v1.134.0/`): FADE-1 to FADE-9 and FOREVER-17, new, each with an empty
`Result:` line. No existing check's expected result moved: a panel's end states are unchanged, and
only how it gets there now fades.

Owed by the test and sim mode re-look before the release (`docs/test-sim/2026-12-16/`, TS-1 to
TS-4): FADE-10, FADE-11, ATTACH-17 and FOREVER-18, new, each with an empty `Result:` line. No signed
check changed its steps or its expected result: ATTACH-5 and FADE-7 keep their sign-offs.

Owed by the perf, loads and windows run (PL-R-PanelMaster, Ka0sAddonsCommonTasks
`docs/2026-12-19-PERF_LOADS_WINDOWS/`): FRAME-38, FRAME-39, PANEL-44 to PANEL-47, STATE-8, DIAG-33,
DIAG-34 and SKIN-49, new, each with an empty `Result:` line. No signed check changed its steps or its
expected result: a tab click, the first open and a repaint end where they did, and only how many
frames they take, and what the console says about it, moved.

Owed by the Item Search redesign and LibKa0s #140+ run's re-vendor of LibKa0s v1.138.0
(IR-R-PanelMaster, Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`,
`docs/revendor/2026-12-22-v1.138.0/`): DIAG-35, DIAG-36, PANEL-48 and FOREVER-19, new, each with an
empty `Result:` line. No signed check changed its steps or its expected result: DIAG-21's minimum
still fits the title, and DIAG-34's `/pm panels` fill is as it was. The 0.08 icon crop
(`skinning-§11`) owes no check here: the addon draws no game icon art (`docs/rendering.md`, *Icon
art*).

Owed by the IR follow-ups run's re-vendor of LibKa0s v1.139.0 (FU-RV-PanelMaster, Ka0sAddonsCommonTasks
`docs/2026-12-22-IR_FOLLOWUPS/`, `docs/revendor/2026-12-22-v1.139.0/`): no new check. Nothing this addon
draws moved: the release changed TooltipBlock, Export, the pooled reorder list and the virtual band,
none of which this addon consumes, and OptionsTabbed 6's `KeepOwn` and `KeepDefer` are opt-in calls
it does not make. No signed check changed its steps or its expected result.

Owed by the pre-release remediation's re-vendor of LibKa0s v1.141.0 and standard reference v2.138.0
(PRR-PanelMaster, Ka0sAddonsCommonTasks `docs/2026-12-24-SETTINGS_RELEASE/`, `docs/revendor/2026-12-24-v1.141.0/`):
INSTALL-10, new, with an empty `Result:` line for each client. No signed check changed its steps or its
expected result: the release touched only Forever-only files this addon prunes.

Owed by the second pre-release remediation's re-vendor of LibKa0s v1.142.0 (PRR2-LK, `docs/revendor/2026-12-25-v1.142.0/`):
no new check; INSTALL-10, still blank, now names v1.142.0. The release moved the call-out, waypoint arrow,
toast and feed, none of which this addon consumes, so no signed check changed its steps or its expected result.

Owed by the LibKa0s v1.148.0 re-vendor (RV-PM, Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`,
`docs/revendor/2026-12-28-v1.148.0/`): FADE-12 (Tool window scale) and FADE-13 (a composed row's default
sentence), new, each with an empty `Result:` line. No signed check changed its steps: FADE-1's three rows
are as they were, with a fourth below them.

Owed by the LibKa0s v1.149.0 re-vendor (R2-PM, Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`,
`docs/revendor/2026-12-29-v1.149.0/`): FADE-14 (the windows Tool window scale's tooltip names), new, with an
empty `Result:` line. No signed check changed its steps or its expected result.

Owed by the save box run (SB-PM-01 and SB-PM-02, Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`,
`docs/revendor/2026-12-31-v1.151.0/`): PANEL-49, PANEL-50, PANEL-51, ATTACH-18, ART-31 and LABEL-13, new, each with
an empty `Result:` line. PANEL-18's **Okay** button is now the **Save** button inside the box, which PANEL-49
checks; its other steps and its recorded result stand.

Owed by the settings review (`docs/settings/2026-12-30/`): PANEL-52 to PANEL-56, new, each with an empty
`Result:` line. Labels moved on the General and Panels pages (*Labels renamed on 2026-12-31*, above), and a row
that does nothing right now is gray. No signed check changed what it expects to happen on screen, so they keep
their recorded results.

Owed by PM-069 (`docs/audits/2026-12-31/`): FRAME-40, COMBAT-10 and SKIN-50, new, each with an empty
`Result:` line. The checks they sit beside (FRAME-39, COMBAT-2, COMBAT-8, SKIN-48) keep their steps and
their recorded results.

Owed by the debug coverage fixes (`docs/debug-coverage/2026-12-30/`): DIAG-37 and DIAG-38, new, each with an
empty `Result:` line. The `attach:` line ATTACH-11 and ATTACH-13 read has one more word, `target shown=yes`; their steps and
recorded results stand.

Owed by the test and sim mode re-look (`docs/test-sim/2026-12-31/`, TS-1 and TS-2): COMBAT-11 and LOOK-34, new,
each with an empty `Result:` line. No signed check changed its steps or its expected result.
