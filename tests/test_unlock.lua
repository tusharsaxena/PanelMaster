local T = _G.PM_TEST
local NS = T.NS
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local U, R, Canvas = NS.Unlock, NS.Registry, NS.Canvas

local function fresh()
  T.mocks.__inCombat = false
  U:SetUnlocked(false)
  R:DeleteAll()
  Canvas:RenderAll()
end

test("Unlock.SnapPosition: snapping off just rounds", function()
  local x, y = U.SnapPosition(37.6, -12.4, { snapToGrid = false })
  assertEqual(x, 38)
  assertEqual(y, -12)
end)

test("Unlock.SnapPosition: snaps to the configured grid", function()
  local x, y = U.SnapPosition(37, 38, { snapToGrid = true, gridSize = 4 })
  assertEqual(x, 36)
  assertEqual(y, 40)
end)

test("Unlock.SnapPosition: snapping is symmetric across zero", function()
  local x = U.SnapPosition(-37, 0, { snapToGrid = true, gridSize = 4 })
  assertEqual(x, -36)
end)

test("Unlock.SnapPosition: an out-of-range grid is clamped, not obeyed", function()
  local x = U.SnapPosition(100, 0, { snapToGrid = true, gridSize = 99999 })
  -- Clamped to MAX_GRID (64), so 100 snaps to 128 (two grid steps) rather than to 0 or some absurd
  -- multiple of 99999.
  assertEqual(x, 128)
end)

test("Unlock.SnapPosition: a grid above the slider's 64 snaps on a grid of 64", function()
  -- A hand-edited SavedVariables value of 65-128 is the only way to hold one; the drag maths bounds it
  -- at the same maximum the slider and the write seam do. On a grid of 100, 70 would snap to 100.
  local x, y = U.SnapPosition(70, 150, { snapToGrid = true, gridSize = 100 })
  assertEqual(x, 64)
  assertEqual(y, 128)
end)

test("Unlock.SnapPosition: a missing settings table does not error", function()
  local x, y = U.SnapPosition(10.4, 20.6)
  assertEqual(x, 10)
  assertEqual(y, 21)
end)

test("Unlock.SetUnlocked: flips the session flag", function()
  fresh()
  assertEqual(U:SetUnlocked(true), true)
  assertTrue(NS.State.unlocked)
  assertEqual(U:SetUnlocked(false), false)
  assertFalse(NS.State.unlocked)
end)

test("Unlock.Toggle: alternates", function()
  fresh()
  U:Toggle()
  assertTrue(NS.State.unlocked)
  U:Toggle()
  assertFalse(NS.State.unlocked)
end)

test("Unlock: unlocking during combat is deferred, not applied", function()
  fresh()
  T.mocks.__inCombat = true
  assertEqual(U:SetUnlocked(true), nil, "unlock should report deferral, not a state")
  assertFalse(NS.State.unlocked, "panels unlocked during combat")
  assertTrue(U.__hasPending())
  T.mocks.__inCombat = false
end)

test("Unlock: the deferred unlock is replayed when combat ends", function()
  fresh()
  T.mocks.__inCombat = true
  U:SetUnlocked(true)
  T.mocks.__inCombat = false
  assertTrue(U:ResumePending())
  assertTrue(NS.State.unlocked)
  assertFalse(U.__hasPending(), "the pending flag was not cleared")
end)

test("Unlock: ResumePending is a no-op with nothing queued", function()
  fresh()
  assertFalse(U:ResumePending())
end)

test("Unlock: LOCKING during combat is never deferred", function()
  fresh()
  U:SetUnlocked(true)
  T.mocks.__inCombat = true
  -- Locking only ever makes the UI quieter, so refusing it mid-combat would be the one case where
  -- the gate made things worse.
  assertEqual(U:SetUnlocked(false), false)
  assertFalse(NS.State.unlocked)
  T.mocks.__inCombat = false
end)

test("Unlock: locking clears a queued unlock", function()
  fresh()
  T.mocks.__inCombat = true
  U:SetUnlocked(true)          -- queued
  U:SetUnlocked(false)         -- explicit lock while still in combat
  T.mocks.__inCombat = false
  -- Otherwise the queued unlock would fire on leaving combat and undo the user's explicit lock.
  assertFalse(U.__hasPending())
end)

