-- tests/test_settings_layout.lua — the settings layout of item 020, line by line.
--
-- WHAT IT PROVES. That each settings tab the layout pass touched (Ka0sAddonsCommonTasks
-- docs/2026-10-24-KEYBINDS_LAYOUT_STRATA, item PM-LY) draws its controls on the designed LINES,
-- under the designed subsection headings, with the designed labels; and that the tooltips the pass
-- reworded say what it decided they say. The owner's rule for the pass was "move, regroup and
-- relabel only", so tests/test_settings_guard.lua holds the other half: no stored path, default or
-- range moved.
--
-- HOW A TAB IS READ. The Panels page's editor is bespoke (settings/PanelEditorTabs.lua): it adds a
-- Heading per subsection and one Flow row (a SimpleGroup) per line to one List container. So a tab
-- reads as that container's children in order: "# <heading>" for a Heading, and the captions of a
-- row's widgets joined by " | " for a line -- a label for a labeled control, "[text]" for a button.
-- Spacers carry no layout and are skipped. The General page is the library's flow engine over the
-- schema, which pairs consecutive rows, so its order is read from the rows themselves.
--
-- WRITTEN OUT, NOT DERIVED. Each expectation is the designed table, on purpose: a derived one agrees
-- with any arrangement, including the one where a row has drifted.
local T = _G.PM_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local E = NS.PanelEditor
local C = NS.Constants

local ELLIPSIS = "\226\128\166"

local function freshPanelsCtx()
  local ctx = NS.Helpers.CreatePanel(nil, "Panels", { pageKey = "panels" })
  ctx.dropdowns, ctx.rebuilders = {}, {}
  ctx.refreshers = ctx.refreshers or {}
  E:BuildPage(ctx)
  return ctx
end

local function created()
  return T.mocks.LibStub("AceGUI-3.0", true).__created
end

local function caption(w)
  if w.type == "Button" then return "[" .. tostring(w.text) .. "]" end
  return w.labelText or ("<" .. tostring(w.type) .. ">")
end

local function isFlowRow(w)
  return w.type == "SimpleGroup" and w.layout == "Flow"
end

-- The editor body: a List group holding at least one Flow row (the last such group wins).
local function isEditorBody(w)
  if w.type ~= "SimpleGroup" or w.layout ~= "List" then return false end
  for _, c in ipairs(w.children or {}) do
    if isFlowRow(c) then return true end
  end
  return false
end

