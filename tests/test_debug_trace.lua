-- tests/test_debug_trace.lua — what a pasted log can explain, and what logging costs while it is off
-- (debug-logging-§4, §8, §9; the rulings of docs/debug-coverage/2026-12-30/, DC-1 to DC-9): nothing
-- is built for a line nobody will read, a hidden panel says why, an attached panel says what became
-- of its target, missing artwork is named, a refusal that only reached chat reaches the log, and the
-- skin picker names its edges. tests/test_debuglog.lua holds the console's own wiring and the older
-- coverage cases.

local T = _G.PM_TEST
local NS, mocks = T.NS, T.mocks
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local D, R, Canvas, U = NS.DebugLog, NS.Registry, NS.Canvas, NS.Unlock

local function logging(on)
  NS.State.debug = false
  D:Clear()
  NS.State.debug = on and true or false
end

local function fresh()
  logging(false)
  mocks.__inCombat = false
  U:DropPending("test")
  U:SetUnlocked(false)
  R:DeleteAll()
  Canvas:RenderAll()
  logging(false)
end

--- The console's messages under `tag`, in order.
local function tagged(tag)
  local out = {}
  for _, line in ipairs(D.buffer) do
    local msg = line:match("%[" .. tag .. "%] (.*)$")
    if msg then out[#out + 1] = msg end
  end
  return out
end

--- `fn()` with this addon's chat held back and the harness put back whatever it raised.
local function case(fn)
  return function()
    fresh()
    local cf = mocks.DEFAULT_CHAT_FRAME
    local add = cf.AddMessage
    cf.AddMessage = function() end
    local ok, err = pcall(fn)
    cf.AddMessage = add
    fresh()
    if not ok then error(err, 0) end
  end
end

--- `fn()` with `owner[key]` replaced by a counter that still calls through; answers the count.
local function counting(owner, key, fn)
  local real, n = owner[key], 0
  owner[key] = function(...) n = n + 1; return real(...) end
  local ok, err = pcall(fn)
  owner[key] = real
  if not ok then error(err, 0) end
  return n
end

-- ── Nothing is built while logging is off (DC-1, DC-2) ───────────────────────────────────────

--- Reset all settings with the first-run picker held down: it is due on every reset profile.
local function resetAll()
  local show = NS.MaybeShowSkinPicker
  NS.MaybeShowSkinPicker = function() end
  local ok, err = pcall(NS.Slash.DoResetAll, NS.Slash)
  NS.MaybeShowSkinPicker = show
  if not ok then error(err, 0) end
end

-- red under: Sl:DoResetAll taking its snapshot whatever the flag says, or the reset handler counting
-- the changed rows ahead of the gate.
test("trace: Reset all settings copies and compares nothing while logging is off", case(function()
  local S = NS.Schema
  assertEqual(counting(S, "SnapshotPersisted", resetAll), 0, "a reset copied every setting for no line")
  assertEqual(counting(S, "CountChangedSince", resetAll), 0, "a reset compared every setting for no line")
  logging(true)
  assertEqual(counting(S, "SnapshotPersisted", resetAll), 1, "no snapshot with logging on: no count")
  assertEqual(tagged("Set")[1],
    ("reset profile '%s' to defaults (0 rows)"):format(NS.db:GetCurrentProfile()))
end))

-- red under: the snapshot staying the sign that the handler logged the reset, which with none taken
-- reads as "never reset" and lets the bracket write a second line for one reset.
test("trace: a reset with no snapshot still reports itself landed", case(function()
  local S = NS.Schema
  local real, landed = S.BulkEnd, nil
  S.BulkEnd = function(act, scope, count, err, info)
    if scope == "all" then landed = info and info.profileReset end
    return real(act, scope, count, err, info)
  end
  local ok, err = pcall(resetAll)
  S.BulkEnd = real
  if not ok then error(err, 0) end
  assertEqual(landed, true, "the bracket took a finished reset for one that never landed")
  assertNil(S.resetPending)
  assertNil(S.resetSnapshot)
end))

-- red under: ("'%s'"):format(...) back in R:Reset or R:CopyFrom, whose one reader is the `[Set]` line.
test("trace: a copy and a reset name their act only while logging is on", case(function()
  local a, b = R:New("ActA"), R:New("ActB")
  local RT = NS.SchemaRuntime
  local run, scopes = RT.BulkRun, {}
  RT.BulkRun = function(act, scope, walk)
    scopes[#scopes + 1] = tostring(scope)
    return run(act, scope, walk)
  end
  local ok, err = pcall(function()
    R:Reset(a.id)
    R:CopyFrom(b.id, a.id)
    logging(true)
    R:Reset(a.id)
    R:CopyFrom(b.id, a.id)
  end)
  RT.BulkRun = run
  if not ok then error(err, 0) end
  assertEqual(table.concat(scopes, "|"), "nil|nil|'ActA'|from 'ActA' to 'ActB'")
end))

-- red under: NS.MigrationSummary(...) as an argument of NS.Debug.
test("trace: a migration writes its summary only while logging is on", case(function()
  local g = NS.db.global
  local was = g.schemaVersion
  local function migrate() g.schemaVersion = 2; NS:RunMigrations() end
  local ok, err = pcall(function()
    assertEqual(counting(NS, "MigrationSummary", migrate), 0, "the summary was built for no line")
    logging(true)
    migrate()
    assertEqual(tagged("Migrate")[1], ("v2 -> v%s, 0 panels touched"):format(NS.SCHEMA_VERSION))
  end)
  g.schemaVersion = was
  if not ok then error(err, 0) end
end))

-- The rule over every debug call this addon makes: the console turns its arguments to text itself,
-- behind the gate and safely, so a call that does it first pays for it on every pass.
-- red under: a tostring, a :format or a table.concat inside any NS.Debug* call.
test("trace: no debug call turns a value to text before the gate", function()
  local Loader = dofile("tests/_kit/loader.lua")
  local calls, bad = 0, {}
  for _, path in ipairs(Loader.tocFiles("PanelMaster.toc")) do
    local fh = assert(io.open(path, "rb"))
    local src = fh:read("*a"):gsub("%-%-[^\n]*", "")
    fh:close()
    for call in src:gmatch("NS%.Debug[A-Z]?%a*(%b())") do
      calls = calls + 1
      if call:find("tostring%(") or call:find(":format%(") or call:find("concat%(") then
        bad[#bad + 1] = path .. ": " .. call:gsub("%s+", " ")
      end
    end
  end
  assertTrue(calls > 30, "the scan found only " .. calls .. " debug calls")
  assertEqual(#bad, 0, "built before the gate:\n" .. table.concat(bad, "\n"))
end)

-- ── Why a panel is hidden (DC-3) ─────────────────────────────────────────────────────────────

--- A shown frame under a global name, gone again when `fn(frame)` returns.
local function withTarget(name, fn)
  local f = mocks.CreateFrame("Frame", name)
  f:SetSize(300, 120)
  f:Show()
  _G[name] = f
  local ok, err = pcall(fn, f)
  _G[name] = nil
  if not ok then error(err, 0) end
end

--- The one line a full repaint writes.
local function rendered(inCombat)
  logging(true)
  Canvas:RenderAll(inCombat)
  local lines = tagged("Canvas")
  assertEqual(#lines, 1, "a repaint wrote " .. #lines .. " [Canvas] lines")
  return lines[1]
end

-- red under: the summary without its reasons, one reason folded into another, or a reason written
-- when every panel is shown.
test("trace: the repaint line says why each hidden panel is hidden", case(function()
  local settings = NS.db.profile.settings
  local was = settings.visibility
  local ok, err = pcall(withTarget, "PMTraceHidden", function(target)
    local a, b, c = R:New("One"), R:New("Two"), R:New("Three")
    R:New("Four")
    assertEqual(rendered(), "rendered 4 panels, 4 shown")
    R:Set(a.id, "enabled", false)
    assertEqual(rendered(), "rendered 4 panels, 3 shown; hidden: 1 switched off")
    R:Set(b.id, "visibility", "inCombat")
    R:Set(c.id, "attachTo", "PMTraceHidden")
    target:Hide()
    assertEqual(rendered(),
      "rendered 4 panels, 1 shown; hidden: 1 switched off, 1 by its own visibility, 1 with its target")
    settings.visibility = "outOfCombat"
    -- The edge's own truth: at the pull no combat API reads true yet, so the line must take the event's.
    assertEqual(rendered(true),
      "rendered 4 panels, 0 shown; hidden: 1 switched off, 3 by visibility 'outOfCombat'")
  end)
  settings.visibility = was
  if not ok then error(err, 0) end
end))

-- red under: the stand-down read after the panels' own switches, which would blame each panel's.
test("trace: a stood-down repaint says so once", case(function()
  R:New("Up"); R:New("Down", { enabled = false })
  logging(true)
  NS.Schema:Set(NS.Schema.ENABLED_PATH, false)
  local ok, err = pcall(function()
    Canvas:RenderAll()
    local lines = tagged("Canvas")
    assertEqual(lines[#lines], "rendered 2 panels, 0 shown; hidden: 2 stood down")
  end)
  NS.Schema:Set(NS.Schema.ENABLED_PATH, true)
  if not ok then error(err, 0) end
end))

local function fire(f, script)
  for _, fn in ipairs((f.__hooks or {})[script] or {}) do fn(f) end
end

-- ── An attached panel and its target (DC-4, DC-5) ────────────────────────────────────────────

-- red under: no A.Trace at the end of a render, or its reason left out.
test("trace: a panel says whether it is attached to its target, or why it waits", case(function()
  local rec = R:New("Chat")
  logging(true)
  R:Set(rec.id, "attachTo", "PMTraceDock")
  assertEqual(table.concat(tagged("Attach"), "|"), "'Chat' waits for PMTraceDock: no such frame yet")
  withTarget("PMTraceDock", function()
    NS.addon:OnAddonLoaded()
    assertEqual(tagged("Attach")[2], "'Chat' attached to PMTraceDock")
  end)
  withTarget("PMTraceBad", function(bad)
    local f = Canvas:FrameFor(rec.id)
    local real = f.SetPoint
    f.SetPoint = function(self, p, to, ...)
      if to == bad then error("no") end
      return real(self, p, to, ...)
    end
    local ok, err = pcall(R.Set, R, rec.id, "attachTo", "PMTraceBad")
    f.SetPoint = nil
    if not ok then error(err, 0) end
    assertEqual(tagged("Attach")[3], "'Chat' waits for PMTraceBad: the client refused the anchor")
    -- Detached, then attached to the same frame again: that is news, not a repeat.
    R:Set(rec.id, "attachTo", "")
    R:Set(rec.id, "attachTo", "PMTraceBad")
    assertEqual(tagged("Attach")[4], "'Chat' attached to PMTraceBad")
  end)
  assertEqual(#tagged("Attach"), 4)
end))

-- red under: the trace read inside each panel's own render, where the first of two panels drawn has
-- no frame to attach to yet. The harness puts no frame in _G, so the global is planted as Late is drawn.
test("trace: a rebuild speaks after it has settled, not on each panel's turn", case(function()
  local a, b = R:New("Early"), R:New("Late")
  local name = R.FrameName(b)
  a.attachTo = name
  local real = Canvas.Render
  Canvas.Render = function(self, id, ...)
    local f = real(self, id, ...)
    if id == b.id then _G[name] = f end
    return f
  end
  logging(true)
  local ok, err = pcall(Canvas.RenderAll, Canvas)
  Canvas.Render, _G[name] = real, nil
  if not ok then error(err, 0) end
  assertEqual(table.concat(tagged("Attach"), "|"), "'Early' attached to " .. name)
end))

-- red under: no line for the hide, or a plain NS.Debug for it.
test("trace: a panel hidden with its target says so once, however often the target comes and goes",
  case(function()
    withTarget("PMTraceShy", function(target)
      local rec = R:New("Shy")
      R:Set(rec.id, "attachTo", "PMTraceShy")
      logging(true)
      Canvas:Render(rec.id)
      local function hideAndShow()
        target:Hide(); fire(target, "OnHide")
        target:Show(); fire(target, "OnShow")
      end
      hideAndShow()
      local said = "'Shy' attached to PMTraceShy|'Shy' hidden with PMTraceShy (later hides not logged)"
      assertEqual(table.concat(tagged("Attach"), "|"), said)
      for _ = 1, 100 do hideAndShow() end
      for _ = 1, 100 do NS.addon:OnAddonLoaded() end
      assertEqual(table.concat(tagged("Attach"), "|"), said, "a target that comes and goes flooded the log")
    end)
  end))

-- red under: the hide written for a panel that would be hidden, or drawn, whatever its target did.
test("trace: a target's hide is not blamed for a panel off by its own switch, or unlocked", case(function()
  withTarget("PMTraceShy", function(target)
    local off, open = R:New("Off", { enabled = false }), R:New("Open")
    R:Set(off.id, "attachTo", "PMTraceShy")
    R:Set(open.id, "attachTo", "PMTraceShy")
    U:SetPanelUnlocked(open.id, true)
    logging(true)
    target:Hide()
    Canvas:RenderAll()
    assertEqual(table.concat(tagged("Attach"), "|"),
      "'Off' attached to PMTraceShy|'Open' attached to PMTraceShy")
    -- Locked again, it goes with its target, and that has its line.
    U:SetPanelUnlocked(open.id, false)
    assertEqual(tagged("Attach")[3], "'Open' hidden with PMTraceShy (later hides not logged)")
  end)
end))

-- red under: the flag asked after the reads. The spy is on the first of them.
test("trace: with logging off an attached panel's trace reads and builds nothing", case(function()
  withTarget("PMTraceDock", function(target)
    local rec = R:New("Silent")
    R:Set(rec.id, "attachTo", "PMTraceDock")
    target:Hide()
    local f = Canvas:FrameFor(rec.id)
    local n = counting(Canvas, "HiddenReason", function()
      Canvas:RenderAll()
      Canvas:Render(rec.id)
      local reads = counting(NS.PanelAttach, "TargetName", function() NS.PanelAttach.Trace(rec, f) end)
      assertEqual(reads, 0, "the trace read the record with logging off")
    end)
    assertEqual(n, 0, "the trace asked why a panel is hidden with logging off")
    assertEqual(#D.buffer, 0)
  end)
end))

--- The `attach:` line of the diagnostics report.
local function attachLine()
  for _, l in ipairs(D:BuildDiagnostics().lines) do
    local text = type(l) == "table" and (l.text or l.msg or l[2]) or tostring(l)
    local found = text:match("attach: .*$")
    if found then return found end
  end
end

-- red under: the target's own state left out of modules/Diagnostics.lua's attachLine, or read
-- without the guard for a secret (the kit's simulator raises on nothing here, so the word is what
-- tells: a secret answer must print "unknown", never "yes").
test("trace: the report says whether an attached panel's target is showing", case(function()
  local rec = R:New("Told")
  R:Set(rec.id, "attachTo", "PMTraceTold")
  assertEqual(attachLine(), "attach: PMTraceTold found=NO target shown=- attached=NO pad L0 R0 T0 B0")
  withTarget("PMTraceTold", function(target)
    Canvas:Render(rec.id)
    assertEqual(attachLine(), "attach: PMTraceTold found=yes target shown=yes attached=yes pad L0 R0 T0 B0")
    target:Hide()
    assertEqual(attachLine(), "attach: PMTraceTold found=yes target shown=NO attached=yes pad L0 R0 T0 B0")
    local restore = T.installSecretValue(mocks)
    target.IsVisible = function() return T.secret(true) end
    local ok, line = pcall(attachLine)
    target.IsVisible = nil
    restore()
    assertTrue(ok, tostring(line))
    assertEqual(line, "attach: PMTraceTold found=yes target shown=unknown attached=yes pad L0 R0 T0 B0")
  end)
end))

-- ── Artwork that is not there (DC-6) ─────────────────────────────────────────────────────────

-- red under: no line for a missing id, a line per repaint, or the line written by the resolve, which
-- the diagnostics report runs as well.
test("trace: missing artwork is named once, by a repaint and never by the report", case(function()
  local gone, blank, fine = R:New("Gone"), R:New("Blank"), R:New("Fine")
  gone.artTexture = "sunn-trace-gone"
  blank.artTexture, blank.artCustomPath = NS.Constants.ARTWORK_CUSTOM, "  "
  fine.artTexture = NS.Artwork.Catalog[1].id
  logging(true)
  D:BuildDiagnostics()
  assertEqual(#tagged("Canvas"), 0, "the report wrote a trace line")
  for _ = 1, 10 do
    for _, rec in ipairs({ gone, blank, fine }) do Canvas:Render(rec.id) end
  end
  assertEqual(table.concat(tagged("Canvas"), "|"),
    "artwork 'sunn-trace-gone' not found: drawn without it|custom artwork has no path: drawn without it")
end))

-- ── Refusals that only reached chat (DC-7) ───────────────────────────────────────────────────

-- red under: usage() in settings/Slash.lua printing without its line.
test("trace: a command of this addon typed without what it needs is one [Cmd] line", case(function()
  R:New("Bars")
  logging(true)
  for _, line in ipairs({ "new", "delete", "rename Bars", "panel" }) do NS.Slash:OnSlash(line) end
  assertEqual(table.concat(tagged("Cmd"), "|"),
    "refused new: usage|refused delete: usage|refused rename: usage|refused panel: usage")
end))

-- red under: the drag refusal of modules/Unlock.lua's ArmDrag saying so in chat alone.
test("trace: a drag on an attached panel logs why it did not move", case(function()
  withTarget("PMTraceDock", function()
    local rec = R:New("Fixed")
    R:Set(rec.id, "attachTo", "PMTraceDock")
    U:SetPanelUnlocked(rec.id, true)
    local f = Canvas:FrameFor(rec.id)
    logging(true)
    f:GetScript("OnDragStart")(f)
    f:GetScript("OnDragStop")(f)
    assertEqual(table.concat(tagged("Unlock"), "|"), "drag of 'Fixed' refused: attached to PMTraceDock")
  end)
end))

-- red under: A.Pick with no onCancel, or its false answer left to the caller's chat line.
test("trace: a frame pick that is canceled or does not start says so", case(function()
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local rec = R:New("Picky")
  logging(true)
  assertTrue(NS.PanelAttach.Pick(rec.id), "the pick did not start")
  W.__framePick.spec.onCancel()
  W.FramePickStop()
  assertEqual(table.concat(tagged("Attach"), "|"), "frame pick canceled")
  local real = NS.Compat.PickFrame
  NS.Compat.PickFrame = function() return false end
  local ok, err = pcall(function()
    assertEqual(NS.PanelAttach.Pick(rec.id), false)
    mocks.__inCombat = true
    assertEqual(NS.PanelAttach.Pick(rec.id), false)
  end)
  NS.Compat.PickFrame = real
  if not ok then error(err, 0) end
  assertEqual(tagged("Attach")[2], "frame pick not started: not available")
  assertEqual(tagged("Attach")[3], "frame pick not started: in combat")
end))

-- red under: P:Open's or R:DeleteAll's silent return.
test("trace: no settings page to open, and no panel to delete, each leave a line", case(function()
  logging(true)
  NS.Panel.__setCategoryIDForTest(nil)
  local ok, err = pcall(NS.Panel.Open, NS.Panel)
  NS.Panel.__setCategoryIDForTest(1)
  if not ok then error(err, 0) end
  assertEqual(tagged("Cfg")[1], "open refused: no settings page on this client")
  assertEqual(R:DeleteAll(), 0)
  assertEqual(table.concat(tagged("Panel"), "|"), "delete all: no panels")
end))

-- ── The skin picker's edges (DC-8) ───────────────────────────────────────────────────────────

--- `fn()` with this profile's picker due and the account's one-time notice already seen (it would show
--- the same picker first), put back whatever it raised.
local function pickerDue(fn)
  local S, O, lib = NS.Schema, NS.Helpers, mocks.LibStub("LibKa0s-Options-1.0")
  local real, g = O.SkinPicker, NS.db.global
  local seen, claimed = g.skinNotice, lib.__noticeClaimed
  g.skinNotice = lib.SKIN_NOTICE_VERSION
  NS.HideSkinPicker()
  local was = S:Get("skin.pickerSeen")
  S:Set("skin.pickerSeen", false)
  local ok, err = pcall(fn, O)
  O.SkinPicker = real
  g.skinNotice, lib.__noticeClaimed = seen, claimed
  mocks.__inCombat = false
  NS.HideSkinPicker()
  S:Set("skin.pickerSeen", was)
  if not ok then error(err, 0) end
end

-- red under: no line at the hold, the showing or the close; or the showing told twice, by the
-- preview's enter and by the answered frame.
test("trace: the skin picker says when it is held, shown and closed", case(function()
  pickerDue(function(O)
    logging(true)
    mocks.__inCombat = true
    NS.MaybeShowSkinPicker()
    NS.MaybeShowSkinPicker()
    assertEqual(table.concat(tagged("Skin"), "|"), "picker held: in combat")
    mocks.__inCombat = false
    mocks.__fireEvent("PLAYER_REGEN_ENABLED")
    mocks.__fireTimers()
    assertEqual(tagged("Skin")[2], "picker shown (first run)")
    O.HideSkinPicker()
    assertEqual(table.concat(tagged("Skin"), "|"),
      "picker held: in combat|picker shown (first run)|picker closed")
    logging(true)
    NS.RunSkinVerb()
    O.HideSkinPicker()
    assertEqual(table.concat(tagged("Skin"), "|"), "picker shown (/pm skin)|picker closed")
  end)
end))

-- red under: the "queued" answer dropped, or a showing told for a picker that is only queued.
test("trace: a picker behind another addon's says it is queued", case(function()
  pickerDue(function(O)
    O.SkinPicker = function() return nil, "queued" end
    logging(true)
    NS.MaybeShowSkinPicker()
    assertEqual(table.concat(tagged("Skin"), "|"), "picker queued behind another addon's")
  end)
end))

-- ── One act, one line (DC-9) ─────────────────────────────────────────────────────────────────

-- red under: "panels unlocked" / "panels locked" back in U:SetUnlocked beside the seam's own line.
test("trace: an unlock and a lock are one line each, and a replayed hold still has its own", case(function()
  logging(true)
  NS.Slash:OnSlash("unlock")
  NS.Slash:OnSlash("lock")
  assertEqual(table.concat(tagged("Set"), "|"), "state.locked = false|state.locked = true")
  assertEqual(#tagged("Unlock"), 0, table.concat(tagged("Unlock"), "|"))
  mocks.__inCombat = true
  NS.Slash:OnSlash("unlock")
  mocks.__inCombat = false
  U:ResumePending()
  assertEqual(table.concat(tagged("Unlock"), "|"),
    "unlock all held: in combat|combat over: flushed held unlocks (all=yes, 0 panel(s), 0 gone)")
end))
