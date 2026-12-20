local _, NS = ...
NS.Canvas = NS.Canvas or {}
local Canvas = NS.Canvas
local C = NS.Constants
local Util = NS.Util

-- The renderer: turns panel records into on-screen frames and keeps them in step with the registry.
--
-- Panels are NON-SECURE frames (standalone-windows), so none of this is combat-gated — creating,
-- moving, recoloring and hiding a plain backdrop frame is all legal in combat, and gating it would
-- mean a panel that visibly failed to follow a settings change mid-pull. Unlock mode is the one part
-- that IS gated, and for a UX reason rather than a taint one (modules/Unlock.lua).
--
-- CROSS-MODULE REACH CONVENTION, recorded here because a reviewer counted the two exceptions and
-- read the majority as the bug. Every sibling this file reaches — NS.Compat, NS.Registry, NS.State,
-- NS.Unlock — is reached DIRECTLY and unguarded, in all thirteen places. That is correct and
-- deliberate: the TOC loads every module before any of these functions can be called, so a nil
-- sibling here is not a degraded build, it is a broken load order — and a guard would convert that
-- into a panel that silently renders wrong instead of an error naming the file that failed to load.
--
-- The `if NS.Unlock and NS.Unlock.X` guards (StripOverlay on the retire path; on the render path,
-- StripOverlay in the stood-down branch and Decorate in the other) are NOT load-order guards and are
-- NOT the convention: they are METHOD-presence checks on the overlay surface, the one part of Unlock
-- these paths call into optionally — an undecorated frame is a complete, correct, locked panel, so
-- retire and render must stay total whichever branch runs.

