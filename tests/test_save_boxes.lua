-- The Panels page's five text boxes are save boxes (options-ui-§36, standalone-windows "Typed text is saved
-- on Enter or Save, and the box shows whether it is"; Ka0sAddonsCommonTasks docs/2026-12-31-SAVE_BOXES).
-- Every case drives the real page through tests/save_box_bench.lua, whose edit boxes behave as the client's.

local T = _G.PM_TEST
local NS = T.NS
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local E, R = NS.PanelEditor, NS.Registry
local B = dofile("tests/save_box_bench.lua")(T.mocks)

-- The four boxes that edit one panel: where each is drawn, the record field it stores, and two values.
local BOXES = {
  { label = "Panel name", tab = "General", field = "name", old = "Alpha", new = "Omega" },
  { label = "Target frame", tab = "Size and position", field = "attachTo", old = "ChatFrame1", new = "Minimap" },
  { label = "Custom texture path", tab = "Artwork", field = "artCustomPath", old = "art\\a.tga", new = "art\\b.tga" },
  { label = "Label text", tab = "Label", field = "labelText", old = "Damage", new = "Damage Meter" },
}

local function state(w) return NS.Helpers.SaveBoxState(w) end

--- The page's box captioned `label` that is on screen now.
local function box(label)
  local list = T.mocks.LibStub("AceGUI-3.0", true).__created
  for i = #list, 1, -1 do
    local w = list[i]
    if w.type == "EditBox" and w.labelText == label and not w.__released then return w end
  end
  error("no box captioned " .. label, 2)
end

local function show(ctx, id, tab)
  E.__setSelectedID(id)
  ctx.activeTab = tab
  E:Rebuild(ctx)
end

--- Run `body(ctx, one, two)` on a built, wired page with two panels, each holding `row.old` (panel names
--- are unique, so the second keeps its own), panel one selected on `row.tab`.
local function onPage(row, body)
  B.run(function()
    R:DeleteAll()
    local one, two = R:New("Alpha"), R:New("Beta")
    if row.field and row.field ~= "name" then
      assertTrue(R:Set(one.id, row.field, row.old)); assertTrue(R:Set(two.id, row.field, row.old))
    end
    -- The Label text box is off while the label is (docs/settings/2026-12-30, D-12).
    if row.field == "labelText" then
      R:Set(one.id, "labelEnabled", true); R:Set(two.id, "labelEnabled", true)
    end
    if row.field == "artCustomPath" then
      R:Set(one.id, "artTexture", NS.Constants.ARTWORK_CUSTOM); R:Set(two.id, "artTexture", NS.Constants.ARTWORK_CUSTOM)
    end
    local ctx = NS.Helpers.CreatePanel(nil, "Panels", { pageKey = "panels" })
    ctx.dropdowns, ctx.rebuilders, ctx.refreshers = {}, {}, ctx.refreshers or {}
    -- The bus as E:WireBus has it, onto this page: structural rebuilds, scalar refreshes in place.
    local ev = NS.NewBusTarget()
    ev:RegisterMessage(R.MSG.PANELS, function() E:Rebuild(ctx) end)
    ev:RegisterMessage(R.MSG.PANEL, function(_, id)
      if id ~= E.__getSelectedID() then return end
      for _, fn in ipairs(ctx.refreshers) do fn() end
    end)
    local ok, err = pcall(function()
      E:BuildPage(ctx)
      show(ctx, one.id, row.tab or "General")
      body(ctx, one, two)
    end)
    ev:UnregisterAllMessages()
    NS.Helpers.DropSaveDrafts()
    E.__setSelectedID(nil)
    R:DeleteAll()
    if not ok then error(err, 0) end
  end)
end

