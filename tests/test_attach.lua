-- tests/test_attach.lua — attach a panel to a target frame, with per-side padding (#13): the fields
-- and their repair, the CLI, the loop guard, the anchors and the measured size, the fallback while
-- the target is missing, hide-with-target, a secret answer from the client, the unlock view (the drag
-- refusal, the overlay name's attach state, a waiting panel's drag, the hide put back on lock) and
-- the frame picker.

local T = _G.PM_TEST
local NS, mocks = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local R, Canvas, C, A = NS.Registry, NS.Canvas, NS.Constants, NS.PanelAttach

local FIELDS = { "attachTo", "padLeft", "padRight", "padTop", "padBottom" }

-- Globals this file plants, removed by fresh() so no other suite sees a stray frame.
local planted = {}

local function plant(name, frame)
  _G[name] = frame
  planted[#planted + 1] = name
  return frame
end

local function fresh()
  mocks.__inCombat = false
  NS.Unlock:SetUnlocked(false)
  R:DeleteAll()
  Canvas:RenderAll()
  for _, name in ipairs(planted) do _G[name] = nil end
  planted = {}
end

-- A target frame of `w` x `h` under a global name, shown.
local function target(name, w, h)
  local f = mocks.CreateFrame("Frame", name)
  f:SetSize(w or 300, h or 120)
  f:Show()
  return plant(name, f)
end

-- What the addon printed while running `fn`.
local function capture(fn)
  local chat = mocks.__chat
  local before = #chat
  fn()
  local out = {}
  for i = before + 1, #chat do out[#out + 1] = chat[i] end
  return table.concat(out, "\n")
end

local function fire(f, script)
  for _, fn in ipairs((f.__hooks or {})[script] or {}) do fn(f) end
end

-- ── The record ───────────────────────────────────────────────────────────────────────────────

test("Attach: every field is in the template, typed, and in the dump order", function()
  local inOrder = {}
  for _, f in ipairs(C.PANEL_FIELD_ORDER) do inOrder[f] = true end
  for _, field in ipairs(FIELDS) do
    assertTrue(C.PANEL_TEMPLATE[field] ~= nil, field .. " has no template default")
    assertTrue(C.PANEL_FIELD_TYPE[field] ~= nil, field .. " has no declared type")
    assertTrue(inOrder[field], field .. " missing from PANEL_FIELD_ORDER")
  end
  assertEqual(C.PANEL_FIELD_TYPE.attachTo, "frame")
end)

test("Attach: unattached and unpadded by default, so no existing panel moves on upgrade", function()
  local rec = R.Sanitize({ name = "Old" })
  assertEqual(rec.attachTo, "")
  for _, pad in ipairs({ "padLeft", "padRight", "padTop", "padBottom" }) do
    assertEqual(rec[pad], 0, pad)
  end
  assertNil(A.TargetName(rec))
end)

test("Attach: Sanitize clamps the paddings, trims the name and drops one too long", function()
  local rec = R.Sanitize({ padLeft = 9999, padRight = -9999, attachTo = "  ChatFrame1  " })
  assertEqual(rec.padLeft, C.MAX_ATTACH_PAD)
  assertEqual(rec.padRight, C.MIN_ATTACH_PAD)
  assertEqual(rec.attachTo, "ChatFrame1")
  rec = R.Sanitize({ attachTo = ("x"):rep(C.MAX_ATTACH_NAME + 1) })
  assertEqual(rec.attachTo, "")
  rec = R.Sanitize({ attachTo = 42 })
  assertEqual(rec.attachTo, "")
end)

-- ── The CLI ──────────────────────────────────────────────────────────────────────────────────

test("Attach: the CLI sets a name, 'none' detaches, and a name with a space is refused", function()
  fresh()
  local rec = R:New("Back")
  NS.Slash:CliPanel("Back attachTo ChatFrame1")
  assertEqual(R:Get(rec.id).attachTo, "ChatFrame1")
  NS.Slash:CliPanel("Back padTop 6")
  assertEqual(R:Get(rec.id).padTop, 6)
  NS.Slash:CliPanel("Back attachTo NONE")
  assertEqual(R:Get(rec.id).attachTo, "")
  assertEqual(R.FormatField(R:Get(rec.id), "attachTo"), "none")
  local out = capture(function() NS.Slash:CliPanel("Back attachTo Chat Frame") end)
  assertTrue(out:find("one frame name", 1, true) ~= nil, "no refusal sentence: " .. out)
  assertEqual(R:Get(rec.id).attachTo, "")
  fresh()
end)

-- ── The loop guard ───────────────────────────────────────────────────────────────────────────

test("Attach: a panel cannot be attached to itself, nor to a panel attached to it", function()
  fresh()
  local a, b, c = R:New("A"), R:New("B"), R:New("C")
  local ok, why = R:Set(a.id, "attachTo", R.FrameName(a))
  assertFalse(ok)
  assertTrue(tostring(why):find("itself", 1, true) ~= nil, tostring(why))
  assertTrue(R:Set(a.id, "attachTo", R.FrameName(b)))
  ok, why = R:Set(b.id, "attachTo", R.FrameName(a))
  assertFalse(ok, "B -> A closed the loop A -> B")
  assertTrue(tostring(why):find("'A' is attached to this panel", 1, true) ~= nil, tostring(why))
  -- A longer chain: A -> B -> C, then C -> A is refused.
  assertTrue(R:Set(b.id, "attachTo", R.FrameName(c)))
  ok = R:Set(c.id, "attachTo", R.FrameName(a))
  assertFalse(ok, "C -> A closed the loop A -> B -> C")
  assertEqual(R:Get(c.id).attachTo, "")
  fresh()
end)

-- ── The paint ────────────────────────────────────────────────────────────────────────────────

test("Attach: an attached panel is pinned to its target's corners, pushed out by each padding", function()
  fresh()
  local t = target("PMTestTarget", 300, 120)
  local rec = R:New("Backer")
  local manualW, manualH = rec.width, rec.height
  R:Set(rec.id, "padLeft", 4)
  R:Set(rec.id, "padRight", 6)
  R:Set(rec.id, "padTop", 8)
  R:Set(rec.id, "padBottom", 10)
  R:Set(rec.id, "attachTo", "PMTestTarget")
  local f = Canvas:FrameFor(rec.id)
  assertEqual(f.__attached, t, "the frame is not attached to its target")
  assertEqual(f:GetNumPoints(), 2, "an attached panel is held by exactly two anchors")
  local p1, rel1, rp1, x1, y1 = f:GetPoint(1)
  local p2, rel2, rp2, x2, y2 = f:GetPoint(2)
  assertEqual(p1 .. ">" .. rp1, "TOPLEFT>TOPLEFT")
  assertEqual(p2 .. ">" .. rp2, "BOTTOMRIGHT>BOTTOMRIGHT")
  assertTrue(rel1 == t and rel2 == t, "the anchors are not on the target")
  assertEqual(x1 .. "," .. y1, "-4,8")
  assertEqual(x2 .. "," .. y2, "6,-10")
  -- The measured size, which the artwork and the label are fitted to.
  assertEqual(f.__spec.width, 310)
  assertEqual(f.__spec.height, 138)
  -- The manual geometry is untouched by the attach.
  local stored = R:Get(rec.id)
  assertEqual(stored.width .. "x" .. stored.height, manualW .. "x" .. manualH)
  assertTrue(f.__spec.attached == "PMTestTarget")
  fresh()
end)

test("Attach: a missing target falls back to the manual geometry and is found on ADDON_LOADED", function()
  fresh()
  local rec = R:New("Waiting")
  R:Set(rec.id, "attachTo", "PMTestLater")
  local f = Canvas:FrameFor(rec.id)
  assertNil(f.__attached, "attached to a frame that does not exist")
  local p, rel = f:GetPoint(1)
  assertEqual(p, R:Get(rec.id).point, "not on its manual anchor")
  assertTrue(rel == mocks.UIParent, "the fallback is not anchored to UIParent")
  assertEqual(f.__w, R:Get(rec.id).width, "the fallback is not at its manual width")
  -- The frame arrives with another addon; ADDON_LOADED re-resolves.
  local t = target("PMTestLater")
  NS.addon:OnAddonLoaded()
  assertEqual(f.__attached, t, "ADDON_LOADED did not attach the waiting panel")
  -- Detaching puts the manual geometry back.
  R:Set(rec.id, "attachTo", "")
  assertNil(f.__attached)
  p, rel = f:GetPoint(1)
  assertTrue(rel == mocks.UIParent and p == R:Get(rec.id).point, "detach did not restore the anchor")
  fresh()
end)

test("Attach: the panel hides with its target and comes back with it", function()
  fresh()
  local t = target("PMTestShy")
  local rec = R:New("Follower")
  R:Set(rec.id, "attachTo", "PMTestShy")
  local f = Canvas:FrameFor(rec.id)
  assertTrue(f:IsShown(), "an attached panel over a shown target is hidden")
  t:Hide()   -- the mock fires OnHide hooks itself
  assertFalse(f:IsShown(), "the panel did not hide with its target")
  t:Show()
  fire(t, "OnShow")
  assertTrue(f:IsShown(), "the panel did not come back with its target")
  -- An unlocked panel is shown anyway: you cannot find a panel you cannot see.
  t:Hide()
  NS.Unlock:SetUnlocked(true)
  assertTrue(f:IsShown(), "unlock did not show the panel whose target is hidden")
  fresh()
end)

-- preview-mode's *Placement outranks a visibility rule*: the unlock shows a panel whose target is
-- hidden, and the lock puts the hide back (TS-2 of docs/test-sim/2026-12-14/). Characterizes
-- today's behavior.
-- red under: the lock path not re-rendering (U:SetUnlocked(false) skipping its Canvas:RenderAll),
-- or U:StripOverlay re-showing the frame.
test("Attach: a panel shown over its hidden target while unlocked hides again on lock", function()
  fresh()
  local t = target("PMTestCloset")
  local rec = R:New("Closet")
  R:Set(rec.id, "attachTo", "PMTestCloset")
  local f = Canvas:FrameFor(rec.id)
  t:Hide()
  assertFalse(f:IsShown(), "the panel did not hide with its target")
  NS.Unlock:SetUnlocked(true)
  assertTrue(f:IsShown(), "the unlock did not show the panel over its hidden target")
  NS.Unlock:SetUnlocked(false)
  assertFalse(f:IsShown(), "the lock left the panel on screen over its hidden target")
  t:Show()
  fire(t, "OnShow")
  assertTrue(f:IsShown(), "the panel did not come back with its target after the lock")
  fresh()
end)

test("Attach: a target resize repaints only a panel whose art or label is sized by it", function()
  fresh()
  local t = target("PMTestGrow", 200, 50)
  local rec = R:New("Grower")
  R:Set(rec.id, "attachTo", "PMTestGrow")
  assertEqual(A.TargetChanged(t, true), 0, "a plain panel repainted on a resize the anchors handle")
  R:Set(rec.id, "labelEnabled", true)
  R:Set(rec.id, "labelText", "Hi")
  t:SetSize(400, 50)
  fire(t, "OnSizeChanged")
  assertEqual(Canvas:FrameFor(rec.id).__spec.width, 400, "the label's box did not follow the resize")
  fresh()
end)

test("Attach: a panel can back another panel, whichever is drawn first", function()
  fresh()
  local a, b = R:New("Front"), R:New("Behind")
  plant(R.FrameName(b), Canvas:FrameFor(b.id))
  plant(R.FrameName(a), Canvas:FrameFor(a.id))
  -- A (drawn first) attaches to B (drawn after it): the rebuild's settle pass finds it.
  R:Set(a.id, "attachTo", R.FrameName(b))
  Canvas:RenderAll()
  assertEqual(Canvas:FrameFor(a.id).__attached, Canvas:FrameFor(b.id))
  -- Hiding B (disabled) hides A with it.
  R:Set(b.id, "enabled", false)
  assertFalse(Canvas:FrameFor(a.id):IsShown(), "the backing panel did not hide with its target panel")
  fresh()
end)

test("Attach: a target the client will not anchor to falls back instead of raising", function()
  fresh()
  target("PMTestStubborn")
  local rec = R:New("Refused")
  local f = Canvas:FrameFor(rec.id)
  rawset(f, "SetPoint", function(self, point, rel, ...)
    if rel ~= mocks.UIParent and type(rel) == "table" then error("Cannot anchor to a region dependent on it") end
    return getmetatable(self).__index(self, "SetPoint")(self, point, rel, ...)
  end)
  local ok = pcall(R.Set, R, rec.id, "attachTo", "PMTestStubborn")
  rawset(f, "SetPoint", nil)
  assertTrue(ok, "a refused anchor raised out of the paint")
  assertNil(f.__attached, "a refused anchor still counts as attached")
  fresh()
end)

-- ── Secret answers from the client ───────────────────────────────────────────────────────────

-- A restricted frame on Retail can answer IsVisible or GetWidth with a secret (client-quirks-§2,
-- forever-quirks-§3); A.Visible and A.Measure guard both with NS.Compat.IsSecret (TS-7 of
-- docs/test-sim/2026-12-14/). On the kit's simulator (T.secret, T.installSecretValue), with the
-- addon's environment answering `type` as the client does (T.installSecretType): otherwise a
-- secret wrapper is a table, `type(v) ~= "number"` stops it in number() and the guard's removal
-- passes. A secret's truthiness cannot be trapped, so the visibility half spies on IsSecret.
-- red under: `secret(v)` removed from A.Visible or from number() (modules/PanelAttach.lua).
test("Attach: a secret visibility or size from the client counts as visible and unmeasured", function()
  fresh()
  local SECRET_SHOWN, SECRET_W = T.secret(false), T.secret(300)
  local restoreValue = T.installSecretValue(mocks)
  local restoreType = T.installSecretType(mocks)
  local realIsSecret = NS.Compat.IsSecret
  local asked = {}
  NS.Compat.IsSecret = function(v)
    asked[v] = true
    return realIsSecret(v)
  end
  local ok, err = pcall(function()
    assertTrue(realIsSecret(SECRET_SHOWN), "the kit's issecretvalue did not reach NS.Compat.IsSecret")
    local shy = { IsVisible = function() return SECRET_SHOWN end }
    assertTrue(A.Visible(shy), "a secret visibility answer hid the panel")
    assertTrue(asked[SECRET_SHOWN], "A.Visible did not ask NS.Compat.IsSecret about the answer")
    local restricted = { GetWidth = function() return SECRET_W end, GetHeight = function() return 80 end }
    assertNil(A.Measure(restricted, R.Sanitize({}), 1), "a secret width was measured")
    -- Through a paint: the art and the label fit the panel's stored size instead.
    local t = target("PMTestSecret", 300, 80)
    rawset(t, "GetWidth", function() return SECRET_W end)
    local rec = R:New("Restricted")
    R:Set(rec.id, "attachTo", "PMTestSecret")
    local f = Canvas:FrameFor(rec.id)
    assertTrue(f.__attached == t, "a secret size stopped the attach itself")
    assertEqual(f.__spec.width, R:Get(rec.id).width, "the art was not fitted to the stored width")
  end)
  NS.Compat.IsSecret = realIsSecret
  restoreType()
  restoreValue()
  fresh()
  if not ok then error(err, 0) end
end)

-- ── Unlock ───────────────────────────────────────────────────────────────────────────────────

test("Attach: an attached panel refuses the unlock drag, and says why", function()
  fresh()
  target("PMTestDock")
  local rec = R:New("Docked")
  R:Set(rec.id, "attachTo", "PMTestDock")
  NS.Unlock:SetUnlocked(true)
  local f = Canvas:FrameFor(rec.id)
  local moved = false
  rawset(f, "StartMoving", function() moved = true end)
  local out = capture(function() f:GetScript("OnDragStart")(f) end)
  rawset(f, "StartMoving", nil)
  assertFalse(moved, "an attached panel started moving")
  assertTrue(out:find("attached to PMTestDock", 1, true) ~= nil, "no refusal: " .. out)
  -- options-ui-§21: a location string starts at its page (docs/settings/2026-12-30, SR-15).
  assertTrue(out:find("(Panels > Size and position > Attach to a frame,", 1, true) ~= nil,
    "the refusal does not say where the target is set: " .. out)
  local before = R:Get(rec.id).x
  f:GetScript("OnDragStop")(f)
  assertEqual(R:Get(rec.id).x, before, "a drag stop wrote a target-relative offset")
  fresh()
end)

-- A panel waiting for its target is not attached, so the unlock view lets it be dragged, and the
-- drop writes the manual geometry it falls back to (TS-3 of docs/test-sim/2026-12-14/; PM-13 "it
-- stays editable then"). Characterizes today's behavior.
-- red under: the drag guard reading A.TargetName(rec) (the record names a target) in place of
-- frame.__attached (a target was found and anchored).
test("Attach: a waiting panel stays draggable while unlocked, and its drop writes the fallback geometry",
  function()
  fresh()
  local settings = NS.db.profile.settings
  local snap = settings.snapToGrid
  settings.snapToGrid = false
  local rec = R:New("Waiting")
  R:Set(rec.id, "attachTo", "NoSuchFrame")
  NS.Unlock:SetUnlocked(true)
  local f = Canvas:FrameFor(rec.id)
  assertNil(f.__attached, "a panel waiting for a missing frame counts as attached")
  local moved = false
  rawset(f, "StartMoving", function() moved = true end)
  local out = capture(function() f:GetScript("OnDragStart")(f) end)
  rawset(f, "StartMoving", nil)
  assertTrue(moved, "a waiting panel refused the drag")
  assertTrue(out:find("moves with it", 1, true) == nil, "a waiting panel printed the refusal: " .. out)
  -- The drop: the frame ends up somewhere new, and OnDragStop reads it back into the record.
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", mocks.UIParent, "TOPLEFT", 103, -57)
  f:GetScript("OnDragStop")(f)
  local stored = R:Get(rec.id)
  assertEqual(stored.point .. " " .. stored.x .. "," .. stored.y, "TOPLEFT 103,-57",
    "the drop did not write the fallback geometry")
  assertEqual(stored.attachTo, "NoSuchFrame", "the drop dropped the target the panel waits for")
  settings.snapToGrid = snap
  fresh()
end)

-- The unlock view draws each panel's attach state in its overlay name (TS-1 of
-- docs/test-sim/2026-12-14/): the three states a player meets live, which the outline alone cannot
-- tell apart from a free panel.
-- red under: U:Decorate setting `rec.name` alone on the overlay label (no U.OverlayName).
test("Attach: the unlock name says attached, hidden or waiting", function()
  fresh()
  local t = target("PMTestDock")
  local docked, waiting, free = R:New("Docked"), R:New("Waiting"), R:New("Free")
  R:Set(docked.id, "attachTo", "PMTestDock")
  R:Set(waiting.id, "attachTo", "NoSuchFrame")
  NS.Unlock:SetUnlocked(true)
  local function name(rec) return Canvas:FrameFor(rec.id).overlay.label:GetText() end
  assertEqual(name(docked), "Docked (attached to PMTestDock)")
  assertEqual(name(waiting), "Waiting (waiting for NoSuchFrame)")
  assertEqual(name(free), "Free", "a free panel's name grew words")
  -- The target's OnHide hook repaints the panel while unlocked, and the words follow.
  t:Hide()
  assertEqual(name(docked), "Docked (attached to PMTestDock, which is hidden)")
  t:Show()
  fire(t, "OnShow")
  assertEqual(name(docked), "Docked (attached to PMTestDock)")
  -- The published reader answers the same words the overlay draws.
  local f = Canvas:FrameFor(docked.id)
  assertEqual(NS.Unlock.OverlayName(f, R:Get(docked.id)), "Docked (attached to PMTestDock)")
  -- With Show names off the words go with the name: they are never a second marker.
  NS.Schema:Set("settings.showLabels", false)
  assertFalse(f.overlay.label:IsShown(), "the attach words stayed up with Show names off")
  NS.Schema:Set("settings.showLabels", true)
  fresh()
end)

-- ── The picker ───────────────────────────────────────────────────────────────────────────────

test("Attach: the picker offers other panels but never the addon's other frames or a loop", function()
  fresh()
  local a, b = R:New("PickA"), R:New("PickB")
  assertTrue(A.PickRejects(a.id, "PanelMasterSettingsFrame"), "an own non-panel frame was offered")
  assertFalse(A.PickRejects(a.id, R.FrameName(b)), "another panel was refused")
  assertTrue(A.PickRejects(a.id, R.FrameName(a)), "the panel itself was offered")
  assertFalse(A.PickRejects(a.id, "ChatFrame1"))
  R:Set(b.id, "attachTo", R.FrameName(a))
  assertTrue(A.PickRejects(a.id, R.FrameName(b)), "a panel attached to this one was offered")
  fresh()
end)

test("Attach: a pick writes the picked name, from the editor's seam and from /pm", function()
  fresh()
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local rec = R:New("Picked")
  assertTrue(A.Pick(rec.id), "the pick did not start")
  local spec = W.__framePick.spec
  assertTrue(spec ~= nil and spec.owner == "PanelMaster", "the pick is not PanelMaster's")
  local out = capture(function() spec.onPick("ChatFrame1") end)
  W.FramePickStop()
  assertEqual(R:Get(rec.id).attachTo, "ChatFrame1")
  assertTrue(out:find("attached to ChatFrame1", 1, true) ~= nil, out)
  -- The CLI half.
  NS.Slash:CliPanel("Picked pickframe")
  assertTrue(W.FramePickActive() or W.__framePick.spec ~= nil, "/pm panel <name> pickframe did not start")
  W.FramePickStop()
  -- In combat the picker refuses and the caller adds nothing of its own.
  mocks.__inCombat = true
  assertNil(A.PickRefusal())
  mocks.__inCombat = false
  fresh()
end)

test("Attach: the stand-down stops a pick and the target hooks go inert", function()
  fresh()
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local t = target("PMTestDown")
  local rec = R:New("Down")
  R:Set(rec.id, "attachTo", "PMTestDown")
  assertTrue(A.Pick(rec.id))
  NS.Schema:Set(NS.Schema.ENABLED_PATH, false)
  assertNil(W.__framePick.spec, "the stand-down left a pick running")
  assertEqual(A.TargetChanged(t, false), 0, "a target hook repainted while stood down")
  NS.Schema:Set(NS.Schema.ENABLED_PATH, true)
  fresh()
end)

test("Attach: Copy settings carries the paddings but not the target, which is position", function()
  fresh()
  local src, dst = R:New("Source"), R:New("Copy")
  R:Set(src.id, "attachTo", "ChatFrame1")
  R:Set(src.id, "padTop", 12)
  assertTrue(R:CopyFrom(dst.id, src.id))
  assertEqual(R:Get(dst.id).attachTo, "", "a copy attached the panel to the source's frame")
  assertEqual(R:Get(dst.id).padTop, 12, "a copy dropped the paddings")
  fresh()
end)

test("Attach: the editor's attached answer is the render's resolve, not a frame read", function()
  fresh()
  local E = NS.PanelEditor
  local rec = R:New("Asked")
  assertFalse(E.IsAttached(rec.id))
  R:Set(rec.id, "attachTo", "PMTestAsk")
  assertFalse(E.IsAttached(rec.id), "attached to a frame that does not exist")
  target("PMTestAsk")
  assertTrue(E.IsAttached(rec.id), "the frame exists, so the next render attaches")
  fresh()
end)
