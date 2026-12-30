local _, NS = ...
NS.PanelEditor = NS.PanelEditor or {}
local E = NS.PanelEditor
local C = NS.Constants
local print = NS.Print   -- secret-safe, [PM]-prefixed shared printer (events-frames-taint-§8)

local AceGUI = LibStub and LibStub("AceGUI-3.0", true)

-- Every AceGUI widget this file acquires, painted for this addon's skin (skinning-§3). The handle
-- above is AceGUI itself, not the Options instance's owner proxy, so nothing else paints them:
-- NS.SkinPaintAce does (core/SkinSetup.lua), nothing while the Scope's Ignore settings panel is on
-- (a new profile's default), and the release hands each back to AceGUI's shared pool stock. The
-- Ka0sMedia_* pickers paint as a Dropdown. The ColorPicker's Blizzard frame has no painter and stays
-- stock.
local function acquire(wtype)
  local w = AceGUI:Create(wtype)
  NS.SkinPaintAce(w)
  return w
end

-- ── The Panels subcategory's body ───────────────────────────────────────────────
-- The chrome band's two controls — the panel picker and the create box, one row — and one panel's
-- appearance editor under a six-tab strip. The six page-wide acts live on the editor's own General
-- tab, which is first (options-ui-§14, standard v2.40.0). This is the structural page: its content depends on how many panels exist, so it lives
-- behind `rebuilders` and is repainted only when the SET of panels changes (options-ui-§11) or when
-- a tab is clicked, never on every OnShow.
--
-- It lives in its own file rather than in settings/Panel.lua because the editor is the largest thing
-- on the page by a wide margin and has nothing to do with the page's chrome (layout-§1 permits an
-- oversized file to be peeled into siblings in the same folder). settings/Panel.lua keeps the
-- header, the scroll frame, the tooltip, the schema renderer, the landing page and registration, and
-- drives this file through E:WireBus / E:BuildPage / E:Rebuild.
--
-- What is ON each of the editor's six tabs lives one file further out, in
-- settings/PanelEditorTabs.lua (layout-§1, PanelMaster#47): the tab names, the editor's vertical
-- rhythm and buildPanelEditor. This file keeps the page -- the selection, the mutation actions, the
-- control kit the tabs are drawn with, the strip, the chrome band, the rebuilder and the bus -- and
-- reaches the tabs through one call, buildPanelEditor, plus the strip's two tab tables.

-- ── Helpers shared with settings/Panel.lua ──────────────────────────────────────
-- The editor draws with the PAGE's helpers: the scroll frame it is emitted into, the tooltip
-- attacher, the section heading, the paired-button width and the open-dropdown registry all belong
-- to settings/Panel.lua, and a second copy here would give the two halves two subtly different looks
-- the first time either was edited.
--
-- They are bound on first use rather than captured at load, because the TOC loads THIS file before
-- settings/Panel.lua — the page has to be able to reach the editor by the time it registers, so the
-- editor cannot depend on the page existing yet at load time.
local attachTooltip, ensureScroll
local trackDropdown, forgetDropdowns, safeRun, createMediaPicker

-- The editor tabs' half, published by settings/PanelEditorTabs.lua as E.__editorTabs and bound here
-- the same way, so the two editor files may load in either order. `makePairButton` and
-- `BUTTON_PAIR_REL` are no longer bound here: the only controls that used them are on the tabs.
local EDITOR_TABS, IS_EDITOR_TAB, buildPanelEditor

-- `section`, `addSpacer` and `ROW_VSPACER` are no longer among them. They drew the two untabbed
-- "Create" and "Edit" headings and the gaps around them, and both sections have moved into the
-- page's chrome band (options-ui-§14) where a scroll-anchored heading cannot go. The in-tab
-- subsection headings (options-ui-§7) are the library's O.Section drawn into the editor's own
-- container (settings/PanelEditorTabs.lua), so SECTION_HEADING_H left with the hand-built copy.
local function bindHelpers()
  local tabs = E.__editorTabs
  if tabs then
    EDITOR_TABS, IS_EDITOR_TAB, buildPanelEditor = tabs.EDITOR_TABS, tabs.IS_EDITOR_TAB,
                                                   tabs.buildPanelEditor
  end
  local ui = NS.Panel and NS.Panel.__ui
  if not ui then return end
  attachTooltip,  ensureScroll                    = ui.attachTooltip, ui.ensureScroll
  trackDropdown,  forgetDropdowns, safeRun        = ui.trackDropdown, ui.forgetDropdowns, ui.safeRun
  createMediaPicker                               = ui.createMediaPicker
end

local function runRebuilders(ctx)
  bindHelpers()
  -- Every refresher closure holds a widget this rebuild is about to hand back to AceGUI's pool, so
  -- the list is emptied FIRST and repopulated as each control is built again. A survivor would
  -- re-sync a released widget the next time a field changed — by which point AceGUI has recycled it
  -- into something else entirely.
  for i = #ctx.refreshers, 1, -1 do ctx.refreshers[i] = nil end
  for i, fn in ipairs(ctx.rebuilders) do safeRun(fn, "Panels rebuilder " .. i) end
end

-- The panel currently being edited, as an id. The Panels page shows ONE editor at a time, chosen
-- from a dropdown: a page that stacked every panel's editor grew past a screen at three panels and
-- past a scrollbar's usefulness at ten, and rebuilding all of them on every create/delete is the
-- O(N) teardown options-ui-§11 exists to prevent. nil means "nothing selected yet".
local selectedID

-- Test seams for the selection. It is a file-local, and the whole of the page's scalar-refresh
-- policy is phrased in terms of it ("is this the panel the user is looking at?"), so a test has to
-- be able to read it and to put the page on a chosen panel.
function E.__getSelectedID() return selectedID end
function E.__setSelectedID(id) selectedID = id end

-- The record the page is showing, resolved FRESH, or nil when nothing is selected.
--
-- Every control in the chrome band calls this from inside its own callback rather than closing over
-- a record, and that is the difference between the band and the editor below it. The editor is
-- rebuilt per selection, so a `rec` upvalue is correct there by construction. The band is built once
-- per session: a record captured at build time would be whichever panel happened to be selected the
-- first time the page was shown, and Delete would go on deleting it forever.
local function currentRecord()
  if not selectedID then return nil end
  return NS.Registry:Get(selectedID)
end

-- Forget the selection, so the next rebuild falls back to the first panel by name.
--
-- Called on a profile switch, and only there. Everywhere else a surviving selection is exactly what
-- is wanted — the id is stable across a rename, a field write and a create. A profile switch is the
-- one event that invalidates it, because ids are allocated per profile: the check the rebuilder
-- makes is `NS.Registry:Get(selectedID)`, which after a switch happily resolves to whatever
-- DIFFERENT panel the incoming profile has under that id. So the editor would open on an arbitrary
-- panel rather than on the first, with no way for the user to tell it had been chosen for them.
--
-- Nil rather than "clamp to the first" here: choosing the fallback is the rebuilder's job and it
-- already does it, and duplicating the choice is how the two get to disagree.
function E:ForgetSelection() selectedID = nil end

-- ── The page's mutation actions ─────────────────────────────────────────────────
-- Every control that changes the SET of panels routes through one of these, and every one has the
-- same shape: decide the selection first, mutate, and then do nothing at all.
--
-- Doing nothing is the point. `NS.Registry` broadcasts synchronously from inside the mutating call,
-- and the page's bus subscription rebuilds on that broadcast — so a handler that also called
-- runRebuilders itself rebuilt the page twice, the first time while the widget whose callback was
-- still on the stack had already been released back to AceGUI's pool (F-002). The bus is the single
-- rebuild trigger; the selection is set BEFORE the mutation so that the one rebuild lands on the
-- right panel rather than on a stale or deleted one.
--
-- They are named rather than left inline for a second reason: the headless harness stubs AceGUI out,
-- so a body that lives inside a SetCallback closure is never built and cannot be tested.
local pageAction = {}
E.__pageActions = pageAction

-- Create. The one case where the selection cannot be decided in advance: the id does not exist until
-- R:New has made the record, and R:New has already broadcast by the time it returns. The NAME is
-- known, though, so it is parked on the context and the bus handler resolves it to an id before it
-- rebuilds.
-- Answers whether the panel was made: a refusal leaves the typed name in the box, still not saved, so
-- the player can correct it rather than retype it, and the library's add box empties itself on a yes.
function pageAction.create(ctx, text)
  ctx.pendingSelect = text
  local rec, err = NS.Registry:New(text)
  if not rec then
    ctx.pendingSelect = nil
    print("error: " .. tostring(err))
    return false
  end
  return true
end

-- Store the text of one of the editor's boxes, answering whether it was stored; a refusal is said in
-- chat and the box keeps the text, still not saved. `name` goes through R:Set to R:Rename, which is
-- structural (the name is how every list and dropdown labels the panel), so it rebuilds — but the id
-- does not change, so the selection needs no help.
function pageAction.saveText(rec, field, text)
  local ok, err = NS.Registry:Set(rec.id, field, text)
  if not ok then print("error: " .. tostring(err)) end
  return ok and true or false
end

-- Delete and Reset are irreversible and sit side by side, so a click only ASKS (PM-R-05): it shows
-- KA0S_PANELMASTER_DELETE / _RESET (settings/Slash.lua) naming the panel, with the panel's id as the
-- popup's data, and the act runs from the popup's OnAccept through E.AcceptDelete / E.AcceptReset.
-- The accept resolves the id afresh, so a panel deleted while the popup was up is a no-op. Without
-- StaticPopup_Show (the headless suite) the click acts at once, the bargain doDeleteAll strikes.
-- In combat the press is refused before anything is shown, and the popup's OnAccept asks again
-- (options-ui-§2, NS.Slash.RefusedInCombat).
local function confirmThen(popup, rec, accept, kind)
  if NS.Slash.RefusedInCombat(kind, "panel") then return end
  if type(StaticPopup_Show) == "function" then
    StaticPopup_Show(popup, rec.name, nil, rec.id)
  else
    accept(rec.id)
  end
end

function E.AcceptDelete(id)
  local rec = NS.Registry:Get(id)
  if not rec then return end
  -- Cleared BEFORE the mutation: the rebuild must not look for a deleted panel.
  if selectedID == rec.id then selectedID = nil end
  NS.Registry:Delete(rec.id)
end

-- Reset and CopyFrom both broadcast MSG.PANEL, not MSG.PANELS: the set of panels is unchanged and
-- only this editor's values are stale, so they refresh in place instead of rebuilding.
function E.AcceptReset(id)
  local rec = NS.Registry:Get(id)
  if not rec then return end
  local ok, err = NS.Registry:Reset(rec.id)
  if not ok then print("error: " .. tostring(err)) end
end

function pageAction.delete(rec)
  confirmThen("KA0S_PANELMASTER_DELETE", rec, E.AcceptDelete, "delete")
end

function pageAction.reset(rec)
  confirmThen("KA0S_PANELMASTER_RESET", rec, E.AcceptReset, "reset")
end

function pageAction.copyFrom(widget, rec, sourceID)
  -- On success the second return is the SOURCE's name, not an error.
  local ok, result = NS.Registry:CopyFrom(rec.id, sourceID)
  widget:SetValue(nil)   -- snap back: nothing is selected, something was done
  if not ok then print("error: " .. tostring(result)); return end
  print(("copied settings from '%s'"):format(tostring(result)))
end

-- ── Editor building blocks ──────────────────────────────────────────────────────
-- The editor emits into a List-layout container as a sequence of full-width ROWS, rather than
-- pouring every widget into one Flow group. A single Flow reflows controls of differing heights into
-- whatever gaps it can find — which is what made the first version look cluttered: a checkbox would
-- ride up beside a slider's label and two unrelated settings would end up sharing a line.
-- Explicit rows mean a row holds exactly what it is meant to and nothing drifts into it.
-- The panels, ordered for a HUMAN reading a dropdown rather than for storage.
--
-- Registry:All() returns the live `db.profile.panels` array in creation order, which is the right
-- order for the file and the wrong one for a list you have to find a name in — after a few panels
-- it is effectively arbitrary. Sorting a COPY is not fussiness: All() hands back the stored table
-- itself, so sorting it in place would silently reorder the user's saved variables, and
-- Registry:FindByName returns a positional index alongside its record.
--
-- Compared case-insensitively so "artwork #2" and "Artwork #2" cannot straddle a run of capitals,
-- and tie-broken on id because table.sort is NOT stable: two panels sharing a name would otherwise
-- be free to swap places between rebuilds and make the list flicker for no reason.
local function panelsByName()
  local sorted = {}
  for i, rec in ipairs(NS.Registry:All()) do sorted[i] = rec end
  table.sort(sorted, function(a, b)
    local na, nb = tostring(a.name or ""):lower(), tostring(b.name or ""):lower()
    if na ~= nb then return na < nb end
    return tostring(a.id) < tostring(b.id)
  end)
  return sorted
end

-- Test seam, matching __getSelectedID above: the ordering is a decision worth asserting, and the
-- dropdown it feeds is built by AceGUI, which the headless harness stubs out.
E.__panelsByName = panelsByName

local function editorRow(parent)
  local row = acquire("SimpleGroup")
  row:SetLayout("Flow")
  row:SetFullWidth(true)
  parent:AddChild(row)
  return row
end

local function editorSpacer(parent, height)
  local sp = acquire("SimpleGroup")
  sp:SetLayout(nil)
  sp:SetFullWidth(true)
  sp:SetHeight(height)
  parent:AddChild(sp)
end

-- ── Per-editor scalar refreshers (options-ui-§11) ───────────────────────────────
-- Every control in the editor registers one: a closure that re-reads the LIVE record and pushes the
-- value back into the widget. MSG.PANEL runs them in place, so a drag, a `/pm panel Chat width 400`
-- or a Reset updates the open editor without a teardown — a full rebuild per field write is
-- anti-pattern #39, and would release the very control the user is still holding.
--
-- The record is looked up again rather than closed over: `rec` is the table the editor was built
-- from, and a profile switch replaces the whole panel list with different tables for the same ids.
local function addRefresher(ctx, rec, apply)
  ctx.refreshers[#ctx.refreshers + 1] = function()
    local live = NS.Registry:Get(rec.id)
    if live then apply(live) end
  end
end

-- One of the editor's text boxes, made the library's save box (options-ui-§36, LibKa0s v1.151.0): it
-- stores record field `field` on Enter or its Save button and never on losing focus, and it shows
-- whether its text is stored. The caller makes and labels the widget; the library sets its text and
-- its OnEnterPressed.
--
-- The draft key names the PANEL and the field, because the editor shows one panel of several and is
-- rebuilt often: unsaved text comes back for the panel it was typed for and never shows on another.
-- Panel ids are per profile, so core/Database.lua drops every draft on a profile change.
--
-- The refresher hands the same opts back, which moves the stored text the box compares with and leaves
-- unsaved text alone, so no focus guard is needed and none is written.
local function saveBox(ctx, rec, widget, field)
  local opts = {
    draftKey = ("panel:%s:%s"):format(tostring(rec.id), field),
    stored = function()
      local live = NS.Registry:Get(rec.id)
      return live and live[field] or ""
    end,
    onSave = function(text) return pageAction.saveText(rec, field, text) end,
  }
  local function sync() NS.Helpers.SaveBox(widget, opts) end
  sync()
  addRefresher(ctx, rec, sync)
end

-- The span a numeric slider covers for one record: the bounds Constants names, widened when needed
-- to REACH the value the record actually holds.
--
-- A Blizzard slider clamps both its thumb and the value it reports, so a record living outside the
-- nominal span would be silently rewritten to the bound on the first click, drag or mouse-wheel.
-- That matters for x/y, which Registry.Sanitize deliberately leaves unclamped so a multi-monitor
-- layout can carry a large offset (audit decision A-003) — a bound the editor cannot exceed would
-- turn C.EDITOR_OFFSET_RANGE from a reach into the clamp its own comment says it is not. Width and
-- height cannot exceed C.MAX_SIZE, so this is a no-op for them.
--
-- Published on the module rather than kept file-local because AceGUI is stubbed in the headless
-- suite: the widget never exists there, so this arithmetic is the only part a test can see.
function E.SliderSpan(value, minV, maxV)
  local v = tonumber(value) or 0
  return math.min(minV, v), math.max(maxV, v)
end

-- A LibSharedMedia picker for one of a panel's media fields: the previewing Ka0sMedia_* type
-- (options-ui-§23). Every C.PANEL_FIELD_MEDIA kind has one.
local function makeMediaDropdown(ctx, row, rec, field, label, tooltip)
  local mediaType = C.PANEL_FIELD_MEDIA[field]
  local dd = createMediaPicker(mediaType)
  if dd then NS.SkinPaintAce(dd) else dd = acquire("Dropdown") end
  trackDropdown(ctx, dd)
  dd:SetLabel(label)
  dd:SetRelativeWidth(0.5)

  -- The list is rebuilt at build time rather than captured once at file load: other addons register
  -- media throughout the session, so a list snapshotted early would be missing whatever loaded after
  -- this addon.
  local list, order = {}, {}
  for i, name in ipairs(NS.Compat.MediaList(mediaType)) do
    list[name] = name
    order[i] = name
  end
  dd:SetList(list, order)
  dd:SetValue(rec[field])

  dd:SetCallback("OnValueChanged", function(_, _, value)
    NS.Registry:Set(rec.id, field, value)
  end)
  attachTooltip(dd, label, E.RowTooltip(field, tooltip))
  row:AddChild(dd)
  addRefresher(ctx, rec, function(live) dd:SetValue(live[field]) end)
  return dd
end

-- A color control plus its "Use class color" companion (options-ui-§17).
--
-- Driven off C.COLOR_FIELDS rather than written out per color, so a color added to the panel
-- record later gets its class-color checkbox for free. That map is why this addon met §17's
-- "immediately to its right" rule before the rule existed; what the adoption changed is the
-- companion's LABEL (the standard names it), the swatch's tooltip (which now carries the
-- collection's own sentence rather than this file's paraphrase of it) and where the color is
-- resolved (LibKa0s-Core-1.0, through Util.ResolveColor).
--
-- WHICH CLASS is declared in C.COLOR_CLASS_SOURCE, not decided here: all six of this addon's
-- colors are panel chrome and take the PLAYER's class. There is no per-color branch in this
-- function because there is no per-color difference to branch on.
--
-- The picker stays ENABLED while the class color is on, and it is now forbidden to be anything
-- else: `disabledIf` on a color row is anti-pattern #74. A color's ALPHA is not overridden — it
-- still decides how solid the result is, and the picker is the only control that sets it — so
-- graying it would tell the player something untrue. The tooltip says so in the collection's words;
-- the label carries no `(opacity)` suffix, like the composed swatches (owner's decision 2026-09-12).
-- A tab may still gray the pair by its OWN switch, when nothing on the tab is read at all, which is
-- what the answer is for: the swatch, then its companion (nil for a color with no class-color flag).
local function makeColorPair(ctx, row, rec, field, label)
  local flag = C.COLOR_FIELDS[field]
  local usingClass = flag and rec[flag] and true or false
  local classCheck   -- the companion checkbox, built below when the field has a class-color flag

  local picker = acquire("ColorPicker")
  picker:SetLabel(label)
  picker:SetRelativeWidth(0.5)
  picker:SetHasAlpha(true)
  -- The template value as the fallback, so junk shows the default (black for accentBorderColor)
  -- rather than white.
  local col = NS.Util.Color(rec[field], C.PANEL_TEMPLATE[field])
  picker:SetColor(col[1], col[2], col[3], col[4])

  local function store(_, _, r, g, b, a)
    NS.Registry:Set(rec.id, field, { r, g, b, a })
  end

  -- BOTH callbacks, and this is a correctness fix rather than belt-and-braces.
  --
  -- AceGUI's ColorPicker (v28) only fires OnValueConfirmed from the ALPHA callback, after the
  -- Blizzard picker closes — and its own "no change, skip update" guard returns early when the alpha
  -- callback reports the same values the color callback already applied. So for the overwhelmingly
  -- common case of changing the color WITHOUT touching the opacity slider, OnValueConfirmed never
  -- fires at all: the widget's swatch updated (it calls SetColor on itself first) while the value
  -- was never handed to the addon. That is exactly the shape of "the swatch is green but the panel
  -- is still black".
  --
  -- OnValueChanged fires while the picker is open, so binding it also gives a live preview as the
  -- user drags — which is what a color picker should do anyway.
  picker:SetCallback("OnValueChanged", store)
  picker:SetCallback("OnValueConfirmed", store)
  -- The note is the LIBRARY's string, not a paraphrase: options-ui-§17 fixes what a swatch says
  -- about its companion, and nine addons saying it nine ways is the drift the constant ends.
  attachTooltip(picker, label, E.RowTooltip(field,
    "Sets the color and its opacity. "
    .. ((NS.Helpers and NS.Helpers.CLASS_COLOR_NOTE) or "")))
  row:AddChild(picker)

  -- SetColor, NEVER SetValue: SetColor updates the swatch without firing a callback, whereas
  -- SetValue would re-enter `store` and turn a refresh into a write — a MSG.PANEL handler writing
  -- back through Registry:Set is a loop, not a repaint.
  addRefresher(ctx, rec, function(live)
    local c = NS.Util.Color(live[field], C.PANEL_TEMPLATE[field])
    picker:SetColor(c[1], c[2], c[3], c[4])
    if classCheck then classCheck:SetValue(live[flag] and true or false) end
  end)

  if not flag then return picker end

  local cb = acquire("CheckBox")
  classCheck = cb
  -- `Use class color`, verbatim: options-ui-§17 names the control, and it was "Class color" here.
  cb:SetLabel("Use class color")
  cb:SetRelativeWidth(0.5)
  cb:SetValue(usingClass)
  cb:SetCallback("OnValueChanged", function(_, _, v)
    NS.Registry:Set(rec.id, flag, v and true or false)
  end)
  attachTooltip(cb, "Use class color", E.RowTooltip(flag,
    "Use your class color for " .. label:lower() .. ". The opacity from the color picker still "
    .. "applies \226\128\148 a class color at low opacity looks just as washed out as any other."))
  row:AddChild(cb)
  return picker, cb
end

-- The four edge checkboxes for the accent bar, as one quarter-width row.
--
-- A set of independent booleans rather than a dropdown, because the edges are not exclusive — "top
-- and left" is an ordinary choice, and a dropdown would have to enumerate all fifteen combinations
-- to offer it. Each tick writes the WHOLE set through Registry:Set, so the single write seam still
-- sees one complete value rather than four partial ones. Answers the four, for the tab to gray.
local function makeEdgeChecks(ctx, row, rec)
  local checks = {}
  for _, edge in ipairs(C.EDGES) do
    local cb = acquire("CheckBox")
    cb:SetLabel(C.EDGE_LABEL[edge])
    cb:SetRelativeWidth(0.25)
    cb:SetValue(NS.Util.EdgeSet(rec.accentEdges)[edge] and true or false)
    cb:SetCallback("OnValueChanged", function(_, _, v)
      local edges = NS.Util.EdgeSet(rec.accentEdges)
      edges[edge] = v and true or nil
      NS.Registry:Set(rec.id, "accentEdges", edges)
    end)
    attachTooltip(cb, C.EDGE_LABEL[edge],
      E.RowTooltip("accentEdges", ("Draw an accent bar along the %s edge."):format(C.EDGE_LABEL[edge]:lower()),
        C.PANEL_TEMPLATE.accentEdges[edge] == true))
    row:AddChild(cb)
    checks[#checks + 1] = cb
    addRefresher(ctx, rec, function(live)
      cb:SetValue(NS.Util.EdgeSet(live.accentEdges)[edge] and true or false)
    end)
  end
  return checks
end

-- The control kit, published for settings/PanelEditorTabs.lua, which draws every tab with it. One
-- kit rather than a copy per file, for the reason the Panel.lua helpers are shared: two copies are
-- two looks the first time either is edited.
E.__controls = {
  editorRow         = editorRow,
  editorSpacer      = editorSpacer,
  addRefresher      = addRefresher,
  saveBox           = saveBox,
  makeMediaDropdown = makeMediaDropdown,
  makeColorPair     = makeColorPair,
  makeEdgeChecks    = makeEdgeChecks,
}

-- ── The editor's tab strip ──────────────────────────────────────────────────────
-- Drawn straight onto the page's chrome band with H.TabStrip. `ctx.activeTab` is the one piece of
-- state it needs, and buildPanelEditor dispatches on the same field, so the strip and the editor
-- cannot disagree about which tab is showing.
--
-- A click re-runs the page's rebuilders rather than re-rendering the whole page: the create box and
-- the panel picker in the band above are untouched by a tab change, and releasing them to build the
-- same two widgets again would drop whatever the user had typed into the create box.
local function drawTabStrip(ctx)
  if not (NS.Helpers and NS.Helpers.TabStrip) then return end
  if not IS_EDITOR_TAB[ctx.activeTab] then ctx.activeTab = EDITOR_TABS[1] end

  local tabs = {}
  for i, name in ipairs(EDITOR_TABS) do tabs[i] = { key = name, label = name } end

  NS.Helpers.TabStrip(ctx, {
    tabs  = tabs,
    value = ctx.activeTab,
    onSelect = function(key) E:SelectTab(ctx, key) end,
  })
end

-- ── Kept tab bodies (performance-§13: a transition within 16 ms) ─────────────────
-- A tab click is a change of VIEW, not of structure: the panel, the panel set and the skin are
-- where they were. So the body the click leaves is KEPT -- taken off the editor, its frame hidden,
-- its refreshers and the dropdowns it registered held with it -- and a click back re-shows those
-- same widgets with every value re-read through its refreshers, making none. A body was a full
-- release and re-acquire of 23 to 47 widgets per click (01_AUDIT's rank 4, 6-15 ms estimated in the
-- client) before this.
--
-- The same idea as the library's kept tabs (`RenderTabbedSchema`'s `opts.keep`, OptionsTabbed 4),
-- written here because this page is not drawn by RenderTabbedSchema: its editor is its own.
--
-- A kept body is faithful because every value a tab shows that a write elsewhere can change has a
-- refresher (the MSG.PANEL policy below already rests on that), and every build-time choice reads
-- either the panel set or the record's identity, both of which only a STRUCTURAL rebuild moves.
-- So every rebuild that is not a tab click lets the kept bodies go: MSG.PANELS (create, delete,
-- rename, profile switch), a picker change (the bodies were built against another record), a skin
-- change, and the first fill. One panel's bodies at most, six at most.
local function releaseKept(ctx)
  local kept = ctx and ctx.__pmKept
  if not kept then return end
  for tab, body in pairs(kept.bodies) do
    if AceGUI and body.group then AceGUI:Release(body.group) end
    kept.bodies[tab] = nil
  end
  kept.panelID = nil
end

-- Take the body on screen off the editor without releasing it. AceGUI has no RemoveChild, so the
-- container's children list loses the entry and the frame is hidden; the List layout's next pass
-- shows it again when AddChild puts it back.
local function parkBody(ctx)
  local body, list = ctx.__pmBody, ctx.__pmList
  if not (body and list) or body.panelID ~= selectedID then return end
  local kids = list.children
  for i = #kids, 1, -1 do
    if kids[i] == body.group then table.remove(kids, i); break end
  end
  local f = body.group.frame
  if f then
    if f.ClearAllPoints then f:ClearAllPoints() end
    if f.Hide then f:Hide() end
  end
  local kept = ctx.__pmKept or { bodies = {} }
  ctx.__pmKept = kept
  if kept.panelID ~= body.panelID then
    releaseKept(ctx)
    kept.panelID = body.panelID
  end
  kept.bodies[body.tab] = body
  ctx.__pmBody = nil
end

-- Put a kept body back under the strip: its dropdowns rejoin the scroll-close registry (which the
-- rebuild emptied), its refreshers become the page's again, and each runs once so a value written
-- while it was kept is shown. Answers the body, or nil when there is none for this tab and panel.
local function reshowBody(ctx, list, rec)
  local kept = ctx.__pmKept
  local body = kept and kept.panelID == rec.id and kept.bodies[ctx.activeTab]
  if not body then return nil end
  kept.bodies[ctx.activeTab] = nil
  list:AddChild(body.group)
  for _, dd in ipairs(body.dropdowns) do trackDropdown(ctx, dd) end
  for _, fn in ipairs(body.refreshers) do ctx.refreshers[#ctx.refreshers + 1] = fn end
  for _, fn in ipairs(body.refreshers) do safeRun(fn, "Panels kept tab refresher") end
  return body
end

-- Build the active tab's body and record what it registered, so a later click can keep it.
local function buildBody(ctx, list, rec)
  local r0, d0 = #ctx.refreshers, #ctx.dropdowns
  local group = buildPanelEditor(ctx, list, rec)
  local body = { group = group, tab = ctx.activeTab, panelID = rec.id, refreshers = {}, dropdowns = {} }
  for i = r0 + 1, #ctx.refreshers do body.refreshers[#body.refreshers + 1] = ctx.refreshers[i] end
  for i = d0 + 1, #ctx.dropdowns do body.dropdowns[#body.dropdowns + 1] = ctx.dropdowns[i] end
  return body
end

-- The strip's click: park the body on screen, then re-run the page's rebuilders as a view switch,
-- which re-shows the clicked tab's kept body or builds it.
function E:SelectTab(ctx, key)
  if key == ctx.activeTab then return end
  bindHelpers()
  -- One [TIMING] line a click (a transition, 16 ms): `(first)` on the label's first this session,
  -- and whether the body was kept or built.
  local t = NS.DebugLog:OpenTimer("Panels tab: " .. tostring(key), "transition")
  parkBody(ctx)
  ctx.activeTab = key
  ctx.__pmViewSwitch = true
  local keptBefore = ctx.__pmKept and ctx.__pmKept.bodies[key] ~= nil
  runRebuilders(ctx)
  ctx.__pmViewSwitch = nil
  t:Done(keptBefore and "kept" or "built")
end

-- ── The page-wide block, ABOVE the strip (options-ui-§14) ───────────────────────
--
-- ONE ROW: the Panel picker and the New panel box, the two controls that stay put on every
-- tab. The panel's other page-wide acts are on the `General` tab; the tab constants in
-- settings/PanelEditorTabs.lua say why.
--
-- ONE chrome block per page, and this is it. H.PageHeader and H.PageBanner release the same ledger
-- and write the same reserved height, so the picker goes INSIDE this block and no banner is drawn
-- separately: two blocks would be two bands, and the second would push the page down for nothing.
--
-- NOT BOXED, either. The band is already separated from the page by its own divider and by the
-- content panel's top edge, and a bounded box would state a boundary the band already states.
--
-- Built ONCE, from BuildPage, and never released by a rebuild. The create box is the reason: a
-- create broadcasts MSG.PANELS from inside R:New, so the rebuild lands while the user's own
-- callback is still on the stack, and releasing the box would hand the widget they are typing into
-- back to AceGUI's pool. The picker is refreshed in place instead, through ctx.__pmPicker.
--
-- THE BLOCK IS THE LIBRARY'S (OptionsHeader minor 2, LibKa0s v1.130.0, G-36). `layout = "List"`
-- has O.PageHeader hand the builder an AceGUI SimpleGroup it parents to the band frame, shows
-- explicitly (AceGUI's pool hands a released group back hidden, and a hand-parented group is no
-- container's child for a layout to show), gives the band's width, re-flows on OnSizeChanged and
-- lays out after the builder. This file used to build all of that by hand. The library releases the
-- group one render late, at the page's next PageHeader; this band is built once a session, so that
-- release never comes while the create box's callback is on the stack.
local bandCtx   -- the Panels page's ctx once its band is built (one per session)

local function drawPageHeader(ctx)
  local H = NS.Helpers
  if not (H and H.PageHeader) then return end

  H.PageHeader(ctx, {
    -- ONE ROW of LABELED controls, at the library's own floor for exactly that -- which is what
    -- H.BANNER_H is, and it is read rather than restated (options-ui-§8).
    --
    -- It was three rows until v2.40.0 of the standard bounded the band at one and let the acts move
    -- to the `General` tab. Reserving the old height now would leave a hole of precisely the size
    -- the acts used to fill, which is the argument this file already makes for not hiding controls
    -- when there is no panel -- running the other way.
    height = H.BANNER_H,
    layout = "List",
    build = function(_, _, block)
      -- nil only without AceGUI, where there is nothing to draw the controls with either.
      if not block then return end

      local makeRow = editorRow(block)

      -- The picker carries a LABEL. It did not when it lived under an "Edit" section heading that
      -- said what it was for; in the band there is no heading above it, and an unlabeled dropdown
      -- beside a labeled edit box reads as a control that lost its caption.
      local picker = acquire("Dropdown")
      picker:SetLabel("Panel")
      picker:SetRelativeWidth(0.5)
      picker:SetCallback("OnValueChanged", function(_, _, id)
        local t = NS.DebugLog:OpenTimer("Panels picker", "transition")
        selectedID = id
        runRebuilders(ctx)
        t:Done()
      end)
      attachTooltip(picker, "Panel",
        "Which panel the tabs below are editing. A disabled panel is marked in the list, so it is "
        .. "obvious why editing it changes nothing on screen.")
      makeRow:AddChild(picker)
      -- An ADD BOX (options-ui-§36): there is no stored text to compare with, so a typed name stays
      -- in it, marked not saved, until Enter or the Save button inside the box makes the panel, and
      -- the box is empty again after. Tabbing away creates nothing. The same gesture as the Panel name
      -- box on the General tab. No draftKey: the band is built once a session and never released, so
      -- the text lives as long as the box does.
      local newBox = acquire("EditBox")
      -- "New panel", not "New panel name". The band holds three controls that name a panel, and
      -- the reader's question at this one is which of them MAKES a panel — a label naming the
      -- field's contents answered a question nobody had. It reads *New <noun>*, the collection's
      -- form for the act that makes an instance (options-ui-§21); it was "Create new panel".
      newBox:SetLabel("New panel")
      newBox:SetRelativeWidth(0.5)
      H.SaveBox(newBox, { add = true, onSave = function(text) return pageAction.create(ctx, text) end })
      -- The defaults it creates from are on another page, so the tooltip says where.
      attachTooltip(newBox, "New panel",
        "Type a name and press Enter, or click Save, to create the panel. New panels start at the "
        .. "size, layer and opacity set on the General page > New panels.")
      makeRow:AddChild(newBox)

      ctx.__pmPicker = picker
      ctx.__pmNewBox = newBox
      bandCtx = ctx
      -- The picker is the only band control left to park. The six acts moved to the `General`
      -- tab (options-ui-§14, v2.40.0): three band rows for controls touched once a session was
      -- a second page above the page, and the tab the editor OPENS on is not a tab anything is
      -- hidden behind. They are rebuilt with the editor now, so nothing has to re-point them.
      -- Parked for the cases that assert the band holds both controls and is the library's group.
      ctx.__pmHeaderBlock = block
    end,
  })
end

-- The band follows a skin switch IN PLACE (NS.Skin.OnLooksChanged, which also fires on a Scope
-- change). The library's re-render of an open page releases and re-acquires every row it drew, which
-- repaints the editor below, but the band is built once for the session and never released (above),
-- so nothing re-acquires its picker and create box: PaintAce repaints each for the new skin, or hands
-- it back stock while the settings panel is ignored.
local function repaintBand()
  local ctx = bandCtx
  if not ctx then return end
  if ctx.__pmPicker then NS.SkinPaintAce(ctx.__pmPicker) end
  if ctx.__pmNewBox then NS.SkinPaintAce(ctx.__pmNewBox) end
  -- A kept tab body was painted for the skin it was built under, and nothing repaints a hidden one.
  -- The body on screen is re-acquired by the re-render; the kept ones are let go.
  releaseKept(ctx)
end
if NS.Skin and NS.Skin.OnLooksChanged then NS.Skin.OnLooksChanged(repaintBand) end

-- Re-point the picker at the current panel list, without releasing it.
--
-- Re-registered for scroll-close on every rebuild because `forgetDropdowns` empties that registry
-- at the top of one: the widget survives the rebuild, so it has to be put back rather than left out
-- of a list every other dropdown on the page rejoins.
local function refreshPicker(ctx, records)
  local picker = ctx.__pmPicker
  if not picker then return end
  trackDropdown(ctx, picker)

  local list, order = {}, {}
  for i, rec in ipairs(records) do
    -- A disabled panel is marked in the list, so it is obvious why editing it changes nothing
    -- on screen. `~= false` matches REPAIR.enabled and the renderer: nil is drawn, so it is
    -- enabled. The marker's gray is the skin's `text.disabled` (Ka0s Default |cff808080), read
    -- here so every rebuild draws the skin of the moment, and Ka0s Default's while the Scope
    -- ignores the settings panel (NS.SkinPanelEscape), so it does not leak past that.
    list[rec.id] = rec.enabled ~= false and rec.name
      or (rec.name .. " " .. (NS.SkinPanelEscape("text.disabled") or "") .. "(disabled)|r")
    order[i] = rec.id
  end
  picker:SetList(list, order)
  picker:SetValue(selectedID)
  -- Nothing to pick from is a disabled control rather than an absent one: a picker that vanished
  -- with the last panel would take its label with it and leave a hole in the band.
  picker:SetDisabled(#records == 0)
end



local function buildPanelsPage(ctx)
  bindHelpers()
  local scroll = ensureScroll(ctx)

  drawPageHeader(ctx)

  -- Everything a rebuild repaints lives in here, so a rebuild releases exactly the editor and
  -- nothing in the band above it.
  local listGroup = acquire("SimpleGroup")
  listGroup:SetLayout("List"); listGroup:SetFullWidth(true)
  scroll:AddChild(listGroup)
  ctx.__pmList = listGroup

  ctx.rebuilders[#ctx.rebuilders + 1] = function()
    -- A tab click parked the body on screen before it got here (E:SelectTab), so the release below
    -- leaves it alone; any other rebuild lets every kept body go (see "Kept tab bodies" above).
    local viewSwitch = ctx.__pmViewSwitch
    if not viewSwitch then releaseKept(ctx) end
    -- Whatever rebuild runs first fills the page: a first fill still waiting for its frame is spent.
    if ctx.__pmFill then ctx.__pmFill:Cancel() end
    if ctx.__pmLoading then ctx.__pmLoading:Hide() end
    ctx.__pmBody = nil
    -- The widgets about to be released include every dropdown registered for scroll-close, so the
    -- registry is emptied before the new ones re-register.
    forgetDropdowns(ctx)
    listGroup:ReleaseChildren()

    -- THE STRIP IS DRAWN FIRST, AND ALWAYS (options-ui-§13).
    --
    -- It used to be RELEASED when there were no panels, on the argument that a strip over nothing
    -- is chrome for its own sake. That is the conditional no-strip state the rule forbids: a page
    -- that loses its strip is the page that looks broken, and the empty state belongs INSIDE the
    -- page rather than in place of it. `releaseTabStrip` went with the branch — it existed only to
    -- serve it, and with the create box and the picker now in the chrome band, giving the band back
    -- would have taken them off the screen as well.
    --
    -- Redrawn on every rebuild rather than once at BuildPage: H.TabStrip owns its own ledger and
    -- drains it, and the ACTIVE tab is drawn as a disabled button, so the highlight can only move
    -- by rebuilding the buttons. A rebuild is also exactly when the band's height can change (a
    -- strip that wrapped to two rows on a narrow panel).
    drawTabStrip(ctx)

    local records = panelsByName()

    -- Keep the selection if it still exists, otherwise fall back to the first panel. A deleted
    -- selection must not leave the page blank with a picker pointing at nothing.
    if not (selectedID and NS.Registry:Get(selectedID)) then
      selectedID = records[1] and records[1].id or nil
    end
    local rec = currentRecord()
    refreshPicker(ctx, records)

    if not rec then
      -- The empty state is CONTENT, under the same strip every other state draws.
      local empty = acquire("Label")
      empty:SetFullWidth(true)
      empty:SetText("No panels yet. Type a name in the box above and press Enter to make one.")
      listGroup:AddChild(empty)
    else
      -- No heading naming the panel: the picker in the band above already shows which one is
      -- selected, and a heading repeating it was a third line of chrome between choosing a panel
      -- and editing it.
      ctx.__pmBody = (viewSwitch and reshowBody(ctx, listGroup, rec)) or buildBody(ctx, listGroup, rec)
    end

    if ctx.scroll and ctx.scroll.DoLayout then ctx.scroll:DoLayout() end
  end
end

-- The Panels page's whole repaint policy, and its only two triggers (options-ui-§11).
--
--   MSG.PANELS is STRUCTURAL — a panel was created, deleted or renamed, so the selector's contents
--   and the editor's identity both change. One rebuild.
--   MSG.PANEL is SCALAR — one field of one panel changed, from the CLI, a drag, Reset or CopyFrom.
--   The open editor re-syncs in place and nothing is released. Rebuilding here instead would be a
--   full AceGUI teardown per field write (anti-pattern #39) and would take the control out from
--   under a user mid-drag, which is precisely why it is not done.
--
-- Both are scoped to the on-screen page: an off-screen page is only flagged dirty, so a `/pm new`
-- with the options window closed costs nothing and is picked up by the next OnShow.
--
-- THAT SCOPING IS THE LIBRARY'S, not this file's, and it is why both handlers are one call to
-- O.RefreshPanel. This file used to hand-roll the branch — `if ctx.panel:IsShown() then rebuild else
-- ctx.dirty = true end` — and the flag was WRONG: the gate in LibKa0s's SetRenderer OnShow reads
-- `ctx._dirty`, with the underscore, so `ctx.dirty` was written in four places and read in none. The
-- deferral silently never happened. A profile switch fires MSG.PANELS from Registry:ReloadProfile
-- while this page is hidden (the user is on the Profiles page to make the switch), so the page kept
-- the widget tree it had built for the OLD profile: its panel dropdown, its copy-from list and its
-- editor still showed panels that were no longer in the registry, while Canvas — which is not a
-- settings page and never consulted the flag — had correctly cleared the screen.
--
-- The fix is not a corrected flag name. A private field the host has to guess is the defect; the
-- library now publishes O.RefreshPanel(ctx, structural), which owns the shown/hidden decision, the
-- flag and both tiers. Nothing here writes `_dirty`, and there is no second copy of the rule to get
-- out of step. Needs LibKa0s Options minor >= 8.
--
-- Wired at REGISTRATION rather than from the page build, because the build is lazy: a page that has
-- never been shown would otherwise miss every change made before its first OnShow.
local function wirePanelsBus(ctx)
  E.__ctx = ctx
  if E.__evPanels then return end
  local ev = NS.NewBusTarget()
  if not ev then return end

  ev:RegisterMessage(NS.Registry.MSG.PANELS, function()
    -- A create hands its selection over by NAME, because the id did not exist when the mutation
    -- started and this message arrives from inside R:New (see pageAction.create).
    if ctx.pendingSelect then
      local rec = NS.Registry:FindByName(ctx.pendingSelect)
      ctx.pendingSelect = nil
      if rec then selectedID = rec.id end
    end
    NS.Helpers.RefreshPanel(ctx, true)
  end)

  ev:RegisterMessage(NS.Registry.MSG.PANEL, function(_, id)
    if id ~= selectedID then return end   -- some other panel changed; this editor is not showing it
    NS.Helpers.RefreshPanel(ctx, false)
  end)

  E.__evPanels = ev
end

-- ── The three things settings/Panel.lua drives this file with ───────────────────
-- Subscribe the page's context to the panel bus. Called from P:Register, not from the build, so a
-- page that has never been shown still tracks changes made while it was hidden.
function E:WireBus(ctx) wirePanelsBus(ctx) end

-- Re-read the Unlock tick after an unlock transition (modules/Unlock.lua); scalar tier, no new message.
function E:RefreshUnlock()
  local ctx = E.__ctx
  if ctx and NS.Helpers and NS.Helpers.RefreshPanel then NS.Helpers.RefreshPanel(ctx, false) end
end

-- Emit the page's static furniture (the create box, the two section headings, the selector's
-- container) and install the rebuilder that draws the tab strip and the editor itself. First OnShow
-- only: the strip and the editor belong to the rebuilder, because both change with the panel list
-- and with the selected tab, while Create and Edit never do.
function E:BuildPage(ctx) buildPanelsPage(ctx) end

-- The first fill after BuildPage (performance-§13: a first open within 50 ms; 01_AUDIT, PanelMaster
-- fix 4, rank 2). The first show used to build the band, the strip and the General tab's ~23 cold
-- widgets in one frame. Now the band (BuildPage) and the strip are drawn in the show's frame with
-- the library's "Loading..." line under them, and the editor is built on the next frame by a
-- one-step LibKa0s-Stepper-1.0 run (core/StepperSetup.lua). Any rebuild that lands first (a
-- MSG.PANELS in between) fills the page itself and spends the pending step. With no Stepper, or no
-- C_Timer.NewTimer (the headless suite), the editor is built at once, as it always was.
function E:FirstFill(ctx)
  bindHelpers()
  local st = ctx.__pmFill
  if st == nil then
    st = NS.NewStepper and NS.NewStepper({
      name = "PanelMaster Panels first fill",
      -- combat = "pause" (the default): a step landing in combat waits for PLAYER_REGEN_ENABLED, as
      -- renderCtx refuses a structural render in combat (the page is covered then).
      -- Not held by the stand-down latch: the settings pages work while the addon is stood down,
      -- and a fill the latch stopped would leave the page on its loading line.
      lifecycle = false,
      step = function()
        local t = NS.DebugLog:OpenTimer("Panels page fill", "transition")
        runRebuilders(ctx)
        t:Done()
        return true
      end,
    }) or false
    ctx.__pmFill = st
  end
  if not (st and st:Start()) then return runRebuilders(ctx) end
  drawTabStrip(ctx)
  if ctx.__pmLoading == nil then
    ctx.__pmLoading = (ctx.scroll and NS.Compat.LoadingState(ctx.scroll.frame, { anchor = "TOP" })) or false
  end
  if ctx.__pmLoading then ctx.__pmLoading:Show() end
end

-- Repaint the selector and the open editor. The one structural entry point: first paint, a page that
-- went dirty while hidden, and every MSG.PANELS.
function E:Rebuild(ctx) runRebuilders(ctx) end