-- One child of the editor body as a line: "# heading" for a Heading, "a | b" for a Flow row, nil
-- for anything else.
local function lineOf(c)
  if c.type == "Heading" then return "# " .. tostring(c.text) end
  if not isFlowRow(c) then return nil end
  local caps = {}
  for _, k in ipairs(c.children or {}) do caps[#caps + 1] = caption(k) end
  return table.concat(caps, " | ")
end

-- Render one editor tab and answer (lines, widgets): the tab as "# heading" / "a | b" strings, and
-- every widget it created, for the tooltip cases.
local function renderTab(ctx, tab)
  local list = created()
  local from = #list + 1
  ctx.activeTab = tab
  E:Rebuild(ctx)
  local editor, widgets = nil, {}
  for i = from, #list do
    local w = list[i]
    widgets[#widgets + 1] = w
    if isEditorBody(w) then editor = w end
  end
  local lines = {}
  for _, c in ipairs(editor and editor.children or {}) do
    local line = lineOf(c)
    if line then lines[#lines + 1] = line end
  end
  return lines, widgets
end

-- The tooltip a widget shows on hover, as (title, body): its OnEnter fired against a recording
-- GameTooltip, which is what O.AttachTooltip draws into.
local function tooltipOf(w)
  local saved, got = T.mocks.GameTooltip, {}
  T.mocks.GameTooltip = setmetatable({
    SetText = function(_, text) got.title = text end,
    AddLine = function(_, text) got.body = text end,
  }, { __index = function() return function() end end })
  local ok, err = pcall(w.__fire, w, "OnEnter")
  T.mocks.GameTooltip = saved
  assertTrue(ok, tostring(err))
  return got.title, got.body
end

local function find(widgets, cap)
  for _, w in ipairs(widgets) do
    if caption(w) == cap then return w end
  end
end

local function assertLines(tab, got, want)
  local shown = "\n  " .. table.concat(got, "\n  ")
  assertEqual(#got, #want, ("the '%s' tab draws %d lines, not %d:%s"):format(tab, #got, #want, shown))
  for i, line in ipairs(want) do
    assertEqual(got[i], line, ("the '%s' tab, line %d:%s"):format(tab, i, shown))
  end
end

local function withPanels(fn)
  NS.Registry:DeleteAll()
  local rec = NS.Registry:New("Laid out")
  NS.Registry:New("Other")
  E.__setSelectedID(rec.id)
  local ok, err = pcall(fn, freshPanelsCtx(), rec)
  NS.Registry:DeleteAll()
  E.__setSelectedID(nil)
  if not ok then error(err, 0) end
end

local function startsWith(s, prefix) return type(s) == "string" and s:sub(1, #prefix) == prefix end
local function endsWith(s, suffix) return type(s) == "string" and s:sub(-#suffix) == suffix end

local NEW_PANELS_NOTE = "New panels start at the size, layer and opacity set on the General page "
  .. "> New panels."

-- ── The Panels page ─────────────────────────────────────────────────────────────

test("Layout: the Panels page's tabs draw their designed lines and headings", function()
  withPanels(function(ctx)
    local DESIGN = {
      -- Two subjects, two headings (options-ui-§7); the acts last and unheaded. The Visibility block
      -- is the old Opacity and fade tab (docs/settings-rework/2026-12-09, options-ui-§21).
      { "General", {
        "# Panel",
        "Panel name | Copy settings from panel",
        "Enable this panel | Unlock this panel",
        "# Visibility",
        "Panel visibility | Panel opacity",
        "Fade unless hovered | Faded opacity",
        "Hover fade-in duration (seconds) | Hover fade-out duration (seconds)",
        "[Reset panel" .. ELLIPSIS .. "] | [Delete panel" .. ELLIPSIS .. "]",
      } },
      -- Attach to a frame (#13) first: while attached it decides the size and position below.
      { "Size and position", {
        "# Attach to a frame",
        "Target frame",
        "[Pick a frame] | [Detach]",
        "<Label>",
        "Left padding (px) | Right padding (px)",
        "Top padding (px) | Bottom padding (px)",
        "# Size",
        "Width (px) | Height (px)",
        "Panel scale",
        "# Position",
        "Anchor point | Screen anchor point",
        "X offset | Y offset",
        "# Layer",
        "Frame strata | Frame level",
      } },
      { "Background and border", {
        "# Background",
        "Background texture",
        "Background color | Use class color",
        "# Border",
        "Border style | Border thickness (px)",
        "Border color | Use class color",
        "Border offset (px)",
      } },
      { "Accent bar", {
        "Enable accent bar",
        "# Edges",
        "Top | Bottom | Left | Right",
        "# Fill",
        "Bar texture | Bar opacity",
        "Bar color | Use class color",
        "Bar thickness (px) | Bar offset (px)",
        "# Border",
        "Border style | Border thickness (px)",
        "Border color | Use class color",
        "Border offset (px)",
      } },
      { "Artwork", {
        "# Image",
        "Artwork",
        "Custom texture path | [Fit to artwork]",
        "# Layout",
        "Fill | Artwork scale",
        "Artwork anchor point | Draw layer",
        "Artwork X offset (px) | Artwork Y offset (px)",
        "# Orientation",
        "Rotation",
        "Flip horizontal | Flip vertical",
        "# Color and blending",
        "Artwork opacity | Blend mode",
        "Artwork color | Use class color",
        "Desaturate",
      } },
      -- The text label (#2): the master switch unheaded, then three subjects; the font block is the
      -- composed options-ui-§16 one, under the library's own labels.
      { "Label", {
        "Enable label",
        "# Text",
        "Label text",
        "# Font",
        "Font | Font size",
        "Font color | Use class color",
        "Font flags | Font shadow",
        "# Position",
        "Label anchor point",
        "Label X offset (px) | Label Y offset (px)",
      } },
    }
    assertEqual(#E.TABS, #DESIGN, "the editor has a different number of tabs than designed")
    for i, entry in ipairs(DESIGN) do
      assertEqual(E.TABS[i], entry[1], ("editor tab %d"):format(i))
      local lines = renderTab(ctx, entry[1])
      assertLines(entry[1], lines, entry[2])
    end
  end)
end)

-- options-ui-§7 U-05e: a bespoke editor draws one Heading per subject through the library's Section.
-- Since OptionsWidgets minor 48 (LibKa0s v1.130.0) O.Section takes `parent`, so every editor heading
-- is the library's own, drawn into the editor's releasable container: the Heading at the library's
-- height, the library's recorded spacer under it, and its top gap above every heading but a tab's
-- first. None lands in the page scroll, which a rebuild does not release.
-- red under: a site drawing its own Heading (no library spacer under it), or O.Section called
-- without `parent` (the heading goes to the page scroll).
test("Layout: every editor heading is the library's Section, drawn into the editor, never the page scroll", function()
  withPanels(function(ctx)
    local lib = T.mocks.LibStub("LibKa0s-Options-1.0")
    local L = lib.LAYOUT
    assertTrue(type(L.SECTION_BOTTOM_SPACER) == "number" and type(L.SECTION_TOP_SPACER) == "number",
      "the library publishes no section spacer heights to compare against")
    assertTrue(ctx.scroll ~= nil, "the Panels page has no scroll to keep headings out of")
    local headings = 0
    for _, tab in ipairs(E.TABS) do
      local _, widgets = renderTab(ctx, tab)
      local editor
      for _, w in ipairs(widgets) do if isEditorBody(w) then editor = w end end
      assertTrue(editor ~= nil, tab .. ": no editor body was drawn")
      local kids, first = editor.children, true
      for i, c in ipairs(kids) do
        if c.type == "Heading" then
          headings = headings + 1
          local what = ("%s > %s"):format(tab, tostring(c.text))
          assertEqual(c.height, NS.Helpers.SECTION_HEADING_H, what .. ": not the library's heading height")
          local below, above = kids[i + 1], kids[i - 1]
          assertTrue(below ~= nil and lib.__isSpacer(below) and below.height == L.SECTION_BOTTOM_SPACER,
            what .. ": no library spacer under the heading")
          if not first then
            assertTrue(above ~= nil and lib.__isSpacer(above) and above.height == L.SECTION_TOP_SPACER,
              what .. ": no library gap above the heading")
          end
          first = false
        end
      end
      for _, c in ipairs(ctx.scroll and ctx.scroll.children or {}) do
        assertTrue(c.type ~= "Heading", tab .. ": a heading was drawn into the page scroll")
      end
    end
    assertEqual(headings, 18, "the editor's eighteen subsection headings")
  end)
end)

-- red under: putting the Opacity and fade tab back, or moving General off the front of the strip.
test("Layout: the Panels strip is six tabs, General first and no Opacity and fade", function()
  local want = { "General", "Size and position", "Background and border", "Accent bar", "Artwork",
                 "Label" }
  assertEqual(#E.TABS, #want, "the Panels strip has " .. #E.TABS .. " tabs: "
    .. table.concat(E.TABS, ", "))
  for i, name in ipairs(want) do
    assertEqual(E.TABS[i], name, ("Panels strip tab %d"):format(i))
  end
end)

-- The General tab's editor body, as its children in order (spacers included).
local function generalBody(ctx)
  local list = created()
  local from = #list + 1
  ctx.activeTab = "General"
  E:Rebuild(ctx)
  local body
  for i = from, #list do
    if isEditorBody(list[i]) then body = list[i] end
  end
  return assert(body, "the General tab drew no editor body").children
end

-- The acts carry no heading (options-ui-§7, *No heading over an act*), so the gap above them is
-- what keeps Reset panel and Delete panel from reading as members of Visibility.
--
-- red under: spacing the acts line with EDITOR_ROW_GAP, or with no spacer at all.
test("Layout: General's acts line sits a subsection gap below the Visibility block", function()
  withPanels(function(ctx)
    local kids = generalBody(ctx)
    local headingGap, actsGap
    for i, c in ipairs(kids) do
      local prev = kids[i - 1]
      local isSpacer = prev and prev.type == "SimpleGroup" and prev.layout == nil
      if c.type == "Heading" and c.text == "Visibility" and isSpacer then headingGap = prev.height end
      if isFlowRow(c) and lineOf(c):find("[Reset panel", 1, true) == 1 then
        actsGap = isSpacer and prev.height or 0
      end
    end
    assertTrue(type(headingGap) == "number" and headingGap > 0,
      "no spacer above the Visibility heading to measure against")
    assertTrue(type(actsGap) == "number" and actsGap >= headingGap,
      ("the acts line is %s px below Visibility, less than the %d px between subsections")
        :format(tostring(actsGap), headingGap))
  end)
end)

test("Layout: the band's create box is labeled New panel and says where new panels start", function()
  NS.Registry:DeleteAll()
  local list = created()
  local from = #list + 1
  freshPanelsCtx()
  local box
  for i = from, #list do
    if list[i].type == "EditBox" and list[i].labelText == "New panel" then box = list[i] end
  end
  assertTrue(box ~= nil, "the band drew no New panel box")
  local title, body = tooltipOf(box)
  assertEqual(title, "New panel")
  assertTrue(endsWith(body, NEW_PANELS_NOTE),
    "the New panel tooltip does not point at the General page > New panels: " .. tostring(body))
  NS.Registry:DeleteAll()
end)

test("Layout: the General tab's reworded labels and tooltips", function()
  withPanels(function(ctx)
    local _, widgets = renderTab(ctx, "General")

    local _, copy = tooltipOf(assert(find(widgets, "Copy settings from panel")))
    assertEqual(copy, "Copy everything from another panel except its name and its position (anchor "
      .. "and offsets): size and scale, layer, visibility, opacity and fade, background, border, accent "
      .. "bar, artwork, label, and whether it is enabled. This panel stays where it is.")

    assertEqual((tooltipOf(assert(find(widgets, "Enable this panel")))), "Enable this panel")
    assertEqual((tooltipOf(assert(find(widgets, "Unlock this panel")))), "Unlock this panel")

    local resetTitle, reset = tooltipOf(assert(find(widgets, "[Reset panel" .. ELLIPSIS .. "]")))
    assertEqual(resetTitle, "Reset panel" .. ELLIPSIS)
    assertTrue(endsWith(reset, NEW_PANELS_NOTE),
      "the Reset panel tooltip does not point at the General page > New panels")
    local deleteTitle = tooltipOf(assert(find(widgets, "[Delete panel" .. ELLIPSIS .. "]")))
    assertEqual(deleteTitle, "Delete panel" .. ELLIPSIS)
  end)
end)

test("Layout: the copy tooltip's exclusions are exactly what Registry.CopyFrom skips", function()
  -- The tooltip says "everything except its name and its position (anchor and offsets)". That is
  -- true only while the copy skips id, name, frameName, point, relPoint, x and y and nothing else,
  -- so the claim is checked against a real copy rather than taken on trust.
  local R = NS.Registry
  R:DeleteAll()
  local source = R:New("Source")
  local target = R:New("Target")
  local SKIPPED = { id = true, name = true, frameName = true,
                    point = true, relPoint = true, x = true, y = true }
  R:Set(source.id, "point", "TOPLEFT")
  R:Set(source.id, "x", 40)
  R:Set(source.id, "y", -30)
  R:Set(source.id, "width", 333)
  R:Set(source.id, "enabled", false)
  assertTrue((R:CopyFrom(target.id, source.id)), "the copy was refused")
  local s, t = R:Get(source.id), R:Get(target.id)
  for _, field in ipairs(C.PANEL_FIELD_ORDER) do
    if not SKIPPED[field] then
      assertTrue(NS.Util.DeepEqual(s[field], t[field]),
        ("the copy did not carry %s, so the tooltip's 'everything' is wrong"):format(field))
    end
  end
  assertEqual(t.name, "Target")
  assertEqual(t.point, "CENTER", "the copy moved the anchor")
  assertEqual(t.x, 0, "the copy moved the panel")
  R:DeleteAll()
end)

test("Layout: the Size and position, Accent bar, Artwork and Visibility tooltips", function()
  withPanels(function(ctx)
    local _, size = renderTab(ctx, "Size and position")
    local _, strataTip = tooltipOf(assert(find(size, "Frame strata")))
    assertEqual(strataTip, NS.Helpers.StrataTooltip(C.STRATA) .. " Default: LOW.",
      "the editor's Frame strata row does not carry the library's one strata tooltip")
    -- options-ui-§21, *Rows a Master row multiplies*.
    local _, scale = tooltipOf(assert(find(size, "Panel scale")))
    assertTrue(endsWith(scale, "Multiplied by Master scale on the General page > Master controls."),
      "the Panel scale tooltip does not name Master scale: " .. tostring(scale))

    local _, accent = renderTab(ctx, "Accent bar")
    local _, enable = tooltipOf(assert(find(accent, "Enable accent bar")))
    assertTrue(endsWith(enable, "Everything below on this tab applies only while this is ticked. "
      .. "Default: on."),
      "the Enable accent bar tooltip does not state the dependency: " .. tostring(enable))
    local _, thick = tooltipOf(assert(find(accent, "Bar thickness (px)")))
    assertEqual(thick, "How thick the accent bar is, in pixels. Default: 5 px. Needs Enable accent bar.")

    local _, art = renderTab(ctx, "Artwork")
    local _, fit = tooltipOf(assert(find(art, "[Fit to artwork]")))
    -- options-ui-§21, *Location strings*: the page > tab path, not "(Size and position tab)".
    assertTrue(startsWith(fit, "Overwrites this panel's Width and Height (Panels > Size and "
      .. "position) with "), "the Fit to artwork tooltip does not say what it overwrites: "
      .. tostring(fit))

    local _, general = renderTab(ctx, "General")
    local _, opacity = tooltipOf(assert(find(general, "Panel opacity")))
    assertTrue(startsWith(opacity, "How visible the whole panel is: background, border, accent "
      .. "bars and artwork together."), "the Panel opacity tooltip understates its reach")
    assertTrue(endsWith(opacity, "This is also the opacity a mouseover panel fades up to. "
      .. "Default: 100%. Multiplied by Master opacity on the General page > Master controls."),
      "the Panel opacity tooltip does not end on Master opacity: " .. tostring(opacity))
    -- options-ui-§21, *Dependent rows*: same tab as its parent, so no location tail.
    local _, faded = tooltipOf(assert(find(general, "Faded opacity")))
    assertTrue(endsWith(faded, " Needs Fade unless hovered."),
      "the Faded opacity tooltip does not end on its parent in the 'Needs' form: " .. tostring(faded))
  end)
end)

-- options-ui-§21 and §32, docs/settings/2026-12-30 D-1 and D-7 to D-12: what each hand-drawn row's
-- tooltip ENDS on. Written out, not derived, so a default that moves in C.PANEL_TEMPLATE or a tail that is
-- dropped is red here. The composed rows are held by tests/test_options_groups.lua.
-- red under: a maker attaching the words without E.RowTooltip; a field missing from its tail or unit table.
test("Layout: every hand-drawn Panels row states its default, and what it needs last", function()
  local MASTER = " on the General page > Master controls."
  local ACCENT, LABEL, ART = " Needs Enable accent bar.", " Needs Enable label.", " Needs Artwork."
  local FRAME = "Not read while the panel is attached to a frame. Default: "
  local ENDS = {
    ["General"] = {
      ["Enable this panel"] = "Default: on.", ["Unlock this panel"] = "Default: off.",
      ["Panel visibility"] = "Default: Always.",
      ["Panel opacity"] = "Default: 100%. Multiplied by Master opacity" .. MASTER,
      ["Fade unless hovered"] = "Default: off.",
      ["Faded opacity"] = "0% hides it completely. Default: 0%. Needs Fade unless hovered.",
      ["Hover fade-in duration (seconds)"] = "0 shows it at once. Default: 0.15 seconds. "
        .. "Needs Fade unless hovered.",
      ["Hover fade-out duration (seconds)"] = "0 fades it at once. Default: 0.3 seconds. "
        .. "Needs Fade unless hovered.",
    },
    ["Size and position"] = {
      ["Target frame"] = "whenever an addon loads. Default: empty.",
      ["Left padding (px)"] = "Default: 0 px. Needs Target frame.",
      ["Bottom padding (px)"] = "Default: 0 px. Needs Target frame.",
      ["Width (px)"] = FRAME .. "240 px.", ["Height (px)"] = FRAME .. "120 px.",
      ["Panel scale"] = "Default: 1. Multiplied by Master scale" .. MASTER,
      ["Anchor point"] = FRAME .. "CENTER.", ["Screen anchor point"] = FRAME .. "CENTER.",
      ["X offset"] = FRAME .. "0 px.", ["Y offset"] = FRAME .. "0 px.",
      ["Frame level"] = "Default: 0.",
    },
    ["Background and border"] = { ["Background texture"] = "Default: Solid." },
    ["Accent bar"] = {
      ["Top"] = "Default: on." .. ACCENT, ["Bottom"] = "Default: off." .. ACCENT,
      ["Left"] = "Default: off." .. ACCENT, ["Right"] = "Default: off." .. ACCENT,
    },
    ["Artwork"] = {
      ["Artwork"] = "Default: None.",
      ["Custom texture path"] = "with no error. Default: empty." .. ART,
      ["Fill"] = "Default: Fit (contain)." .. ART, ["Artwork scale"] = "Default: 1." .. ART,
      ["Artwork anchor point"] = "Default: CENTER." .. ART,
      ["Draw layer"] = "Default: Above background." .. ART,
      ["Artwork X offset (px)"] = "Default: 0 px." .. ART, ["Artwork Y offset (px)"] = "Default: 0 px." .. ART,
      ["Rotation"] = "Default: 0\194\176." .. ART,
      ["Flip horizontal"] = "Default: off." .. ART, ["Flip vertical"] = "Default: off." .. ART,
      ["Artwork opacity"] = "Default: 100%." .. ART, ["Blend mode"] = "Default: Normal." .. ART,
      ["Use class color"] = "Default: off." .. ART, ["Desaturate"] = "Default: off." .. ART,
      ["Artwork color"] = ART,
    },
    ["Label"] = {
      ["Enable label"] = "Default: off.", ["Label text"] = "Default: empty." .. LABEL,
      ["Label anchor point"] = "Default: CENTER." .. LABEL,
      ["Label X offset (px)"] = "Default: 0 px." .. LABEL, ["Label Y offset (px)"] = "Default: 0 px." .. LABEL,
    },
  }
  withPanels(function(ctx)
    for tab, rows in pairs(ENDS) do
      local _, widgets = renderTab(ctx, tab)
      for label, want in pairs(rows) do
        local _, body = tooltipOf(assert(find(widgets, label), tab .. " drew no " .. label))
        assertTrue(endsWith(body, want), ("%s > %s does not end on '%s': %s"):format(tab, label, want,
          tostring(body)))
        assertTrue(body:find("UI units", 1, true) == nil, label .. " still counts in UI units")
      end
    end
    local _, art = renderTab(ctx, "Artwork")
    local _, fill = tooltipOf(assert(find(art, "Fill")))
    assertTrue(fill:find("Stretch ignores Artwork scale", 1, true) ~= nil, "Fill names no such row as Scale")
    local _, general = renderTab(ctx, "General")
    for _, label in ipairs({ "Panel opacity", "Faded opacity" }) do
      assertEqual(assert(find(general, label)).isPercent, true, label .. " is not a percent")
    end
    assertEqual(assert(find(art, "Artwork opacity")).isPercent, true, "Artwork opacity is not a percent")
  end)
end)

-- options-ui-§32: a row nothing reads right now is gray, and follows the record without a rebuild.
-- Each step writes one field through the registry and runs the page's refreshers, as MSG.PANEL does.
-- red under: a tab dropping grayWhile or grayRows; a new row left out of its group; an E.UNREAD
-- question reading the wrong field.
test("Layout: a Panels row that does nothing right now is gray, and comes back with what it needs", function()
  withPanels(function(ctx, rec)
    local widgets
    local function open(tab)
      local _, made = renderTab(ctx, tab)
      widgets = made
    end
    local function set(field, value)
      assertTrue(NS.Registry:Set(rec.id, field, value), "the registry refused " .. field)
      for _, fn in ipairs(ctx.refreshers) do fn() end
    end
    -- Every control carrying a value, but the ones named live.
    local VALUE = { CheckBox = true, Slider = true, Dropdown = true, ColorPicker = true, EditBox = true }
    local function assertGray(what, want, live)
      local seen = 0
      for _, w in ipairs(widgets) do
        if VALUE[w.type] and w.labelText and not (live and live[w.labelText]) then
          seen = seen + 1
          assertEqual(w.disabled and true or false, want, what .. ": " .. w.labelText)
        end
      end
      assertTrue(seen > 0, what .. " checked no control")
    end

    open("Accent bar")
    local SWITCH = { ["Enable accent bar"] = true }
    assertGray("the accent bar on", false)
    set("accentEnabled", false)
    assertGray("the accent bar off", true, SWITCH)
    assertTrue(not find(widgets, "Enable accent bar").disabled, "the switch grayed itself")
    set("accentEnabled", true)
    assertGray("the accent bar on again", false)

    open("Label")
    assertGray("the label off", true, { ["Enable label"] = true })
    set("labelEnabled", true)
    assertGray("the label on", false)

    open("General")
    local FADE = { "Faded opacity", "Hover fade-in duration (seconds)", "Hover fade-out duration (seconds)" }
    for _, label in ipairs(FADE) do
      assertTrue(find(widgets, label).disabled, label .. " is live with no fade")
    end
    set("mouseover", true)
    for _, label in ipairs(FADE) do
      assertTrue(not find(widgets, label).disabled, label .. " stayed gray under its switch")
    end

    open("Artwork")
    local PATH = { ["Artwork"] = true, ["Custom texture path"] = true }
    assertGray("no artwork", true, { ["Artwork"] = true })
    assertTrue(find(widgets, "[Fit to artwork]").disabled, "Fit to artwork is live with no artwork")
    set("artTexture", "Custom")
    set("artFill", "FIT")
    assertGray("a custom artwork under Fit", false)
    set("artFill", "STRETCH")
    local PLACED = { ["Artwork anchor point"] = true, ["Artwork X offset (px)"] = true,
                     ["Artwork Y offset (px)"] = true }
    for label in pairs(PLACED) do
      assertTrue(find(widgets, label).disabled, label .. " is live under Stretch")
    end
    assertTrue(find(widgets, "Artwork scale").disabled, "Artwork scale is live under Stretch")
    for _, fill in ipairs({ "FILL", "TILE" }) do
      set("artFill", fill)
      assertTrue(not find(widgets, "Artwork scale").disabled, "Artwork scale is gray under " .. fill)
      for label in pairs(PLACED) do
        assertTrue(find(widgets, label).disabled, label .. " is live under " .. fill)
      end
    end
    set("artFill", "STATIC")
    assertGray("a custom artwork at its native size", false, PATH)
  end)
end)

-- The size and position rows and the paddings gray the opposite way round (#13, D-8).
-- red under: either group dropping its grayWhile, or the new anchor row left out of `geometry`.
test("Layout: the paddings are gray while not attached, the size and position rows while attached", function()
  local target = T.mocks.CreateFrame("Frame", "PMTestLayoutDock")
  target:SetSize(200, 100)
  target:Show()
  rawset(_G, "PMTestLayoutDock", target)
  local PADS = { "Left padding (px)", "Right padding (px)", "Top padding (px)", "Bottom padding (px)" }
  local GEOMETRY = { "Width (px)", "Height (px)", "Anchor point", "Screen anchor point", "X offset", "Y offset" }
  local ok, err = pcall(withPanels, function(ctx, rec)
    local _, widgets = renderTab(ctx, "Size and position")
    local function assertState(attached)
      for _, label in ipairs(PADS) do
        assertEqual(find(widgets, label).disabled and true or false, not attached, label)
      end
      for _, label in ipairs(GEOMETRY) do
        assertEqual(find(widgets, label).disabled and true or false, attached, label)
      end
      assertTrue(not find(widgets, "Panel scale").disabled, "Panel scale is read either way")
    end
    assertState(false)
    NS.Registry:Set(rec.id, "attachTo", "PMTestLayoutDock")
    for _, fn in ipairs(ctx.refreshers) do fn() end
    assertState(true)
    NS.Registry:Set(rec.id, "attachTo", "")
    for _, fn in ipairs(ctx.refreshers) do fn() end
    assertState(false)
  end)
  rawset(_G, "PMTestLayoutDock", nil)
  if not ok then error(err, 0) end
end)

-- A panel hangs from two points (options-ui-§33, docs/settings/2026-12-30 D-1). The page used to offer
-- one row, named for the screen's point and writing the panel's own.
-- red under: the new row writing `point`, or the old row writing both.
test("Layout: the two anchor rows write one point each, and the panel hangs from both", function()
  withPanels(function(ctx, rec)
    local _, widgets = renderTab(ctx, "Size and position")
    assert(find(widgets, "Anchor point")):__fire("OnValueChanged", "TOPLEFT")
    local live = NS.Registry:Get(rec.id)
    assertEqual(live.point, "TOPLEFT")
    assertEqual(live.relPoint, "CENTER", "Anchor point moved the screen's point too")
    assert(find(widgets, "Screen anchor point")):__fire("OnValueChanged", "TOPRIGHT")
    live = NS.Registry:Get(rec.id)
    assertEqual(live.point, "TOPLEFT", "Screen anchor point moved the panel's own point")
    assertEqual(live.relPoint, "TOPRIGHT")
    local point, _, relPoint = NS.Canvas:FrameFor(rec.id):GetPoint(1)
    assertEqual(point, "TOPLEFT")
    assertEqual(relPoint, "TOPRIGHT", "the panel does not hang from the screen point picked")
  end)
end)

-- ── The General page ────────────────────────────────────────────────────────────

local MOVING_NOTE = "These only matter while panels are unlocked: untick Lock frame on the General "
  .. "page > Master controls, or tick Unlock this panel on Panels > General."

test("Layout: Moving panels pairs each switch with what it governs", function()
  -- The flow engine pairs consecutive rows of a group, so this order IS the two lines:
  -- [Show names while unlocked][Unlock outline thickness (px)] / [Snap to grid][Grid size (px)].
  local want = { "settings.showLabels", "settings.unlockOutlineSize",
                 "settings.snapToGrid", "settings.gridSize" }
  local got = {}
  for _, row in ipairs(NS.Schema.ProfileRows()) do
    if row.group == "Moving panels" then got[#got + 1] = row.path end
  end
  assertEqual(#got, #want, "Moving panels holds a different number of rows")
  for i, path in ipairs(want) do
    assertEqual(got[i], path, ("Moving panels row %d"):format(i))
    local row = NS.Schema:FindRow(path)
    assertTrue(not row.startsLine and not row.wide and not row.solo,
      path .. " forces a line break, so the pairing above is not what renders")
    assertTrue(row.tooltip:find(MOVING_NOTE .. " Default: ", 1, true) ~= nil,
      path .. " lost the unlock cross-reference, or its default sentence does not follow it")
  end
end)

-- options-ui-§21 (units), §32 (a setting's tooltip states its default) and §33 (opacity is a percent):
-- docs/settings/2026-12-30, D-5 and D-6. The sentence is the library's own reading of the row, so a
-- default that moves without its words is red here.
-- red under: any of the eight losing its default sentence or its unit; a default changed in the row and
-- not in the tooltip; Default opacity drawn as 0 to 1; Grid size live while Snap to grid is off; the
-- unlock outline's tooltip naming a color, which is the skin's to choose (PM-075).
test("Layout: the Moving panels and New panels rows state their unit and their default", function()
  local LABELS = {
    ["settings.showLabels"] = "Show names while unlocked",
    ["settings.unlockOutlineSize"] = "Unlock outline thickness (px)",
    ["settings.snapToGrid"] = "Snap to grid",
    ["settings.gridSize"] = "Grid size (px)",
    ["settings.defaultWidth"] = "Default width (px)",
    ["settings.defaultHeight"] = "Default height (px)",
    ["settings.defaultStrata"] = "Default frame strata",
    ["settings.defaultAlpha"] = "Default opacity",
  }
  local lib = T.mocks.LibStub("LibKa0s-Options-1.0")
  for path, label in pairs(LABELS) do
    local row = NS.Schema:FindRow(path)
    assertEqual(row.label, label)
    local tail = path == "settings.gridSize" and " Needs Snap to grid." or ""
    local want = " " .. lib.__defaultSentence(row) .. tail
    assertTrue(endsWith(row.tooltip, want), ("%s does not end on '%s': %s"):format(path, want, row.tooltip))
    assertTrue(row.tooltip:find("UI units", 1, true) == nil, path .. " still counts in UI units")
  end
  assertTrue(NS.Schema:FindRow("settings.unlockOutlineSize").tooltip:lower():find("gold", 1, true) == nil,
    "the unlock outline is called gold, and only Ka0s Default draws it gold")
  assertEqual(NS.Schema:FindRow("settings.defaultAlpha").isPercent, true, "Default opacity is not a percent")
  local grid = NS.Schema:FindRow("settings.gridSize")
  local s = NS.db.profile.settings
  local was = s.snapToGrid
  s.snapToGrid = false
  local off = grid.disabledIf(grid)
  s.snapToGrid = true
  local on = grid.disabledIf(grid)
  s.snapToGrid = was
  assertEqual(off, true, "Grid size stays live while Snap to grid is off")
  assertEqual(on, false, "Grid size is gray while Snap to grid is on")
end)

test("Layout: each New panels default says where panels are made", function()
  for _, path in ipairs({ "settings.defaultWidth", "settings.defaultHeight",
                          "settings.defaultStrata", "settings.defaultAlpha" }) do
    local row = NS.Schema:FindRow(path)
    assertEqual(row.group, "New panels")
    assertTrue(row.tooltip:find("Panels are made on the Panels page.", 1, true) ~= nil,
      path .. " does not say where panels are made")
  end
  -- And the strata row still carries the library's tier text, once (PAN-L20 is O.StrataTooltip).
  local strata = NS.Schema:FindRow("settings.defaultStrata")
  local tip = NS.Helpers.StrataTooltip(C.STRATA)
  local first = strata.tooltip:find(tip, 1, true)
  assertTrue(first ~= nil, "Default frame strata lost the library's strata tooltip")
  assertTrue(strata.tooltip:find(tip, first + 1, true) == nil, "the strata tiers are stated twice")
end)

-- Show the General page on one tab and answer the widgets it created.
local function generalTab(tab)
  local ctx = NS.Panel.general
  local list = created()
  local from = #list + 1
  ctx.activeTab = tab
  ctx._dirty = true
  ctx.panel:GetScript("OnShow")(ctx.panel)
  local out = {}
  for i = from, #list do out[#out + 1] = list[i] end
  return out
end

-- THE COMPOSED WORDS ARE THE LIBRARY'S (options-ui-§15, anti-pattern #106; docs/settings-rework/
-- 2026-12-09, S1). This addon reaches them only through `notes`, `resetPositionTooltip` and
-- `lockIsPreview`: each row's tooltip opens on the composer's canonical sentence, and a note, where
-- there is one, is one sentence after it.
--
-- red under: a `tooltip` key back in any wire() call in settings/Schema.lua, or dropping
-- `lockIsPreview = true` from the MasterControls spec.
local LOCK_PREVIEW_TIP = "Stop the frame being dragged. While it is unlocked the display shows "
  .. "placeholder content, or your own content, so it can be seen and placed; this is the addon's test "
  .. "mode."

test("Layout: Master controls carries the composer's words, this addon's only as notes", function()
  local CANONICAL = {
    ["settings.enabled"]    = "Turn the addon off without unloading it.",
    ["settings.visibility"] = "When this addon's display is shown at all.",
    ["settings.scale"]      = "Scales the whole addon's display.",
    ["settings.alpha"]      = "Opacity of the whole addon's display.",
    ["state.locked"]        = LOCK_PREVIEW_TIP,
    ["state.debugConsole"]  = "Show this session's developer log window.",
  }
  local NOTED = { ["settings.enabled"] = true, ["settings.scale"] = true, ["settings.alpha"] = true,
                  ["state.locked"] = true }
  for path, canonical in pairs(CANONICAL) do
    local row = NS.Schema:FindRow(path)
    assertTrue(row ~= nil, "no composed row at " .. path)
    if NOTED[path] then
      assertTrue(startsWith(row.tooltip, canonical .. " "),
        path .. " does not open on the composer's words: " .. tostring(row.tooltip))
      local note = row.tooltip:sub(#canonical + 2)
      assertTrue(note:find("%.%s") == nil and note:sub(-1) == ".",
        path .. "'s note is not one sentence: " .. note)
    else
      assertEqual(row.tooltip, canonical, path .. " carries words of this addon's own")
    end
  end
end)

test("Layout: Lock frame shows the exact options-ui-§15 lockIsPreview tooltip", function()
  local row = NS.Schema:FindRow("state.locked")
  assertTrue(startsWith(row.tooltip, LOCK_PREVIEW_TIP),
    "Lock frame does not carry the library's lockIsPreview sentence: " .. tostring(row.tooltip))
  assertTrue(endsWith(row.tooltip, "Session-only, so a reload locks every panel again; combat locks "
    .. "them for the fight and unlocks them when it ends."), "Lock frame lost its session-only note")
end)

test("Layout: Reset position names the panels, and the header Defaults says what Reset all says",
  function()
    local reset
    for _, w in ipairs(generalTab("Master controls")) do
      if w.type == "Button" and w.text == "Reset position" then reset = w end
    end
    assertTrue(reset ~= nil, "the Master controls tab drew no Reset position button")
    local _, body = tooltipOf(reset)
    assertEqual(body, "Move every panel back to the middle of the screen.")
    -- options-ui-§12: the global reset's header Defaults carries O.ResetAllTooltip(), nothing else.
    local tip = NS.Panel.general.panel.defaultsTooltip
    assertTrue(type(tip) == "string" and tip ~= "", "the General page's Defaults has no tooltip")
    assertEqual(tip, NS.Helpers.ResetAllTooltip(),
      "the General page's Defaults tooltip is not the library's Reset all settings text")
  end)

test("Layout: Recover panels leads the Master controls tab's buttons, above the resets", function()
  local order, recover = {}, nil
  for _, w in ipairs(generalTab("Master controls")) do
    if w.type == "Button" and w.text then
      order[#order + 1] = w.text
      if w.text == "Recover panels" then recover = w end
    end
  end
  local joined = table.concat(order, ", ")
  assertTrue(recover ~= nil, "the Master controls tab drew no Recover panels button: " .. joined)
  local at = {}
  for i, text in ipairs(order) do at[text] = at[text] or i end
  assertTrue(at["Reset position"] ~= nil and at["Recover panels"] < at["Reset position"],
    "Recover panels is not above Reset position: " .. joined)
  local _, body = tooltipOf(recover)
  assertTrue(endsWith(body, "Unlike Reset position below, panels that are on screen stay where "
    .. "they are."), "the Recover panels tooltip does not contrast it with Reset position")

  -- And it is no longer drawn on Moving panels.
  for _, w in ipairs(generalTab("Moving panels")) do
    assertTrue(not (w.type == "Button" and w.text == "Recover panels"),
      "Recover panels is still drawn on the Moving panels tab")
  end
end)
