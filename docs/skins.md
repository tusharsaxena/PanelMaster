# Skins

How PanelMaster wears the collection's skins (`skinning`), split out of
[ARCHITECTURE.md](ARCHITECTURE.md) ▸ *Skins*, which keeps the summary. The seam itself is
`core/SkinSetup.lua` ([module-map.md](module-map.md)); the `skin.*` keys are in [schema.md](schema.md).

PanelMaster wears the collection's skins (skinning-§3) since the skinning rollout (Ka0sAddonsCommonTasks
`docs/2026-10-29-SKINNING_ROLLOUT/`, items PM-RV to PM-05; Loot History's pattern, cut to what this
addon draws).

- **The seam.** `core/SkinSetup.lua` registers the owner `"PanelMaster"` at file load and publishes
  `NS.Skin`, the read and write seams `NS.SkinChoice` / `NS.WriteSkinChoice` (both through
  `NS.Schema`) and the apply helpers ([module-map.md](module-map.md)). The choice is eight
  per-profile keys under `profile.skin` ([schema.md](schema.md)): `source`, `skin`, the Scope's
  `ignorePanel` (**on** for a new profile, the collection's default) and `ignoreFonts`, the
  overrides `font` and `texture`, the font `outline` (below), and `pickerSeen`. `NS.ApplySkinChoice` runs right after
  `NS:InitDB` and first on every profile event, so a switch, copy or reset re-applies the choice.
- **The Skin tab.** The library's `O.AppearanceTab`, the General page's **last** tab (there is no
  Keybindings tab here), keyed `Appearance` so it takes the `skin.*` rows' group
  ([settings-panel.md](settings-panel.md)).
- **What follows the skin.** The library's own surfaces for this owner: the landing, General and
  Profiles chrome, the AceGUI widgets acquired through the Options proxy, the debug console and its
  copy window. This addon's own: the unlock overlay (outline `list.dropLine`, label `S.Text`
  `accent`, repainted on `OnLooksChanged`), the Panels picker's *(disabled)* marker
  (`text.disabled`), and the AceGUI widgets the Panels editor and AceConfigDialog acquire past the
  proxy (`NS.SkinPaintAce` / `NS.SkinPaintAceTree`; the kept band repainted in place). The settings
  pages are painted only while **Ignore settings panel** is off. Ka0s Default is a skin like any
  other: the unignored tab strip and its content box wear the Ka0s look under it, and the game's look
  is the WoW Default skin. The debug console and its copy window are windows, not the settings panel: they wear
  the skin whatever **Ignore settings panel** says, and **Ignore fonts** reaches their title-bar
  words. This addon has no settings-page `S.Text` string and no owned Widgets control, so it passes
  no `panel` flag; the *(disabled)* marker is its one token read on a settings page, and
  `NS.SkinPanelEscape` gates it on `Skin:GetIgnore(owner)`.
