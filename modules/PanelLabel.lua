local _, NS = ...

-- modules/PanelLabel.lua — a panel's optional text label (#2): its spec and its paint.
--
-- A label is one line of text drawn inside a panel, styled and placed independently of the panel
-- itself: its own face, size, outline, shadow and color (with the class-color companion every panel
-- color has), anchored at one of the nine points with an offset. Its fields are ordinary panel
-- fields (core/Constants.lua's C.PANEL_TEMPLATE, C.PANEL_FIELD_TYPE and C.PANEL_FIELD_ORDER), so the
-- CLI, `/pm panel <name>`, copy-settings and profiles carry them with no code here.
--
-- A FILE OF ITS OWN rather than more of modules/Canvas.lua, which is already in the 1000-1500 band
-- (layout-§1). The renderer calls the three functions below at call time, from its spec builder,
-- its applySpec and its release; this file reaches nothing of Canvas's.
--
-- What the label is NOT:
--   * interactive. Its frame takes no mouse, and a FontString takes none, so a panel stays exactly as
--     click-through as it was. Unlock mode makes the PANEL take the drag, never this.
--   * skinned. A panel is the player's content (the owner's U-23, 2026-11-20): no skin restyles its
--     face, color or shadow. Every value here comes from the record or a named constant.
--   * named. No global FontString name: the panel frame's own name is the anchor contract, and a
--     second public name would be a promise with nothing behind it (the batch's ruling on #2).
--   * dynamic. The text is drawn as typed, with no tokens expanded.

NS.PanelLabel = NS.PanelLabel or {}
local L = NS.PanelLabel
local C = NS.Constants
local Util = NS.Util

-- How the text justifies inside its one-line box, from the anchor point: a label pinned to a left
-- corner or edge reads from that edge, a right one ends on it, and anything else is centered.
local function justifyFor(point)
  if point:find("LEFT", 1, true) then return "LEFT" end
  if point:find("RIGHT", 1, true) then return "RIGHT" end
  return "CENTER"
end

-- The width of the label's one-line box: the panel's width less the room the horizontal offset has
-- taken, so text that would run past the panel truncates (with the client's ellipsis) instead of
-- spilling over the panel's edge. A centered box loses the offset on both sides. Never below 1,
-- because a zero-width FontString draws its whole text unclipped.
local function boxWidth(panelWidth, point, x)
  local w = tonumber(panelWidth) or 0
  local used = math.abs(x)
  if justifyFor(point) == "CENTER" then used = used * 2 end
  return math.max(1, w - used)
end

--- The label half of a panel spec: everything the paint needs, read and repaired from the record.
--- PURE, like Canvas.BuildSpec, which calls it: the face stays a NAME here and is resolved to a
--- path at paint time (NS.Compat.FetchFont), where LibSharedMedia is read.
---
--- `shown` is false while the switch is off AND while the text is empty: an empty label is no label,
--- and nothing is built for it.
function L.BuildSpec(rec, panelWidth)
  if type(rec) ~= "table" then return nil end
  local t = C.PANEL_TEMPLATE
  local text = type(rec.labelText) == "string" and rec.labelText or t.labelText
  local point = Util.IsPoint(rec.labelPoint) and rec.labelPoint or t.labelPoint
  local x = Util.Clamp(rec.labelX, C.MIN_LABEL_OFFSET, C.MAX_LABEL_OFFSET, t.labelX)
  local y = Util.Clamp(rec.labelY, C.MIN_LABEL_OFFSET, C.MAX_LABEL_OFFSET, t.labelY)
  local outline = NS.Registry.EnumMatch("labelOutline", rec.labelOutline) or t.labelOutline
  return {
    shown    = rec.labelEnabled == true and text ~= "",
    text     = text,
    font     = (type(rec.labelFont) == "string" and rec.labelFont ~= "") and rec.labelFont
               or t.labelFont,
    size     = Util.Clamp(rec.labelFontSize, C.MIN_LABEL_FONT_SIZE, C.MAX_LABEL_FONT_SIZE,
                 t.labelFontSize),
    flags    = C.LABEL_OUTLINE_FLAGS[outline],
    shadow   = rec.labelShadow == true,
    -- Through the shared resolver, so class color is the one C.COLOR_FIELDS row and nothing here.
    color    = Util.ResolveColor(rec, "labelColor"),
    point    = point,
    x        = x,
    y        = y,
    justifyH = justifyFor(point),
    width    = boxWidth(panelWidth, point, x),
  }
end

-- The label's frame, built on the first paint that shows one and kept after, the same lazy bargain
-- as the accent bar's border: most panels never carry a label and never pay for the frame.
--
-- A CHILD FRAME rather than a FontString on the panel itself, for the reason the fill and the border
-- have one: a child frame always draws above its parent's regions, so text on the panel would sit
-- under every one of them. Its own rung (C.LAYERS.LEVEL.LABEL) puts it above the artwork and the
-- accent bar and under the unlock overlay. Still a child, so it inherits the panel's strata and its
-- alpha, which is why there is no separate label opacity: the mouseover fade fades it for free.
local function ensureFrame(f)
  local lf = f.labelFrame
  if lf then return lf end
  lf = CreateFrame("Frame", nil, f)
  lf:EnableMouse(false)
  lf:SetAllPoints(f)
  lf.text = lf:CreateFontString(nil, "OVERLAY")
  -- One line, truncated. Overflow was the issue's open question and the batch settled it: no wrap.
  lf.text:SetWordWrap(false)
  f.labelFrame = lf
  return lf
end

-- Whether `fs` took the face. Only an error or an explicit `false` is a refusal: a client that
-- answers SetFont with nothing (the case LibKa0s' OptionsMedia setFace allows for) has set it.
-- Treating that nil as a failure would draw every label in the fallback face whatever the player
-- picked. No GetFont read-back: the client may hand the path back normalized, and a mismatch there
-- would be the same wrong fallback.
local function setFace(fs, path, size, flags)
  local ok, set = pcall(fs.SetFont, fs, path, size, flags)
  return ok and set ~= false
end

--- Paint `spec.label` onto panel frame `f`. Idempotent, like applySpec, which calls it after the
--- artwork. A spec that shows no label hides a frame that exists and builds none that does not.
function L.Apply(f, spec)
  local s = spec and spec.label
  if not (s and s.shown) then
    L.Release(f)
    return
  end
  local lf = ensureFrame(f)
  -- Re-asserted on every paint, because the base moves whenever the player changes the level.
  lf:SetFrameLevel((f:GetFrameLevel() or 0) + C.LAYERS.LEVEL.LABEL)

  local fs = lf.text
  -- SetFont answers false for a file the client cannot load, and the text then draws nothing; the
  -- client's own face is the last rung, as it is for the debug console's font.
  if not setFace(fs, NS.Compat.FetchFont(s.font), s.size, s.flags) then
    fs:SetFont(C.FONT_FALLBACK, s.size, s.flags)
  end
  local c = s.color
  fs:SetTextColor(c[1], c[2], c[3], c[4])
  if s.shadow then
    local o, sc = C.LABEL_SHADOW_OFFSET, C.LABEL_SHADOW_COLOR
    fs:SetShadowOffset(o, -o)
    fs:SetShadowColor(sc[1], sc[2], sc[3], sc[4])
  else
    fs:SetShadowOffset(0, 0)
  end
  fs:SetJustifyH(s.justifyH)
  fs:ClearAllPoints()
  -- The same point on the label and on the panel, so TOPLEFT is the panel's top-left corner and the
  -- offsets read as an inset from it.
  fs:SetPoint(s.point, lf, s.point, s.x, s.y)
  fs:SetWidth(s.width)
  fs:SetText(s.text)
  lf:Show()
end

--- Make a panel frame's label inert: hidden, with no text. Called from Apply for a spec with no label
--- and from the renderer's release, because a pooled frame that kept its text would show the
--- previous panel's label the moment anything showed it.
function L.Release(f)
  local lf = f and f.labelFrame
  if not lf then return end
  lf:Hide()
  lf.text:SetText("")
end