test("Unlock: an unlocked panel takes the mouse; a locked one does not", function()
  fresh()
  local rec = R:New("Draggable")
  assertFalse(Canvas:FrameFor(rec.id):IsMouseEnabled())
  U:SetUnlocked(true)
  assertTrue(Canvas:FrameFor(rec.id):IsMouseEnabled())
  U:SetUnlocked(false)
  assertFalse(Canvas:FrameFor(rec.id):IsMouseEnabled())
end)

test("Unlock: a DISABLED panel is still shown while unlocked", function()
  fresh()
  local rec = R:New("Hidden")
  R:Set(rec.id, "enabled", false)
  assertFalse(Canvas:FrameFor(rec.id):IsShown())
  U:SetUnlocked(true)
  -- You cannot move a panel you cannot see, and a disabled panel is exactly the one a user is most
  -- likely hunting for.
  assertTrue(Canvas:FrameFor(rec.id):IsShown())
  U:SetUnlocked(false)
end)

test("Unlock: the drag handler writes the dropped position back to the record", function()
  fresh()
  NS.db.profile.settings.snapToGrid = true
  NS.db.profile.settings.gridSize = 4
  local rec = R:New("Dropped")
  U:SetUnlocked(true)
  local f = Canvas:FrameFor(rec.id)

  -- Simulate the drag: the frame ends up somewhere new, then OnDragStop reads it back. Position is
  -- taken from the FRAME rather than accumulated from mouse deltas, which is what this exercises.
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", T.mocks.UIParent, "TOPLEFT", 103, -57)
  f:GetScript("OnDragStop")(f)

  local moved = R:Get(rec.id)
  assertEqual(moved.point, "TOPLEFT", "the drag's new anchor point was not stored")
  assertEqual(moved.x, 104, "x was not snapped to the 4px grid")
  assertEqual(moved.y, -56, "y was not snapped to the 4px grid")
  U:SetUnlocked(false)
end)

test("Unlock: the drag handler ignores a frame whose record is gone", function()
  fresh()
  local rec = R:New("Vanishing")
  U:SetUnlocked(true)
  local f = Canvas:FrameFor(rec.id)
  R:Delete(rec.id)
  -- The frame is pooled but its script survives; firing it must not error on the missing record.
  f:GetScript("OnDragStop")(f)
  U:SetUnlocked(false)
end)

test("Unlock: the global combat gate still defers a plain unlock (F-014)", function()
  -- A bare /pm unlock mid-pull is deferred; nothing in this addon bypasses the gate.
  fresh()
  T.mocks.__inCombat = true
  assertEqual(U:SetUnlocked(true), nil, "the combat gate stopped deferring a plain unlock")
  assertFalse(NS.State.unlocked)
  assertTrue(U.__hasPending())
  T.mocks.__inCombat = false
  U:SetUnlocked(false)
end)

test("Unlock: the overlay outranks every rung of the panel's own ladder", function()
  -- The outline and the name label used to live on the panel frame itself, above its art by DRAW
  -- LAYER alone. That stopped being enough the moment the fill, border, accent and artwork became
  -- child FRAMES: WoW orders by strata, then frame level, then draw layer, so a BACKGROUND texture
  -- on a child at base+2 buries an OVERLAY texture on the parent at base.
  --
  -- The symptom was a gold outline and a panel name rendered underneath the panel's own 85%-opaque
  -- fill on every unlock — i.e. exactly the panels a user is trying to find.
  fresh()
  local C = NS.Constants
  R:New("ZOrder")
  local rec = R:FindByName("ZOrder")
  U:SetUnlocked(true)
  local f = Canvas:FrameFor(rec.id)
  local o = f.overlay
  assertTrue(o ~= nil, "unlocking built no overlay")
  assertTrue(o.frame ~= nil, "the overlay has no frame of its own")

  local base = f:GetFrameLevel()
  local overlay = o.frame:GetFrameLevel()
  for name, lvl in pairs({
    bg     = C.LAYERS.LEVEL.BG,
    border = C.LAYERS.LEVEL.BORDER,
    accent = C.LAYERS.LEVEL.ACCENT,
    bar    = C.LAYERS.LEVEL.ACCENT_BAR,
    barBorder = C.LAYERS.LEVEL.ACCENT_BAR_BORDER,
    art    = C.ART_FRAME_LEVEL.ABOVE_ALL,
  }) do
    assertTrue(overlay > base + lvl,
      ("the unlock overlay (%d) is not above %s (%d)"):format(overlay, name, base + lvl))
  end
  U:SetUnlocked(false)
end)

