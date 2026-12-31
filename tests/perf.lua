-- tests/perf.lua -- offline frame-budget scenarios (performance-§13, LibKa0s#149/#150).
-- Run from the repo root:  lua tests/perf.lua   (KA0S_KIT_CLIENT=forever for the Forever profile)
--
-- OUTSIDE the green gate as a commit gate: `run-automated-tests.sh` records it, and it gates the tag.
-- Every check goes through the kit's tests/_kit/perf_budget.lua, so each prints one `budget:` line
-- and the run exits 1 on any breach.
--
-- WHAT IS JUDGED HOW. Wall clock (`ms`, the largest iteration) is held to the owner's budgets times
-- the kit's machine factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms.
-- The deterministic figures are held strictly to the ceilings below, which are the figures measured
-- when the scenario was added plus about 2%: bytes allocated (gross, the collector stopped), client
-- API calls, AceGUI widgets acquired, frames created, and per scenario the report lines written.
-- The AceGUI here is the kit's MOCK, so the ms is the Lua logic alone; the widget counts are what
-- carries the in-client cost (01_AUDIT's estimates rest on them), and a count that grows is the
-- regression this file exists to catch.
--
-- WHAT IS COVERED. This addon opens no standalone window of its own (the skin picker, the debug
-- console and the launcher menu are the library's). Its one heavy surface is the Panels settings
-- page, which it builds itself: the first open, each of the six editor tabs, a picker change, the
-- structural repaint and the scalar refresh. The General page (schema-composed) gets its first draw
-- and a dirty re-render. Then the HUD work a player action causes in one frame, at 1, 10 and 40
-- panels: RenderAll, the first unlock (one overlay per panel), a later unlock, and a profile switch
-- with the Panels page shown. At 40 panels, the combat edge and one frame of the hover fade. The two report verbs that walk SavedVariables (`/pm panels`,
-- `/pm diagnostics`) and `Artwork.List`. Unlock is the addon's preview (preview-mode's unlock
-- exception), so there is no separate test or sim start. Stepped work has its own `step` rows: the
-- Panels page's first fill, the repaint at 40 panels (`...Steps40`), a long `/pm panels` report
-- filling the console (`reportPanelsSteps120`) and `/pm diagnostics` filling it
-- (`reportDiagnosticsSteps40`, LibKa0s#154).

local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
local PB         = dofile("tests/_kit/perf_budget.lua")
Loader.addonName = "PanelMaster"

local mocks, NS = buildMocks(), {}

-- Frames created: CreateFrame wrapped before the files load, so a file that captures it at load
-- time captures the counting one.
local framesMade = 0
do
  local real = mocks.CreateFrame
  mocks.CreateFrame = function(...) framesMade = framesMade + 1; return real(...) end
end

Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, mocks)
Loader.loadAll(Loader.tocFiles("PanelMaster.toc"), NS, mocks)
NS.addon:OnInitialize()
if NS.db and NS.db.profile and NS.db.profile.skin then NS.db.profile.skin.pickerSeen = true end
NS.addon:OnEnable()

local AceGUI = mocks.LibStub("AceGUI-3.0", true)
local E, R, U = NS.PanelEditor, NS.Registry, NS.Unlock

-- Report lines: every line a `D:Report` body writes, counted on the way to the real writer.
local reportLines = 0
do
  local D = NS.DebugLog
  local real = D.Report
  D.Report = function(self, cat, title, fn, ...)
    return real(self, cat, title, function(out, ...)
      return fn(function(line, ...) reportLines = reportLines + 1; return out(line, ...) end, ...)
    end, ...)
  end
end

-- THE CEILINGS, one row per check: the figures measured when the scenario was added (2026-12-20, both
-- kit profiles, the larger of the two) plus about 2%, rounded up. Every figure here is deterministic
-- on the mock. A count that has to grow (a new control on a tab) moves its row in the same commit,
-- and the commit says why.
--
-- History. 2026-12-20, PL-R-PanelMaster fix 2 (kept tab bodies): the six tab rows are measured
-- through E:SelectTab, the strip's click, and gain a `Back` row each (0 widgets, from 23-47). The
-- first-visit rows keep their widget counts; their bytes, and panelsStructural's, were re-pinned
-- because the scenario's setup now builds more widgets before them, and the gross bytes an
-- iteration allocates follow the mock's growing widget list as well as the page's own work.
-- 2026-12-20, fix 4 (the first fill): panelsPageFirstOpen is the band and the strip (7 widgets, from
-- 30; one more frame and API call, the loading line) and panelsPageFirstFill the editor a frame later
-- (23 widgets). The Panels rows' bytes were re-pinned with it.
-- 2026-12-20, fix 5 (the stepped repaint): unlockFirst40, unlockAgain40 and profileSwitch40 are the
-- caller's frame alone now (1 API call; the switch keeps its page rebuild), and the new
-- unlockFirstSteps40 and profileSwitchSteps40 rows hold the run: 5 steps of at most 8 panels.
-- 2026-12-20, the timing marks: each timed open or click reads the clock and the heap (3 API
-- calls, a few more on the first open), and /pm diagnostics gains its timing section (8 lines).
-- 2026-12-20, PL-R-PanelMaster review: reportPanels120 and reportPanelsSteps120, the stepped report
-- fill (`stepReports`) that no row reached before (/pm panels at 40 panels is under the threshold).
-- 2026-12-22, IR-R-PanelMaster (LibKa0s#154, v1.138.0): /pm diagnostics steps too. reportDiagnostics
-- is the verb's frame alone now (53 API calls, from 383: the 326 lines it queues are no longer
-- written there; bytes 842162, from about 930000), and reportDiagnosticsSteps40 holds the fill:
-- 7 steps of at most 50 lines (REPORT_STEP_LINES), 680 API calls in all.
-- 2026-12-31, the settings review (docs/settings/2026-12-30): tabArtwork's bytes, from 581800. Every row
-- under Artwork now carries a default sentence and is held for graying, so the tab allocates about 9 KB
-- more on its first visit; it makes no more widgets, and a click back is unchanged.
-- 2026-12-31, the settings review, D-2: Panel visibility is one more row on the General tab. It takes the
-- slot a spacer label held, so the widget counts are unchanged, and every row that draws that tab moves by
-- about 7 KB; tabSizeandposition moves with the longer widget list its setup builds. combatEdge40 and
-- combatEdgeOwn40 are new: the pull with no panel on its own visibility paints nothing.
-- 2026-12-31, D-3 of the same review: the two hover fade durations are a new line on the General tab, two
-- sliders and their spacers. Every row that draws the tab gains 4 widgets and about 40 KB;
-- tabBackgroundandborder moves with the longer widget list its setup builds. hoverFade10 is new.
-- 2026-12-31, PM-074: the same review (D-7 to D-12) made two tabs cheaper on their first visit, and their
-- ceilings come down to match: tabAccentbar 478676 bytes, from 688302 (ceiling 699600 -> 488300);
-- tabLabel 723596, from 851372 (865600 -> 738100).
local CEIL = {
  panelsPageFirstOpen    = { bytes = 247900, api = 18, widgets = 8, frames = 11 },
  panelsPageFirstFill    = { bytes = 355600, api = 11, widgets = 28, frames = 0 },
  tabGeneral             = { bytes = 394200, api = 4, widgets = 28, frames = 0 },
  tabSizeandposition     = { bytes = 636300, api = 4, widgets = 46, frames = 0 },
  -- RV-PM (LibKa0s v1.148.0, 2026-12-28): each composed row carries the default sentence's stamp and
  -- each block its panel defaults (294710 -> 301118 bytes; API calls and widgets unchanged).
  tabBackgroundandborder = { bytes = 368800, api = 4, widgets = 24, frames = 0 },
  tabAccentbar           = { bytes = 488300, api = 4, widgets = 40, frames = 0 },
  tabArtwork             = { bytes = 597100, api = 4, widgets = 48, frames = 0 },
  tabLabel               = { bytes = 738100, api = 4, widgets = 34, frames = 0 },
  tabGeneralBack             = { bytes = 74200, api = 4, widgets = 0, frames = 0 },
  tabSizeandpositionBack     = { bytes = 70000, api = 4, widgets = 0, frames = 0 },
  tabBackgroundandborderBack = { bytes = 72400, api = 4, widgets = 0, frames = 0 },
  tabAccentbarBack           = { bytes = 74400, api = 4, widgets = 0, frames = 0 },
  tabArtworkBack             = { bytes = 70400, api = 4, widgets = 0, frames = 0 },
  tabLabelBack               = { bytes = 72600, api = 4, widgets = 0, frames = 0 },
  pickerChange           = { bytes = 343300, api = 0, widgets = 28, frames = 0 },
  panelsStructural       = { bytes = 376500, api = 2, widgets = 28, frames = 0 },
  panelsScalar           = { bytes = 200, api = 0, widgets = 0, frames = 0 },
  artworkList            = { bytes = 0, api = 0, widgets = 0, frames = 0, rows = 106 },
  generalPageFirstOpen   = { bytes = 377300, api = 9, widgets = 25, frames = 7 },
  generalPageRerender    = { bytes = 276500, api = 3, widgets = 23, frames = 0 },
  renderAll1             = { bytes = 12500, api = 2, widgets = 0, frames = 0 },
  unlockFirst1           = { bytes = 59300, api = 6, widgets = 0, frames = 2 },
  unlockAgain1           = { bytes = 20900, api = 5, widgets = 0, frames = 0 },
  profileSwitch1         = { bytes = 360400, api = 3, widgets = 28, frames = 0 },
  renderAll10            = { bytes = 125200, api = 11, widgets = 0, frames = 0 },
  unlockFirst10          = { bytes = 260500, api = 41, widgets = 0, frames = 10 },
  unlockAgain10          = { bytes = 201100, api = 32, widgets = 0, frames = 0 },
  profileSwitch10        = { bytes = 486400, api = 12, widgets = 28, frames = 0 },
  renderAll40            = { bytes = 505400, api = 41, widgets = 0, frames = 0 },
  unlockFirst40          = { bytes = 1000, api = 2, widgets = 0, frames = 0 },
  unlockAgain40          = { bytes = 1000, api = 2, widgets = 0, frames = 0 },
  combatEdge40           = { bytes = 200, api = 0, widgets = 0, frames = 0 },
  hoverFade10            = { bytes = 1000, api = 10, widgets = 0, frames = 0 },
  combatEdgeOwn40        = { bytes = 40600, api = 0, widgets = 0, frames = 0 },
  profileSwitch40        = { bytes = 386400, api = 2, widgets = 28, frames = 0 },
  unlockFirstSteps40     = { bytes = 1002900, api = 210, widgets = 0, frames = 31, steps = 6 },
  profileSwitchSteps40   = { bytes = 533200, api = 97, widgets = 0, frames = 0, steps = 6 },
  reportPanels           = { bytes = 198700, api = 102, widgets = 0, frames = 18, lines = 42 },
  reportDiagnostics      = { bytes = 859000, api = 55, widgets = 0, frames = 2, lines = 335, queued = 335 },
  reportDiagnosticsSteps40 = { bytes = 114500, api = 694, widgets = 0, frames = 0, steps = 8 },
  reportPanels120        = { bytes = 44200, api = 2, widgets = 0, frames = 0 },
  reportPanelsSteps120   = { bytes = 73000, api = 260, widgets = 0, frames = 0 },
}

local api = PB.countCalls(mocks)
local B = PB.new{ counters = {
  api     = api.count,
  widgets = function() return #AceGUI.__created end,
  frames  = function() return framesMade end,
} }

local function seed(n)
  R:DeleteAll()
  for i = 1, n do R:New(("Perf %02d"):format(i)) end
end

-- The page frames are this addon's mock's (tests/wow_mock.lua), which keep scripts but carry no
-- `__fire`: the script is called the way the client calls it.
local function fire(panel, script)
  local fn = panel.GetScript and panel:GetScript(script)
  if fn then fn(panel) end
end
local function show(panel)
  panel:Show(); fire(panel, "OnShow")
end
local function hide(panel)
  panel:Hide(); fire(panel, "OnHide")
end

-- ── The Panels page ─────────────────────────────────────────────────────────────
-- Ten panels, the first selected: the page as a player with a working set opens it.
seed(10)
local panelsPage = mocks.__settingsPanels["Panels"]
assert(panelsPage, "the Panels page is registered")

-- The client's C_Timer.NewTimer, which LibKa0s-Stepper-1.0 arms its steps on: this addon's mock has
-- none (so its suite does all work at once), and here it queues onto the kit's timer list, so one
-- `mocks.__fireTimers()` is one frame of stepped work. A cancel takes the handle off the queue.
mocks.C_Timer.NewTimer = function(delay, cb)
  local t = { fn = cb, delay = delay }
  t.Cancel = function()
    local q = mocks.__timers
    for i = #q, 1, -1 do if q[i] == t then table.remove(q, i) end end
  end
  mocks.__timers[#mocks.__timers + 1] = t
  return t
end
mocks.__fireTimers()   -- whatever loading queued, before the first measured frame

-- First open: SetRenderer's first OnShow builds the band once and the strip, with the loading line
-- (E:FirstFill, audit fix 4); the General tab's editor is the next frame, panelsPageFirstFill.
-- Before fix 4 the open was one frame of 30 widgets; it is now 7, and the fill 23.
B:open("panelsPageFirstOpen", function() show(panelsPage) end,
  { ceilings = CEIL.panelsPageFirstOpen })
local ctx = NS.Panel.panels
assert(ctx and ctx.__pmPicker, "the first open built the Panels page")
B:frame("panelsPageFirstFill", function() mocks.__fireTimers() end,
  { ceilings = CEIL.panelsPageFirstFill })
assert(ctx.__pmBody, "the first fill built the editor")

-- Each editor tab, reached from the one before it by the strip's click (E:SelectTab, which
-- settings/PanelEditor.lua drawTabStrip's onSelect calls). Two figures a tab:
--   tab<Name>      the FIRST visit since a structural rebuild: the body is built. The setup's
--                  E:Rebuild is the structural path, which lets every kept body go.
--   tab<Name>Back  a click BACK to a tab already visited on this panel: the kept body is re-shown
--                  and its values re-read, and no widget is made (audit fix 2, PL-R-PanelMaster).
--                  Before that fix a click back was the same full release and rebuild as the first
--                  visit, so the row's widgets matched tab<Name>'s.
local TAB_KEYS = { "General", "Size and position", "Background and border", "Accent bar", "Artwork", "Label" }
for i, key in ipairs(TAB_KEYS) do
  local from = TAB_KEYS[(i - 2) % #TAB_KEYS + 1]
  local name = "tab" .. key:gsub("%W", "")
  B:transition(name, function() E:SelectTab(ctx, key) end, {
    iters = 20,
    setup = function() ctx.activeTab = from; E:Rebuild(ctx) end,
    ceilings = CEIL[name],
  })
  ctx.activeTab = key; E:Rebuild(ctx)
  B:transition(name .. "Back", function() E:SelectTab(ctx, key) end, {
    iters = 20, setup = function() E:SelectTab(ctx, from) end, ceilings = CEIL[name .. "Back"],
  })
end

-- A picker change: the band's Dropdown callback sets the selection and runs the rebuilders.
do
  local all = R:All()
  local a, b = all[1].id, all[2].id
  local flip = false
  ctx.activeTab = "General"
  B:transition("pickerChange", function()
    flip = not flip
    E.__setSelectedID(flip and b or a)
    E:Rebuild(ctx)
  end, { iters = 20, ceilings = CEIL.pickerChange })
end

-- The structural repaint (MSG.PANELS with the page shown) and the scalar refresh (MSG.PANEL).
B:repaint("panelsStructural", function() NS.Helpers.RefreshPanel(ctx, true) end,
  { iters = 20, ceilings = CEIL.panelsStructural })
B:frame("panelsScalar", function() NS.Helpers.RefreshPanel(ctx, false) end,
  { iters = 50, ceilings = CEIL.panelsScalar })

-- Artwork.List, which the Artwork tab and the CLI's art coercion read. Kept since audit fix 3: an
-- unchanged catalog answers the list it built (27,220 bytes and a sort a read before the fix).
B:frame("artworkList", function() return #NS.Artwork.List() end,
  { iters = 50, ceilings = CEIL.artworkList })
hide(panelsPage)

-- ── The General page ────────────────────────────────────────────────────────────
-- Schema-composed by the library; first draw, then the re-render a refresh marks while it is hidden.
do
  local page = mocks.__settingsPanels["General"]
  assert(page, "the General page is registered")
  B:open("generalPageFirstOpen", function() show(page) end,
    { ceilings = CEIL.generalPageFirstOpen })
  hide(page)
  B:repaint("generalPageRerender", function() show(page) end, {
    iters = 10,
    setup = function() hide(page); NS.Helpers.RefreshAllPanels() end,
    ceilings = CEIL.generalPageRerender,
  })
  hide(page)
end

-- ── HUD work at 1, 10 and 40 panels ─────────────────────────────────────────────
-- Fresh panels each count. Creating a panel already draws it (R:New's MSG.PANELS), so RenderAll is
-- the repaint of frames that exist: the one PLAYER_ENTERING_WORLD and a stand-up run, always one
-- frame. The first unlock makes the overlays; the canvas keeps the frames of deleted panels for
-- reuse, so each count's overlays are the ones the counts before it did not already leave (1, then
-- 9, then 30). The later unlock reuses them all.
--
-- STEPPED ABOVE C.RENDER_STEP_ABOVE (15) PANELS (audit fix 5): an unlock and a profile switch are
-- the player's own acts, so at 40 panels their caller frame renders nothing and the repaint runs a
-- step a frame (Canvas:RenderAllSoon). The `...Steps40` rows measure that run, one
-- `mocks.__fireTimers()` a step. Before fix 5 unlockFirst40 was one frame of 151 API calls and 30
-- frames, profileSwitch40 one frame of 41 API calls with the page rebuild.
local function drain()
  for _ = 1, 200 do
    if #mocks.__timers == 0 then return end
    mocks.__fireTimers()
  end
  error("the timer queue did not drain")
end
local function frameStep() mocks.__fireTimers(); return #mocks.__timers == 0 end

for _, n in ipairs({ 1, 10, 40 }) do
  U:SetUnlocked(false); drain()
  seed(n); drain()
  local stepped = n > NS.Constants.RENDER_STEP_ABOVE
  -- The pull (Canvas:RenderForCombat, PLAYER_REGEN_DISABLED's frame) at 40 panels: first with every panel
  -- shown Always, which paints nothing, then with three panels whose own Panel visibility reads combat.
  if stepped then
    B:frame("combatEdge40", function() NS.Canvas:RenderForCombat(true) end,
      { iters = 10, ceilings = CEIL.combatEdge40 })
    local own = R:All()
    for i = 1, 3 do R:Set(own[i].id, "visibility", "inCombat") end
    local fighting = false
    B:frame("combatEdgeOwn40", function()
      fighting = not fighting
      NS.Canvas:RenderForCombat(fighting)
    end, { iters = 10, setup = drain, ceilings = CEIL.combatEdgeOwn40 })
    for i = 1, 3 do R:Set(own[i].id, "visibility", "always") end
    drain()
    -- One frame of the hover fade (the shared OnUpdate) with ten panels mid-fade, the cursor on one of
    -- them: the addon's one in-combat path (docs/performance.md). The step allocates nothing; the bytes are
    -- the mock's own, a closure for each SetAlpha it looks up. The fades are
    -- set to 1 s, the longest a player can ask for, so all twenty frames measured are fading ones.
    for i = 1, 10 do
      R:Set(own[i].id, "mouseover", true)
      R:Set(own[i].id, "mouseoverFadeIn", NS.Constants.MAX_MOUSEOVER_FADE)
    end
    drain()
    mocks.__mouseIsOver = NS.Canvas:FrameFor(own[1].id)
    local driver = NS.Canvas.__mouseoverDriver
    local tick = driver:GetScript("OnUpdate")
    tick(driver, 0.1)   -- the 10 Hz poll that notices the cursor, and starts the fade
    B:frame("hoverFade10", function() tick(driver, 0.01) end, { iters = 20, ceilings = CEIL.hoverFade10 })
    mocks.__mouseIsOver = nil
    for i = 1, 10 do R:Set(own[i].id, "mouseover", false) end
    drain()
  end
  B:frame(("renderAll%d"):format(n), function() NS.Canvas:RenderAll() end, { ceilings = CEIL["renderAll" .. n] })
  B:frame(("unlockFirst%d"):format(n), function() U:SetUnlocked(true) end, { ceilings = CEIL["unlockFirst" .. n] })
  if stepped then
    B:stepped(("unlockFirstSteps%d"):format(n), frameStep, { ceilings = CEIL["unlockFirstSteps" .. n] })
  end
  B:frame(("unlockAgain%d"):format(n), function() U:SetUnlocked(true) end,
    { iters = 10, setup = function() drain(); U:SetUnlocked(false); drain() end, ceilings = CEIL["unlockAgain" .. n] })
  drain()
  U:SetUnlocked(false); drain()
  -- The profile switch with the Panels page on screen: ReloadProfile's MSG.PANELS repaints the HUD
  -- (stepped at 40) and rebuilds the page in the same frame.
  show(panelsPage)
  B:frame(("profileSwitch%d"):format(n), function() R:ReloadProfile() end,
    { iters = 10, setup = drain, ceilings = CEIL["profileSwitch" .. n] })
  if stepped then
    B:stepped(("profileSwitchSteps%d"):format(n), frameStep, { ceilings = CEIL["profileSwitchSteps" .. n] })
  end
  hide(panelsPage)
  drain()
end

-- ── Report verbs that walk SavedVariables (40 panels seeded above) ─────────────
-- Each into an emptied console, so every iteration is the same report and the figure is the
-- report's, not the console's growing backlog. The first iteration also builds the console window
-- (the frames figure). `lines` is what the report wrote: `/pm panels` through D:Report (counted by
-- the wrapper above), `/pm diagnostics` by the count RunDiagnostics answers. `/pm panels` at 40
-- panels (41 lines) is under the library's REPORT_SYNC_LINES (100), so it writes in one frame.
-- `/pm diagnostics` (about 330 lines) is over it, and since LibKa0s#154 (DebugLogDiagnostics 19,
-- v1.138.0) RunDiagnostics goes through the same stepped fill on this `stepReports` console: the
-- verb's frame still gathers every section, writes the head and queues the rest (`queued`), and
-- `reportDiagnosticsSteps40` holds the fill. Each iteration's setup Clear drops the last one's fill.
local diagLines = 0
B:frame("reportPanels", function() NS.Slash:CliPanels() end, {
  iters = 10, setup = function() NS.DebugLog:Clear() end,
  counters = { lines = function() return reportLines end },
  ceilings = CEIL.reportPanels,
})
B:frame("reportDiagnostics", function()
  diagLines = diagLines + (NS.DebugLog:RunDiagnostics() or 0)
end, {
  iters = 10, setup = function() NS.DebugLog:Clear() end,
  counters = { lines = function() return diagLines end,
               queued = function() return NS.DebugLog.__reportPending() end },
  ceilings = CEIL.reportDiagnostics,
})
B:stepped("reportDiagnosticsSteps40", frameStep, { ceilings = CEIL.reportDiagnosticsSteps40 })
NS.DebugLog:Clear()

-- The stepped report fill (`stepReports = true`, core/DebugLogSetup.lua) at 120 panels: `/pm panels`
-- writes 122 lines, over REPORT_SYNC_LINES, so the caller's frame writes the header and queues the
-- other 121 (`queued`, exact), and the fill writes them REPORT_STEP_LINES (50) a step. The mock's
-- debugprofilestop does not advance, so the step's clock never stops it sooner and the step count
-- is exact: 3. A fill that wrote everything in one step, or in the caller's frame, breaks the row.
seed(120); drain()
local D = NS.DebugLog
B:frame("reportPanels120", function() NS.Slash:CliPanels() end, {
  setup = function() D:Clear() end,
  counters = { queued = function() return D.__reportPending() end },
  ceilings = CEIL.reportPanels120, exact = { queued = 121 },
})
B:stepped("reportPanelsSteps120", frameStep, {
  ceilings = CEIL.reportPanelsSteps120, exact = { steps = 3 },
})
D:Clear()

R:DeleteAll()
B:finish()