- **What does not.** The panels themselves — fill, border, accent bars, accent border, artwork and
  class colors — are the player's content (decision D1): no `fromSkin` companions and **no one-time
  HUD style reset**, so no skin and no upgrade restyles a saved layout. New panels start from the
  template, not the skin (D2), and the template's look is the player's content too (the owner's
  U-23, 2026-11-20). From LibKa0s v1.108.0 the composers add a *Use the skin's ...* companion to
  every block unless the host opts out (ruling R-2), so the Panels editor's four composed blocks
  (the panel's border, the accent bar's fill and its border, and the label's font) pass `fromSkin = false` and draw the
  rows they drew before (`tests/test_options_groups.lua` holds it). StaticPopups, GameTooltip's frame, `ColorPickerFrame` and the
  minimap button stay stock (skinning-§7), though the lines the library writes on the button's
  tooltip follow the skin (LibKa0s v1.85.0); chat lines keep their colors (X7); the console keeps
  its monospace face. The editor tooltips' inline emphasis reads `gtip.emphasis` through
  `NS.SkinPanelEscape`, so it stays yellow while the settings panel is ignored.
- **The first-run skin picker.** `NS.MaybeShowSkinPicker` shows the library's `O.SkinPicker` while
  the profile's `skin.pickerSeen` is false and the latch is up: once per session two seconds after
  the first `PLAYER_ENTERING_WORLD`, and after every profile event; in combat it waits for
  `PLAYER_REGEN_ENABLED` and shows a frame later. It is titled *Choose a skin*, with this addon's label (`NS.BRAND`, from
  `RegisterOwner`) on its own line above the dropdown (the library's `frame.ownerLabel`). Its eye is the **unlock
  mode** (`spec.preview`, LibKa0s OptionsSkinPicker 11, R6-PV of Ka0sAddonsCommonTasks
  `docs/2026-11-03-SMOKE_ROUND6/`, which overturned the no-eye ruling X6): the addon has no window
  and no test mode, and the unlock overlay is the chrome that wears the skin. A picker shown with the
  panels locked unlocks them; the eye locks and unlocks (lit while unlocked); every close (Apply,
  *Apply to all*, the gear, the close control, Escape, `NS.HideSkinPicker`) puts back the lock it
  opened on, and panels already unlocked are left alone. Every move is
  `NS.Schema:Set("state.locked", v)`, the row `/pm lock`, `/pm unlock` and the launcher write
  through, so the *Lock frame* checkbox, the launcher and the verbs agree. In combat the preview
  refuses the unlock rather than let the unlock gate queue it for the combat exit (which would land
  after the picker closed); a lock is never refused. Panels unlocked on their own are unlocked again
  when the preview locks. Unlock is session state, so a `/reload` with the picker up comes back
  locked. `CLAUDE.md` declares the `settings` and `eye` icons. Only the player's close marks it seen; the stand-down and a
  profile event take it down unseen. `/pm skin` shows the same picker on demand (`NS.RunSkinVerb`,
  `O.SkinVerb`), whatever `skin.pickerSeen` says, and so does the launcher menu's **Open skin selector**.
- **The font outline.** `skin.outline` (LibKa0s v1.82.0, ruling D-06): **All text**,
  **HUD text only** (the default since LibKa0s v1.83.0, D-10; a stored mode stays) or **Off**, the Skin tab's *Font outline*, stored through the same write seam
  as the font and texture overrides (`media.outline`) and applied with `Skin:SetOutline` beside
  them at load and on every profile event. It reaches the skinned text this addon draws (the
  unlock overlay's label, the settings pages while not ignored, the console's chrome), never the
  console's monospace face. This addon has **no font settings of its own** outside the panels. The one text a panel
  draws, its label (#2), stores its own face, size, outline, shadow and color per panel as the
  player's content, and no skin, outline mode or **Ignore fonts** restyles it
  (`modules/PanelLabel.lua`), so the font-setting minimum set (D-07) and the HUD size scale (D-09)
  have nothing of the addon's own to apply to.
- **EllesmereUI.** The library's provider (`skin.source = "eui"`); `EllesmereUI` is in the TOC's
  `OptionalDeps`. PanelMaster has no bridge of its own.
- **The gates.** The kit's `tests/_kit/test_skin_values.lua` (kit revision 50, anti-pattern #107)
  fails on a typed color or texture outside its categories and the rows in `tests/run.lua`, each
  naming a cause; from kit revision 58 it also reads tables of numbers, so the new-panel template's
  colors carry rows of their own (cause A8, the owner's U-23). Its `tests/_kit/test_skin_switch.lua`
  fails a surface `tests/skin_surfaces.lua` declares that does not change under a probe skin, and
  from revision 58 each setter family (texture, color, font, shadow) has to move on its own. No
  declared surface draws a texture or holds a StatusBar, so none takes `expect`, `hold` or `clear`;
  the file installs a LibSharedMedia fake for each surface, so the unlock label's and the create
  box's faces are compared too.

