local _, NS = ...

-- settings/PanelEditorWords.lua — the Panels editor's unit, default and "Needs ..." words, and when a row grays.
--
-- One home for the two things options-ui-§32 asks of every row on the page, so no tab types them out:
--
--   E.RowTooltip(field, words)  the row's own words, then "Default: <value>.", then its one tail:
--                               "Needs <row>." or "Multiplied by Master ...". The default is READ from
--                               C.PANEL_TEMPLATE, so a changed default changes its sentence.
--   E.UNREAD                    named questions about a panel record: is this group of rows doing
--                               nothing right now? The tabs gray by them; a grayed row keeps its value.
--
-- The rows the library composes (options-ui-§16) say their default and tail through the composer's
-- `defaults` and `needs`; only the rows this addon adds to a composed block come through here.
--
-- Reads core/Constants.lua at file load and the other editor files at call time, so any order among
-- the settings/PanelEditor*.lua files works.

NS.PanelEditor = NS.PanelEditor or {}
local E = NS.PanelEditor
local C = NS.Constants

-- Field → its unit. "%" also makes the slider read a percent (options-ui-§33); the stored value stays
-- 0 to 1, and so does what `/pm panel` prints.
E.UNIT = {
  width = "px", height = "px", x = "px", y = "px",
  padLeft = "px", padRight = "px", padTop = "px", padBottom = "px",
  borderOffset = "px", accentThickness = "px", accentOffset = "px", accentBorderOffset = "px",
  artX = "px", artY = "px", labelX = "px", labelY = "px",
  alpha = "%", mouseoverAlpha = "%", artAlpha = "%",
  mouseoverFadeIn = "seconds", mouseoverFadeOut = "seconds",
}

-- Field → the option list whose label a dropdown shows for the stored token.
local OPTIONS = {
  visibility = C.PANEL_VISIBILITY_OPTIONS,
  artFill = C.ART_FILL_OPTIONS, artRotation = C.ART_ROTATION_OPTIONS,
  artLayer = C.ART_LAYER_OPTIONS, artBlend = C.ART_BLEND_OPTIONS,
}

-- Field → the sentence that closes its tooltip (options-ui-§21: *Dependent rows*, *Rows a Master row
-- multiplies*). Every parent here is on the row's own tab, so none carries a location.
local TAIL = {
  alpha          = "Multiplied by Master opacity on the General page > Master controls.",
  scale          = "Multiplied by Master scale on the General page > Master controls.",
  mouseoverAlpha = "Needs Fade unless hovered.",
  mouseoverFadeIn = "Needs Fade unless hovered.",
  mouseoverFadeOut = "Needs Fade unless hovered.",
}
for _, field in ipairs({ "padLeft", "padRight", "padTop", "padBottom" }) do
  TAIL[field] = "Needs Target frame."
end
for _, field in ipairs({ "accentEdges", "accentThickness", "accentOffset", "accentBorderOffset" }) do
  TAIL[field] = "Needs Enable accent bar."
end
for _, field in ipairs({ "artCustomPath", "artFill", "artScale", "artPoint", "artLayer", "artX", "artY", "artRotation",
                         "artFlipH", "artFlipV", "artAlpha", "artBlend", "artColor", "artClassColor",
                         "artDesaturate" }) do
  TAIL[field] = "Needs Artwork."
end
for _, field in ipairs({ "labelText", "labelPoint", "labelX", "labelY" }) do
  TAIL[field] = "Needs Enable label."
end

--- A number with at most two decimals and no trailing zeros, and its unit.
local function numberWords(n, unit)
  if unit == "%" then n = n * 100 end
  local text = ("%.2f"):format(n):gsub("0+$", ""):gsub("%.$", "")
  if unit == nil then return text end
  return unit == "%" and (text .. "%") or (text .. " " .. unit)
end

--- What the row for `field` calls `value` (its template default when omitted), or nil for a value no
--- sentence can carry, which is a color.
function E.DefaultWords(field, value)
  if value == nil then value = C.PANEL_TEMPLATE[field] end
  if type(value) == "boolean" then return value and "on" or "off" end
  for _, option in ipairs(OPTIONS[field] or {}) do
    if option.value == value then return option.label end
  end
  if type(value) == "number" then return numberWords(value, E.UNIT[field]) end
  if value == "" then return "empty" end
  return type(value) == "string" and value or nil
end

--- `words`, then the default of `field`, then its tail (options-ui-§32's order). `value` says the
--- default of a control that is not one whole field: a session switch, or one edge of the edge set.
function E.RowTooltip(field, words, value)
  local default, tail = E.DefaultWords(field, value), TAIL[field]
  if default then words = words .. " Default: " .. default .. "." end
  if tail then words = words .. " " .. tail end
  return words
end

-- ── What nothing reads right now ────────────────────────────────────────────────
-- Each answers for the LIVE record. A fill that covers the panel has no room to move the art in, and
-- Stretch has no size of its own to scale (modules/ArtworkGeometry.lua).
local COVERS = { STRETCH = true, FILL = true, TILE = true }

local function noArtwork(rec) return rec.artTexture == C.ARTWORK_NONE end

E.UNREAD = {
  fade     = function(rec) return not rec.mouseover end,
  accent   = function(rec) return not rec.accentEnabled end,
  label    = function(rec) return not rec.labelEnabled end,
  attach   = function(rec) return not E.IsAttached(rec.id) end,
  geometry = function(rec) return E.IsAttached(rec.id) end,
  artwork  = noArtwork,
  artPath  = function(rec) return rec.artTexture ~= C.ARTWORK_CUSTOM end,
  artScale = function(rec) return noArtwork(rec) or rec.artFill == "STRETCH" end,
  artPlace = function(rec) return noArtwork(rec) or COVERS[rec.artFill] == true end,
}
