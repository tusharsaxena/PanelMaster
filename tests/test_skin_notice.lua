-- tests/test_skin_notice.lua — the one-time skin notice on this addon's seam (core/SkinSetup.lua;
-- LibKa0s OptionsSkinPicker minor 9, SG-L3) against the stand-down (slash-commands-§7).
--
-- What this addon owes the notice, and nothing the library pins itself: a stood-down addon takes
-- only the record-only arm (it shows no window, and a seen record still silences the rest), and the
-- combat retry is a timer the stand-down cancels, so a disabled addon never raises the picker. Both
-- were missed by the conformance suite (PM-056 + PM-056a of the 2026-12-08 audit): the guard read a
-- predicate nothing defined, and the retry was an uncancelable C_Timer.After.
--
-- After test_skin_picker; leaves the addon enabled on `Default`, out of combat, the picker down, and
-- the notice record and the library's session claim as it found them.

local T = _G.PM_TEST
local NS, mocks = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local O = NS.Helpers
local ENABLED = NS.Schema.ENABLED_PATH
local PROBE = "NoticeProbe"
local lib = mocks.LibStub("LibKa0s-Options-1.0")

local function copy(t)
  if type(t) ~= "table" then return t end
  local r = {}
  for k, v in pairs(t) do r[k] = copy(v) end
  return r
end

local function quietly(fn)
  local cf = mocks.DEFAULT_CHAT_FRAME
  local add = cf.AddMessage
  cf.AddMessage = function() end
  local ok, err = pcall(fn)
  cf.AddMessage = add
  if not ok then error(err, 0) end
end