test("Unlock: the overlay follows the panel's level when the panel's level changes", function()
  -- Set once at creation, the overlay's level would silently stop clearing the ladder the moment
  -- the user raised the panel's own level — the bug would come back only for panels above level 0.
  fresh()
  R:New("ZFollow")
  local rec = R:FindByName("ZFollow")
  U:SetUnlocked(true)
  R:Set(rec.id, "level", 7)
  -- Fetched AFTER the level change: FrameFor is a lookup in `active`, so a pre-change fetch
  -- proves nothing the assertion below does not.
  local f = Canvas:FrameFor(rec.id)
  assertEqual(f.overlay.frame:GetFrameLevel(),
    f:GetFrameLevel() + NS.Constants.LAYERS.LEVEL.UNLOCK)
  U:SetUnlocked(false)
end)

test("Unlock: the outline thickness comes from the setting, and ships at the old literal", function()
  -- Promoted from the hardcoded C.UNLOCK_OUTLINE_PX in the tabbed-panel pass. The DEFAULT is the
  -- literal it replaced, which is the whole safety property: an install that never touches the
  -- slider draws exactly the outline it always drew.
  local C = NS.Constants
  assertEqual(NS.Schema:Default("settings.unlockOutlineSize"), C.UNLOCK_OUTLINE_PX,
    "the shipped default no longer matches the literal it replaced, so every install just moved")

  NS.Schema:Set("settings.unlockOutlineSize", 5)
  assertEqual(U.OutlineSize(), 5, "the overlay does not read the setting")

  NS.Schema:Set("settings.unlockOutlineSize", C.UNLOCK_OUTLINE_PX)
  assertEqual(U.OutlineSize(), C.UNLOCK_OUTLINE_PX)
end)

