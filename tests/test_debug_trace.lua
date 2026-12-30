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