for _, row in ipairs(BOXES) do
  local function stored(rec) return R:Get(rec.id)[row.field] end

  test(row.label .. ": typing, leaving and a page redraw store nothing and keep the text", function()
    -- red under: a box that stores on leaving, or a rebuild that reads the record over unsaved text.
    onPage(row, function(ctx, one)
      local w = box(row.label)
      assertEqual(state(w), "saved"); assertEqual(w:GetText(), row.old); assertFalse(B.edge(w))
      B.type(w, row.new)
      assertEqual(state(w), "unsaved"); assertTrue(B.edge(w)); assertEqual(B.word(w), "Save")
      B.leave(w)
      assertEqual(state(w), "unsaved"); assertEqual(stored(one), row.old)
      R:Set(one.id, "alpha", 0.4)                    -- a write elsewhere: the editor refreshes in place
      assertEqual(w:GetText(), row.new)
      E:Rebuild(ctx)                                 -- the page is drawn again: a new widget
      local again = box(row.label)
      assertTrue(again ~= w, "the rebuild kept the widget, so the case proves nothing")
      assertEqual(again:GetText(), row.new); assertEqual(state(again), "unsaved")
      assertEqual(stored(one), row.old)
    end)
  end)

  test(row.label .. ": a tab click away and back keeps the unsaved text", function()
    onPage(row, function(ctx, one)
      B.type(box(row.label), row.new)
      E:SelectTab(ctx, row.tab == "Accent bar" and "General" or "Accent bar")
      E:SelectTab(ctx, row.tab)
      local w = box(row.label)
      assertEqual(w:GetText(), row.new); assertEqual(state(w), "unsaved"); assertEqual(stored(one), row.old)
    end)
  end)

  test(row.label .. ": Enter stores the text, and so does the Save button", function()
    onPage(row, function(_, one)
      B.type(box(row.label), "  " .. row.new .. " ")
      B.press(box(row.label), "Enter")
      local w = box(row.label)                       -- a rename draws the page again
      assertEqual(stored(one), row.new); assertEqual(w:GetText(), row.new)
      assertEqual(state(w), "justSaved"); assertEqual(B.word(w), "Saved"); assertTrue(B.edge(w))
      B.wait()
      assertEqual(state(w), "saved"); assertEqual(B.word(w), "Saved"); assertFalse(B.edge(w))
      B.type(w, row.old)
      B.click(w)
      assertEqual(stored(one), row.old)
      assertEqual(state(box(row.label)), "justSaved")
    end)
  end)

  test(row.label .. ": Escape puts the stored text back and lets go of the keys", function()
    onPage(row, function(_, one)
      local w = box(row.label)
      B.type(w, row.new)
      B.press(w, "Escape")
      assertEqual(w:GetText(), row.old); assertEqual(state(w), "saved")
      assertFalse(w.editbox:HasFocus()); assertEqual(stored(one), row.old)
    end)
  end)

  test(row.label .. ": unsaved text stays with its panel, and is there when that panel is picked again", function()
    -- red under: no draftKey, or one that does not name the panel or the field.
    onPage(row, function(ctx, one, two)
      B.type(box(row.label), row.new)
      show(ctx, two.id, row.tab)
      local other = box(row.label)
      assertEqual(other:GetText(), stored(two)); assertEqual(state(other), "saved")
      show(ctx, one.id, row.tab)
      assertEqual(box(row.label):GetText(), row.new); assertEqual(state(box(row.label)), "unsaved")
    end)
  end)

  test(row.label .. ": a value written elsewhere shows at once, or waits under unsaved text", function()
    onPage(row, function(_, one)
      assertTrue(R:Set(one.id, row.field, row.new))
      assertEqual(box(row.label):GetText(), row.new); assertEqual(state(box(row.label)), "saved")
      B.type(box(row.label), "typed")
      assertTrue(R:Set(one.id, row.field, row.old))
      assertEqual(box(row.label):GetText(), "typed")
      B.press(box(row.label), "Escape")
      assertEqual(box(row.label):GetText(), row.old)
    end)
  end)

  test(row.label .. ": a profile change drops the unsaved text", function()
    -- red under: no DropSaveDrafts. The other profile's panels carry the same ids and the same text.
    onPage(row, function(_, one)
      local db, before = NS.db, NS.db.profile
      B.type(box(row.label), row.new)
      db.profile = NS.Util.DeepCopy(before)
      local ok, err = pcall(function()
        db.__fire("OnProfileChanged", db, "Other")
        assertEqual(E.__getSelectedID(), one.id, "the other profile opened on another panel")
        assertEqual(box(row.label):GetText(), row.old); assertEqual(state(box(row.label)), "saved")
        assertEqual(stored(one), row.old)
      end)
      db.profile = before
      db.__fire("OnProfileChanged", db, "Mock - Realm")
      if not ok then error(err, 0) end
    end)
  end)
end

