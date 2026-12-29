local _, NS = ...

-- Profile defaults; every character starts on the shared "Default" profile (core/Database.lua).
-- Everything the user configures lives here; `global` (defaults/Global.lua) declares the
-- schemaVersion floor and LibDBIcon's minimap table, neither of which the user configures here.
NS.defaults = NS.defaults or {}
NS.defaults.profile = {
  -- The panel registry: an array of panel records, in creation order. Ships EMPTY on purpose — a
  -- fresh install draws nothing until the user makes a panel, because an addon whose whole job is
  -- putting opaque blocks on the screen must never put one there uninvited. `/pm new` and
  -- then `/pm unlock` are how a new user sees what a panel looks like.
  --
  -- A structural registry (architecture-§5): its one writer is NS.Registry and its load pass is
  -- NS:RunMigrations plus NS:SweepPreviewPanels (core/Database.lua). Panels are not Schema rows
  -- and are never written through Schema:Set.
  panels = {},

  -- Monotonic id source for panel records. Kept rather than derived from #panels so an id is never
  -- reused after a delete — a stale reference then resolves to nothing instead of silently
  -- resolving to whatever panel happens to occupy that slot now.
  nextID = 1,

  settings = {
    -- ── The Master controls tab's stored half (options-ui-§15) ──
    -- Declared by LibKa0s-Options-1.0's `MasterControls` composer rather than by a literal row in
    -- settings/Schema.lua; the values live here, which is where savedvariables-§2 says a default
    -- is declared. `locked` is NOT here: it is the session-only unlock state (NS.State.unlocked),
    -- inverted, and is never persisted.

    -- Master switch. Off hides every panel without deleting anything, which is the fast way to see
    -- the UI underneath.
    enabled     = true,

    -- When the panels are drawn at all: "always" / "inCombat" / "outOfCombat" / "never".
    -- "always" is what this addon has always done, so no existing install changes behavior — and
    -- there is no boolean to migrate, because this addon never shipped a "show only in combat"
    -- checkbox for one to be written into.
    visibility  = "always",

    -- Addon-wide multipliers over every panel's OWN scale and opacity. 1 is the identity in both
    -- cases, so an upgrade moves nothing on screen. They are deliberately not folded into the
    -- per-panel fields: the editor's sliders keep showing what the player typed for that panel,
    -- and these two move all of them together.
    scale       = 1.0,
    alpha       = 1.0,

    -- Snap-to-grid for the unlock-mode drag. gridSize is in UI units; 1 means no snapping.
    snapToGrid  = true,
    gridSize    = 4,

    -- How thick the gold outline around an unlocked panel is. Ships at C.UNLOCK_OUTLINE_PX, the
    -- number that used to be the only answer, so nothing an existing install draws moves.
    unlockOutlineSize = 2,

    -- Show each panel's name in the middle of it while unlocked. On by default: with several
    -- similar dark rectangles on screen, the label is what tells you which one you have hold of.
    showLabels  = true,

    -- Applied to newly created panels, so a user who has settled on a house style does not re-set
    -- the same four fields on every panel. Existing panels are never touched by a change here.
    -- Width and height ship at C.PANEL_TEMPLATE's own 240x120, so a panel made by someone who
    -- never opens this tab is exactly the panel this addon always made.
    defaultWidth  = 240,
    defaultHeight = 120,
    defaultStrata = "LOW",
    defaultAlpha  = 1.0,

    -- ── The Window tab (LibKa0s#98, options-ui) ──
    -- Every panel fades in when it shows and out when it hides, the library's defaults (on, 0.2 s
    -- in, 0.2 s out; LibKa0s-Widgets-1.0's FADE_DEFAULTS). Read live at every show and hide through
    -- NS.Compat.RegisterFade (core/PanelMaster.lua), so a write needs no repaint. New keys with
    -- defaults: AceDB merges them into every existing profile and no migration is owed.
    fade        = true,
    fadeIn      = 0.2,
    fadeOut     = 0.2,
    toolScale   = 1,       -- the scale of the library's own windows (Tool window scale, LibKa0s#167)
  },

  -- The skin this addon wears (skinning-§2, per addon and per profile): where its look comes from
  -- ("ka0s", the Ka0s skins, or "eui", EllesmereUI's) and which Ka0s skin: NS.DEFAULT_SKIN, the
  -- client's default skin, WoW Forever on the Forever client and Ka0s Default on Retail (skinning-§2).
  -- The Scope's two exceptions: leave the settings panel the client's (on, the collection's
  -- default for a new profile since LootHistory's owner call of 2026-10-27), leave every font the
  -- client's (off). The font and texture overrides: an LSM key each, "" for the skin's own. The
  -- font outline (LibKa0s v1.82.0, ruling D-06): where the skin outlines this addon's text, "all",
  -- "hud" (HUD text only, the default) or "off".
  -- `pickerSeen`: the first-run skin picker was closed on this profile, so every profile, old and
  -- new, shows it once (rollout ruling O3). New keys with defaults, so AceDB merges them into every
  -- existing profile and no migration is owed. A sibling of `settings` rather than inside it: the
  -- skin is not one of the General page's settings rows, and the keys read as `/pm set skin.skin`.
  -- Applied through core/SkinSetup.lua.
  skin = {
    source      = "ka0s",
    skin        = NS.DEFAULT_SKIN or "ka0s",
    ignorePanel = true,
    ignoreFonts = false,
    font        = "",
    texture     = "",
    outline     = "hud",
    pickerSeen  = false,
  },
  -- debug is session-only (NS.State.debug), never persisted here (debug-logging-§5). So is unlock
  -- state (NS.State.unlocked) — see core/State.lua for why.
}
