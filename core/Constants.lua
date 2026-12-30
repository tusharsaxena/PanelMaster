local _, NS = ...
NS.Constants = NS.Constants or {}
local C = NS.Constants

-- ── Frame strata ────────────────────────────────────────────────────────────────
-- The strata a panel may sit in. Values are the literal WoW strata tokens and are STORED, so never
-- rename one; the list is the dropdown's option order, lowest to highest.
--
-- The full set is offered. A backdrop usually wants to be low — LOW is the default, one step above
-- BACKGROUND so a panel sits above the world/parchment art but still under essentially all
-- interface frames — but "which layer" is a judgment about the user's particular UI, not something
-- this addon can make for them. Choosing a high strata is a real choice with a real consequence
-- (the panel covers what is beneath it), and the tooltip says so rather than the list hiding the
-- option.
C.STRATA = {
  "BACKGROUND", "LOW", "MEDIUM", "HIGH",
  "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP",
}

C.STRATA_OPTIONS = {}
for _, s in ipairs(C.STRATA) do
  -- `text` is what LibKa0s reads (both LibKa0s-Slash-1.0's parser and the Options widget makers
  -- read an ordered enum array on { value =, text = }); `label` is what settings/PanelEditorTabs.lua
  -- reads for the dropdowns it draws by hand. Both are written, rather than one being renamed, so
  -- neither reader has to know about the other.
  C.STRATA_OPTIONS[#C.STRATA_OPTIONS + 1] = { value = s, label = s, text = s }
end

-- Membership test, so a stored/CLI-supplied strata can be validated without a linear scan at every
-- call site.
C.STRATA_SET = {}
for _, s in ipairs(C.STRATA) do C.STRATA_SET[s] = true end

-- Each strata's place in the draw order, 1 = BACKGROUND. C.STRATA is the client's order, so this is
-- what "at or above DIALOG" and "never below the panel" compare (modules/Unlock.lua).
C.STRATA_RANK = {}
for i, s in ipairs(C.STRATA) do C.STRATA_RANK[s] = i end

-- ── Anchor points ───────────────────────────────────────────────────────────────
-- The nine anchor points a panel can be pinned by. Stored values; also the dropdown order, read
-- top-left to bottom-right so the list reads like the screen it describes.
C.POINTS = {
  "TOPLEFT", "TOP", "TOPRIGHT",
  "LEFT", "CENTER", "RIGHT",
  "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT",
}

C.POINT_SET = {}
for _, p in ipairs(C.POINTS) do C.POINT_SET[p] = true end

-- ── Panel edges ─────────────────────────────────────────────────────────────────
-- The four edges an accent bar can be drawn on. Stored as the keys of a SET
-- (`accentEdges = { TOP = true }`) rather than a single value, because any combination is legal —
-- a bar on the top and the left at once is a perfectly ordinary look.
--
-- The array is the display/serialization order, so `/pm panel X accentEdges` always prints its
-- edges in the same order regardless of how the set was built.
C.EDGES = { "TOP", "BOTTOM", "LEFT", "RIGHT" }

C.EDGE_SET = {}
for _, e in ipairs(C.EDGES) do C.EDGE_SET[e] = true end

C.EDGE_LABEL = { TOP = "Top", BOTTOM = "Bottom", LEFT = "Left", RIGHT = "Right" }

-- How an accent bar's texture is oriented on each edge.
--
-- A LibSharedMedia STATUSBAR texture is authored as a HORIZONTAL bar: its height carries the bevel
-- (lit along the top, shaded along the bottom) and its width is the fill direction. Stretched into a
-- tall thin LEFT/RIGHT bar with no rotation, that bevel runs along the bar's LENGTH instead of
-- across its thickness — which is why a vertical bar used to read as a vertical smear rather than an
-- edge, while the TOP and BOTTOM bars looked correct.
--
-- These are the EIGHT-argument SetTexCoord form, which maps a texture-space coordinate to each
-- screen corner in the order UL, LL, UR, LR. That form is what makes a true rotation possible at
-- all: the familiar four-argument form can only crop and flip, never transpose the axes.
--
-- LEFT and RIGHT take the SAME rotation rather than mirrored ones, matching TOP and BOTTOM, which
-- are also drawn identically rather than flipped. Mirroring the pair would light the two sides
-- symmetrically, which is a defensible look but a different decision from this one.
C.ACCENT_TEXCOORD_FLAT  = { 0, 0, 0, 1, 1, 0, 1, 1 }   -- as authored
C.ACCENT_TEXCOORD_ROT90 = { 0, 1, 1, 1, 0, 0, 1, 0 }   -- 90 degrees clockwise

-- ── Geometry bounds ─────────────────────────────────────────────────────────────
-- Clamps applied by the registry on every write (Registry.Sanitize), so neither the settings UI, the
-- CLI, nor a hand-edited SavedVariables file can produce a panel that cannot be seen or grabbed.
-- A zero-size panel is invisible AND unclickable, which in unlock mode means unrecoverable without
-- editing the SV file — hence a hard floor rather than a warning.
C.MIN_SIZE = 8
C.MAX_SIZE = 4096
C.MIN_BORDER = 0
C.MAX_BORDER = 32
-- How far the border sits from the panel's edge. Positive pushes it OUTWARD (a halo around the
-- panel), negative pulls it INWARD (an inset frame). Bounded symmetrically and modestly: a border
-- offset large enough to detach the border from its panel entirely is a bug report waiting to
-- happen, not a feature.
C.MIN_BORDER_OFFSET = -32
C.MAX_BORDER_OFFSET = 32
-- Accent-bar bounds. Thickness has a floor of 1 rather than 0 — "no bar" is what the enable switch
-- and the edge set are for, and a 0px bar would be an invisible third way of saying it.
C.MIN_ACCENT_THICKNESS = 1
C.MAX_ACCENT_THICKNESS = 32
C.MIN_ACCENT_OFFSET = -32
C.MAX_ACCENT_OFFSET = 32
-- Panel label bounds (#2). The font size floor is the smallest size the client draws legibly; the
-- ceiling is a heading's size, generous because a label is often a large panel's title. The offsets
-- reach well past any one edge of an ordinary panel without inviting a label parked on the far side
-- of the screen from the panel it names. The text cap keeps a pasted paragraph out of the record:
-- the label is one line and truncates, so anything past this would never be seen.
C.MIN_LABEL_FONT_SIZE = 6
C.MAX_LABEL_FONT_SIZE = 48
C.MIN_LABEL_OFFSET = -512
C.MAX_LABEL_OFFSET = 512
C.MAX_LABEL_TEXT = 128
-- Attach-to-a-frame bounds (#13). The four paddings are how far each side of the panel sits OUTSIDE
-- its target frame's matching side; a negative one pulls that side inside. Wide enough for a
-- backdrop with a generous margin around a large frame, narrow enough that a stray typo cannot send a
-- side of the panel across the screen from the frame it is meant to back. The name cap is far past
-- any real global frame name and keeps a pasted paragraph out of the record.
C.MIN_ATTACH_PAD = -256
C.MAX_ATTACH_PAD = 256
C.MAX_ATTACH_NAME = 128
-- The prefix every panel's own frame name starts with (Registry.FrameName stamps it), so the frame
-- picker can offer another panel as a target while refusing the addon's other named frames.
C.PANEL_FRAME_PREFIX = "PanelMaster_Panel_"
C.MIN_GRID = 1
-- One grid maximum, read by the Grid size slider (settings/Schema.lua), its validate at the write
-- seam, and the drag clamp in modules/Unlock.lua, so the three cannot disagree again. It was 128 while
-- the slider stopped at 64, and no UI or CLI path could ever store more than 64 (the CLI clamps to the
-- row's max). A hand-edited SavedVariables value of 65-128 is the only way to hold one: it snaps on a
-- grid of 64 at the next drag and is otherwise harmless.
C.MAX_GRID = 64
-- Per-panel scale, multiplying the whole frame -- background, border, accent bars and artwork
-- together -- so a panel and everything drawn on it grow and shrink as one piece.
--
-- Bounded more tightly than the artwork's own scale (0.1 to 4.0). That one scales a texture INSIDE
-- a panel whose size and clickable area are unchanged, so an extreme value is only ever ugly; this
-- one scales the frame itself, and 0.1 turns a 240x120 panel into a 24x12 sliver that is hard to
-- find and harder to grab in unlock mode. C.MIN_SIZE exists to prevent exactly that outcome, and a
-- scale floor low enough to reproduce it would walk straight around it.
C.MIN_PANEL_SCALE = 0.25
C.MAX_PANEL_SCALE = 4.0
-- The range the editor's X/Y sliders span. NOT a clamp: Registry.Sanitize deliberately does not
-- bound offsets (a multi-monitor layout legitimately carries large ones), so this is only how far
-- the slider can reach, and it is named here so the panel cannot invent its own number.
C.EDITOR_OFFSET_RANGE = 2000
-- How long after a slider's last change, with no release to commit it, the panel editor stores the
-- value (#5). A drag commits on its release; a mouse-wheel nudge has no release at all, so this is
-- what stores it (before #5 a wheel change moved the slider and never reached the record). Short
-- enough that a wheel nudge lands while the player is still looking, long enough that a run of
-- wheel clicks is one write rather than one per click.
C.EDITOR_COMMIT_DELAY = 0.3
-- The stepped repaint (modules/Canvas.lua, Canvas:RenderAllSoon; performance-§13, PL-R-PanelMaster
-- fix 5). A repaint the player's own act causes is spread over frames once the profile holds MORE
-- than RENDER_STEP_ABOVE panels, at most RENDER_STEP_MAX panels a step and about 5 ms (the Stepper's
-- budget). At or under it the whole set is one frame, which 01_AUDIT estimated under 8 ms in the
-- client for ten panels. The cap keeps a step bounded where the client has no clock to read.
C.RENDER_STEP_ABOVE = 15
C.RENDER_STEP_MAX = 8
-- How long the mouseover fade takes to cross the whole way between a panel's faded and hover
-- opacity, in seconds (#8), for a panel that has not set its own (`mouseoverFadeIn` and
-- `mouseoverFadeOut`, docs/settings/2026-12-30, D-3). A fast reveal and a slower hide: the panel is there the moment you
-- look for it, and leaving it does not make it blink out. A partial crossing (a reversal halfway)
-- takes the matching share of the time, because the fade moves at a fixed rate, not a fixed length.
C.MOUSEOVER_FADE_IN  = 0.15
C.MOUSEOVER_FADE_OUT = 0.3
-- The two rows' bounds and step, the ones the library's own fade durations have (General > Window).
-- 0 is "at once". The ceiling also bounds how long the driver may stay on every frame after the cursor
-- crosses a panel (docs/performance.md).
C.MIN_MOUSEOVER_FADE  = 0
C.MAX_MOUSEOVER_FADE  = 1
C.MOUSEOVER_FADE_STEP = 0.05

-- ── Artwork ─────────────────────────────────────────────────────────────────────
-- There is deliberately no fixed category list here any more.
--
-- Categories are DERIVED from the folder a piece of art sits in under media/artwork/, by
-- tools/artwork/update_catalog.py, and are written into the catalog rows it generates:
-- media/artwork/faction/expansion/12-midnight/harati.tga becomes the category
-- "Faction -> Expansion -> 12 Midnight". A fixed list here could only ever be a second opinion
-- about the same thing, and would have to be edited every time somebody adds a folder — which is
-- exactly the drift the generator exists to remove.
--
-- Artwork.List therefore sorts categories alphabetically rather than by a declared rank. That
-- ordering is stable, needs no maintenance, and keeps a folder's children adjacent to it because
-- a child's category string starts with its parent's.

-- Where bundled artwork lives. A catalog row carries a bare file STEM and the full path is
-- rebuilt here at render time, so moving the art (or renaming the folder) is a one-line change
-- rather than an edit to every row.
C.ARTWORK_PATH_PREFIX = "Interface\\AddOns\\PanelMaster\\media\\artwork\\"

-- The two reserved artTexture values that are not catalog ids. They are stored strings like any
-- other id, so they are named here rather than spelled inline at the half-dozen places that have to
-- ask "is any artwork selected?" and "is this the user's own file?".
C.ARTWORK_NONE   = "None"
C.ARTWORK_CUSTOM = "Custom"

-- How the art is sized inside the panel. STATIC draws it at its authored pixel size, STRETCH
-- distorts it to the panel exactly, FILL covers the panel and crops the overflow, FIT contains the
-- whole image inside the panel, TILE repeats it. Stored tokens — never rename one.
--
-- STRETCH deliberately ignores artScale: stretching IS "match the panel exactly", so a scaled
-- stretch is really FILL or STATIC depending on which the user meant.
C.ART_FILL = { "STATIC", "STRETCH", "FILL", "FIT", "TILE" }

-- Quarter turns only, and NUMBERS rather than strings, because the value is arithmetic (the spec
-- applies the transpose `artRotation / 90` times) and a numeric field also survives a hand-typed
-- `/pm panel set ... artRotation 180` without a string/number mismatch.
--
-- Only quarter turns are offered. An eight-argument SetTexCoord can express an exact axis transpose
-- with no resampling; an arbitrary angle applied to a CROPPED quad samples outside 0..1 and smears
-- the edge pixels across the corners under CLAMP.
C.ART_ROTATION = { 0, 90, 180, 270 }

-- Where the art sits in the panel's frame ladder. Three choices rather than two because artwork is
-- used both as a watermark under everything and as a logo over everything, and which one a given
-- piece wants is not something the addon can guess.
C.ART_LAYER = { "BELOW_BG", "ABOVE_BG", "ABOVE_ALL" }

-- How the artwork's pixels combine with what is behind them. Two of WoW's five modes, and only two.
--
-- The full set is DISABLE, BLEND, ALPHAKEY, ADD and MOD. Three of them cannot be right for art
-- defined by its alpha channel. DISABLE ignores alpha outright and draws the whole square. MOD
-- multiplies, which needs a transparent region to be WHITE to be a no-op. ALPHAKEY thresholds alpha
-- to on/off, which both destroys the antialiased edge and defeats the opacity slider by drawing
-- whatever survives fully opaque.
--
-- This was once a hard-coded constant, on the reasoning that MOD wants transparency white while ADD
-- wants it black and one texture cannot satisfy both. That stalemate is over: every plate
-- tools/artwork/artwork_cleaner.py produces has its transparent pixels normalized to (0,0,0,0), so
-- black is the answer, ADD is correct BY CONSTRUCTION, and MOD is permanently wrong. Blizzard's own
-- UI has used only BLEND and ADD since 2.2.0, and WeakAuras ships exactly these two.
C.ART_BLEND = { "BLEND", "ADD" }

-- All four artwork enums need the same three shapes: the ordered array (dropdown order and the
-- "expected one of: ..." error text), a membership set for validation, and a {value=, label=}
-- option list for the settings widgets. Building them by hand four times over would be four chances
-- to let the three drift apart, so they are derived from one array plus one parallel label list.
local function enumTables(values, labels)
  local set, options = {}, {}
  for i = 1, #values do
    set[values[i]] = true
    options[i] = { value = values[i], label = labels[i] }
  end
  return set, options
end

C.ART_FILL_SET, C.ART_FILL_OPTIONS = enumTables(C.ART_FILL, {
  "Native size", "Stretch", "Fill (crop)", "Fit (contain)", "Tile",
})

-- The degree sign is written as its decimal escape: this file is read by tooling that does not
-- promise a UTF-8 locale, and a mangled label would ship silently.
C.ART_ROTATION_SET, C.ART_ROTATION_OPTIONS = enumTables(C.ART_ROTATION, {
  "0\194\176", "90\194\176", "180\194\176", "270\194\176",
})

C.ART_LAYER_SET, C.ART_LAYER_OPTIONS = enumTables(C.ART_LAYER, {
  "Behind background", "Above background", "Above border and accent",
})

-- Labeled for what they LOOK like rather than what the API calls them. "Glow" is the name
-- WeakAuras uses for ADD, so anyone arriving from there recognizes it immediately; "Opaque" is its
-- name for BLEND and is avoided here because standard alpha blending is not opaque at all.
C.ART_BLEND_SET, C.ART_BLEND_OPTIONS = enumTables(C.ART_BLEND, {
  "Normal", "Glow",
})

-- When ONE panel is shown (docs/settings/2026-12-30, D-2), in General visibility's own stored words and
-- its order, so `/pm` reads the same in both places. No `never`: *Enable this panel* answers that
-- (options-ui-§21). Canvas.VisibilityShows reads both.
C.PANEL_VISIBILITY = { "always", "inCombat", "outOfCombat" }
C.PANEL_VISIBILITY_SET, C.PANEL_VISIBILITY_OPTIONS = enumTables(C.PANEL_VISIBILITY, {
  "Always", "Only in combat", "Only out of combat",
})

-- Artwork scale bounds. The floor is not 0: a zero-scale image is invisible, which is what
-- artTexture = "None" already says, and an invisible-but-selected artwork reads as a bug. The
-- ceiling is generous because FILL and STATIC legitimately zoom well past the panel.
C.MIN_ART_SCALE = 0.1
C.MAX_ART_SCALE = 4.0

-- ── Panel label (#2) ────────────────────────────────────────────────────────────
-- The label's outline, as stored tokens. Tokens rather than the client's flag strings because the
-- client's "no outline" is the empty string, which nobody can type at the CLI; NONE maps onto it in
-- C.LABEL_OUTLINE_FLAGS. MONOCHROME is deliberately not offered (the owner's batch ruling of
-- 2026-12-13: the extra fields the issue listed are skipped).
C.LABEL_OUTLINES = { "NONE", "OUTLINE", "THICKOUTLINE" }
C.LABEL_OUTLINE_FLAGS = { NONE = "", OUTLINE = "OUTLINE", THICKOUTLINE = "THICKOUTLINE" }
-- The editor's words for each token, in the options-ui-§16 font block's own wording.
C.LABEL_OUTLINE_LABELS = { NONE = "None", OUTLINE = "Outline", THICKOUTLINE = "Thick outline" }

-- The Font shadow toggle's shadow: one pixel down and right, in black. Named here rather than at the
-- paint so the renderer holds no literal; a panel is the player's content, so no skin restyles it.
C.LABEL_SHADOW_OFFSET = 1
C.LABEL_SHADOW_COLOR = { 0, 0, 0, 1 }

-- ── Frame layering (frame-layering-§5) ─────────────────────────────────────────
-- THE ONE LAYERS TABLE. Every SetFrameStrata and SetFrameLevel in the addon reads it; nothing else
-- names a strata or a level. The addon's whole stack, bottom to top:
--
--   T1b  panels (player-layered backdrops)   the record's `strata` (any of C.STRATA, a documented
--        deviation) and level `level x PANEL_STRIDE`. A new frame states STRATA.BACKDROP at
--        creation, before its first paint, so it never exists at UIParent's inherited strata.
--        Inside one panel, offsets from the panel's OWN GetFrameLevel() (LEVEL below):
--          +1 artwork BELOW_BG   +4 border            +7 accent bar border   (lazy, built at size>0)
--          +2 background fill    +5 accent container  +8 artwork ABOVE_ALL
--          +3 artwork ABOVE_BG   +6 accent bars       +9 text label (modules/PanelLabel.lua)
--                                                     +10 unlock overlay (modules/Unlock.lua)
--   T2   unlock overlay (edit chrome)        its own strata while unlocked: max(panel, CHROME).
--        The floor is HIGH ONLY BECAUSE the overlay takes no mouse (the panel takes the drag);
--        frame-layering-§2 floors mouse-enabled chrome at MEDIUM, so an overlay that is ever made
--        mouse-enabled drops its floor to max(panel, MEDIUM). Never below its panel.
--   T6   Blizzard StaticPopups (the four confirmations, settings/Slash.lua) and the LibKa0s debug
--        console: DIALOG (library- and Blizzard-owned). MODAL is the threshold an unlocked panel
--        at or above which yields the mouse while one of this addon's popups is shown (PAN-Z05).
--   T7   LibKa0s CopyWindow (the console's Copy): FULLSCREEN, library-owned.
--   T8   AceGUI pullouts, the color picker: FULLSCREEN_DIALOG; a pullout while open: TOOLTIP.
--   T9   GameTooltip: TOOLTIP.
--   outside: the Blizzard Settings panel (HIGH, toplevel) hosts the settings canvases; the library
--        chrome inside it (tab strip, combat cover) sets relative levels of its own; the LibDBIcon
--        minimap button is MEDIUM, fixed. The library's resize grip (+10) is on the console only.
--
-- A panel may be raised by the player into T6..T9: a high-strata backdrop is a legitimate choice,
-- and the strata tooltip (O.StrataTooltip) says what such a panel covers. Panels on the same strata
-- and level can interleave rung by rung; the Frame level tooltip says so (frame-layering-§3).
--
-- The three artwork rungs are spread apart rather than consecutive because artwork has to
-- INTERLEAVE with the background, the border and the accent: "behind the background" and "above the
-- accent" must both be expressible. There is still only one art frame; its level is reassigned per
-- render. BELOW_BG is why the fill lives on its own child frame rather than on the panel: a child
-- frame always draws above its parent's own textures whatever draw layer they use.
--
-- The accent bars and the bar's own border are NESTED one level deeper than the other children
-- (bar under the container, border under the bar). They carry explicit rungs of their own, because a
-- container at +5 does not reserve +6 for its children: left implicit, the bars tied with ABOVE_ALL
-- artwork and the bar border tied with the unlock overlay (PAN-Z01).
C.LAYERS = {
  STRATA = {
    BACKDROP = "LOW",      -- T1b: a panel's strata at creation, and the template's default
    CHROME   = "HIGH",     -- T2: the unlock overlay's floor (mouse-off chrome, see above)
    MODAL    = "DIALOG",   -- T6: Blizzard's StaticPopups and the library console live here
  },
  LEVEL = {
    ART_BELOW_BG      = 1,
    BG                = 2,
    ART_ABOVE_BG      = 3,
    BORDER            = 4,
    ACCENT            = 5,
    ACCENT_BAR        = 6,
    ACCENT_BAR_BORDER = 7,
    ART_ABOVE_ALL     = 8,
    -- The panel's text label (#2): above everything the panel draws, artwork over everything
    -- included, because a label hidden under its own panel's art names nothing.
    LABEL             = 9,
    -- The top of the stack by definition: its whole job is to be findable on a panel you would
    -- otherwise not be able to see, so anything that could cover it defeats it. It draws over the
    -- label too, on purpose: the gold name is temporary edit chrome and the label is the panel's.
    UNLOCK            = 10,
  },
}

-- How far apart two panels' frame levels are placed, so one panel's whole stack clears the next
-- one's. A panel occupies base .. base + LEVEL.UNLOCK, so the stride is that plus one, and it is
-- DERIVED, so a rung added to the ladder grows it.
--
-- Without it the user's `level` is used as a raw frame level and the stacks INTERLEAVE: a panel at
-- level 0 puts its accent container at base+5 while a panel at level 3 puts its background fill on
-- a nearby number, and which one wins falls back to frame creation order — which, because Canvas
-- pools frames by name, is not even panel order. Multiplying makes every DISTINCT level separate
-- cleanly, which is what the setting has always claimed. EQUAL levels still interleave, and the
-- Frame level tooltip says so (PAN-Z03b).
--
-- The player's level is a BASE (frame-layering-§3), not an absolute level the addon picks. Bounded
-- safely: a panel's level is clamped to C.MIN_PANEL_LEVEL .. C.MAX_PANEL_LEVEL (Registry.Sanitize,
-- Canvas.BuildSpec, the editor's Frame level slider), so the highest frame level this can produce is
-- 1 000 + 10 — far under the client's per-strata ceiling of 10 000.
C.LAYERS.PANEL_STRIDE = C.LAYERS.LEVEL.UNLOCK + 1

-- The stored `artLayer` token → its rung. A token, not a number, is what a record stores, so the
-- ladder can be renumbered without moving a saved value. A view of LAYERS, not a second ladder.
C.ART_FRAME_LEVEL = {
  BELOW_BG  = C.LAYERS.LEVEL.ART_BELOW_BG,
  ABOVE_BG  = C.LAYERS.LEVEL.ART_ABOVE_BG,
  ABOVE_ALL = C.LAYERS.LEVEL.ART_ABOVE_ALL,
}

-- The per-panel `level` setting's range. Named once, because three places read it: the Registry's
-- clamp, Canvas's BuildSpec and the Frame level slider on the Size and position tab (options-ui-§8).
C.MIN_PANEL_LEVEL = 0
C.MAX_PANEL_LEVEL = 100

-- ── Panel record template ───────────────────────────────────────────────────────
-- The shipped shape of a new panel, and the source every field default is read from when an older
-- (or hand-edited) record is missing one. Registry.New copies this; Registry.Sanitize fills gaps
-- from it. There is no second list of "what a panel has" anywhere in the addon.
--
-- Colors are {r, g, b, a} arrays rather than {r=,g=,b=,a=} maps because that is the order every
-- WoW color setter takes them in, so the record unpacks straight into SetColorTexture.
C.PANEL_TEMPLATE = {
  name        = "Panel",
  enabled     = true,
  -- "always", so a panel that predates the field is shown exactly when it was.
  visibility  = "always",
  width       = 240,
  height      = 120,
  -- CENTER at 0,0 — a new panel appears in the middle of the screen, where it is impossible to miss.
  -- That matters more than the anchor being convenient later: the very next thing a user does is
  -- unlock and drag it somewhere, and a panel that starts pinned to a screen corner can land
  -- underneath other UI and read as "nothing happened".
  point       = "CENTER",
  relPoint    = "CENTER",
  x           = 0,
  y           = 0,
  -- LOW, not BACKGROUND: one step up puts a panel above the world and Blizzard's parchment/backdrop
  -- art while staying under essentially every interface frame — which is what a backdrop wants in
  -- practice. BACKGROUND is still offered for a panel that must sit under absolutely everything.
  strata      = C.LAYERS.STRATA.BACKDROP,
  level       = 0,
  -- 1.0 is the identity, so every panel that already exists is unaffected and SetScale is a no-op
  -- until someone asks for one.
  scale       = 1.0,
  bgColor      = { 0.05, 0.05, 0.07, 0.85 },
  borderColor  = { 0.35, 0.35, 0.40, 1.00 },
  -- No panel border out of the box. The shipped look leans on the accent bar for definition
  -- instead, and a panel wearing both an outline and a bar reads as busy rather than framed. The
  -- color above is kept so raising the size gives something sensible immediately.
  borderSize   = 0,
  borderOffset = 0,
  alpha        = 1.0,

  -- LibSharedMedia names, resolved at render time (Compat.FetchMedia). Stored as NAMES, not paths:
  -- a path would break the moment the user uninstalled the addon that supplied the texture, whereas
  -- an unresolvable name degrades to the flat default and can be re-selected.
  bgTexture     = "Solid",
  borderTexture = "Solid",

  -- Class-color flags. Each one overrides the RGB of its paired color field while leaving that
  -- field's ALPHA in force — see C.COLOR_FIELDS.
  bgClassColor     = false,
  borderClassColor = false,

  -- Mouseover fade. When `mouseover` is on the panel sits at `mouseoverAlpha` until the cursor is
  -- over it, then rises to `alpha`. Off by default: a panel that hides itself is a deliberate
  -- choice, not something to surprise a new user with.
  mouseover      = false,
  mouseoverAlpha = 0.0,
  mouseoverFadeIn  = C.MOUSEOVER_FADE_IN,
  mouseoverFadeOut = C.MOUSEOVER_FADE_OUT,

  -- ── Accent bar ──
  -- A thin detached strip along one or more of the panel's edges, in the style of BenikUI's panels.
  -- Purely decorative: it is drawn as textures on the panel's own frame, so it inherits the panel's
  -- strata, level and alpha, and it is as click-through as everything else here.
  --
  -- ON by default: the accent bar IS the shipped look. A new panel arrives as a dark block with a
  -- class-colored strip along its top rather than a plain rectangle, so the addon shows what it is
  -- for without the user having to go and find the switch. The panel's own border is off to
  -- compensate (see borderSize above) — one piece of definition, not two.
  accentEnabled   = true,
  -- A SET, not a single edge — any combination is legal. Top alone is the BenikUI look and the
  -- default. An empty set is valid and draws nothing, so unticking every edge does not silently
  -- re-tick one.
  accentEdges     = { TOP = true },
  -- Drawn from LibSharedMedia's STATUSBAR pool rather than `background`: statusbar textures are
  -- authored to be read as thin horizontal strips, which is exactly what this is, and it is the pool
  -- a user has already curated for their bars.
  --
  -- "Blizzard" is LibSharedMedia's OWN default statusbar, so it resolves on any install and gives
  -- the bar a slight sheen rather than the flat block "Solid" produces.
  accentTexture   = "Blizzard",
  accentThickness = 5,
  -- Flush against the panel by default. The bar reads as part of the panel's frame rather than as a
  -- separate floating strip; push the offset positive for the detached look instead.
  accentOffset    = 0,
  -- Class color is ON by default, so the bar picks up the wearer's color with no configuration.
  -- The stored color underneath is pure white, which is what shows the moment class color is
  -- switched off: neutral against any panel, and the honest "no color chosen yet" answer. It was
  -- the BenikUI green, which looked deliberate without anyone having chosen it.
  accentColor      = { 1.00, 1.00, 1.00, 1.00 },
  accentClassColor = true,
  -- The bar group's mandated opacity row (options-ui-§16). 1.0 is the identity, so every accent bar
  -- that already exists is unaffected. It multiplies the resolved accent COLOR's alpha rather than
  -- replacing it, which is what keeps it independent of the panel-wide `alpha` below: that one
  -- fades the whole frame -- background, border and bars together -- and cannot fade the bar alone.
  accentAlpha      = 1.00,

  -- The accent bar's OWN border, mirroring the panel's. Shares the panel border's bounds, so the two
  -- sliders read alike. It ships at size 1 (below), so every accent bar builds one and the border
  -- has a rung of its own on the panel ladder (C.LAYERS.LEVEL.ACCENT_BAR_BORDER).
  accentBorderTexture   = "Solid",
  -- A 1px black outline around the bar. Black rather than the panel border's gray because its job is
  -- to SEPARATE the bar from whatever is behind it — against a bright background a bare class color
  -- bleeds into the scenery, and a dark hairline restores the edge whatever the class color is.
  accentBorderSize      = 1,
  accentBorderOffset    = 0,
  accentBorderColor     = { 0.00, 0.00, 0.00, 1.00 },
  accentBorderClassColor = false,

  -- ── Artwork ──
  -- A texture layer drawn within the panel's bounds: a bundled catalog piece, or the user's own
  -- file. Everything about it is per-panel, because artwork is the one part of a panel that is
  -- purely taste — the same layout wants a faction crest on one panel and nothing on the next.
  --
  -- Stored as a catalog ID, never as a path. A stored path is only true until the addon that
  -- supplied the file is uninstalled or its folder is renamed, and then the record points at
  -- nothing with no way back; an ID that no longer resolves degrades to "no artwork" and can be
  -- re-picked from the list. This is the same reasoning that makes bgTexture store a
  -- LibSharedMedia NAME rather than the path that name currently resolves to.
  --
  -- "None" by default, and that default is load-bearing: every panel that predates this feature —
  -- and every profile, and every copied record — gains these fields on the next Sanitize, and must
  -- look exactly as it did before. Any other default would silently restyle the user's whole UI on
  -- upgrade.
  artTexture     = "None",
  -- Only consulted when artTexture == "Custom". Kept as its own field rather than overloading
  -- artTexture so that switching to a catalog piece and back does not lose what the user typed.
  artCustomPath  = "",
  -- White, i.e. "show the art as authored" — multiplying by white is a no-op, so the tint does
  -- nothing until the user picks a color. It applies to EVERY piece now, full-color included;
  -- Desaturate is what makes that produce a clean tint rather than mud.
  artColor       = { 1, 1, 1, 1 },
  artClassColor  = false,
  -- Collapses the art to grayscale before the tint multiplies against it. Off by default: it
  -- changes how existing art looks, and no upgrade should restyle a panel the user already had.
  artDesaturate  = false,
  -- Normal alpha compositing. ADD ("Glow") adds the art's color to whatever is behind, which reads
  -- as a lit emblem over a dark panel and cannot darken anything.
  artBlend       = "BLEND",
  -- Art opacity, multiplied on top of the panel's own alpha rather than replacing it, so fading the
  -- panel fades its artwork with it.
  artAlpha       = 1.0,
  -- FIT, not STRETCH: fitting shows the whole image undistorted at any panel size, which is the
  -- only fill type that cannot make a bundled piece look broken on a panel it was not authored for.
  artFill        = "FIT",
  -- Anchor of the art within the panel. Honored only by the fill types that leave room to move
  -- (STATIC and FIT) — STRETCH, FILL and TILE cover the panel by definition.
  artPoint       = "CENTER",
  artX           = 0,
  artY           = 0,
  artScale       = 1.0,
  artRotation    = 0,
  artFlipH       = false,
  artFlipV       = false,
  -- Above the background but under the border and the accent bar: the panel's own framing stays
  -- legible and the artwork reads as part of the fill rather than as something laid on top of it.
  artLayer       = "ABOVE_BG",

  -- ── Text label (#2) ──
  -- One line of text drawn inside the panel, styled and placed on its own. Shaped like the accent
  -- bar: an enable switch, then the canonical font block (options-ui-§16), then where it sits. It is
  -- a child of the panel, so it inherits the panel's strata, level and alpha (no labelAlpha: the
  -- color's own alpha and the panel's opacity are the two that decide), and it is as click-through
  -- as everything else here.
  --
  -- OFF by default, and that default is load-bearing for the same reason artTexture's "None" is:
  -- every panel that predates the label gains these fields on its next Sanitize and must look exactly
  -- as it did. The text starts EMPTY rather than as the panel's name: the switch is what says "show a
  -- label", and a name copied in at create would go stale on the first rename.
  labelEnabled    = false,
  labelText       = "",
  -- A LibSharedMedia FONT name, stored as a name for the reason bgTexture is. "Friz Quadrata TT" is
  -- LibSharedMedia's own registration of the client's standard face, so it resolves on any install;
  -- C.MEDIA_FALLBACK.font is the same face for a name that no longer resolves.
  labelFont       = "Friz Quadrata TT",
  labelFontSize   = 14,
  -- An outline by default: a label sits over a panel's fill and often over its artwork, and the
  -- outline is what keeps it legible over both. One of C.LABEL_OUTLINES.
  labelOutline    = "OUTLINE",
  labelShadow     = false,
  labelColor      = { 1.00, 1.00, 1.00, 1.00 },
  labelClassColor = false,
  -- One of the nine C.POINTS, read as both the label's own point and the panel's: TOPLEFT pins the
  -- label's top-left corner to the panel's, so the offsets below are an inset.
  labelPoint      = "CENTER",
  labelX          = 0,
  labelY          = 0,

  -- ── Attach to a frame (#13) ──
  -- The global name of a frame this panel backs. While it names a frame that exists, the panel is
  -- sized AND placed by that frame: its top-left corner is pinned to the target's top-left and its
  -- bottom-right to the target's bottom-right, each pushed out by its side's padding, so the panel
  -- follows the target's moves and resizes with no polling and hides while the target is hidden.
  -- width, height, point, relPoint, x and y are kept, untouched, and are what draws the panel
  -- whenever the target does not exist (an addon that has not loaded yet, or a typo), so detaching
  -- puts the panel back exactly where it was.
  --
  -- EMPTY by default, and that is load-bearing for the reason labelEnabled's false is: every panel
  -- that predates the field gains it on its next Sanitize and must draw exactly as it did.
  attachTo  = "",
  -- How far each side of the panel reaches past the target's matching side, in the panel's own
  -- (scaled) units. Positive is outward, a margin around the frame; negative is inward.
  padLeft   = 0,
  padRight  = 0,
  padTop    = 0,
  padBottom = 0,
}

-- Color field → the boolean field that class-colors it.
--
-- This map is the generic seam: anything that reads a color goes through Util.ResolveColor, which
-- consults this table. Adding a color to a panel later means adding the two fields and ONE row
-- here — the renderer, the CLI, the settings page and the field dump all pick it up with no further
-- edit. Without it, "does this color support class color?" would be re-decided at every call site.
C.COLOR_FIELDS = {
  bgColor     = "bgClassColor",
  borderColor = "borderClassColor",
  accentColor = "accentClassColor",
  accentBorderColor = "accentBorderClassColor",
  -- Artwork inherits class color for the price of this one row: the tint already resolves through
  -- the shared resolver, so the renderer, the CLI, the settings page and the field dump all pick it
  -- up without a line of new code anywhere.
  artColor    = "artClassColor",
  -- The text label (#2): the same one row.
  labelColor  = "labelClassColor",
}

-- Color field → WHOSE class the class color means (options-ui-§17).
--
-- DECLARED, never inferred. The rule is that a color resolves to the class of the unit the surface
-- DESCRIBES, and no amount of reading a field name can establish that — a control stored under a
-- unit's own key can still be drawing the player's own spells. So the intent is written down per
-- field, and this table is what an audit reads.
--
-- All five are "player", and the argument is the same for every one of them: a panel is CHROME. It
-- is a backdrop the player put behind their own UI, it tracks no unit, and it has no unit token to
-- ask about — so LibKa0s.ResolveColor is called with a nil unit, which is its "the player" answer.
-- The day a panel gains a tracked unit, the row for that color changes here and nowhere else.
C.COLOR_CLASS_SOURCE = {
  bgColor           = "player",
  borderColor       = "player",
  accentColor       = "player",
  accentBorderColor = "player",
  artColor          = "player",
  labelColor        = "player",
}

-- Field → type, for the CLI's `/pm panel set <name> <field> <value>` coercion and for validation.
-- Derived from the template's own values where the type is unambiguous; colors and media names are
-- called out because a Lua array is a `table` and a media name is a free string with a live list.
C.PANEL_FIELD_TYPE = {
  name = "string", enabled = "boolean", visibility = "enum",
  width = "number", height = "number", x = "number", y = "number",
  point = "point", relPoint = "point",
  strata = "strata", level = "number", scale = "number",
  borderSize = "number", borderOffset = "number", alpha = "number",
  bgColor = "color", borderColor = "color",
  bgTexture = "media", borderTexture = "media",
  bgClassColor = "boolean", borderClassColor = "boolean",
  mouseover = "boolean", mouseoverAlpha = "number",
  mouseoverFadeIn = "number", mouseoverFadeOut = "number",
  accentEnabled = "boolean", accentEdges = "edges", accentTexture = "media",
  accentThickness = "number", accentOffset = "number",
  accentColor = "color", accentClassColor = "boolean", accentAlpha = "number",
  accentBorderTexture = "media", accentBorderSize = "number",
  accentBorderOffset = "number",
  accentBorderColor = "color", accentBorderClassColor = "boolean",
  -- "artwork" is its own kind, validated against the LIVE catalog the same way "media" is
  -- validated against the live LibSharedMedia list — a typo is refused with the real list rather
  -- than stored and silently rendered as nothing. "enum" is the generic closed-list kind; which
  -- list a field belongs to is C.PANEL_FIELD_ENUM below.
  artTexture = "artwork", artCustomPath = "string",
  artColor = "color", artClassColor = "boolean", artAlpha = "number",
  artFill = "enum", artPoint = "point", artX = "number", artY = "number",
  artScale = "number", artRotation = "enum",
  artFlipH = "boolean", artFlipV = "boolean",
  artLayer = "enum", artDesaturate = "boolean", artBlend = "enum",
  -- The text label (#2). labelText is a free string: the CLI takes the rest of the line as its
  -- value (settings/Slash.lua's parseFieldValue), so `/pm panel Chat labelText Damage Meter` stores
  -- "Damage Meter" with no quoting.
  labelEnabled = "boolean", labelText = "string", labelFont = "media",
  labelFontSize = "number", labelOutline = "enum", labelShadow = "boolean",
  labelColor = "color", labelClassColor = "boolean",
  labelPoint = "point", labelX = "number", labelY = "number",
  -- Attach to a frame (#13). attachTo is its own kind, "frame": a typed global name, trimmed, with
  -- `none` clearing it, because the CLI cannot type an empty string (settings/PanelSchema.lua).
  attachTo = "frame",
  padLeft = "number", padRight = "number", padTop = "number", padBottom = "number",
}

-- Fitting a panel to its artwork is an ACTION, not a stored mode, so there is no field for it here
-- and no set of writes that re-derive the height. It was a boolean once: the panel reshaped itself
-- whenever the width or the artwork changed, which meant a control that silently overwrote a height
-- the user had typed, and needed an explicit carve-out so that editing `height` did not immediately
-- undo itself. A button does the same arithmetic once, when asked, and leaves the height an ordinary
-- field afterwards. Registry.FitToArtwork is the seam; the editor and `/pm panel <name> fitart` are
-- its two callers.

-- Enum field → its ordered list of legal values. One generic "enum" kind driven by this table,
-- rather than five near-identical branches in Registry:Set, so the next closed-list field costs a
-- row here and nothing else. The array order is also the order the rejection message lists.
C.PANEL_FIELD_ENUM = {
  visibility  = C.PANEL_VISIBILITY,
  artFill     = C.ART_FILL,
  artRotation = C.ART_ROTATION,
  artLayer    = C.ART_LAYER,
  artBlend    = C.ART_BLEND,
  labelOutline = C.LABEL_OUTLINES,
}

-- Media field → the LibSharedMedia media type it selects from. Drives both the CLI's validation and
-- the settings page's choice of Ka0sMedia_* picker.
C.PANEL_FIELD_MEDIA = {
  bgTexture     = "background",
  borderTexture = "border",
  accentTexture = "statusbar",
  accentBorderTexture = "border",
  labelFont     = "font",
}

-- Ordered field list for `/pm panel <name>`, so the dump reads in a stable, sensible order rather
-- than pairs() order (which is arbitrary and changes between runs).
C.PANEL_FIELD_ORDER = {
  "name", "enabled", "visibility", "width", "height", "point", "relPoint", "x", "y",
  "attachTo", "padLeft", "padRight", "padTop", "padBottom",
  "strata", "level", "scale", "alpha",
  "bgTexture", "bgColor", "bgClassColor",
  "borderTexture", "borderSize", "borderOffset", "borderColor", "borderClassColor",
  "mouseover", "mouseoverAlpha", "mouseoverFadeIn", "mouseoverFadeOut",
  "accentEnabled", "accentEdges", "accentTexture", "accentAlpha",
  "accentThickness", "accentOffset",
  "accentColor", "accentClassColor",
  "accentBorderTexture", "accentBorderSize", "accentBorderOffset",
  "accentBorderColor", "accentBorderClassColor",
  "artTexture", "artCustomPath", "artColor", "artClassColor", "artAlpha",
  "artDesaturate", "artBlend",
  "artFill", "artPoint", "artX", "artY", "artScale",
  "artRotation", "artFlipH", "artFlipV", "artLayer",
  "labelEnabled", "labelText", "labelFont", "labelFontSize",
  "labelColor", "labelClassColor", "labelOutline", "labelShadow",
  "labelPoint", "labelX", "labelY",
}

-- ── Shared media ────────────────────────────────────────────────────────────────
-- The addon registers one entry of its own in each media type: a flat white 8x8, which is what the
-- stock look is drawn with. LSM ships a "Solid" BACKGROUND but no solid BORDER, and a plain 1px
-- outline is both this addon's default appearance and the most useful border it has — so it is
-- registered rather than left to whatever other addons happen to provide.
C.SOLID_TEXTURE = "Interface\\Buttons\\WHITE8X8"
C.SOLID_MEDIA_NAME = "Solid"
-- LibSharedMedia's convention for "draw nothing". Named here rather than spelled inline so the
-- renderer's "is this an explicit no-op?" check and the dropdown's guaranteed entry are the same
-- string.
C.NONE_MEDIA_NAME = "None"

-- What a media field falls back to when its stored name resolves to nothing — because the addon
-- that supplied the texture was uninstalled, or because LibSharedMedia is absent entirely.
C.MEDIA_FALLBACK = {
  background = C.SOLID_MEDIA_NAME,
  border     = C.SOLID_MEDIA_NAME,
  statusbar  = C.SOLID_MEDIA_NAME,
  -- LibSharedMedia's own name for the client's standard face, the panel label's default (#2).
  font       = "Friz Quadrata TT",
}

-- The font a label falls back to when even C.MEDIA_FALLBACK.font does not resolve: LibSharedMedia
-- absent, or a client that registered no fonts. A real client font, for the reason C.FONT_MONO's
-- fallback below is one: SetFont on a path that is not there draws nothing at all.
C.FONT_FALLBACK = _G.STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"

-- ── Preview marker (legacy) ─────────────────────────────────────────────────────
-- The field an older build's sample panels carried in the registry. Test mode and its samples are
-- gone (options-ui-§15 exempts an addon whose unlocked view is its preview), but a profile saved
-- mid-preview by an older build can still hold marked records, so NS:SweepPreviewPanels
-- (core/Database.lua) removes them at load and on every profile reload. This constant is all that
-- sweep needs, and all that is left of the machinery.
--
-- Deliberately absent from PANEL_FIELD_TYPE, PANEL_FIELD_ORDER and PANEL_TEMPLATE, so the CLI cannot
-- set it, `/pm panel <name>` does not print it, and a normally-created panel never carries it.
C.PREVIEW_FIELD = "preview"

-- ── Global frame names ──────────────────────────────────────────────────────────
-- Every panel frame is created with a deterministic global name, `PanelMaster_Panel_<slug>`, so
-- another addon (or a WeakAura, or a macro) can anchor to it by name without this addon exposing an
-- API at all:
--
--     myFrame:SetPoint("TOPLEFT", "PanelMaster_Panel_Chat_BG", "TOPLEFT", 4, -4)
--
-- The name is derived from the panel's name (Util.Slugify) AT CREATE TIME and then stored on the
-- record, which makes it predictable when you make the panel rather than something you have to look
-- up. From that moment it is identity, like the panel's id: a rename relabels the panel and leaves
-- the frame name alone, so anything anchored to it stays anchored.
--
-- The trade that buys: after a rename the frame name no longer matches the panel's name and stops
-- being derivable from it. That is deliberate. The alternative — recomputing it — is what used to
-- orphan every external anchor the moment somebody renamed a panel, silently and with no migration
-- possible, because a frame's name is immutable after CreateFrame. The settings page shows the
-- current frame name on the name box's tooltip, which is where you look it up after a rename.
C.FRAME_NAME_PREFIX = "PanelMaster_Panel_"

-- ── Unlock-mode styling ─────────────────────────────────────────────────────────
-- The overlay a panel wears while unlocked: an outline and a centered name label, so a panel that
-- is otherwise near-invisible (low alpha, dark color) can still be found and grabbed. Their colors
-- are the skin's (modules/Unlock.lua): the outline `list.dropLine` and the label the `accent` text
-- role, both the gold {1, 0.82, 0} on Ka0s Default, the outline at 0.9 alpha.
-- The SHIPPED outline thickness, and the fallback modules/Unlock.lua reads when the db is not up
-- yet. It is no longer the only answer: `settings.unlockOutlineSize` is the setting a player sets,
-- and it ships at this exact number, so an install that touches nothing is drawn as it always was.
C.UNLOCK_OUTLINE_PX  = 2
-- The bounds that thickness is clamped to, on the slider AND on the way out of SavedVariables. A
-- floor of 1 rather than 0 for the same reason the accent bar's is: "no outline" is not a thing
-- unlock mode may offer, because the outline is how a near-invisible panel is found at all.
C.MIN_UNLOCK_OUTLINE = 1
C.MAX_UNLOCK_OUTLINE = 12

-- ── Media ───────────────────────────────────────────────────────────────────────
-- Monospace font (JetBrains Mono, OFL) used by the debug console and its copy box. A sanctioned
-- styling exception — WoW ships no monospace font object, and the console's aligned
-- `<HH:MM:SS> | [tag]` columns require a fixed-width one (debug-logging-§2).
--
-- The face is the COLLECTION's now, not this addon's: it arrives inside the LibKa0s payload and is
-- reached through core/MediaSetup.lua, which is why that file is TOC-listed ahead of this one. The
-- local media/fonts/ copy is gone, along with the second copy of its license.
--
-- FONT_MONO_NAME is the LibSharedMedia key core/MediaSetup.lua registers the face under, and the
-- only string that has to agree with the library; the path below is derived from it rather than
-- restated beside it.
C.FONT_MONO_NAME = "JetBrains Mono"

-- THE FALLBACK IS A REAL CLIENT FONT, and that is the whole point of the ladder. SetFont accepts a
-- path to a file that is not there, fails to load it, and the text simply does not draw — so a
-- degraded install (no LibKa0s, hence no payload and no face) has to land on something the client
-- itself guarantees. Proportional digits in the console are a cosmetic loss; an empty console is
-- not.
C.FONT_MONO = NS.MediaFont and NS.MediaFont(C.FONT_MONO_NAME) or _G.STANDARD_TEXT_FONT

-- Addon logo, shown on the settings landing page (options-ui-§5). WoW cannot load .jpg/.png at
-- runtime, so the shipped runtime asset must be a power-of-two .tga. A missing file renders nothing
-- and raises no error, so treat it as required rather than optional.
C.LOGO_PATH = "Interface\\AddOns\\PanelMaster\\media\\logos\\panelmaster.logo.tga"

-- The addon's ICON, and it is a DIFFERENT file from the logo above doing a different job
-- (layout-§4). One file is the addon's face in three places at once -- the AddOns list, through
-- the TOC's `## IconTexture`; the minimap button; and any broker display -- so a player who has
-- seen this addon once recognizes it in all three. The landing page's logo is drawn at 300x300 and
-- is unchanged by any of that.
--
-- 128x128, uncompressed 32-bit (TGA image type 2). Both facts are load-bearing: 128 is a power of
-- two so nothing rescales it, and an RLE-compressed or 24-bit file is unproven in the IconTexture
-- role and would draw NOTHING while raising nothing. `tests/test_constants.lua` reads the header
-- bytes for exactly that reason.
--
-- THE STRING IS SPELLED OUT HERE AND AGAIN IN THE TOC, and that is unavoidable rather than sloppy:
-- a TOC directive cannot read a Lua constant. `tests/test_constants.lua` asserts the two agree.
C.ICON_PATH = "Interface\\AddOns\\PanelMaster\\media\\logos\\panelmaster.logo.128.tga"

-- Solid color is the shipped default for both the background and the border on purpose: a backdrop
-- panel's job is to be a quiet block behind other frames, and a decorative texture fights the UI it
-- is meant to sit under. Anything else the user has installed is offered through LibSharedMedia (see
-- C.SOLID_MEDIA_NAME and Compat.FetchMedia).