-- Frame pool (hard rule #14: ≥10 dynamic frames use a pool). A user with thirty panels who toggles
-- the master switch twice would otherwise leak sixty frames — WoW frames are never garbage
-- collected, so "create one per record on every rebuild" is a permanent leak, not a slow one.
--
-- The pool is keyed by GLOBAL FRAME NAME rather than being a flat stack, because every panel frame
-- carries a name (`PanelMaster_Panel_<slug>`) that other addons anchor to — and a frame's name is
-- fixed at CreateFrame time and can never be changed afterwards. So a released frame can only be
-- reused by a panel that wants the same name, which in practice means: delete a panel and re-create
-- it with the same name and you get the same frame back.
--
-- The bound on frames is therefore "one per distinct FRAME name used this session", and a frame name
-- is stamped onto the record once at create and never recomputed (Registry.FrameName). A rename
-- keeps the panel on the frame it already had, so renaming ten times costs no frames at all — which
-- is what makes the bound "one per panel the user has ever created this session" rather than the
-- open-ended "one per name they have ever typed".
--
-- One frame per name also holds across a profile switch that SWAPS names between ids (profile A has
-- id 1 = Alpha, id 2 = Xray; profile B the other way round), because Canvas:RenderAll releases every
-- mismatched frame before any id acquires one: by the time id 1 asks for Xray's name, id 2 has
-- already handed that frame back to the pool.
--
-- The alternative (anonymous pooled frames plus `_G` aliases) keeps a flat pool but hands out frames
-- whose `GetName()` is nil, which breaks every consumer that expects a real named frame.
local pool = {}      -- globalName → a released frame, ready to be reused under that same name
local active = {}    -- panel id → the frame currently on screen for it
Canvas.__pool, Canvas.__active = pool, active

-- Panels currently running the mouseover fade, so one shared ticker drives all of them.
local mouseoverPanels = {}
local mouseoverDriver

-- ── The render spec ─────────────────────────────────────────────────────────────
-- PURE: record + settings → exactly what the frame should look like. No frames touched, so the whole
-- of "what does this panel render as" is unit-testable headlessly, and the frame code below becomes
-- a thin, uninteresting application of the result.
--
-- `shown` folds the two independent switches — the addon-wide master and the panel's own — into one
-- answer, so no call site has to remember both.
-- ── The addon-wide master controls (options-ui-§15) ─────────────────────────────
-- Three settings that act on EVERY panel at once, honored here because this is the one place a
-- panel's final geometry and opacity are decided. Each is a MULTIPLIER over the panel's own value
-- rather than a replacement: the editor's per-panel sliders keep showing what the player typed for
-- that panel, which is what options-ui-§15 means by the master rows and the per-instance rows being
-- different settings.
--
-- All three degrade to the identity, so a profile written before they existed renders byte for byte
-- as it did.

-- Is the addon's display shown at all right now?
--
-- PURE, and separately published, because it is the only part of the visibility rule that is worth
-- asserting: `inCombat` and `outOfCombat` are the two answers a boolean could never give, and the
-- combat state is an input rather than something read in here.
function Canvas.VisibilityShows(mode, inCombat)
  if mode == "never"       then return false end
  if mode == "inCombat"    then return inCombat and true or false end
  if mode == "outOfCombat" then return not inCombat end
  return true   -- "always", and anything a hand-edited file put there that is not one of the four
end

-- The master opacity. 0..1 is not a library constant, it is what alpha IS, so it is clamped here.
local function masterAlpha(settings)
  return Util.Clamp(settings.alpha, 0, 1, 1)
end

-- Where the panel sits and how big it is. Written into the spec in place rather than returned as a
-- tuple, so each writer owns a coherent slice and nothing has to be threaded back through a caller.
local function addGeometry(spec, rec, settings)
  -- Written first because the artwork geometry needs the CLAMPED size, not the raw record fields:
  -- art fitted to a width the panel will never actually be drawn at is art that lands in the wrong
  -- place the moment the clamp bites.
  spec.width  = Util.Clamp(rec.width,  C.MIN_SIZE, C.MAX_SIZE, C.PANEL_TEMPLATE.width)
  spec.height = Util.Clamp(rec.height, C.MIN_SIZE, C.MAX_SIZE, C.PANEL_TEMPLATE.height)
  -- The whole frame's scale, applied to the panel and inherited by every child — background,
  -- border, accent bars and artwork alike. It is deliberately NOT folded into `width`/`height`
  -- here: the stored size is what the user typed and what the editor's sliders show, and
  -- multiplying it would make a scaled panel report a size nobody set.
  --
  -- Multiplied by the addon-wide master scale, and multiplied rather than replaced for the same
  -- reason it is not folded into width/height: the per-panel scale is what the player set for THIS
  -- panel and the master one moves all of them together. Util.EffectiveScale is the one definition,
  -- shared with `/pm recover`, which bounds the offsets in these same scaled units.
  spec.scale    = Util.EffectiveScale(rec, settings)
  spec.point    = Util.IsPoint(rec.point) and rec.point or C.PANEL_TEMPLATE.point
  spec.relPoint = Util.IsPoint(rec.relPoint) and rec.relPoint or C.PANEL_TEMPLATE.relPoint
  spec.x        = tonumber(rec.x) or 0
  spec.y        = tonumber(rec.y) or 0
  spec.strata   = Util.IsStrata(rec.strata) and rec.strata or C.PANEL_TEMPLATE.strata
  spec.level    = Util.Clamp(rec.level, C.MIN_PANEL_LEVEL, C.MAX_PANEL_LEVEL, 0)
end

-- What the panel looks like: opacity and its mouseover fade, the background and the border.
local function addAppearance(spec, rec, settings)
  -- The panel's own opacity, faded by the addon-wide master. The mouseover floor below is computed
  -- from the RESULT, so the resting alpha can still never exceed the alpha it fades up to.
  local alpha = Util.Clamp(rec.alpha, 0, 1, 1) * masterAlpha(settings)
  local mouseover = rec.mouseover and true or false
  spec.alpha = alpha
  -- Colors come from the shared resolver, so the class-color override is applied in exactly one
  -- place for every color the addon will ever have (C.COLOR_FIELDS).
  spec.bg     = Util.ResolveColor(rec, "bgColor")
  spec.border = Util.ResolveColor(rec, "borderColor")
  spec.bgTexture     = rec.bgTexture or C.PANEL_TEMPLATE.bgTexture
  spec.borderTexture = rec.borderTexture or C.PANEL_TEMPLATE.borderTexture
  -- A zero border is a real choice (a plain block with no outline), so it is honored rather than
  -- floored to 1 — it means no backdrop is applied at all rather than one drawn at zero size.
  spec.borderSize   = Util.Clamp(rec.borderSize, C.MIN_BORDER, C.MAX_BORDER, 1)
  spec.borderOffset =
    Util.Clamp(rec.borderOffset, C.MIN_BORDER_OFFSET, C.MAX_BORDER_OFFSET, 0)
  spec.mouseover = mouseover
  -- The alpha the panel rests at when the cursor is elsewhere. Clamped to at most `alpha`: a
  -- resting alpha above the hover alpha would make the panel FADE when you moused over it, which
  -- is not what the setting says it does.
  spec.mouseoverAlpha =
    mouseover and math.min(Util.Clamp(rec.mouseoverAlpha, 0, 1, 0) * masterAlpha(settings), alpha)
      or alpha
end

-- The accent bar's own opacity multiplied into its resolved color's alpha. A separate step rather
-- than a fourth argument to the resolver, because it is this addon's composition and not the
-- class-color rule's: `Util.ResolveColor` decides the HUE and preserves the stored alpha, and this
-- decides how much of the result is drawn.
local function accentFill(color, rec)
  local a = Util.Clamp(rec.accentAlpha, 0, 1, C.PANEL_TEMPLATE.accentAlpha)
  return { color[1], color[2], color[3], color[4] * a }
end

-- The accent bar, resolved into one sub-table so the renderer takes a single decision per edge
-- rather than re-reading and re-validating the record four times.
local function buildAccentSpec(rec)
  return {
    enabled   = rec.accentEnabled and true or false,
    edges     = Util.EdgeSet(rec.accentEdges),
    texture   = rec.accentTexture or C.PANEL_TEMPLATE.accentTexture,
    thickness = Util.Clamp(rec.accentThickness,
      C.MIN_ACCENT_THICKNESS, C.MAX_ACCENT_THICKNESS, C.PANEL_TEMPLATE.accentThickness),
    offset    = Util.Clamp(rec.accentOffset,
      C.MIN_ACCENT_OFFSET, C.MAX_ACCENT_OFFSET, C.PANEL_TEMPLATE.accentOffset),
    -- Through the same shared resolver as every other color, so the class-color override needed
    -- no new code here at all — just the C.COLOR_FIELDS row.
    -- The bar group's mandated opacity row (options-ui-§16), applied to the bar's FILL alpha. It
    -- multiplies what the color already carries rather than replacing it, so a bar whose color was
    -- picked at half opacity and whose bar opacity is a half lands at a quarter -- which is the
    -- same composition the panel-wide alpha makes with every other color here.
    color     = accentFill(Util.ResolveColor(rec, "accentColor"), rec),
    -- The bar's own border, sharing the panel border's bounds so the two sliders read alike.
    borderTexture = rec.accentBorderTexture or C.PANEL_TEMPLATE.accentBorderTexture,
    borderSize    = Util.Clamp(rec.accentBorderSize,
      C.MIN_BORDER, C.MAX_BORDER, C.PANEL_TEMPLATE.accentBorderSize),
    borderOffset  = Util.Clamp(rec.accentBorderOffset,
      C.MIN_BORDER_OFFSET, C.MAX_BORDER_OFFSET, C.PANEL_TEMPLATE.accentBorderOffset),
    borderColor   = Util.ResolveColor(rec, "accentBorderColor"),
  }
end

--- Record + settings + the combat state → exactly what the frame should look like.
---
--- `inCombat` is an ARGUMENT rather than a call to InCombatLockdown from in here, because this
--- function is the addon's one pure spec builder and the whole of "what does this panel render as"
--- is unit-testable only for as long as it stays that way. Canvas:Render supplies it; a caller that
--- omits it gets the out-of-combat answer, which is what every existing caller and every stored
--- profile written before `visibility` existed already meant.
function Canvas.BuildSpec(rec, settings, inCombat)
  if type(rec) ~= "table" then return nil end
  settings = settings or {}
  local spec = {
    id        = rec.id,
    name      = rec.name,
    -- The record's STORED frame name, never re-derived from `rec.name` — that derivation is what
    -- made a rename swap frames. NS.Registry owns the fallback for a record that predates the stored
    -- field, so this stays the one reader rather than a second copy of the rule.
    frameName = NS.Registry.FrameName(rec),
    -- Three independent switches folded into one answer: the addon-wide master, the addon-wide
    -- visibility rule (options-ui-§15) and the panel's own.
    shown     = (settings.enabled ~= false)
                and Canvas.VisibilityShows(settings.visibility, inCombat)
                and (rec.enabled ~= false),
  }
  addGeometry(spec, rec, settings)
  addAppearance(spec, rec, settings)
  spec.accent = buildAccentSpec(rec)

  -- The artwork layer, resolved entirely by modules/ArtworkGeometry.lua — every fill, crop, flip and
  -- quarter-turn is arithmetic on the record, and none of it belongs in a renderer. nil means
  -- "this panel draws no artwork", which is the default and stays the cheapest answer.
  --
  -- Fed spec.width/spec.height rather than the record's own, so "the art is fitted to the size the
  -- panel will really be drawn at" is enforced by the structure instead of by a convention.
  --
  -- Guarded on the module existing so a partial load (or a test harness that skips it) yields a
  -- panel with no art rather than an error out of the spec builder, which every render path calls.
  spec.art = NS.Artwork and NS.Artwork.BuildArtSpec(rec, spec.width, spec.height) or nil
  -- The text label (#2), resolved by modules/PanelLabel.lua on the same terms: fed the width the
  -- panel is drawn at, so its one-line box truncates at the panel's edge, and guarded the same way.
  spec.label = NS.PanelLabel and NS.PanelLabel.BuildSpec(rec, spec.width) or nil
  return spec
end

local function currentSettings()
  local p = NS.db and NS.db.profile
  return (p and p.settings) or {}
end

-- ── Frame construction ──────────────────────────────────────────────────────────

-- Build a bare panel frame under its deterministic global name.
--
-- The name is passed to CreateFrame rather than assigned afterwards because a frame's name is
-- immutable — this is the only moment it can be set, and it is what makes
-- `PanelMaster_Panel_<slug>` a real, anchorable frame rather than a table in `_G`.
--
-- `BackdropTemplate` is required: the border is drawn as a backdrop `edgeFile` so it can use any
-- LibSharedMedia border texture. (The first version used four flat textures, which cannot render an
-- edge file's corners at all.) The BACKGROUND fill stays a plain texture, because a backdrop's
-- `bgFile` insets under the edge and a panel wants its fill to run to the frame's actual bounds.
local function newFrame(globalName)
  local f = CreateFrame("Frame", globalName, UIParent)
  -- Stated at creation (PAN-Z07), so the frame never exists at UIParent's inherited strata. Hygiene:
  -- applySpec writes the record's own strata in the same Lua call, before the client draws a frame.
  f:SetFrameStrata(C.LAYERS.STRATA.BACKDROP)
  f:SetClampedToScreen(false)   -- a panel may legitimately hang off the screen edge
  f:EnableMouse(false)          -- locked panels are mouse-transparent; Unlock flips this

  -- The fill lives on its OWN child frame rather than on the panel, for one reason: a child frame
  -- always draws above its parent's textures whatever draw layer those use, so with the fill on the
  -- panel itself there is NO level a child frame could take to get underneath it — and "artwork
  -- behind the background" would be unreachable. The texture keeps the field name `f.bg` so every
  -- call site and test that paints it is unchanged; only what it hangs off moved.
  f.bgFrame = CreateFrame("Frame", nil, f)
  f.bgFrame:EnableMouse(false)
  f.bgFrame:SetAllPoints(f)

  f.bg = f.bgFrame:CreateTexture(nil, "BACKGROUND")
  f.bg:SetAllPoints(f.bgFrame)

  -- The border lives on its own child frame rather than on the panel itself, so it can be OFFSET
  -- from the panel's edge (borderOffset). A backdrop is always drawn at its own frame's bounds, so
  -- the only way to move the border in or out is to move the frame carrying it.
  --
  -- It is a child, so it inherits the panel's strata, level and alpha automatically — the border can
  -- never end up on a different layer from the panel it belongs to.
  f.borderFrame = CreateFrame("Frame", nil, f, "BackdropTemplate")
  f.borderFrame:EnableMouse(false)

  -- Accent bars, one texture per edge, created up front and shown/hidden per render. Four textures
  -- is cheaper than creating and destroying them as the edge set changes, and it keeps the render
  -- path allocation-free.
  --
  -- They live on their OWN child frame rather than directly on the panel, purely for z-order: a
  -- child frame always draws above its parent's textures whatever draw layer those use, so with the
  -- border on one child frame and the bars on the panel itself, the border covered the bars no
  -- matter what. Two child frames with explicit levels (see applySpec) put the accent above the
  -- border, which is the way round it has to be — the bar is the top decoration.
  --
  -- Still a child of the panel, so it inherits strata and alpha: an accent bar can never end up on a
  -- different layer from the panel it accents, and it fades with the mouseover fade for free.
  f.accentFrame = CreateFrame("Frame", nil, f)
  f.accentFrame:EnableMouse(false)
  f.accentFrame:SetAllPoints(f)

  -- One FRAME per edge rather than a bare texture, because a bar can carry its own border and a
  -- backdrop needs a frame to live on. The fill is a texture filling that frame.
  f.accents = {}
  for _, edge in ipairs(C.EDGES) do
    local bar = CreateFrame("Frame", nil, f.accentFrame)
    bar:EnableMouse(false)
    bar.fill = bar:CreateTexture(nil, "ARTWORK")
    bar.fill:SetAllPoints(bar)
    f.accents[edge] = bar
  end

  -- ONE artwork frame, not three. The layer choice (behind the background, above it, above
  -- everything) is expressed by reassigning this frame's level per render — frame levels are mutable
  -- at any time — so three frames for three choices would be two frames created to sit hidden
  -- forever on every panel the user owns.
  f.artFrame = CreateFrame("Frame", nil, f)
  f.artFrame:EnableMouse(false)
  f.artFrame:SetAllPoints(f)
  -- This is what makes "artwork renders inside the panel's bounds" true for offset and scaled art:
  -- without it, STATIC art anchored near an edge simply hangs off the panel. Guarded on the METHOD
  -- being present rather than a build check, exactly as SetBackdrop is — a headless stub frame has
  -- no real clipping either, and both cases must degrade to unclipped art instead of erroring.
  --
  -- Clipping is on the ART frame specifically, never on the panel: the accent bars deliberately hang
  -- OUTSIDE the panel's bounds, and a clip one level up would eat them.
  if type(f.artFrame.SetClipsChildren) == "function" then
    f.artFrame:SetClipsChildren(true)
  end
  -- A LIST of textures, of which one is built here and the rest are not.
  --
  -- Almost every panel draws a single piece of art, so index 1 is created eagerly exactly as the
  -- lone texture always was. A composed Sunn bar is N files laid flush, and only such a panel ever
  -- pays for indices 2..N — created on first use by ensureArtTexture and then kept, because a panel
  -- that toggles between art types should not churn texture objects.
  --
  -- The renderer iterates this list unconditionally, so the single-texture case is a one-element
  -- loop rather than a separate path that could drift away from the composite one.
  f.artTextures = { f.artFrame:CreateTexture(nil, "ARTWORK") }
  -- Kept as an alias, not a copy: `f.art` is the name the rest of the addon and the suite already
  -- know this texture by, and it is still the only one most panels have.
  f.art = f.artTextures[1]

  -- THE FADE (LibKa0s#98): a panel is a HUD display, so it shows by fading in and hides by fading
  -- out, with the General > Window tab's settings (NS.Compat.RegisterFade). Attached here, once per
  -- frame, with the panel's RESTING alpha stated as a function (Canvas.RestingAlpha), because a
  -- panel's opacity moves: its own alpha, the master opacity, the mouseover fade and the unlock
  -- override all write it, and a fade-in must end on whichever of them applies now.
  --
  -- Built HIDDEN, so a panel's first show goes through the fader like every later one: a frame
  -- CreateFrame hands back is already shown, and the fader would read that as nothing to show.
  NS.Compat.Fader(f, { alpha = function(host) return Canvas.RestingAlpha(host) end })
  f:Hide()

  return f
end

-- The i'th artwork texture, built on first use. Same lazy bargain as the accent bar's border frame.
local function ensureArtTexture(f, i)
  local tex = f.artTextures[i]
  if tex then return tex end
  tex = f.artFrame:CreateTexture(nil, "ARTWORK")
  f.artTextures[i] = tex
  return tex
end

-- The accent bar's own border frame, built on first use.
--
-- Lazy because a player who sets the bar border's size to 0 never needs it (it ships at size 1, so
-- most panels do build it), and this would otherwise be four frames per panel created for nothing.
-- Same shape as the panel's border: a separate frame, so the border can be OFFSET from the bar it
-- outlines.
local function ensureAccentBorder(bar)
  if bar.borderFrame then return bar.borderFrame end
  bar.borderFrame = CreateFrame("Frame", nil, bar, "BackdropTemplate")
  bar.borderFrame:EnableMouse(false)
  return bar.borderFrame
end

-- Paint one accent bar's border. Mirrors applyBorder exactly — including that
-- SetBackdropBorderColor MUST follow SetBackdrop, which resets it to white.
--
-- `base` is the panel's own frame level. The border's rung is set HERE, right after
-- ensureAccentBorder, because that call can build the frame mid-render: a level set earlier in
-- applySpec would miss a border built on this very paint (PAN-Z02).
local function applyAccentBorder(bar, spec, base)
  local a = spec.accent
  local wanted = a.borderSize > 0 and NS.Compat.FetchMedia("border", a.borderTexture) or nil
  if not wanted then
    -- Never built one, and none wanted: nothing to do. This is the common case and is why the
    -- border frame is lazy.
    if not bar.borderFrame then return end
    bar.borderFrame:SetBackdrop(nil)
    bar.borderFrame:Hide()
    return
  end

  local b = ensureAccentBorder(bar)
  b:SetFrameLevel(base + C.LAYERS.LEVEL.ACCENT_BAR_BORDER)
  if type(b.SetBackdrop) ~= "function" then return end
  b:ClearAllPoints()
  b:SetPoint("TOPLEFT", bar, "TOPLEFT", -a.borderOffset, a.borderOffset)
  b:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", a.borderOffset, -a.borderOffset)
  b:Show()
  b:SetBackdrop({ edgeFile = wanted, edgeSize = a.borderSize })
  b:SetBackdropBorderColor(
    a.borderColor[1], a.borderColor[2], a.borderColor[3], a.borderColor[4])
end

-- Lay out and paint the accent bars.
--
-- Each bar spans its edge in full and is offset OUTWARD from the panel: positive pushes it away
-- (the detached BenikUI look), negative pulls it over the panel's own area. The anchor pair per edge
-- is what makes "covers the entirety of that edge" true by construction — the bar is pinned to both
-- corners of that side, so it tracks the panel's size with no recalculation.
local function applyAccents(f, spec)
  local accents = f.accents
  if not accents then return end

  local a = spec.accent
  local thickness, offset = a.thickness, a.offset
  local base = f:GetFrameLevel() or 0

  for _, edge in ipairs(C.EDGES) do
    local bar = accents[edge]
    if not a.enabled or not a.edges[edge] then
      bar:Hide()
    else
      bar:ClearAllPoints()
      if edge == "TOP" then
        bar:SetPoint("BOTTOMLEFT",  f, "TOPLEFT",     0, offset)
        bar:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT",    0, offset)
        bar:SetHeight(thickness)
      elseif edge == "BOTTOM" then
        bar:SetPoint("TOPLEFT",     f, "BOTTOMLEFT",  0, -offset)
        bar:SetPoint("TOPRIGHT",    f, "BOTTOMRIGHT", 0, -offset)
        bar:SetHeight(thickness)
      elseif edge == "LEFT" then
        bar:SetPoint("TOPRIGHT",    f, "TOPLEFT",     -offset, 0)
        bar:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT",  -offset, 0)
        bar:SetWidth(thickness)
      else -- RIGHT
        bar:SetPoint("TOPLEFT",     f, "TOPRIGHT",    offset, 0)
        bar:SetPoint("BOTTOMLEFT",  f, "BOTTOMRIGHT", offset, 0)
        bar:SetWidth(thickness)
      end

      local path = NS.Compat.FetchMedia("statusbar", a.texture)
      if path then
        bar.fill:SetTexture(path)
        bar.fill:SetVertexColor(a.color[1], a.color[2], a.color[3], a.color[4])
      else
        bar.fill:SetColorTexture(a.color[1], a.color[2], a.color[3], a.color[4])
      end
      -- A statusbar texture is authored horizontally, so the vertical edges need it turned a quarter
      -- turn or the bevel runs the wrong way (see C.ACCENT_TEXCOORD_ROT90). Applied AFTER SetTexture,
      -- which resets a texture's coords, and on every repaint rather than once at creation — a
      -- pooled frame reused for another panel would otherwise keep whatever the last one asked for.
      local coord = (edge == "LEFT" or edge == "RIGHT")
        and C.ACCENT_TEXCOORD_ROT90 or C.ACCENT_TEXCOORD_FLAT
      bar.fill:SetTexCoord(coord[1], coord[2], coord[3], coord[4],
                           coord[5], coord[6], coord[7], coord[8])
      applyAccentBorder(bar, spec, base)
      bar:Show()
    end
  end
end

-- Paint the background fill. An LSM background name resolves to a texture path that is tinted with
-- the panel's color via SetVertexColor; the "None" entry means draw no fill at all.
local function applyBackground(f, spec)
  local path = NS.Compat.FetchMedia("background", spec.bgTexture)
  if not path then
    f.bg:SetTexture(nil)
    f.bg:Hide()
    return
  end
  f.bg:Show()
  f.bg:SetTexture(path, "REPEAT", "REPEAT")
  f.bg:SetVertexColor(spec.bg[1], spec.bg[2], spec.bg[3], spec.bg[4])
end

-- Paint the border as a backdrop edge. `edgeSize` is the border thickness the user set, which for
-- the flat "Solid" texture is a literal pixel width and for a decorative edge file is the size its
-- slices are drawn at — the same knob either way, which is why it stays one setting.
--
-- Guarded on the METHOD being present, rather than on a build check: it is the frame in hand that
-- has to answer, and a headless stub has no real SetBackdrop either. Both cases degrade to a plain
-- borderless panel instead of erroring.
local function applyBorder(f, spec)
  local b = f.borderFrame
  if not b or type(b.SetBackdrop) ~= "function" then return end

  -- Offset the border frame from the panel's edge. Positive pushes it outward (a halo), negative
  -- pulls it inward (an inset frame); 0 sits exactly on the edge.
  b:ClearAllPoints()
  b:SetPoint("TOPLEFT", f, "TOPLEFT", -spec.borderOffset, spec.borderOffset)
  b:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", spec.borderOffset, -spec.borderOffset)

  local path = spec.borderSize > 0 and NS.Compat.FetchMedia("border", spec.borderTexture) or nil
  if not path then
    -- No border at all: a zero thickness, or the "None" texture. Clearing the backdrop is what
    -- removes it — a backdrop drawn at zero size still costs a draw call and can leave artifacts.
    b:SetBackdrop(nil)
    b:Hide()
    return
  end
  b:Show()
  -- BackdropTemplate wants the table verbatim on every call; it is not merged with the previous one.
  b:SetBackdrop({ edgeFile = path, edgeSize = spec.borderSize })
  -- MUST follow SetBackdrop: applying a backdrop resets its border color to white, so coloring
  -- first would be silently undone.
  b:SetBackdropBorderColor(spec.border[1], spec.border[2], spec.border[3], spec.border[4])
end

-- Paint the artwork layer. Every decision worth making was already made in Artwork.BuildArtSpec —
-- this is the dumb applier, which is the point: the fill math is arithmetic on a record and is
-- verified headlessly, so nothing here needs a judgment call.
local function applyArtwork(f, spec)
  local frame = f.artFrame
  if not frame or not f.artTextures then return end

  local art = spec.art
  if not art then
    -- Cleared as well as hidden. A hidden frame still holds its texture's file reference, and this
    -- same frame is about to be handed to whatever panel the pool gives it to next.
    for _, t in ipairs(f.artTextures) do t:SetTexture(nil) end
    frame:Hide()
    return
  end
  frame:Show()

  -- The one place the ladder is not a fixed offset: which of the three artwork levels this panel
  -- wants is a per-record choice, resolved into a number by the spec.
  local base = f:GetFrameLevel() or 0
  frame:SetFrameLevel(base + art.level)

  -- One quad per texture. A single piece of art is one quad; a composed Sunn bar is one per section
  -- (times the number of bar repeats, when it tiles). Every number below was decided by
  -- BuildArtSpec — this loop makes no judgment about any of them, which is the whole arrangement.
  for i, quad in ipairs(art.quads) do
    local tex = ensureArtTexture(f, i)

    -- Wrap mode is the one thing the spec cannot express as a number: REPEAT is what makes TILE's
    -- out-of-range coords mean anything, and passing it unconditionally would let a FILL crop's
    -- rounding sample the opposite edge instead of clamping to the border pixel. A tiled COMPOSITE
    -- clamps horizontally and repeats vertically — the vertical repeat is inside one file, but the
    -- horizontal one runs across section boundaries and is drawn as separate quads instead.
    if quad.wrapH then
      tex:SetTexture(quad.path, quad.wrapH, quad.wrapV)
    else
      tex:SetTexture(quad.path)
    end

    tex:SetSize(quad.width, quad.height)
    tex:ClearAllPoints()
    tex:SetPoint(quad.point, frame, quad.point, quad.x, quad.y)

    -- MUST follow SetTexture, which resets a texture's coords — the same rule the accent bars
    -- already document, and the reason the crop/flip/rotation is reapplied on every repaint rather
    -- than once.
    local uv = quad.uv
    tex:SetTexCoord(uv[1], uv[2], uv[3], uv[4], uv[5], uv[6], uv[7], uv[8])
    -- Desaturate BEFORE the tint, because the two compose: grayscale art multiplied by a color comes
    -- back as a clean, saturated version of that color, where full-color art multiplied by the same
    -- one comes back as a darkened average of whatever hues it already had.
    --
    -- Guarded because SetDesaturated is not universally present on every texture object across
    -- flavors, and a missing method here would take down the whole repaint rather than lose one
    -- effect. Compat owns the deprecated-API surface, but this is an absence rather than a rename.
    if tex.SetDesaturated then
      tex:SetDesaturated(art.desaturate)
    end

    tex:SetVertexColor(art.color[1], art.color[2], art.color[3], art.color[4])

    -- Both of these are set explicitly rather than left to the texture's default, because this
    -- texture is POOLED: it is the same object a previous panel drew with, so any value one panel
    -- changed would otherwise leak into the next.
    tex:SetBlendMode(art.blend)
    tex:Show()
  end

  -- Textures this panel no longer needs. Not destroyed — a panel that switches between a composed
  -- bar and a single piece would otherwise churn objects on every change — but cleared as well as
  -- hidden, for the same reason the no-art branch above clears: a hidden texture still holds its
  -- file reference, and this frame is pooled.
  for i = #art.quads + 1, #f.artTextures do
    f.artTextures[i]:SetTexture(nil)
    f.artTextures[i]:Hide()
  end
end

-- Apply a spec to a frame. Idempotent — running it twice with the same spec is a no-op — so the
-- repaint path never has to track what changed.
local function applySpec(f, spec)
  -- BEFORE the size and the anchor, and that order is load-bearing. A frame's own scale is the unit
  -- both SetSize and SetPoint's offsets are expressed in, so setting it afterwards would leave the
  -- panel one repaint behind: sized and placed in the old scale's units, corrected only on the next
  -- unrelated write. Guarded because a headless stub frame has no real scale.
  if type(f.SetScale) == "function" then f:SetScale(spec.scale) end
  -- An attached panel (#13) was already pinned to its target by modules/PanelAttach.lua's Prepare,
  -- whose two anchors decide its size as well as its place, so neither is written here.
  if not spec.attached then
    f:SetSize(spec.width, spec.height)
    f:ClearAllPoints()
    f:SetPoint(spec.point, UIParent, spec.relPoint, spec.x, spec.y)
  end
  -- The player's strata (T1b in C.LAYERS' header): a stored, validated token, never a literal.
  f:SetFrameStrata(spec.strata)
  -- Multiplied by the stride, so each panel's whole stack gets a band of its own rather than
  -- interleaving with the next panel's. The user's `level` is a relative ordering ("higher draws in
  -- front") and a BASE (frame-layering-§3), not a raw frame level — used raw it stopped meaning that
  -- as soon as a panel occupied more than one rung. See C.LAYERS.PANEL_STRIDE.
  f:SetFrameLevel(spec.level * C.LAYERS.PANEL_STRIDE)

  -- Explicit child levels, every rung of the ladder C.LAYERS.LEVEL states (core/Constants.lua has
  -- the picture). Left to itself every child frame merely defaults to parent + 1, which would pile
  -- the fill, the border and the accent onto one level and leave their order to creation sequence.
  -- Four rungs are not set here: the art frame's (applyArtwork, per layer), the accent bar
  -- border's (applyAccentBorder, which may build it on this paint), the label's
  -- (modules/PanelLabel.lua, likewise) and the unlock overlay's (modules/Unlock.lua, which builds it
  -- lazily). Re-asserted on every paint, because the base
  -- moves whenever the player changes the level.
  --
  -- Read back with GetFrameLevel rather than reusing spec.level, because the client clamps a frame's
  -- level to a minimum and the value that landed may not be the value asked for.
  local base = f:GetFrameLevel() or 0
  if f.bgFrame then f.bgFrame:SetFrameLevel(base + C.LAYERS.LEVEL.BG) end
  if f.borderFrame then f.borderFrame:SetFrameLevel(base + C.LAYERS.LEVEL.BORDER) end
  if f.accentFrame then f.accentFrame:SetFrameLevel(base + C.LAYERS.LEVEL.ACCENT) end
  -- The bars are the container's children, one level deeper; a container at +5 does not reserve +6
  -- for them, so they get the rung explicitly (PAN-Z02). Hidden bars too: a pooled frame keeps them.
  if f.accents then
    for _, edge in ipairs(C.EDGES) do
      f.accents[edge]:SetFrameLevel(base + C.LAYERS.LEVEL.ACCENT_BAR)
    end
  end

  applyBackground(f, spec)
  applyBorder(f, spec)
  applyAccents(f, spec)
  applyArtwork(f, spec)
  -- Last, and on its own rung above the art (C.LAYERS.LEVEL.LABEL), which it sets itself because
  -- it may build its frame on this paint, as the accent bar border does.
  NS.PanelLabel.Apply(f, spec)

  -- The resting alpha. While unlocked this is overridden to full opacity by Unlock:Decorate — you
  -- cannot place a panel you cannot see — so the mouseover fade is an editing-mode-off behavior.
  f.__spec = spec
  local alpha = Canvas.RenderAlpha(f, spec)
  -- Not while the fader runs: it owns the alpha until its fade ends, and ends on RestingAlpha,
  -- which reads this same spec. Writing it mid-fade would flash a fading-out panel back to full for
  -- one frame on every re-render (a settings drag, a combat edge).
  if not NS.Compat.FadeIsFading(f) then f:SetAlpha(alpha) end
  -- `spec.shown and` is the stand-down half (slash-commands-§7), and it is not a tidy-up. A panel
  -- that is not drawn has no mouseover to fade, so tracking one is a per-frame cursor test over a
  -- frame nobody can see -- and because this is the ONLY caller that adds to the tracked set, the
  -- set empties as the last visible panel goes and SetMouseoverTracked takes the shared 10Hz
  -- OnUpdate off the driver frame. That is how the ticker is canceled when the addon stands down:
  -- through the show ladder, not through a second sweep that would have to agree with it.
  Canvas.SetMouseoverTracked(spec.id, f, spec.shown and spec.mouseover)

  -- Through the fader (LibKa0s#98): a fade in or out, or the reversal of one under way. A render
  -- that changes nothing (the frame already where spec.shown says) is a no-op for the fader.
  NS.Compat.FadeSetShown(f, spec.shown)
end

-- The alpha a fade-in ends at, and the alpha a finished fade-out leaves on the hidden frame: the
-- full alpha while the panel is unlocked (Unlock:Decorate's override: you cannot place a panel you
-- cannot see), else the alpha the mouseover fade has reached, else the spec's own. nil for a frame
-- with no spec (a pooled one), which the fader reads as its own remembered alpha.
function Canvas.RestingAlpha(f)
  local spec = f and f.__spec
  if not spec then return nil end
  if NS.Unlock:IsPanelUnlocked(f.panelID) then return spec.alpha end
  if spec.mouseover and f.__fadeAlpha then return f.__fadeAlpha end
  return spec.alpha
end

-- ── Mouseover fade ──────────────────────────────────────────────────────────────
-- One shared OnUpdate drives every mouseover panel, rather than one script per panel: the work is a
-- MouseIsOver call per tracked panel and a shared ticker keeps that a single scheduled callback no
-- matter how many panels the user has.
--
-- Deliberately polled rather than driven by OnEnter/OnLeave, because those require the frame to take
-- mouse input — and a panel that takes the mouse stops being click-through, which is the one
-- guarantee a backdrop must never break. Polling reads the cursor without claiming it.
local MOUSEOVER_INTERVAL = 0.1   -- 10Hz; well under a frame budget and imperceptible as a delay

-- The fade is animated (#8), and it is done by the same driver, not a second timer. Each panel
-- carries the alpha the fade has reached (`f.__fadeAlpha`), and every visit moves it toward the
-- target at a fixed rate: the whole way between the faded and the hover alpha takes
-- C.MOUSEOVER_FADE_IN rising and C.MOUSEOVER_FADE_OUT falling. Because a visit only ever steps from
-- the alpha already reached, a cursor that leaves halfway through a fade-in turns it round from
-- where it is: no restart, no jump. While any panel is between its two alphas the driver visits
-- every frame, so the fade is smooth; once all have settled it drops back to the 10Hz hover poll.

-- The alpha a render leaves the panel at. A panel without the fade rests at its alpha. A fading
-- panel keeps the alpha its fade had reached, pulled into its (possibly new) range: a re-render
-- while the cursor sits on it -- entering combat, a zone change, a settings drag -- would otherwise
-- drop it to the faded alpha and fade it back in. A panel that is not drawn starts over from rest.
function Canvas.RenderAlpha(f, spec)
  if not spec.mouseover then
    f.__fadeAlpha = nil
    return spec.alpha
  end
  local cur = spec.shown and f.__fadeAlpha or nil
  if cur == nil or cur < spec.mouseoverAlpha then
    cur = spec.mouseoverAlpha
  elseif cur > spec.alpha then
    cur = spec.alpha
  end
  f.__fadeAlpha = cur
  return cur
end

-- One visit of one panel: step its alpha toward the target and report whether it is still moving.
-- A nil `dt` settles at once (the headless seam, which has no frame clock). Allocation-free.
local function stepFade(f, spec, hovered, dt)
  local target = hovered and spec.alpha or spec.mouseoverAlpha
  local cur = f.__fadeAlpha or target
  if dt == nil then
    cur = target
  elseif cur < target then
    cur = math.min(target, cur + (spec.alpha - spec.mouseoverAlpha) * dt / C.MOUSEOVER_FADE_IN)
  elseif cur > target then
    cur = math.max(target, cur - (spec.alpha - spec.mouseoverAlpha) * dt / C.MOUSEOVER_FADE_OUT)
  end
  f.__fadeAlpha = cur
  f:SetAlpha(cur)
  return cur ~= target
end

-- Visit every tracked panel once, `dt` seconds after the last visit. Returns true while any panel
-- is still between its two alphas, which is what keeps the driver on every frame.
local function updateMouseover(dt)
  local unlocked = NS.State.unlocked
  local moving = false
  for id, f in pairs(mouseoverPanels) do
    local spec = f.__spec
    -- A panel showing or hiding through the fader (LibKa0s#98) is skipped: the alpha is the fader's
    -- until it ends, on Canvas.RestingAlpha, which reads the alpha this fade had reached. Picked up
    -- on the next visit after it ends.
    if not spec then
      mouseoverPanels[id] = nil
    elseif not NS.Compat.FadeIsFading(f) then
      if unlocked or NS.Unlock:IsPanelUnlocked(id) then
        -- Editing this panel: hold it fully visible so it can be found and dragged. On lock it
        -- fades down from here rather than snapping.
        f.__fadeAlpha = spec.alpha
        f:SetAlpha(spec.alpha)
      elseif stepFade(f, spec, NS.Compat.MouseIsOver(f), dt) then
        moving = true
      end
    end
  end
  return moving
end
Canvas.__updateMouseover = updateMouseover   -- test seam: the headless build has no OnUpdate

-- The tick itself, built once at file scope rather than per install: SetMouseoverTracked takes the
-- script off again when the tracked set empties, so this is assigned more than once per session.
-- Settled, it polls at 10Hz; while a fade runs, it visits every frame with that frame's delta. A
-- poll that finds a new hover state also steps by the one frame's delta, not the 0.1 s it waited,
-- so a fade never opens with a jump.
local mouseoverElapsed = 0
local mouseoverFading = false
local mouseoverRunning = false
local function mouseoverTick(_, delta)
  delta = delta or 0
  if not mouseoverFading then
    mouseoverElapsed = mouseoverElapsed + delta
    if mouseoverElapsed < MOUSEOVER_INTERVAL then return end
    mouseoverElapsed = 0
  end
  mouseoverFading = updateMouseover(delta)
end

local function ensureMouseoverDriver()
  if not mouseoverDriver then
    mouseoverDriver = CreateFrame("Frame")
    Canvas.__mouseoverDriver = mouseoverDriver   -- test seam: created once, so never stale
  end
  -- Installed whenever it is not running, not only on creation: the frame outlives the tracked set
  -- but its script does not, so a driver that already exists may well be sitting there scriptless.
  -- It is NOT re-installed while it runs: every render calls this, and resetting the clock on each
  -- one would stall a fade that a settings drag happens to be re-rendering through.
  if not mouseoverRunning then
    mouseoverElapsed, mouseoverFading, mouseoverRunning = 0, false, true
    mouseoverDriver:SetScript("OnUpdate", mouseoverTick)
  end
  return mouseoverDriver
end

-- Add or drop a panel from the mouseover ticker, and start the ticker on first use.
--
-- The frame is never destroyed once created — it is one frame, and re-creating it would leak the old
-- one. Its script is another matter: an OnUpdate over an empty tracked set is not free, it runs every
-- frame to add a delta it will do nothing with, and it would outlive by the whole session the one
-- panel that installed it. So the script comes off when the set empties, and ensureMouseoverDriver
-- puts it back.
function Canvas.SetMouseoverTracked(id, frame, tracked)
  if tracked then
    mouseoverPanels[id] = frame
    ensureMouseoverDriver()
  else
    mouseoverPanels[id] = nil
    if mouseoverDriver and next(mouseoverPanels) == nil then
      mouseoverDriver:SetScript("OnUpdate", nil)
      mouseoverRunning, mouseoverFading = false, false
    end
  end
end

Canvas.__mouseoverPanels = mouseoverPanels   -- test seam

-- ── Pool ────────────────────────────────────────────────────────────────────────

-- Get the frame that carries `globalName`, reusing a released one if that exact name has been seen
-- before. A frame can only ever answer to the name it was created with, so the pool is a lookup, not
-- a stack.
local function acquire(globalName)
  local f = pool[globalName]
  if f then
    pool[globalName] = nil
    return f
  end
  return newFrame(globalName)
end

-- Tear down the backdrop border a panel frame or an accent bar carries. The same idiom for both,
-- because both hang their outline off a `borderFrame` child — and the SetBackdrop type test is
-- presence-based rather than a build check, exactly as applyBorder is: a headless stub frame has no
-- real SetBackdrop either.
local function clearBackdrop(owner)
  if owner and owner.borderFrame and type(owner.borderFrame.SetBackdrop) == "function" then
    owner.borderFrame:SetBackdrop(nil)
    owner.borderFrame:Hide()
  end
end

-- Accent bars are anchored OUTSIDE the panel's bounds, so a pooled frame that kept them would
-- leave four colored strips floating where the panel used to be.
local function releaseAccents(f)
  for _, bar in pairs(f.accents or {}) do
    bar:Hide()
    clearBackdrop(bar)
  end
end

-- Same reasoning as the bars: a released frame must be inert, not merely hidden. It sits in the
-- pool until some other panel claims its name, and anything that shows it before applySpec runs
-- again — Unlock's overlay, a stray Show() — would put the PREVIOUS panel's artwork
-- on screen for the new one. Clearing the texture as well as hiding the frame also drops the file
-- reference for a panel that may never come back.
local function releaseArt(f)
  if f.artFrame then f.artFrame:Hide() end
  if f.artTextures then
    for _, t in ipairs(f.artTextures) do t:SetTexture(nil) end
  end
end

-- The key this frame goes back into the pool under, or nil for a frame that has no usable name.
--
-- `__frameName` is the authority, not `GetName()`: the headless stub frame answers every
-- PascalCase call with itself, so GetName() there returns a table and would key the pool on a
-- frame object.
local function poolName(f)
  local name = f.__frameName or (f.GetName and f:GetName())
  if type(name) == "string" then return name end
  return nil
end

local function release(f)
  if not f then return end
  -- A retired panel goes at once, never with a fade-out: its parts are torn down below, so a fade
  -- would only show an emptying frame. Any fade under way is completed first (the library's rule
  -- for a pooled frame), so the pooled frame carries no running fade into its next panel.
  NS.Compat.FadeFinish(f)
  f:Hide()
  f:ClearAllPoints()
  f:EnableMouse(false)
  f.__spec = nil
  f.__fadeAlpha = nil
  f.__attached = nil
  if f.panelID then Canvas.SetMouseoverTracked(f.panelID, nil, false) end
  -- Cleared only after the untrack above, which reads it. A pooled frame that kept `panelID` would
  -- name a record it no longer draws — harmless (Canvas:Render reassigns it) but misleading in a
  -- `/pm diagnostics` report.
  f.panelID = nil
  clearBackdrop(f)
  releaseAccents(f)
  releaseArt(f)
  NS.PanelLabel.Release(f)
  if NS.Unlock and NS.Unlock.StripOverlay then NS.Unlock:StripOverlay(f) end
  local name = poolName(f)
  if name then pool[name] = f end
end

-- How many frames are parked in the pool. A helper rather than `#pool` because the pool is keyed by
-- frame name, so it has no array part to take a length of.
function Canvas.PooledCount()
  local n = 0
  for _ in pairs(pool) do n = n + 1 end
  return n
end

-- ── Render ──────────────────────────────────────────────────────────────────────

local paint   -- defined below Canvas:Render, which is its first caller

-- Repaint one panel by id. Cheap and targeted: the drag path and every single-field edit come
-- through here, so moving a panel does not touch the other twenty-nine.
--
-- `inCombat` is optional. A combat transition passes the truth its event carries (see
-- RenderForCombat); every other caller omits it and the state is read through NS.Compat.InCombat.
function Canvas:Render(id, inCombat)
  local rec = NS.Registry:Get(id)
  if not rec then
    -- The record is gone: retire its frame rather than leaving it on screen. This is what makes a
    -- delete visible without a full rebuild.
    if active[id] then release(active[id]); active[id] = nil end
    return nil
  end
  return paint(rec, inCombat)
end

-- The body of a render, for a record that has already been looked up. Split out of Canvas:Render
-- so Canvas:Preview can paint a record that is not the stored one through the very same path: the
-- show ladder, the stand-down rung, the frame-name check and the unlock overlay all apply to a
-- preview exactly as they do to a render, so a previewed panel cannot look different from the one
-- the commit will draw.
function paint(rec, inCombat)
  local id = rec.id
  if inCombat == nil then inCombat = NS.Compat.InCombat() end
  local spec = Canvas.BuildSpec(rec, currentSettings(), inCombat)
  -- THE STAND-DOWN RUNG (slash-commands-§7). Hiding while the addon is stood down is enforced HERE,
  -- inside the one show decision every frame passes through, rather than by an imperative sweep of
  -- Hide() from core/LifecycleSetup.lua -- because a hidden frame comes back. A combat transition, a
  -- profile switch or a settings change re-renders the panel, and an addon that hid imperatively is
  -- visibly running again while it still claims to be off.
  --
  -- It sits in Render rather than in BuildSpec because BuildSpec is PURE -- record + settings +
  -- combat state in, spec out, no globals -- and the latch is none of those three. Putting it here
  -- keeps the whole of "what does this panel render as" unit-testable headlessly and still catches
  -- every path, because nothing shows a panel frame except this function.
  --
  -- It is NOT the same rung as `settings.enabled`, which BuildSpec already folds into `spec.shown`.
  -- That one answers the player's master switch; this one answers the latch, whose `perf` hold has
  -- nothing to do with the master switch at all.
  --
  -- The same rung also STRIPS THE UNLOCK OVERLAY, below. Unlock:Decorate shows an unlocked panel
  -- whatever spec.shown says (you cannot move a panel you cannot see) and arms drag on it, so if it
  -- ran here while the latch is down, its own f:Show() would undo the hide one line after applySpec
  -- made it. Read once, the latch picks which of the two overlay calls runs: stood down, the frame is
  -- stripped -- hidden, mouse-transparent, not movable -- and Decorate never runs. The session unlock
  -- state (NS.State.unlocked, unlockedPanels) is left alone, so NS.StandUp -> RenderAll decorates
  -- again from state as it is then (performance-§6), with no imperative lock in NS.StandDown.
  local down = NS.Lifecycle and NS.Lifecycle:IsDown()
  if down then spec.shown = false end
  local f = active[id]
  -- A frame can only ever answer to the name it was created with, so a frame holding the wrong name
  -- has to be retired and the one belonging to the right name brought in.
  --
  -- A rename no longer reaches this branch: the frame name is stamped at create and a rename leaves
  -- it alone, so a renamed panel keeps its frame and everything anchored to it stays attached. What
  -- is left is the genuine mismatch — an id whose record was replaced under it (a profile switch
  -- lands a different panel on the same id) — where swapping really is the right answer.
  --
  -- This is now the FALLBACK, for the per-id MSG.PANEL path. A full rebuild never reaches it with a
  -- mismatch: RenderAll releases every mismatched frame first (releaseMismatched), which is what keeps
  -- a profile switch that SWAPS names between ids from creating a second frame under one name.
  if f and f.__frameName ~= spec.frameName then
    release(f)
    active[id] = nil
    f = nil
  end
  if not f then
    f = acquire(spec.frameName)
    f.__frameName = spec.frameName
    active[id] = f
  end
  f.panelID = rec.id
  -- Attach to the target frame, if the record names one that exists (#13). After the stand-down
  -- rung, so a stood-down panel stays hidden whatever its target does, and before applySpec, which
  -- leaves an attached panel's size and anchors to it.
  if NS.PanelAttach then NS.PanelAttach.Prepare(f, spec, rec) end
  applySpec(f, spec)
  if down then
    if NS.Unlock and NS.Unlock.StripOverlay then NS.Unlock:StripOverlay(f) end
  elseif NS.Unlock and NS.Unlock.Decorate then
    NS.Unlock:Decorate(f, rec)
  end
  return f
end

-- Paint one panel as if `field` held `value`, WITHOUT storing it or saying so on the bus (#5). The
-- panel editor's sliders call this on every OnValueChanged of a drag, so the panel follows the
-- slider live; the one real write is NS.Registry:Set on release, and that write's MSG.PANEL repaints
-- from the record again. Nothing here is remembered: the next render of this id from any path draws
-- the stored record, which is the whole of the "revert" a preview needs.
--
-- The value is repaired by the field's own rule (NS.Registry.SanitizeField) first, and the copy is
-- built through Canvas.BuildSpec like any render, so the artwork fit, the accent bars and the border
-- follow a previewed size exactly as they will follow the committed one. A fresh shallow copy per
-- call rather than a reused scratch table, because the spec keeps references into the record it was
-- built from (f.__spec) and a scratch table rewritten under it would change a drawn panel's spec.
-- Returns the painted frame, or nil for an unknown id.
function Canvas:Preview(id, field, value)
  local rec = NS.Registry:Get(id)
  if not rec then return nil end
  local copy = {}
  for k, v in pairs(rec) do copy[k] = v end
  copy[field] = NS.Registry.SanitizeField(field, value)
  return paint(copy)
end

-- Rebuild the whole set: render every record, and retire any frame whose record no longer exists.
-- The structural path — a create, a delete, a rename or a master-switch flip. `inCombat` is optional
-- and handed to every Render unchanged (nil means "read it").
--
-- TWO PASSES, and the order is the point. Every frame that will not survive -- a retired id, or an id
-- whose record now wants a different frame name -- goes back to the pool BEFORE any id acquires one.
-- Resolving it one id at a time, as Render's own mismatch branch does, breaks when a profile switch
-- swaps names between ids: id 1 asks for the name still held by active[2], finds the pool empty, and
-- CreateFrame's a second frame under that global name, orphaning one on every switch.
local want = {}   -- panel id → the frame name its record wants; scratch, wiped on every call

-- Release every active frame whose id is gone or wants another name. Reads `want`, which the caller
-- has just filled; deleting the current key from `active` inside pairs() is legal in Lua.
local function releaseMismatched()
  for id, f in pairs(active) do
    if want[id] ~= f.__frameName then
      release(f)
      active[id] = nil
    end
  end
end

-- Refill `want` from the live record list in place, so a rebuild allocates nothing.
local function fillWant(records)
  for id in pairs(want) do want[id] = nil end
  for _, rec in ipairs(records) do want[rec.id] = NS.Registry.FrameName(rec) end
end

-- The render summary's second figure, built only once NS.DebugBuild is past the gate: how many of
-- the rendered panels the show ladder left visible. A plain function reference, never a closure
-- (see NS.DebugBuild). "rendered 4 panels, 0 shown" is the line that answers "my panels vanished"
-- -- visibility, the master switch or the stand-down rung hid them -- without a diagnostics run.
local function renderCounts()
  local shown = 0
  for _, f in pairs(active) do
    if f.__spec and f.__spec.shown then shown = shown + 1 end
  end
  return NS.Registry:Count(), shown
end

-- The stepped repaint's run (Canvas:RenderAllSoon below): its stepper, made on first use, and the
-- ids still to render (`queued` is nil until a run is prepared: prepareRun, below).
local stepper, queued
local queue = {}   -- reused run to run (wiped in place), so the caller's frame allocates nothing

function Canvas:RenderAll(inCombat)
  -- One frame repaints everything, so a stepped run still pending has nothing left to do.
  if stepper then stepper:Cancel() end
  queued = nil
  local records = NS.Registry:All()
  fillWant(records)
  releaseMismatched()
  for _, rec in ipairs(records) do Canvas:Render(rec.id, inCombat) end
  -- A panel attached to another panel drawn after it found no frame on its own turn (#13): one
  -- more look, for those panels alone, now that every frame exists.
  if NS.PanelAttach then NS.PanelAttach.Settle() end
  NS.DebugBuild("Canvas", "rendered %s panels, %s shown", renderCounts)
end

-- The stepped repaint (performance-§13: no frame the addon causes over 16 ms; 01_AUDIT, PanelMaster
-- fix 5, ranks 5 and 6). A repaint the player's own act causes -- a create, delete or rename, a
-- profile switch (MSG.PANELS), a General page setting (MSG.SETTINGS), an unlock -- went over every
-- panel in one frame: at 40 panels with artwork, 20-60 ms estimated in the client for a profile
-- switch and 15-30 ms for the first unlock (one overlay frame per panel). Above
-- C.RENDER_STEP_ABOVE panels it is now a LibKa0s-Stepper-1.0 run (core/StepperSetup.lua): nothing in
-- the caller's frame but the run's preparation, which reads the record list and retires the frames
-- that will not survive (the same two passes RenderAll makes, so a profile switch that swaps names
-- still orphans nothing); then each step renders up to C.RENDER_STEP_MAX panels within the step's
-- budget. A second request while one runs starts the run over from the record list. The panels are not protected
-- frames, so the run steps in combat too. At or under the threshold, with no Stepper, or with no
-- C_Timer.NewTimer, it is RenderAll.
--
-- What stays one frame, on purpose: the loading screen's repaint (PLAYER_ENTERING_WORLD, under the
-- loading screen), the stand-up and the stand-down (the latch's own edge, which must leave nothing
-- running), and the combat edges (RenderForCombat and Unlock's LockForCombat: the asked-for
-- visibility at the moment the fight starts or ends).
--
-- The run's preparation (prepareRun) is done in the caller's frame by Canvas:RenderAllSoon, never
-- left to the first step: until the mismatched frames are retired, `active` still maps the new
-- record list's ids to the old one's frames, and a per-id Canvas:Render in between (a PanelAttach
-- target hook, a MSG.PANEL) would find its name still active under another id and CreateFrame a
-- second frame under it (PL-R-PanelMaster review). It renders nothing, so the frame stays cheap.
local function prepareRun()
  local records = NS.Registry:All()
  fillWant(records)
  releaseMismatched()
  for i = #queue, 1, -1 do queue[i] = nil end
  for i, rec in ipairs(records) do queue[i] = rec.id end
  queued = 0
end

local function renderStep(budget)
  if not queued then prepareRun() end
  local clock = debugprofilestop
  local t0 = clock and clock()
  local done = 0
  while queued < #queue do
    queued = queued + 1
    Canvas:Render(queue[queued])
    done = done + 1
    if done >= C.RENDER_STEP_MAX then break end
    if t0 and clock() - t0 >= budget then break end
  end
  if queued < #queue then return false end
  queued = nil
  if NS.PanelAttach then NS.PanelAttach.Settle() end
  NS.DebugBuild("Canvas", "rendered %s panels, %s shown (stepped)", renderCounts)
  return true
end

--- A repaint of every panel, stepped above C.RENDER_STEP_ABOVE panels (see renderStep above).
--- Answers true when it was stepped, false when it repainted at once.
function Canvas:RenderAllSoon()
  if NS.Registry:Count() > C.RENDER_STEP_ABOVE then
    if stepper == nil then
      stepper = NS.NewStepper and NS.NewStepper({
        name = "PanelMaster repaint", combat = "run", step = renderStep,
      }) or false
    end
    if stepper then
      prepareRun()   -- a run under way starts over from the record list
      if stepper:IsRunning() or stepper:Start() then return true end
    end
  end
  Canvas:RenderAll()
  return false
end

-- Published for tests/perf.lua, which measures one step at a time.
Canvas.__renderStep = renderStep

-- Repaint on a combat transition, and ONLY when the general-visibility setting is one of the two
-- that depend on it (options-ui-§15). `Always` and `Never` answer the same thing in and out of
-- combat, so the common case costs one table read per pull instead of a full RenderAll.
--
-- Returns whether it repainted, which is the part a headless test can see: the alternative is a
-- case that asserts on frame state and passes for the wrong reason when nothing was drawn at all.
--
-- `inCombat` is the transition's own truth, passed by the REGEN handlers (core/PanelMaster.lua):
-- at PLAYER_REGEN_DISABLED no combat API reliably reads true yet, so the event is the answer.
function Canvas:RenderForCombat(inCombat)
  local mode = currentSettings().visibility
  if mode ~= "inCombat" and mode ~= "outOfCombat" then return false end
  -- The combat edge, logged only when the renderer acts on it (debug-logging-§8: an edge the addon
  -- does not react to needs no line), so "Always" stays silent across a whole dungeon of pulls.
  NS.Debug("Canvas", "combat %s: repainting for visibility '%s'", inCombat and "entered" or "left", mode)
  Canvas:RenderAll(inCombat)
  return true
end

-- The frame currently showing a given panel, or nil. Unlock mode needs it to attach drag handles;
-- the tests use it to assert that a record really produced a frame.
function Canvas:FrameFor(id)
  return active[id]
end

-- ── Bus wiring ──────────────────────────────────────────────────────────────────
-- Registered on this module's OWN AceEvent target, never on the shared bus-as-self: CallbackHandler
-- keys callbacks by (message, target), so two consumers sharing a target silently clobber each other
-- (architecture-§4).
--
-- Every name below is the SENDER's published constant, never a literal. modules/Registry.lua loads
-- before this file and settings/Schema.lua after it, but Enable() runs at OnEnable — long after the
-- whole TOC has loaded — so all three resolve at call time and the load order does not bear on it.
-- A literal here would let a sender rename its message and leave this receiver silently deaf, which
-- is the failure the constants exist to make impossible.
function Canvas:Enable()
  if Canvas.__ev then return end
  local ev = NS.NewBusTarget()
  if not ev then return end
  Canvas.__ev = ev
  -- Both structural messages through the stepped repaint (Canvas:RenderAllSoon): the player's own act.
  ev:RegisterMessage(NS.Registry.MSG.PANELS, function() Canvas:RenderAllSoon() end)
  ev:RegisterMessage(NS.Registry.MSG.PANEL, function(_, id) Canvas:Render(id) end)
  ev:RegisterMessage(NS.Schema.MSG.SETTINGS, function() Canvas:RenderAllSoon() end)
end

-- The other half of the seam, and the reason Enable's guard is on `__ev` rather than on a boolean:
-- the renderer's three subscriptions are ACTUALLY UNREGISTERED when the addon stands down, never
-- gated (slash-commands-§7, anti-pattern #85). A handler that early-returns has not stopped
-- watching, it has stopped reacting, and it still pays the dispatch every time the message goes out.
--
-- The TARGET goes with them. NS.NewBusTarget() hands back a fresh AceEvent-embedded table each call,
-- so dropping this one and taking a new one on the next Enable costs one table and removes the whole
-- question of whether a stale target is still keyed in CallbackHandler.
--
-- Called only from NS.StandDown (core/LifecycleSetup.lua), which the latch calls on the edge.
function Canvas:Disable()
  local ev = Canvas.__ev
  if not ev then return false end
  Canvas.__ev = nil
  if ev.UnregisterAllMessages then ev:UnregisterAllMessages() end
  return true
end
