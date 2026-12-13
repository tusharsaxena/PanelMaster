-- tests/test_label.lua — a panel's optional text label (#2): its fields, their repair, the CLI, the
-- spec modules/PanelLabel.lua builds, and the paint it makes on a panel frame.

local T = _G.PM_TEST
local NS, mocks = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local R, Canvas, C = NS.Registry, NS.Canvas, NS.Constants
local Label = NS.PanelLabel

local FIELDS = { "labelEnabled", "labelText", "labelFont", "labelFontSize", "labelColor",
                 "labelClassColor", "labelOutline", "labelShadow", "labelPoint", "labelX", "labelY" }

local function fresh()
  mocks.__inCombat = false
  NS.Unlock:SetUnlocked(false)
  R:DeleteAll()
  Canvas:RenderAll()
end

-- Run `fn` with a LibSharedMedia that knows `fonts` (name -> path), then put the absent one back.
local function withFonts(fonts, fn)
  local saved = mocks.__libs["LibSharedMedia-3.0"]
  local names = {}
  for name in pairs(fonts) do names[#names + 1] = name end
  table.sort(names)
  mocks.__libs["LibSharedMedia-3.0"] = {
    Fetch = function(_, kind, name) return kind == "font" and fonts[name] or nil end,
    List = function(_, kind) return kind == "font" and names or {} end,
  }
  local ok, err = pcall(fn)
  mocks.__libs["LibSharedMedia-3.0"] = saved
  if not ok then error(err, 0) end
end

-- ── The record ───────────────────────────────────────────────────────────────────────────────

test("Label: every field is in the template, typed, and in the dump order", function()
  local inOrder = {}
  for _, f in ipairs(C.PANEL_FIELD_ORDER) do inOrder[f] = true end
  for _, field in ipairs(FIELDS) do
    assertTrue(C.PANEL_TEMPLATE[field] ~= nil, field .. " has no template default")
    assertTrue(C.PANEL_FIELD_TYPE[field] ~= nil, field .. " has no declared type")
    assertTrue(inOrder[field], field .. " missing from PANEL_FIELD_ORDER")
  end
end)

test("Label: OFF and empty by default, so no existing panel changes on upgrade", function()
  assertFalse(C.PANEL_TEMPLATE.labelEnabled)
  assertEqual(C.PANEL_TEMPLATE.labelText, "")
  local rec = R.Sanitize({ name = "Old" })
  assertFalse(rec.labelEnabled)
  assertEqual(rec.labelText, "")
  assertEqual(rec.labelPoint, "CENTER")
end)

test("Label: class color is one C.COLOR_FIELDS row, declared as the player's", function()
  assertEqual(C.COLOR_FIELDS.labelColor, "labelClassColor")
  assertEqual(C.COLOR_CLASS_SOURCE.labelColor, "player")
end)

test("Label: the face is a LibSharedMedia font, with a fallback name and a fallback path", function()
  assertEqual(C.PANEL_FIELD_MEDIA.labelFont, "font")
  assertEqual(type(C.MEDIA_FALLBACK.font), "string")
  assertEqual(type(C.FONT_FALLBACK), "string")
  assertEqual(C.PANEL_TEMPLATE.labelFont, C.MEDIA_FALLBACK.font)
end)

test("Label: Sanitize clamps the size and offsets to the named bounds", function()
  local rec = R.Sanitize({ labelFontSize = 999, labelX = -9999, labelY = 9999 })
  assertEqual(rec.labelFontSize, C.MAX_LABEL_FONT_SIZE)
  assertEqual(rec.labelX, C.MIN_LABEL_OFFSET)
  assertEqual(rec.labelY, C.MAX_LABEL_OFFSET)
  rec = R.Sanitize({ labelFontSize = 1 })
  assertEqual(rec.labelFontSize, C.MIN_LABEL_FONT_SIZE)
end)

test("Label: Sanitize snaps junk outline, point and font back to the template", function()
  local rec = R.Sanitize({ labelOutline = "GLOW", labelPoint = "MIDDLE", labelFont = "" })
  assertEqual(rec.labelOutline, C.PANEL_TEMPLATE.labelOutline)
  assertEqual(rec.labelPoint, C.PANEL_TEMPLATE.labelPoint)
  assertEqual(rec.labelFont, C.PANEL_TEMPLATE.labelFont)
  assertEqual(R.Sanitize({ labelOutline = "thickoutline" }).labelOutline, "THICKOUTLINE")
end)

test("Label: the text keeps an empty string and folds line breaks to spaces", function()
  assertEqual(R.SanitizeField("labelText", ""), "")
  assertEqual(R.SanitizeField("labelText", 42), "")
  assertEqual(R.SanitizeField("labelText", "Damage\nMeter\t1"), "Damage Meter 1")
end)

test("Label: the text is held to C.MAX_LABEL_TEXT without cutting a character in half", function()
  local long = ("a"):rep(C.MAX_LABEL_TEXT + 10)
  assertEqual(#R.SanitizeField("labelText", long), C.MAX_LABEL_TEXT)
  -- "é" is two bytes; a cut that lands between them drops the half.
  local accented = ("a"):rep(C.MAX_LABEL_TEXT - 1) .. "\195\169"
  local cut = R.SanitizeField("labelText", accented)
  assertEqual(cut, ("a"):rep(C.MAX_LABEL_TEXT - 1))
  local fits = ("a"):rep(C.MAX_LABEL_TEXT - 2) .. "\195\169"
  assertEqual(R.SanitizeField("labelText", fits), fits)
end)

-- ── The CLI ──────────────────────────────────────────────────────────────────────────────────

test("Label CLI: labelText takes the rest of the line as its value, no quoting", function()
  fresh()
  local rec = R:New("Chat")
  NS.Slash:OnSlash("panel Chat labelText Damage Meter")
  assertEqual(R:Get(rec.id).labelText, "Damage Meter")
end)

test("Label CLI: the switch, the outline and the point coerce like every other field", function()
  fresh()
  local rec = R:New("Chat")
  NS.Slash:OnSlash("panel Chat labelEnabled on")
  NS.Slash:OnSlash("panel Chat labelOutline thickoutline")
  NS.Slash:OnSlash("panel Chat labelPoint topleft")
  local live = R:Get(rec.id)
  assertTrue(live.labelEnabled)
  assertEqual(live.labelOutline, "THICKOUTLINE")
  assertEqual(live.labelPoint, "TOPLEFT")
  local ok = R:Set(rec.id, "labelOutline", "GLOW")
  assertFalse(ok, "an unknown outline token was stored")
end)

test("Label CLI: an unknown font is refused naming the live font list", function()
  fresh()
  local rec = R:New("Chat")
  withFonts({ ["Friz Quadrata TT"] = "Fonts\\FRIZQT__.TTF", Morpheus = "Fonts\\MORPHEUS.TTF" },
    function()
      local ok, why = R:Set(rec.id, "labelFont", "Comic Sans")
      assertFalse(ok)
      assertTrue(tostring(why):find("unknown font", 1, true) ~= nil, tostring(why))
      assertTrue(tostring(why):find("Morpheus", 1, true) ~= nil, tostring(why))
      assertTrue((R:Set(rec.id, "labelFont", "morpheus")))
      assertEqual(R:Get(rec.id).labelFont, "Morpheus")
    end)
end)

test("Label CLI: copy-settings carries the label to another panel", function()
  fresh()
  local source = R:New("Source", { labelEnabled = true, labelText = "Loot", labelPoint = "TOP" })
  local target = R:New("Target")
  assertTrue((R:CopyFrom(target.id, source.id)))
  local t = R:Get(target.id)
  assertTrue(t.labelEnabled)
  assertEqual(t.labelText, "Loot")
  assertEqual(t.labelPoint, "TOP")
end)

-- ── Media ────────────────────────────────────────────────────────────────────────────────────

test("Compat.FetchFont: no LibSharedMedia draws in the client's own face", function()
  assertEqual(NS.Compat.FetchFont("Morpheus"), C.FONT_FALLBACK)
  assertEqual(NS.Compat.FetchMedia("font", "Morpheus"), C.FONT_FALLBACK)
end)

test("Compat.FetchFont: a name that no longer resolves falls to the fallback face, never nil", function()
  withFonts({ ["Friz Quadrata TT"] = "Fonts\\FRIZ.TTF", Morpheus = "Fonts\\MORPHEUS.TTF" },
    function()
      assertEqual(NS.Compat.FetchFont("Morpheus"), "Fonts\\MORPHEUS.TTF")
      assertEqual(NS.Compat.FetchFont("Gone"), "Fonts\\FRIZ.TTF")
      assertEqual(NS.Compat.FetchFont("None"), "Fonts\\FRIZ.TTF")
    end)
  withFonts({}, function()
    assertEqual(NS.Compat.FetchFont("Gone"), C.FONT_FALLBACK)
  end)
end)

test("Compat.MediaList: a font list carries no None and no Solid, and always the fallback face", function()
  local list = NS.Compat.MediaList("font")
  assertEqual(#list, 1)
  assertEqual(list[1], C.MEDIA_FALLBACK.font)
  withFonts({ Morpheus = "Fonts\\MORPHEUS.TTF" }, function()
    local names = NS.Compat.MediaList("font")
    local seen = {}
    for _, n in ipairs(names) do seen[n] = true end
    assertTrue(seen.Morpheus)
    assertTrue(seen[C.MEDIA_FALLBACK.font])
    assertNil(seen[C.NONE_MEDIA_NAME])
    assertNil(seen[C.SOLID_MEDIA_NAME])
  end)
end)

-- ── The spec ─────────────────────────────────────────────────────────────────────────────────

test("Label spec: hidden while off, and while on with no text", function()
  assertFalse(Label.BuildSpec({ labelEnabled = false, labelText = "Hi" }, 200).shown)
  assertFalse(Label.BuildSpec({ labelEnabled = true, labelText = "" }, 200).shown)
  assertTrue(Label.BuildSpec({ labelEnabled = true, labelText = "Hi" }, 200).shown)
end)

test("Label spec: the outline token maps to the client's flags, NONE to the empty string", function()
  assertEqual(Label.BuildSpec({ labelOutline = "NONE" }, 200).flags, "")
  assertEqual(Label.BuildSpec({ labelOutline = "OUTLINE" }, 200).flags, "OUTLINE")
  assertEqual(Label.BuildSpec({ labelOutline = "THICKOUTLINE" }, 200).flags, "THICKOUTLINE")
  assertEqual(Label.BuildSpec({ labelOutline = "junk" }, 200).flags, "OUTLINE")
end)

test("Label spec: justification follows the anchor point", function()
  assertEqual(Label.BuildSpec({ labelPoint = "TOPLEFT" }, 200).justifyH, "LEFT")
  assertEqual(Label.BuildSpec({ labelPoint = "RIGHT" }, 200).justifyH, "RIGHT")
  assertEqual(Label.BuildSpec({ labelPoint = "BOTTOM" }, 200).justifyH, "CENTER")
end)

test("Label spec: the one-line box is the panel's width less the offset, never below 1", function()
  assertEqual(Label.BuildSpec({ labelPoint = "LEFT", labelX = 10 }, 200).width, 190)
  assertEqual(Label.BuildSpec({ labelPoint = "CENTER", labelX = -10 }, 200).width, 180)
  assertEqual(Label.BuildSpec({ labelPoint = "LEFT", labelX = 500 }, 200).width, 1)
end)

test("Label spec: the color resolves through the shared resolver, class color included", function()
  local s = Label.BuildSpec({ labelColor = { 0.2, 0.4, 0.6, 0.5 } }, 200)
  assertEqual(s.color[1], 0.2)
  assertEqual(s.color[4], 0.5)
  assertTrue(Canvas.BuildSpec({ labelEnabled = true, labelText = "x" }, {}).label.shown,
    "Canvas.BuildSpec does not carry the label half")
end)

-- ── The paint ────────────────────────────────────────────────────────────────────────────────

test("Label paint: a panel with no label builds no label frame", function()
  fresh()
  local rec = R:New("Plain")
  assertNil(Canvas:FrameFor(rec.id).labelFrame)
end)

test("Label paint: draws the text with its face, size, outline, color and anchor", function()
  fresh()
  local rec = R:New("Named", { labelEnabled = true, labelText = "Damage Meter", labelFontSize = 18,
    labelOutline = "THICKOUTLINE", labelColor = { 1, 0.5, 0, 1 }, labelPoint = "TOPLEFT",
    labelX = 6, labelY = -4 })
  local f = Canvas:FrameFor(rec.id)
  local lf = assert(f.labelFrame, "no label frame was built")
  local fs = lf.text
  assertTrue(lf:IsShown())
  assertEqual(fs:GetText(), "Damage Meter")
  assertEqual(fs.__font.path, C.FONT_FALLBACK)
  assertEqual(fs.__font.size, 18)
  assertEqual(fs.__font.flags, "THICKOUTLINE")
  assertEqual(fs.__textColor[2], 0.5)
  assertEqual(fs.__justifyH, "LEFT")
  assertFalse(fs.__wordWrap, "the label wraps, so long text runs past the panel")
  local point, relTo, relPoint, x, y = fs:GetPoint(1)
  assertEqual(point, "TOPLEFT")
  assertTrue(relTo == lf, "the label is not anchored to its own frame over the panel")
  assertEqual(relPoint, "TOPLEFT")
  assertEqual(x, 6)
  assertEqual(y, -4)
end)

test("Label paint: the label never takes the mouse, so the panel stays click-through", function()
  fresh()
  local rec = R:New("Clicky", { labelEnabled = true, labelText = "x" })
  local f = Canvas:FrameFor(rec.id)
  assertFalse(f.labelFrame:IsMouseEnabled())
  assertFalse(f:IsMouseEnabled())
end)

test("Label paint: the shadow toggle draws a one-pixel shadow, and off clears it", function()
  fresh()
  local rec = R:New("Shady", { labelEnabled = true, labelText = "x", labelShadow = true })
  local fs = Canvas:FrameFor(rec.id).labelFrame.text
  assertEqual(fs.__shadowOffset[1], C.LABEL_SHADOW_OFFSET)
  assertEqual(fs.__shadowOffset[2], -C.LABEL_SHADOW_OFFSET)
  R:Set(rec.id, "labelShadow", false)
  fs = Canvas:FrameFor(rec.id).labelFrame.text
  assertEqual(fs.__shadowOffset[1], 0)
end)

test("Label paint: the label sits on its own rung, above the art and under the unlock overlay", function()
  local L = C.LAYERS.LEVEL
  assertTrue(L.LABEL > L.ART_ABOVE_ALL)
  assertTrue(L.LABEL < L.UNLOCK)
  fresh()
  local rec = R:New("Rung", { labelEnabled = true, labelText = "x", level = 2 })
  local f = Canvas:FrameFor(rec.id)
  assertEqual(f.labelFrame:GetFrameLevel(), f:GetFrameLevel() + L.LABEL)
end)

test("Label paint: switching it off hides the frame and drops the text", function()
  fresh()
  local rec = R:New("Toggle", { labelEnabled = true, labelText = "Hello" })
  R:Set(rec.id, "labelEnabled", false)
  local lf = Canvas:FrameFor(rec.id).labelFrame
  assertFalse(lf:IsShown())
  assertEqual(lf.text:GetText(), "")
end)

test("Label paint: a released frame keeps no label for the next panel to show", function()
  fresh()
  local rec = R:New("Gone", { labelEnabled = true, labelText = "Old words" })
  local f = Canvas:FrameFor(rec.id)
  R:Delete(rec.id)
  assertFalse(f.labelFrame:IsShown())
  assertEqual(f.labelFrame.text:GetText(), "")
end)

test("Label paint: a face the client cannot load falls back to its own", function()
  fresh()
  local rec = R:New("Broken", { labelEnabled = true, labelText = "x" })
  local fs = Canvas:FrameFor(rec.id).labelFrame.text
  local calls = 0
  rawset(fs, "SetFont", function(_, path, size, flags)
    calls = calls + 1
    fs.__font = { path = path, size = size, flags = flags }
    return calls > 1
  end)
  R:Set(rec.id, "labelFontSize", 20)
  assertEqual(fs.__font.path, C.FONT_FALLBACK)
  assertEqual(fs.__font.size, 20)
end)

-- PM-REV: a client may answer SetFont with nothing at all (LibKa0s' own setFace allows for it). That
-- is not a refusal: the face the player picked must stay, not be swapped for the fallback.
test("Label paint: a SetFont that answers nothing keeps the picked face", function()
  fresh()
  local PICKED = "Interface\\AddOns\\SomePack\\Picked.ttf"
  local fetch = NS.Compat.FetchFont
  NS.Compat.FetchFont = function() return PICKED end
  local ok, err = pcall(function()
    local rec = R:New("Quiet", { labelEnabled = true, labelText = "x" })
    local fs = Canvas:FrameFor(rec.id).labelFrame.text
    local paths = {}
    rawset(fs, "SetFont", function(_, path, size, flags)
      paths[#paths + 1] = path
      fs.__font = { path = path, size = size, flags = flags }
    end)
    R:Set(rec.id, "labelFontSize", 18)
    assertTrue(#paths > 0, "the label was not painted")
    for _, p in ipairs(paths) do
      assertEqual(p, PICKED, "a nil answer was taken for a refusal and the fallback was set")
    end
    assertEqual(fs.__font.path, PICKED)
  end)
  NS.Compat.FetchFont = fetch
  if not ok then error(err, 0) end
end)

test("Label paint: a SetFont that raises falls back instead of breaking the paint", function()
  fresh()
  local rec = R:New("Raises", { labelEnabled = true, labelText = "x" })
  local fs = Canvas:FrameFor(rec.id).labelFrame.text
  local calls = 0
  rawset(fs, "SetFont", function(_, path, size, flags)
    calls = calls + 1
    if calls == 1 then error("cannot open font") end
    fs.__font = { path = path, size = size, flags = flags }
    return true
  end)
  R:Set(rec.id, "labelFontSize", 16)
  assertEqual(fs.__font.path, C.FONT_FALLBACK)
  assertEqual(fs.__font.size, 16)
end)