test("Unlock: a hand-edited outline thickness is clamped, not drawn", function()
  -- The slider cannot produce these; SavedVariables can, and an outline of 0 is a panel that cannot
  -- be found in unlock mode rather than an error anybody would see.
  local C = NS.Constants
  local settings = NS.db.profile.settings
  local before = settings.unlockOutlineSize

  settings.unlockOutlineSize = 0
  assertEqual(U.OutlineSize(), C.MIN_UNLOCK_OUTLINE, "a zero outline was drawn as zero")
  settings.unlockOutlineSize = 4000
  assertEqual(U.OutlineSize(), C.MAX_UNLOCK_OUTLINE, "an absurd outline was drawn at full size")
  settings.unlockOutlineSize = "thick"
  assertEqual(U.OutlineSize(), C.UNLOCK_OUTLINE_PX, "a non-number did not fall back to the shipped value")
  settings.unlockOutlineSize = nil
  assertEqual(U.OutlineSize(), C.UNLOCK_OUTLINE_PX, "a missing value did not fall back")

  settings.unlockOutlineSize = before
  -- And the schema refuses the same values the clamp exists for.
  assertFalse((NS.Schema:Set("settings.unlockOutlineSize", 0)))
  assertFalse((NS.Schema:Set("settings.unlockOutlineSize", 4000)))
end)
test("Unlock.PendingSnapshot: reports the combat queue as a copy, and reading it changes nothing", function()
  -- The diagnostics report reads the queue through this accessor. It must never flush the queue or
  -- hand out the live table: a report taken mid-fight would otherwise cancel or corrupt the unlocks
  -- the player asked for.
  fresh()
  local a, b = R:New("QueuedA"), R:New("QueuedB")
  local snap = U:PendingSnapshot()
  assertFalse(snap.unlock, "an empty queue reported a global unlock")
  assertEqual(#snap.panels, 0, "an empty queue reported panel ids")

  T.mocks.__inCombat = true
  U:SetUnlocked(true)
  U:SetPanelUnlocked(b.id, true)
  U:SetPanelUnlocked(a.id, true)
  snap = U:PendingSnapshot()
  assertTrue(snap.unlock, "the queued global unlock was not reported")
  assertEqual(#snap.panels, 2)
  assertEqual(snap.panels[1], math.min(a.id, b.id), "panel ids are not sorted")
  assertEqual(snap.panels[2], math.max(a.id, b.id), "panel ids are not sorted")

  -- Mutating the snapshot must not reach the queue.
  snap.unlock = false
  snap.panels[1] = nil
  snap.panels[2] = nil
  assertTrue(U.__hasPending(), "the snapshot aliased the global flag")
  assertTrue(U.__hasPending(a.id) and U.__hasPending(b.id), "the snapshot aliased the panel queue")

  -- Reading twice is not a flush.
  U:PendingSnapshot()
  assertTrue(U.__hasPending(), "reading the snapshot flushed the queue")
  assertFalse(NS.State.unlocked, "reading the snapshot applied the unlock")

  T.mocks.__inCombat = false
  U:SetUnlocked(false)
  assertFalse(U:PendingSnapshot().unlock)
  assertEqual(#U:PendingSnapshot().panels, 0)
end)

-- ── An unlock made before a pull (PM-063) ──────────────────────────────────────────────────────
-- The overlay is combat-gated because draggable frames mid-pull are a UX hazard, so an unlock that
-- is already up when combat starts is put away at PLAYER_REGEN_DISABLED and held, and the combat
-- exit replays it through the same queue a combat-time unlock request uses.

test("Unlock: an unlock made before a pull is locked at combat entry and replayed at its exit", function()
  -- red under: an addon:OnRegenDisabled (core/PanelMaster.lua) that only repaints, leaving the
  -- unlock draggable and mouse-enabled for the whole fight.
  fresh()
  local rec = R:New("PrePull")
  U:SetUnlocked(true)
  assertTrue(Canvas:FrameFor(rec.id):IsMouseEnabled(), "the unlocked panel takes the mouse")
  T.mocks.__inCombat = true
  NS.addon:OnRegenDisabled()
  assertFalse(NS.State.unlocked, "the unlock stayed up into the pull")
  assertFalse(Canvas:FrameFor(rec.id):IsMouseEnabled(), "a panel took the mouse in combat")
  assertTrue(U.__hasPending(), "the unlock was not held for the combat exit")
  T.mocks.__inCombat = false
  NS.addon:OnRegenEnabled()
  assertTrue(NS.State.unlocked, "the combat exit did not put the unlock back")
  assertTrue(Canvas:FrameFor(rec.id):IsMouseEnabled(), "the restored panel does not take the mouse")
  assertFalse(U.__hasPending(), "the held unlock was not flushed")
  fresh()
end)

test("Unlock: a per-panel unlock made before a pull is locked at combat entry and replayed at its exit", function()
  -- red under: the same OnRegenDisabled, which left NS.State.unlockedPanels alone.
  fresh()
  local rec = R:New("PrePullOne")
  U:SetPanelUnlocked(rec.id, true)
  assertTrue(Canvas:FrameFor(rec.id):IsMouseEnabled(), "the unlocked panel takes the mouse")
  T.mocks.__inCombat = true
  NS.addon:OnRegenDisabled()
  assertFalse(U:IsPanelUnlocked(rec.id), "the panel's unlock stayed up into the pull")
  assertFalse(Canvas:FrameFor(rec.id):IsMouseEnabled(), "the panel took the mouse in combat")
  assertTrue(U.__hasPending(rec.id), "the panel's unlock was not held for the combat exit")
  T.mocks.__inCombat = false
  NS.addon:OnRegenEnabled()
  assertTrue(U:IsPanelUnlocked(rec.id), "the combat exit did not put the panel's unlock back")
  assertTrue(Canvas:FrameFor(rec.id):IsMouseEnabled(), "the restored panel does not take the mouse")
  fresh()
end)

test("Unlock: a lock made in combat drops the held pre-pull unlock", function()
  -- The player's own lock wins over the replay, as it does over a combat-time unlock request.
  fresh()
  R:New("PrePullLocked")
  U:SetUnlocked(true)
  T.mocks.__inCombat = true
  NS.addon:OnRegenDisabled()
  U:SetUnlocked(false)
  T.mocks.__inCombat = false
  NS.addon:OnRegenEnabled()
  assertFalse(NS.State.unlocked, "the combat exit undid the player's lock")
  fresh()
end)

-- A panel's own visibility rule under the unlock view and across a pull (TS-1, docs/test-sim/2026-12-31/).
-- The unlock outranks the rule out of combat only: in the fight the rule governs again.
test("Unlock: a panel's own visibility gives way to the unlock, governs the fight, and applies again on lock", function()
  -- red under: the show dropped from U:Decorate, U:LockForCombat not run at the pull, Canvas:RenderForCombat
  -- skipping the panels' own rules, or a combat exit that does not replay the held unlock.
  fresh()
  local fight = R:New("Fight", { visibility = "inCombat" })
  local calm = R:New("Calm", { visibility = "outOfCombat" })
  local function state(rec)
    local f = Canvas:FrameFor(rec.id)
    return (f:IsShown() and "shown" or "hidden") .. (f:IsMouseEnabled() and ", draggable" or "")
  end
  assertEqual(state(fight), "hidden")
  assertEqual(state(calm), "shown")
  U:SetUnlocked(true)
  assertEqual(state(fight), "shown, draggable", "its own rule beat the unlock")
  assertEqual(state(calm), "shown, draggable")
  -- The pull. No combat API reads true yet at PLAYER_REGEN_DISABLED, so the mock's flag stays off for it.
  NS.addon:OnRegenDisabled()
  assertEqual(state(fight), "shown", "the fight's panel is missing in the fight, or still draggable")
  assertEqual(state(calm), "hidden", "the unlock kept a calm-only panel up in the fight")
  T.mocks.__inCombat = true
  Canvas:RenderAll()
  assertEqual(state(fight), "shown")
  assertEqual(state(calm), "hidden")
  T.mocks.__inCombat = false
  NS.addon:OnRegenEnabled()
  assertEqual(state(fight), "shown, draggable", "the unlock did not come back over the panel's own rule")
  assertEqual(state(calm), "shown, draggable")
  U:SetUnlocked(false)
  assertEqual(state(fight), "hidden", "the lock left a combat-only panel on screen")
  assertEqual(state(calm), "shown")
  fresh()
end)

-- ── The unlock's empty view (TS-1, docs/test-sim/2026-12-09/) ──────────────────────────────────
-- Unlocking is this addon's preview, and a profile with no panels has nothing to draw, so the one
-- handler says so and names the way forward, in the words `/pm panels` uses for the same state.

--- Every chat line printed while running `fn`.
local function chatDuring(fn)
  local chat = T.mocks.__chat
  local before = #chat
  fn()
  local out = {}
  for i = before + 1, #chat do out[#out + 1] = chat[i] end
  return out
end

local function countNew(lines)
  local n = 0
  for _, line in ipairs(lines) do
    if line:find("/pm new <name>", 1, true) then n = n + 1 end
  end
  return n
end

test("Unlock: unlocking with no panels says how to make one", function()
  -- red under: U:SetUnlocked printing nothing for an empty registry (the line removed), or printing
  -- it on a lock, on a combat-held unlock or with panels present.
  fresh()
  local lines = chatDuring(function() U:SetUnlocked(true) end)
  assertEqual(countNew(lines), 1, "an empty unlock did not name /pm new once")
  assertEqual(lines[#lines]:find(NS.Slash.NO_PANELS_LINE, 1, true) ~= nil, true,
    "the empty unlock's line is not the one /pm panels prints")
  assertEqual(countNew(chatDuring(function() U:SetUnlocked(false) end)), 0, "a lock printed the empty line")
  T.mocks.__inCombat = true
  assertEqual(countNew(chatDuring(function() U:SetUnlocked(true) end)), 0, "a held unlock printed the empty line")
  T.mocks.__inCombat = false
  U:SetUnlocked(false)
  -- The skin picker: opening itself unlocks quietly (core/SkinSetup.lua, U:Quietly), and the eye,
  -- the player's own ask, says it.
  local preview = NS.SkinPickerSpec().preview
  assertEqual(countNew(chatDuring(function() preview.enter("picker") end)), 0,
    "the picker opening by itself printed the empty line")
  assertTrue(NS.State.unlocked, "the picker's quiet unlock did not apply")
  preview.exit("picker")
  assertEqual(countNew(chatDuring(function() preview.enter("eye") end)), 1, "the picker's eye did not say it")
  preview.exit("eye")
  R:New("NotEmpty")
  assertEqual(countNew(chatDuring(function() U:SetUnlocked(true) end)), 0,
    "an unlock with a panel printed the empty line")
  fresh()
end)

-- ── General visibility and the names under the unlock (TS-2 and TS-3, docs/test-sim/2026-12-09/) ──

test("Unlock: a panel General visibility hides is shown while unlocked and hidden again on lock", function()
  -- red under: f:Show() dropped from U:Decorate (an unlock cannot show a panel visibility hides),
  -- or the lock's render leaving the frame shown (StripOverlay or BuildSpec's `shown` ignored).
  fresh()
  local rec = R:New("Unseen")
  NS.Schema:Set("settings.visibility", "never")
  assertFalse(Canvas:FrameFor(rec.id):IsShown(), "General visibility Never did not hide the panel")
  U:SetUnlocked(true)
  assertTrue(Canvas:FrameFor(rec.id):IsShown(), "the unlock did not show a panel visibility hides")
  U:SetUnlocked(false)
  assertFalse(Canvas:FrameFor(rec.id):IsShown(), "the lock left the hidden panel on screen")
  NS.Schema:Set("settings.visibility", "always")
  fresh()
end)

test("Unlock: Show names off hides the overlay label, on shows the panel's name", function()
  -- red under: `showLabels` ignored in U:Decorate (modules/Unlock.lua), which would keep the name
  -- up with the setting off; tests/test_canvas.lua only counts the repaint.
  fresh()
  local rec = R:New("Named")
  U:SetUnlocked(true)
  local label = Canvas:FrameFor(rec.id).overlay.label
  assertTrue(label:IsShown(), "the unlocked panel's name is not shown")
  assertEqual(label:GetText(), "Named", "the overlay label is not the panel's name")
  NS.Schema:Set("settings.showLabels", false)
  assertFalse(label:IsShown(), "Show names off left the name shown")
  assertEqual(label:GetText(), "", "Show names off left the name's text")
  NS.Schema:Set("settings.showLabels", true)
  assertTrue(label:IsShown(), "Show names on did not bring the name back")
  assertEqual(label:GetText(), "Named", "Show names on did not put the name back")
  U:SetUnlocked(false)
  fresh()
end)

test("Unlock: a panel made or renamed while everything is unlocked is outlined under its new name", function()
  -- red under: a repaint for MSG.PANELS that leaves U:Decorate out, or one that writes the name only
  -- when the overlay is first built; either leaves a new panel bare or a renamed one under its old name.
  fresh()
  U:SetUnlocked(true)
  local rec = R:New("Before")
  local f = Canvas:FrameFor(rec.id)
  assertTrue(f.overlay ~= nil, "a panel made while unlocked has no edit chrome")
  assertTrue(f.overlay.edges.TOP:IsShown(), "a panel made while unlocked is not outlined")
  assertTrue(f:IsMouseEnabled(), "a panel made while unlocked cannot be dragged")
  assertEqual(f.overlay.label:GetText(), "Before")
  assertTrue(R:Rename(rec.id, "After"))
  assertEqual(f.overlay.label:GetText(), "After", "the unlocked panel still shows its old name")
  U:SetUnlocked(false)
  fresh()
end)

-- LibKa0s#138 (kit revision 75): unlocking IS this addon's test mode, and what it draws is the
-- player's own panels by the names the player typed, never the character. The guard puts a sentinel
-- name and realm behind every name reader the mocks have and records what the overlay is told to
-- show, so a future label that reaches for UnitName("player") goes red here. Nothing in this addon
-- reads the player's name (docs/revendor/2026-12-13-v1.132.0/02_CANDIDATES.md), so there is no
-- SampleYou swap to make; this case keeps it that way.
test("Unlock: test mode (unlocked) never shows the player's real name", function()
  fresh()
  T.assertNoRealName(T.mocks, function(guard)
    local rec = R:New("Named")
    local frame = Canvas:FrameFor(rec.id)
    guard:watch(frame)
    U:SetUnlocked(true)
    local label = frame.overlay and frame.overlay.label
    assertTrue(label ~= nil, "the unlocked panel has no overlay label")
    guard:note("overlay label", label:GetText() or "")
    assertEqual(label:GetText(), "Named", "the overlay label is not the panel's name")
    U:SetUnlocked(false)
  end)
  fresh()
end)

-- test-sim 2026-12-26 TS-1 (docs/test-sim/2026-12-26/): above C.RENDER_STEP_ABOVE panels an unlock is
-- a stepped repaint (Canvas:RenderAllSoon, LibKa0s-Stepper-1.0), so the edit chrome arrives over a few
-- frames. These cases pin what the unlock view draws at the run's end, and what a lock, a combat start
-- or a stand-down that lands one step into the run leaves behind. The suite's mock has no
-- C_Timer.NewTimer, so, as tests/test_canvas.lua's stepped cases do, they lend it one that queues onto
-- the kit's timer list.
local function withSteps(fn)
  local CT = T.mocks.C_Timer
  local real = CT.NewTimer
  CT.NewTimer = function(delay, cb)
    local t = { fn = cb, delay = delay }
    t.Cancel = function()
      local q = T.mocks.__timers
      for i = #q, 1, -1 do if q[i] == t then table.remove(q, i) end end
    end
    T.mocks.__timers[#T.mocks.__timers + 1] = t
    return t
  end
  local ok, err = pcall(fn)
  CT.NewTimer = real
  T.mocks.__fireTimers()
  if not ok then error(err, 0) end
end

local CONST = NS.Constants

local function seedMany()
  fresh()
  local ids = {}
  for i = 1, CONST.RENDER_STEP_ABOVE + 5 do ids[i] = R:New(("Many %02d"):format(i)).id end
  T.mocks.__fireTimers()
  return ids
end

-- How many of `ids` wear the edit chrome: the outline shown and the panel taking the drag.
local function armedCount(ids)
  local n = 0
  for _, id in ipairs(ids) do
    local f = Canvas:FrameFor(id)
    local o = f and f.overlay
    if f and f:IsMouseEnabled() and o and o.edges.TOP:IsShown() then n = n + 1 end
  end
  return n
end

local function drain()
  local steps = 0
  while #T.mocks.__timers > 0 and steps < 50 do
    T.mocks.__fireTimers()
    steps = steps + 1
  end
  return steps
end

test("Unlock among many panels: no outline in the caller's frame, every panel outlined and draggable after the steps", function()
  -- red under: a renderStep (modules/Canvas.lua) that stops at C.RENDER_STEP_MAX without rescheduling,
  -- which leaves every panel past the first step locked and unoutlined.
  local ids = seedMany()
  withSteps(function()
    U:SetUnlocked(true)
    assertEqual(armedCount(ids), 0, "the unlock outlined panels in the caller's frame")
    assertTrue(drain() >= 2, "the unlock of many panels took one step")
    assertEqual(armedCount(ids), #ids, "a panel was left without its outline or its drag")
  end)
  U:SetUnlocked(false)
  R:DeleteAll()
end)

-- One step into an unlock's run, `edge` lands; then nothing may stay outlined or draggable once the
-- timers drain, and `atOnce` cases must already hold in the edge's own frame.
local function edgeMidRun(edge, atOnce)
  local ids = seedMany()
  withSteps(function()
    U:SetUnlocked(true)
    T.mocks.__fireTimers()
    assertTrue(armedCount(ids) > 0, "the first step outlined nothing, so this case cannot fail")
    edge()
    if atOnce then assertEqual(armedCount(ids), 0, "a panel stayed outlined or draggable in the edge's frame") end
    drain()
    assertEqual(armedCount(ids), 0, "a later step outlined or armed a panel after the edge")
  end)
end

test("Unlock among many panels: a lock, combat start or stand-down one step into the run leaves no panel outlined or draggable", function()
  -- red under: a U:LockForCombat (modules/Unlock.lua) or an NS.StandDown (core/LifecycleSetup.lua)
  -- that repaints through the stepped Canvas:RenderAllSoon rather than the one-frame RenderAll, which
  -- leaves the first step's panels outlined and draggable in the fight's or the stand-down's frame;
  -- and a U:SetUnlocked(false) that does not repaint, which leaves them so for good. (A RenderAll
  -- that does not cancel the stepper is not red here: each later step's Render reads the live lock
  -- state, so the stale queue strips the panels it reaches.)
  -- The lock is the player's own act, so its repaint is stepped too: it is checked once the timers
  -- drain. Combat and the stand-down are one-frame edges, so they are checked in their own frame.
  edgeMidRun(function() U:SetUnlocked(false) end, false)
  fresh()
  edgeMidRun(function()
    T.mocks.__inCombat = true
    NS.addon:OnRegenDisabled()
  end, true)
  T.mocks.__inCombat = false
  U:DropPending("test")
  fresh()
  edgeMidRun(function() NS.Schema:Set(NS.Schema.ENABLED_PATH, false) end, true)
  NS.Schema:Set(NS.Schema.ENABLED_PATH, true)
  U:SetUnlocked(false)
  R:DeleteAll()
  fresh()
end)