--- Run `fn(pickerCalls, noticeCalls)` with the notice DUE (no account record, no session claim),
--- O.SkinPicker and O.SkinNotice spied, and a C_Timer.After that queues on the kit's timer queue
--- (this harness's own is a no-op, which hid the old retry from every survey). Everything is put
--- back whatever `fn` raised.
local function noticeDue(fn)
  local g = NS.db.global
  local seen, claimed = g.skinNotice, lib.__noticeClaimed
  local realPicker, realNotice = O.SkinPicker, O.SkinNotice
  local realTimerG, realTimerM = _G.C_Timer, mocks.C_Timer
  local timer = {
    After = function(delay, cb) mocks.__timers[#mocks.__timers + 1] = { fn = cb, delay = delay } end,
  }
  local pickerCalls, noticeCalls = {}, {}
  g.skinNotice, lib.__noticeClaimed = nil, nil
  rawset(_G, "C_Timer", timer); mocks.C_Timer = timer
  O.SkinPicker = function(spec)
    pickerCalls[#pickerCalls + 1] = spec
    return { spy = true }
  end
  O.SkinNotice = function(spec, store, recordOnly)
    noticeCalls[#noticeCalls + 1] = { spec = spec, recordOnly = recordOnly == true }
    return realNotice(spec, store, recordOnly)
  end
  local ok, err = pcall(fn, pickerCalls, noticeCalls)
  O.SkinPicker, O.SkinNotice = realPicker, realNotice
  rawset(_G, "C_Timer", realTimerG); mocks.C_Timer = realTimerM
  mocks.__inCombat = false
  quietly(function()
    if NS.db:GetCurrentProfile() ~= "Default" then NS.db:SetProfile("Default") end
    if NS.Schema:Get(ENABLED) == false then NS.Schema:Set(ENABLED, true) end
    mocks.__profiles[PROBE] = nil
  end)
  NS.HideSkinPicker()
  g.skinNotice, lib.__noticeClaimed = seen, claimed
  if not ok then error(err, 0) end
end

test("Skin notice: a combat retry is canceled by the stand-down and never raises the picker", function()
  -- red under: b61dbcc's `_G.C_Timer.After(NOTICE_RETRY, ...)` in NS.MaybeShowSkinNotice
  -- (core/SkinSetup.lua), a retry held by no handle that NS.HideSkinPicker could not cancel.
  mocks.__fireTimers()
  noticeDue(function(pickerCalls)
    local before = #mocks.__timers()
    mocks.__inCombat = true
    local frame, why = NS.MaybeShowSkinNotice()
    assertEqual(frame, nil)
    assertEqual(why, "combat", "in combat nothing is claimed")
    assertEqual(#mocks.__timers(), before + 1, "the combat retry is armed")
    quietly(function() NS.Schema:Set(ENABLED, false) end)
    assertTrue(NS.Lifecycle:IsDown(), "the switch stood the addon down")
    assertEqual(#mocks.__timers(), 0, "the notice retry survived the stand-down")
    mocks.__inCombat = false
    mocks.__fireTimers()
    assertEqual(#pickerCalls, 0, "a stood-down addon raised the skin picker")
    assertEqual(NS.db.global.skinNotice, nil, "a stood-down addon claimed the notice")
  end)
end)

test("Skin notice: a profile switch between two disabled profiles takes only the record-only arm", function()
  -- red under: b61dbcc's `if NS.IsStoodDown and NS.IsStoodDown() then` in NS.MaybeShowSkinNotice
  -- (core/SkinSetup.lua): NS.IsStoodDown is defined nowhere, so the switch's NS.MaybeShowSkinPicker
  -- (core/Database.lua) claimed the notice and showed the picker on a disabled addon.
  noticeDue(function(pickerCalls, noticeCalls)
    quietly(function() NS.Schema:Set(ENABLED, false) end)
    assertTrue(NS.Lifecycle:IsDown(), "the addon stands down on Default")
    for i = #pickerCalls, 1, -1 do pickerCalls[i] = nil end
    for i = #noticeCalls, 1, -1 do noticeCalls[i] = nil end
    -- The harness's SetProfile hands every switch a fresh defaults profile (switched on), so the
    -- second disabled profile is made the way AceDB would load a stored one: the outgoing profile's
    -- values under a new name, then the event.
    quietly(function()
      mocks.__profileName = PROBE
      mocks.__profiles[PROBE] = true
      NS.db.profile = copy(NS.db.profile)
      NS.db.__fire("OnProfileChanged", NS.db, PROBE)
    end)
    assertTrue(NS.Lifecycle:IsDown(), "the addon still stands down on " .. PROBE)
    assertEqual(#pickerCalls, 0, "a profile switch on a disabled addon showed the skin picker")
    assertTrue(#noticeCalls >= 1, "the switch asks the notice")
    for _, c in ipairs(noticeCalls) do
      assertTrue(c.recordOnly, "a stood-down addon asked the notice for more than a record")
    end
    assertEqual(NS.db.global.skinNotice, nil, "an unclaimed notice records nothing on a stood-down addon")
  end)
end)

test("Skin notice: a combat retry asks again once combat ends, and claims the notice then", function()
  -- Characterization, written before LIB-PCS-25's adoption moved the retry into the library
  -- (O.SkinNoticeArm): in combat nothing is claimed and one retry is armed; the retry that fires
  -- after combat claims the notice and raises the picker once.
  mocks.__fireTimers()
  noticeDue(function(pickerCalls)
    mocks.__inCombat = true
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat")
    local _, again = NS.MaybeShowSkinNotice()
    assertEqual(again, "combat")
    assertEqual(#mocks.__timers(), 1, "a second ask in combat armed a second retry")
    mocks.__inCombat = false
    mocks.__fireTimers()
    assertEqual(#pickerCalls, 1, "the retry after combat did not raise the picker once")
    assertTrue(NS.db.global.skinNotice ~= nil, "the retry after combat did not claim the notice")
    assertEqual(#mocks.__timers(), 0, "a retry stayed armed after the notice was claimed")
  end)
end)

test("Skin notice: the retry is the library's O.SkinNoticeArm, on this addon's AceTimer", function()
  -- red under: the hand-rolled NOTICE_RETRY block in core/SkinSetup.lua (LIB-PCS-25), which armed
  -- its own AceTimer and never called O.SkinNoticeArm.
  assertTrue(type(O.SkinNoticeArm) == "function", "the vendored Options has no SkinNoticeArm")
  local src = assert(io.open("core/SkinSetup.lua", "rb")):read("*a")
  assertTrue(not src:find("NOTICE_RETRY", 1, true), "core/SkinSetup.lua still carries NOTICE_RETRY")
  assertTrue(src:find("O.SkinNoticeArm(", 1, true) ~= nil, "core/SkinSetup.lua does not arm O.SkinNoticeArm")
  mocks.__fireTimers()
  noticeDue(function()
    local scheduled = 0
    local realSchedule = NS.addon.ScheduleTimer
    NS.addon.ScheduleTimer = function(self, fn, delay)
      scheduled = scheduled + 1
      return realSchedule(self, fn, delay)
    end
    local ok, err = pcall(function()
      mocks.__inCombat = true
      local _, why = NS.MaybeShowSkinNotice()
      assertEqual(why, "combat")
      assertEqual(scheduled, 1, "the retry is not on the addon's AceTimer")
    end)
    NS.addon.ScheduleTimer = realSchedule
    NS.CancelSkinNoticeRetry()
    if not ok then error(err, 0) end
  end)
end)
