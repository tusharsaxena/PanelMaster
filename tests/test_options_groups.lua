-- tests/test_options_groups.lua — the `options-ui-§16` gate over the Panels page.
--
-- WHAT IT PROVES. That `settings/PanelEditorTabs.lua` types out none of `options-ui-§16`'s border, bar
-- or font blocks; that the three blocks it draws are composed through LibKa0s-Options' record-backed
-- arm (`spec.bind`, PanelMaster#48); and that `docs/ARCHITECTURE.md` ▸ `## Documented deviations`
-- carries no `options-ui-§16` row. Below those three gates sits what the composed blocks ARE, control
-- by control.
--
-- WHY IT EXISTS. `options-ui-§16` says the border, bar and font blocks are COMPOSED — the library
-- emits each from one declaration, and a hand-written copy is anti-pattern #73. Until LibKa0s v1.31.0
-- the composers emitted path-keyed schema rows only, the Panels page edits registry RECORDS, and the
-- three blocks were typed out under three ratified register rows that this file used to hold to the
-- code. OptionsCompose minor 4 added the record-backed arm, the blocks compose, and the rows retired
-- on 2026-09-12. What can rot now is a regression in either direction, and both are silent:
--
--   * a hand-written block coming BACK. Someone adds a font group to the Artwork tab by hand,
--     because a media-picker helper is sitting right there in the file, and nothing looks wrong.
--   * a register row coming back for a block that composes: a deviation this addon no longer has,
--     in a table `## Documented deviations` says in as many words is not a graveyard.
--
-- HOW A BLOCK IS RECOGNIZED. By its LEADING row, which `options-ui-§16` names: `Font`, `Border
-- style`, `Bar texture`. Each is a shared-media picker, and a hand-written one on this page would be
-- built by `makeMediaDropdown`, so the leading rows are exactly the `makeMediaDropdown` calls carrying
-- one of those three labels. `Background texture` is deliberately not among them: a group over a
-- background is not a bar group (`options-ui-§16`), it takes the swatch and its companion and nothing
-- else, and this page's background group does exactly that. It is also what keeps the scan honest:
-- the background picker is still a `makeMediaDropdown` call, so a scan that finds none has gone blind.
--
-- IT FAILS RATHER THAN PASSES WHEN IT CANNOT LOOK. No editor source, no ARCHITECTURE.md, no register
-- heading, no media picker found at all — every one of those is a failure, not a skip. A gate that
-- goes quiet when it is blind reports success, which is worse than not existing.

local T = _G.PM_TEST
local test, fail = T.test, T.fail

-- The tab bodies, where every block on the page is drawn. settings/PanelEditor.lua keeps the kit
-- (`makeMediaDropdown` is DEFINED there, with no quoted field, so the scan below skips it) and the
-- page's chrome, which draws no block (#47).
local EDITOR       = "settings/PanelEditorTabs.lua"
local ARCHITECTURE = "docs/ARCHITECTURE.md"
local REGISTER     = "## Documented deviations"
-- The rule id, with the section sign written as its two UTF-8 bytes so this file stays ASCII the way
-- its siblings are. Split at the escape because Lua reads up to three digits after a backslash, and
-- `\16716` would otherwise have to be counted out by whoever reads it next.
local RULE         = "options-ui-\194\167" .. "16"

-- The three block-leading labels `options-ui-§16` mandates. A media picker carrying one of these is
-- the head of a canonical block; one carrying anything else is a media row standing alone, which the
-- rule says is a finder rather than a finding.
local BLOCK_HEADS = {
  ["Font"]         = "the font block",
  ["Border style"] = "the border block",
  ["Bar texture"]  = "the bar block",
}

--- Read a whole file, or fail naming it. Never returns nil.
local function readOrFail(path, why)
  local fh = io.open(path, "r")
  if not fh then fail("optionsgroups: " .. path .. " could not be opened, so " .. why) end
  local body = fh:read("*a") or ""
  fh:close()
  return (body:gsub("\r\n", "\n"))
end

--- Every hand-written canonical block on the Panels page, as { field, label } in source order.
---
--- `%b()` rather than a line pattern: the calls wrap, and their tooltips run to several lines. The
--- two quoted strings after `rec,` are the stored field and the row's label, in that order, and the
--- helper's own signature at the top of the file pins that order.
local function handWrittenBlocks()
  local src = readOrFail(EDITOR, "the gate cannot tell whether a block is typed out")

  local blocks, pickers = {}, 0
  for call in src:gmatch("makeMediaDropdown%b()") do
    local field, label = call:match('rec%s*,%s*"([%w_]+)"%s*,%s*"([^"]+)"')
    if field then pickers = pickers + 1 end
    if field and BLOCK_HEADS[label] then
      blocks[#blocks + 1] = { field = field, label = label }
    end
  end

  if pickers == 0 then
    fail("optionsgroups: no `makeMediaDropdown` call was found in " .. EDITOR .. " at all, not even "
      .. "the background picker. Either the helper has been renamed, in which case this gate has "
      .. "gone blind and must follow it, or the background has moved too, in which case say what "
      .. "a hand-written block would be built with now")
  end
  return blocks
end

--- The `options-ui-§16` rows of the deviation register, as { differs, trigger } .
---
--- A row is a table line inside the register section; the header and the `|---|` separator carry
--- fewer than the five cells a row has and fall out on their own. Reading stops at the next heading
--- of any level, so a later table cannot leak into this one.
local function registerRows()
  local body = readOrFail(ARCHITECTURE, "this gate cannot see the deviation register")

  local rows, inside, found = {}, false, false
  for line in (body .. "\n"):gmatch("([^\n]*)\n") do
    if line == REGISTER then
      inside, found = true, true
    elseif inside and line:sub(1, 1) == "#" then
      break
    elseif inside and line:sub(1, 1) == "|" then
      local cells = {}
      for cell in line:gmatch("|([^|]*)") do cells[#cells + 1] = cell end
      -- Five cells and a trailing empty one from the closing pipe: rule, what differs, why,
      -- decided, re-check trigger.
      if #cells >= 5 and cells[1]:find(RULE, 1, true) then
        rows[#rows + 1] = { differs = (cells[2]:gsub("^%s*(.-)%s*$", "%1")) }
      end
    end
  end

  if not found then
    fail("optionsgroups: " .. ARCHITECTURE .. " carries no '" .. REGISTER .. "' section. That "
      .. "table is the single home for a ratified deviation (`documentation-§3`), and it must not "
      .. "be removed or renamed while this gate names it")
  end
  return rows
end

-- ---------------------------------------------------------------------------
-- The three gates
-- ---------------------------------------------------------------------------

test("optionsgroups: the Panels editor types out no canonical block", function()
  local blocks = handWrittenBlocks()
  if #blocks > 0 then
    local names = {}
    for i, block in ipairs(blocks) do
      names[i] = block.field .. " (" .. BLOCK_HEADS[block.label] .. ")"
    end
    fail("optionsgroups: hand-written `" .. RULE .. "` blocks in " .. EDITOR .. ": "
      .. table.concat(names, ", ") .. " — compose them with O.BorderGroup / O.BarGroup / "
      .. "O.FontGroup and a `bind` over the panel record. A hand-written copy of a group is "
      .. "anti-pattern #73, and the record-backed arm is exactly what took the reason for one away")
  end
end)

test("optionsgroups: the three blocks are composed through the record-backed arm (#48)", function()
  local src = readOrFail(EDITOR, "the gate cannot see how the blocks are built")
  local found = { BorderGroup = 0, BarGroup = 0 }
  -- Either call form: `O.BorderGroup{ ... }` or `O.BorderGroup({ ... })`.
  for composer, body in src:gmatch("O%.(%a+Group)%s*%(?%s*(%b{})") do
    if found[composer] then
      if not body:find("bind%s*=") then
        fail("optionsgroups: an O." .. composer .. " call in " .. EDITOR .. " passes no `bind`. "
          .. "Without one it emits path-keyed schema rows, and a panel is a registry record with "
          .. "no path")
      end
      found[composer] = found[composer] + 1
    end
  end
  if found.BorderGroup ~= 2 or found.BarGroup ~= 1 then
    fail(("optionsgroups: %s composes %d border and %d bar blocks; the Panels page has two border "
      .. "blocks (the panel's, the accent bar's) and one bar block (the accent bar)"):format(
      EDITOR, found.BorderGroup, found.BarGroup))
  end
end)

test("optionsgroups: the deviation register carries no " .. RULE .. " row", function()
  local rows = registerRows()
  if #rows > 0 then
    local names = {}
    for i, row in ipairs(rows) do names[i] = "row " .. i .. " (" .. row.differs:sub(1, 60) .. "\226\128\166)" end
    fail("optionsgroups: `" .. RULE .. "` rows in " .. ARCHITECTURE .. ": " .. table.concat(names, ", ")
      .. " — the three blocks compose now (PanelMaster#48), so a row for one is a deviation this "
      .. "addon does not have. If a new block genuinely cannot compose, that is a question for the "
      .. "owner, not a row added to make this gate quiet")
  end
end)

-- ---------------------------------------------------------------------------
-- What the three blocks ARE, control by control (PanelMaster#48)
-- ---------------------------------------------------------------------------
--
-- Written against the hand-written blocks BEFORE they were composed, and kept green across the
-- swap: this is the characterization that says the composer changed where each control comes from
-- and not what a player sees or what it writes. Per control it pins the label, the widget type,
-- the width, which controls share a row, the slider range and whether it reads as a percentage,
-- the media list and its order, the value it opens on, the tooltip's title and body, a write
-- landing in the record THROUGH `NS.Registry:Set`, and a write made elsewhere reaching the control
-- through the page's refreshers.
--
-- The Ka0sMedia_* widget types are registered for the duration of each case, with the two stock
-- types they build on, because the library answers no picker for a registry without those (the
-- harness default). Both the composed rows and the hand-written picker then build the type a player
-- gets.

local NS = T.NS
local E  = NS.PanelEditor
local assertEqual, assertTrue, assertNear = T.assertEqual, T.assertTrue, T.assertNear

local NOTE = NS.Helpers.CLASS_COLOR_NOTE or ""
local SWATCH_TIP = "Sets the color and its opacity. " .. NOTE
local function companionTip(what)
  return "Use your class color for " .. what .. ". The opacity from the color picker still "
    .. "applies \226\128\148 a class color at low opacity looks just as washed out as any other."
end

-- The library ends a composed row's body with its default (LibKa0s v1.148.0, LibKa0s#168). It must be
-- what a new panel opens on, C.PANEL_TEMPLATE's value, never the composer's own. A swatch has none: its
-- default is a table.
--
-- This addon's own rows after the mandated four say theirs through E.RowTooltip, in the same words. Then
-- the accent bar's rows close on the switch they need (options-ui-§21; docs/settings/2026-12-30, D-10).
local function saysDefault(e)
  local tail = e.field:find("^accent") and " Needs Enable accent bar." or ""
  if not e.said then return e.tip .. tail end
  local v = NS.Constants.PANEL_TEMPLATE[e.field]
  if type(v) == "boolean" then v = v and "on" or "off" end
  if e.percent then v = (v * 100) .. "%" end
  if e.label:find("(px)", 1, true) then v = v .. " px" end
  return e.tip .. " Default: " .. tostring(v) .. "." .. tail
end

-- One row of the expectation table per control, in the order the tab draws them. An entry with no
-- `field` is a control outside the three blocks, pinned by label only so the block's position on
-- its tab is pinned too.
local BORDER = {
  { label = "Border style", type = "Ka0sMedia_Border", field = "borderTexture", media = "border", said = true,
    tip = "The edge style drawn around the panel. 'Solid' is a plain outline; 'None' removes it." },
  { label = "Border thickness (px)", type = "Slider", field = "borderSize", min = 0, max = 32, step = 1,
    said = true, tip = "Border thickness. 0 removes the border entirely." },
  { label = "Border color", type = "ColorPicker", field = "borderColor", tip = SWATCH_TIP },
  { label = "Use class color", type = "CheckBox", field = "borderClassColor",
    said = true, tip = companionTip("border color") },
  { label = "Border offset (px)", type = "Slider", field = "borderOffset", min = -32, max = 32, step = 1,
    said = true, tip = "How far the border sits from the panel's edge. Positive pushes it outward, "
      .. "negative pulls it inward." },
}

local BAR = {
  { label = "Bar texture", type = "Ka0sMedia_Statusbar", field = "accentTexture", media = "statusbar",
    said = true, tip = "The texture the accent bar is drawn with, from your LibSharedMedia status-bar textures. "
      .. "'Solid' is a flat color." },
  { label = "Bar opacity", type = "Slider", field = "accentAlpha", min = 0, max = 1, step = 0.05,
    percent = true, said = true, tip = "How solid the accent bar's fill is. Multiplies with the opacity in the bar color below and "
      .. "with the panel's own opacity, so a faded panel fades its bars with it." },
  { label = "Bar color", type = "ColorPicker", field = "accentColor", tip = SWATCH_TIP },
  { label = "Use class color", type = "CheckBox", field = "accentClassColor",
    said = true, tip = companionTip("bar color") },
  { label = "Bar thickness (px)", type = "Slider", field = "accentThickness", min = 1, max = 32, step = 1,
    said = true, tip = "How thick the accent bar is, in pixels." },
  { label = "Bar offset (px)", type = "Slider", field = "accentOffset", min = -32, max = 32, step = 1,
    said = true, tip = "How far the bar sits from the panel's edge. Positive detaches it from the panel, "
      .. "which is the look this is modeled on; 0 sits flush; negative overlaps the panel." },
}

local BAR_BORDER = {
  { label = "Border style", type = "Ka0sMedia_Border", field = "accentBorderTexture", media = "border",
    said = true, tip = "The edge style drawn around the accent bar. 'None' removes it, as does a thickness of 0." },
  { label = "Border thickness (px)", type = "Slider", field = "accentBorderSize", min = 0, max = 32,
    step = 1, said = true, tip = "Thickness of the accent bar's own border. 0 removes it entirely." },
  { label = "Border color", type = "ColorPicker", field = "accentBorderColor", tip = SWATCH_TIP },
  { label = "Use class color", type = "CheckBox", field = "accentBorderClassColor",
    said = true, tip = companionTip("border color") },
  { label = "Border offset (px)", type = "Slider", field = "accentBorderOffset", min = -32, max = 32,
    step = 1, said = true, tip = "How far the bar's border sits from the bar. Positive pushes it outward, "
      .. "negative inward." },
}

local function concat(...)
  local out = {}
  for _, list in ipairs({ ... }) do
    for _, e in ipairs(list) do out[#out + 1] = e end
  end
  return out
end

-- An ordered list, not a map: the cases below are registered per tab, and `pairs` would register
-- them in a different order on different runs, which docs/test-cases.md cannot carry.
local TABS = {
  {
    name = "Background and border",
    blocks = { BORDER },
    order = concat({ { label = "Background texture", type = "Ka0sMedia_Background" },
                     { label = "Background color" },
                     { label = "Use class color" } }, BORDER),
  },
  {
    name = "Accent bar",
    blocks = { BAR, BAR_BORDER },
    -- The enable and the edges first, then the bar's fill and its border (item 020, PAN-L15).
    order = concat({ { label = "Enable accent bar" },
                     { label = "Top" }, { label = "Bottom" }, { label = "Left" }, { label = "Right" } },
                   BAR, BAR_BORDER),
  },
}

local CONTROL_TYPES = { CheckBox = true, Slider = true, ColorPicker = true, Dropdown = true,
                        Ka0sMedia_Border = true, Ka0sMedia_Statusbar = true,
                        Ka0sMedia_Background = true }

--- Register the Ka0sMedia_* widget types and their two bases for the length of `fn`, then take them
--- back out. Above the library's own version, so it keeps these stand-ins rather than its pickers,
--- which need a real Dropdown. Ka0sMedia_Item is the library's, registered once the bases are there.
local function withMediaWidgets(fn)
  local gui = T.mocks.LibStub("AceGUI-3.0", true)
  local added = { "Ka0sMedia_Item" }
  for _, wt in ipairs({ "Dropdown", "Dropdown-Item-Toggle", "Ka0sMedia_Border", "Ka0sMedia_Statusbar",
                        "Ka0sMedia_Background", "Ka0sMedia_Font" }) do
    added[#added + 1] = wt
    gui:RegisterWidgetType(wt, function() return T.mocks.__makeAceGUIWidget(wt) end, 99)
  end
  local ok, err = pcall(fn)
  for _, wt in ipairs(added) do gui.WidgetRegistry[wt], gui.__widgetVersions[wt] = nil, nil end
  if not ok then error(err, 0) end
end

--- A Panels page on a fresh record, drawn on one tab: the controls it built, in order, and the
--- row (SimpleGroup) each one sits in.
local function renderTab(rec, tab)
  E.__setSelectedID(rec.id)
  local ctx = NS.Helpers.CreatePanel(nil, "Panels", { pageKey = "panels" })
  ctx.dropdowns, ctx.rebuilders = {}, {}
  ctx.refreshers = ctx.refreshers or {}
  E:BuildPage(ctx)
  local created = T.mocks.LibStub("AceGUI-3.0", true).__created
  local from = #created + 1
  ctx.activeTab = tab
  E:Rebuild(ctx)

  local controls, rowOf = {}, {}
  for i = from, #created do
    local w = created[i]
    if CONTROL_TYPES[w.type] and w.labelText then controls[#controls + 1] = w end
    if w.type == "SimpleGroup" then
      for _, child in ipairs(w.children or {}) do rowOf[child] = w end
    end
  end
  return ctx, controls, rowOf
end

--- The tooltip a control shows on hover: its title and its body.
local function tooltipOf(w)
  local saved, got = T.mocks.GameTooltip, {}
  T.mocks.GameTooltip = setmetatable({
    SetText = function(_, text) got.title = text end,
    AddLine = function(_, text) got.body = text end,
  }, { __index = function() return function() end end })
  local ok, err = pcall(w.__fire, w, "OnEnter")
  T.mocks.GameTooltip = saved
  if not ok then error(err, 0) end
  return got.title, got.body
end


local function colorOf(v)
  local c = NS.Util.Color(v)
  return { r = c[1], g = c[2], b = c[3], a = c[4] }
end

local function assertOpensOn(w, e, rec)
  local v = rec[e.field]
  if e.type == "ColorPicker" then
    local want = colorOf(v)
    for _, k in ipairs({ "r", "g", "b", "a" }) do
      assertNear(w.color and w.color[k], want[k], 1e-6, e.field .. " opened on the wrong " .. k)
    end
  else
    assertEqual(w.value, v, e.field .. " opened on the wrong value")
  end
end

--- Everything one block control is on its own: widget, width, tooltip, range, alpha, list, value.
local function assertControl(w, e, rec)
  assertEqual(w.type, e.type, e.label .. " (" .. e.field .. ") is the wrong widget")
  assertEqual(w.relativeWidth, 0.5, e.field .. " is not a half-width control")
  local title, body = tooltipOf(w)
  assertEqual(title, e.label, e.field .. "'s tooltip is titled wrongly")
  assertEqual(body, saysDefault(e), e.field .. "'s tooltip body changed")
  if e.type == "Slider" then
    assertEqual(w.min, e.min, e.field .. " slider minimum")
    assertEqual(w.max, e.max, e.field .. " slider maximum")
    assertNear(w.step, e.step, 1e-9, e.field .. " slider step")
    assertEqual(w.isPercent and true or false, e.percent or false, e.field .. " reads in the wrong unit")
  end
  if e.type == "ColorPicker" then
    assertTrue(w.hasAlpha == true, e.field .. " lost its alpha channel")
  end
  if e.media then
    local names = NS.Compat.MediaList(e.media)
    assertEqual(table.concat(w.order or {}, ","), table.concat(names, ","),
      e.field .. " offers a different media list, or a different order")
    for _, name in ipairs(names) do
      assertEqual(w.list[name], name, e.field .. " labels '" .. name .. "' differently")
    end
  end
  assertOpensOn(w, e, rec)
end

--- One block's rows: [1][2] and [3][4] as two pairs, then this addon's own rows after them.
local function assertRows(spec, block, controls, rowOf)
  local first
  for i, e in ipairs(spec.order) do if e == block[1] then first = i break end end
  local w = function(k) return controls[first + k - 1] end
  assertTrue(rowOf[w(1)] ~= nil and rowOf[w(1)] == rowOf[w(2)],
    block[1].label .. " and " .. block[2].label .. " must share a row")
  assertTrue(rowOf[w(3)] == rowOf[w(4)], block[3].label .. " and its companion must share a row")
  assertTrue(rowOf[w(1)] ~= rowOf[w(3)], "the block's two pairs collapsed onto one row")
  assertTrue(rowOf[w(5)] ~= rowOf[w(3)], "an extra row joined the mandated pair")
  if block[6] then
    assertTrue(rowOf[w(5)] == rowOf[w(6)], block[5].label .. " and " .. block[6].label
      .. " must share a row")
  end
end

--- Fire one control the way a player would, and answer the value the record should now hold.
local function drive(w, e, rec)
  if e.media then
    w:__fire("OnValueChanged", "None")
    return "None"
  elseif e.type == "Slider" then
    local v = (e.max == 1) and 0.5 or 5
    w:__fire("OnMouseUp", v)
    return v
  elseif e.type == "CheckBox" then
    local v = not rec[e.field]
    w:__fire("OnValueChanged", v)
    return v
  else
    w:__fire("OnValueConfirmed", 0.1, 0.2, 0.3, 0.4)
    return { 0.1, 0.2, 0.3, 0.4 }
  end
end

local function assertHolds(rec, e, want)
  local got = NS.Registry:Get(rec.id)[e.field]
  if type(want) == "table" then
    for i = 1, 4 do
      assertNear(got[i], want[i], 1e-6, e.field .. " stored the wrong component " .. i)
    end
  elseif type(want) == "number" then
    assertNear(got, want, 1e-6, e.field .. " stored the wrong value")
  else
    assertEqual(got, want, e.field .. " stored the wrong value")
  end
end

--- A second value for a field, written from elsewhere, to prove the control follows the record.
local function elsewhere(e, rec)
  if e.media then return (rec[e.field] == "Solid") and "None" or "Solid" end
  if e.type == "Slider" then return (e.max == 1) and 0.25 or 3 end
  if e.type == "CheckBox" then return not rec[e.field] end
  return { 0.9, 0.8, 0.7, 0.6 }
end

for _, spec in ipairs(TABS) do
  local tab = spec.name
  test("optionsgroups: the " .. tab .. " tab draws its canonical blocks control by control (#48)",
  function()
    withMediaWidgets(function()
      NS.Registry:DeleteAll()
      local rec = NS.Registry:New("Characterized")
      local _, controls, rowOf = renderTab(rec, tab)

      -- The whole tab's control sequence, so a block moving, or a control appearing inside one, is red.
      -- Exact labels. The typed-out swatch gained a gray " (opacity)" while its companion was ticked
      -- (the accent bar's is ticked out of the box); the composed swatch keeps the canonical label and
      -- says it in its tooltip. That was the one label change the swap made, and the hand-drawn
      -- swatches have since dropped the suffix as well (owner's decision 2026-09-12).
      local labels = {}
      for i, w in ipairs(controls) do labels[i] = w.labelText end
      local want = {}
      for i, e in ipairs(spec.order) do want[i] = e.label end
      assertEqual(table.concat(labels, " | "), table.concat(want, " | "),
        tab .. " no longer draws its controls in the canonical order")

      for i, e in ipairs(spec.order) do
        if e.field then assertControl(controls[i], e, rec) end
        if e.type then assertEqual(controls[i].type, e.type, e.label .. " drew the wrong widget") end
      end

      -- Rows: the mandated four land as two pairs, and this addon's own rows after them.
      for _, block in ipairs(spec.blocks) do assertRows(spec, block, controls, rowOf) end

      -- Writes: every block control writes its own field, through NS.Registry:Set.
      local R = NS.Registry
      local realSet, calls = R.Set, {}
      R.Set = function(self, key, field, value)
        calls[#calls + 1] = { key = key, field = field }
        return realSet(self, key, field, value)
      end
      local ok, err = pcall(function()
        for i, e in ipairs(spec.order) do
          if e.field then
            local before = #calls
            local expected = drive(controls[i], e, R:Get(rec.id))
            assertTrue(#calls > before, e.field .. " did not write through NS.Registry:Set")
            assertEqual(calls[#calls].field, e.field, e.label .. " wrote to the wrong field")
            assertEqual(calls[#calls].key, rec.id, e.field .. " wrote to the wrong panel")
            assertHolds(rec, e, expected)
          end
        end
      end)
      R.Set = realSet
      if not ok then error(err, 0) end

      NS.Registry:DeleteAll()
      E.__setSelectedID(nil)
    end)
  end)

  test("optionsgroups: the " .. tab .. " blocks follow a write made elsewhere (#48)", function()
    withMediaWidgets(function()
      NS.Registry:DeleteAll()
      local rec = NS.Registry:New("Followed")
      local ctx, controls = renderTab(rec, tab)
      for i, e in ipairs(spec.order) do
        if e.field then
          local v = elsewhere(e, NS.Registry:Get(rec.id))
          assertTrue(NS.Registry:Set(rec.id, e.field, v), "the registry refused " .. e.field)
          for _, fn in ipairs(ctx.refreshers) do fn() end
          assertOpensOn(controls[i], e, NS.Registry:Get(rec.id))
        end
      end
      NS.Registry:DeleteAll()
      E.__setSelectedID(nil)
    end)
  end)
end

-- ── the tune tables are structural (options-ui-§16; docs/settings-rework/2026-12-09, S1) ─────────
--
-- A host passes its words to a group composer as `tooltips`, keyed by canonical leaf, and never
-- writes `tooltip` over a composed row. So the editor's retune carries `values`, `min`, `max` and
-- `isPercent` alone; the cases above already pin that every tooltip still reads as it did.
--
-- red under: putting a `tooltip` (or any word) back into borderTune or the bar's tune table.
test("optionsgroups: the editor's tune tables carry no tooltip, only structure", function()
  local ALLOWED = { values = true, min = true, max = true, isPercent = true }
  withMediaWidgets(function()
    NS.Registry:DeleteAll()
    local rec = NS.Registry:New("Tuned")
    local seen = {}
    for _, tab in ipairs({ "Background and border", "Accent bar" }) do
      renderTab(rec, tab)
      for name, tune in pairs(E.__tunes or {}) do
        seen[name] = true
        for field, keys in pairs(tune) do
          for k in pairs(keys) do
            assertTrue(ALLOWED[k] == true, ("the %s tune table carries `%s` on %s; words go "
              .. "through the composer's `tooltips`"):format(name, tostring(k), field))
          end
        end
      end
    end
    for _, name in ipairs({ "border", "bar", "barBorder" }) do
      assertTrue(seen[name], "the editor published no " .. name .. " tune table to check")
    end
    NS.Registry:DeleteAll()
    E.__setSelectedID(nil)
  end)
end)

-- ── the panels stay the player's: no skin companion (owner U-23, 2026-11-20; SD-SK-PM) ──────────
--
-- LibKa0s v1.108.0's composers emit a "Use the skin's ..." companion for every texture, border and
-- color unless the host opts out (OptionsCompose minor 20, ruling R-2). A panel's look is the
-- player's content, its new-panel defaults included (A8; the owner's U-23 of Ka0sAddonsCommonTasks
-- docs/2026-11-20-LIBKA0S_94_97_99_100/SD_RULE.md), so every block the editor composes passes
-- `fromSkin = false`, nothing reads a companion, and a panel record stores none.

test("optionsgroups: every composed block opts out of the skin's companions (owner U-23)", function()
  local src = readOrFail(EDITOR, "the gate cannot see how the blocks are built")
  local seen = 0
  for composer, body in src:gmatch("O%.(%a+Group)%s*%(?%s*(%b{})") do
    if composer == "BorderGroup" or composer == "BarGroup" then
      seen = seen + 1
      assertTrue(body:find("fromSkin%s*=%s*false") ~= nil, "an O." .. composer .. " call in " .. EDITOR
        .. " passes no `fromSkin = false`, so it draws skin companions nothing reads on a panel "
        .. "(owner U-23)")
    end
  end
  assertEqual(seen, 3, "the editor's composed blocks")
end)

for _, spec in ipairs(TABS) do
  test("optionsgroups: the " .. spec.name .. " tab draws no Use the skin's row (owner U-23)",
  function()
    withMediaWidgets(function()
      NS.Registry:DeleteAll()
      local rec = NS.Registry:New("Unskinned")
      local _, controls = renderTab(rec, spec.name)
      assertTrue(#controls > 0, spec.name .. " drew no control")
      for _, w in ipairs(controls) do
        assertTrue(not w.labelText:find("skin", 1, true),
          spec.name .. " draws '" .. w.labelText .. "', a skin companion on a panel (owner U-23)")
      end
      NS.Registry:DeleteAll()
      E.__setSelectedID(nil)
    end)
  end)
end

test("optionsgroups: a new panel record stores no FromSkin field (owner U-23)", function()
  NS.Registry:DeleteAll()
  local rec = NS.Registry:New("Template")
  for field in pairs(NS.Registry:Get(rec.id)) do
    assertTrue(not tostring(field):find("FromSkin", 1, true),
      "a new panel carries " .. tostring(field) .. ", a skin companion (owner U-23)")
  end
  NS.Registry:DeleteAll()
end)

-- ── every media picker previews (options-ui-§23, anti-pattern #109; PM-F02) ──────────────────────

test("optionsgroups: the descriptor passes getLSM, so LSMValues and the font preload work", function()
  local list = NS.Helpers.LSMValues("background")
  T.mocks.__libs["LibSharedMedia-3.0"] = {
    HashTable = function(_, kind) return { ["Probe " .. kind] = "path" } end,
  }
  local ok, got = pcall(list)
  T.mocks.__libs["LibSharedMedia-3.0"] = nil
  assertTrue(ok, tostring(got))
  assertEqual(got["Probe background"], "Probe background", "O.LSMValues read no LibSharedMedia")
end)

test("optionsgroups: every panel media field has a preview picker", function()
  local createMediaPicker = NS.Panel.__ui.createMediaPicker
  withMediaWidgets(function()
    for field, kind in pairs(NS.Constants.PANEL_FIELD_MEDIA) do
      local w = createMediaPicker(kind)
      assertEqual(w and w.type, "Ka0sMedia_" .. kind:sub(1, 1):upper() .. kind:sub(2), field)
    end
  end)
end)

test("optionsgroups: a media row the library draws is tracked, so a scroll closes its list", function()
  withMediaWidgets(function()
    local ctx = NS.Helpers.CreatePanel(nil, "Probe", { pageKey = "probe" })
    ctx.dropdowns, ctx.refreshers = {}, {}
    local rowType = NS.Helpers.RenderField(ctx, { type = "string", path = "probe", label = "Probe",
      dialogControl = "Ka0sMedia_Font", values = function() return { A = "A" } end,
      get = function() return "A" end, set = function() end }, NS.Helpers.EnsureScroll(ctx)).type
    assertEqual(rowType, "Ka0sMedia_Font", "the row did not draw the picker")
    assertEqual(#ctx.dropdowns, 1, "settings/Panel.lua's RenderField wrap did not track the picker")
  end)
end)

test("optionsgroups: the addon loads no second media widget library", function()
  local fh = assert(io.open("PanelMaster.toc", "rb"))
  local toc = fh:read("*a")
  fh:close()
  assertTrue(not toc:find("SharedMediaWidgets", 1, true), "the TOC still names the widget library")
  assertTrue(toc:find("libs\\LibSharedMedia-3.0\\lib.xml", 1, true) ~= nil,
    "the pickers read LibSharedMedia, and the TOC no longer loads it")
  assertTrue(io.open("libs/AceGUI-3.0-SharedMediaWidgets/widget.xml", "rb") == nil,
    "the widget library is still vendored")
end)

test("optionsgroups: the hand-drawn media picker is the library's public CreateMediaPicker", function()
  -- red under: NS.MediaWidgetType in settings/OptionsSetup.lua, which read the library's private
  -- lib.__MediaWidgetType and built the type itself; LibKa0s v1.129.0 (OptionsMedia minor 5) publishes
  -- lib.CreateMediaPicker(kind) for a host that draws the picker outside a settings row.
  local lib = T.mocks.LibStub("LibKa0s-Options-1.0")
  assertTrue(type(lib.CreateMediaPicker) == "function", "the vendored Options has no CreateMediaPicker")
  assertEqual(NS.MediaWidgetType, nil, "NS.MediaWidgetType still reads lib.__MediaWidgetType")
  withMediaWidgets(function()
    NS.Registry:DeleteAll()
    local rec = NS.Registry:New("Picked")
    local real, kinds = lib.CreateMediaPicker, {}
    lib.CreateMediaPicker = function(kind, ...)
      kinds[#kinds + 1] = kind
      return real(kind, ...)
    end
    local ok, err = pcall(function()
      local _, controls = renderTab(rec, "Background and border")
      assertEqual(table.concat(kinds, ","), "background", "the Background texture row did not ask the library")
      assertEqual(controls[1].type, "Ka0sMedia_Background", "the Background texture row is the wrong widget")
    end)
    lib.CreateMediaPicker = real
    NS.Registry:DeleteAll()
    if not ok then error(err, 0) end
  end)
end)