test("Panel name: a taken or empty name is refused, said in chat, and stays in the box unsaved", function()
  -- red under: the old name put back over the text, or a refusal the box takes for a save.
  onPage(BOXES[1], function(_, one)
    for text, why in pairs({ Beta = "already exists", [""] = "needs a name" }) do
      local w, from = box("Panel name"), #T.mocks.__chat
      B.type(w, text)
      B.press(w, "Enter")
      assertEqual(w:GetText(), text); assertEqual(state(w), "unsaved")
      assertEqual(R:Get(one.id).name, "Alpha")
      assertEqual(#T.mocks.__chat, from + 1)
      assertTrue(T.mocks.__chat[from + 1]:find(why, 1, true) ~= nil, T.mocks.__chat[from + 1])
    end
  end)
end)

test("Target frame: a name that would back the panel with itself is refused and stays unsaved", function()
  onPage(BOXES[2], function(_, one)
    local w = box("Target frame")
    B.type(w, R.FrameName(one))
    B.press(w, "Enter")
    assertEqual(w:GetText(), R.FrameName(one)); assertEqual(state(w), "unsaved")
    assertEqual(R:Get(one.id).attachTo, "ChatFrame1")
  end)
end)

test("Target frame, Custom texture path and Label text: emptied and saved, each stores nothing", function()
  for i = 2, 4 do
    local row = BOXES[i]
    onPage(row, function(_, one)
      local w = box(row.label)
      B.type(w, "")
      assertEqual(state(w), "unsaved")
      B.click(w)
      B.wait()
      assertEqual(R:Get(one.id)[row.field], ""); assertEqual(state(w), "empty")
    end)
  end
end)

test("Custom texture path: while another artwork is picked the box is off and saves nothing", function()
  onPage(BOXES[3], function(_, one)
    local w = box("Custom texture path")
    B.type(w, "art\\b.tga")
    R:Set(one.id, "artTexture", "NONE")
    assertTrue(w.disabled)
    B.click(w)
    assertEqual(R:Get(one.id).artCustomPath, "art\\a.tga")
    assertEqual(w:GetText(), "art\\b.tga")
  end)
end)

test("New panel: an add box, which holds unsaved text until it makes the panel and is then empty", function()
  onPage({}, function(ctx)
    local w = ctx.__pmNewBox
    assertEqual(state(w), "empty")
    B.type(w, "Gamma")
    B.leave(w)
    E:Rebuild(ctx)
    assertEqual(state(w), "unsaved"); assertEqual(w:GetText(), "Gamma")
    assertEqual(R:FindByName("Gamma"), nil, "a panel was made without Enter or Save")
    B.click(w)
    assertTrue(R:FindByName("Gamma") ~= nil)
    assertEqual(w:GetText(), ""); assertEqual(state(w), "justSaved")
    B.wait()
    assertEqual(state(w), "empty")
    B.type(w, "Delta")
    B.press(w, "Enter")
    assertTrue(R:FindByName("Delta") ~= nil)
  end)
end)

test("New panel: a taken name is refused and stays unsaved; Escape empties the box", function()
  onPage({}, function(ctx)
    local w, before = ctx.__pmNewBox, #R:All()
    B.type(w, "Beta")
    B.press(w, "Enter")
    assertEqual(#R:All(), before); assertEqual(w:GetText(), "Beta"); assertEqual(state(w), "unsaved")
    B.press(w, "Escape")
    assertEqual(w:GetText(), ""); assertEqual(state(w), "empty")
  end)
end)

test("Save boxes: every EditBox the settings files make is handed to the library's save box", function()
  -- red under: a new hand-made box whose OnEnterPressed the addon sets itself (anti-pattern #151).
  local made, saved = 0, 0
  for _, name in ipairs({ "Panel", "PanelEditor", "PanelEditorTabs", "PanelEditorAttach", "PanelEditorLabel" }) do
    local f = assert(io.open("settings/" .. name .. ".lua", "r"))
    local body = f:read("*a")
    f:close()
    made = made + select(2, body:gsub('acquire%("EditBox"%)', ""))
    saved = saved + select(2, body:gsub('[%s%.]saveBox%(k?%.?ctx, rec, ', "")) + select(2, body:gsub("Helpers%.SaveBox%(newBox", ""))
    assertEqual(body:find('SetCallback%("OnEnterPressed"'), nil, name .. ".lua sets OnEnterPressed itself")
  end
  assertEqual(made, 5); assertEqual(saved, made)
end)
