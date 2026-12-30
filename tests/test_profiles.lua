local T = _G.PM_TEST
local NS = T.NS
local test, assertEqual, assertTrue, assertFalse, assertNear =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNear
local R, Canvas, C = NS.Registry, NS.Canvas, NS.Constants

local function fresh()
  T.mocks.__inCombat = false
  NS.Unlock:SetUnlocked(false)
  R:DeleteAll()
  Canvas:RenderAll()
end

-- ── Copy settings from another panel ────────────────────────────────────────────

test("Registry.CopyFrom: copies appearance across", function()
  fresh()
  local source = R:New("Source", {
    width = 500, height = 300, borderSize = 6, bgTexture = "None",
    accentEnabled = true, accentThickness = 9, mouseover = true, mouseoverAlpha = 0.3,
  })
  local target = R:New("Target")
  assertTrue((R:CopyFrom(target.id, source.id)))

  local after = R:Get(target.id)
  assertEqual(after.width, 500)
  assertEqual(after.height, 300)
  assertEqual(after.borderSize, 6)
  assertEqual(after.bgTexture, "None")
  assertTrue(after.accentEnabled)
  assertEqual(after.accentThickness, 9)
  assertTrue(after.mouseover)
  assertNear(after.mouseoverAlpha, 0.3)
end)

test("Registry.CopyFrom: does NOT copy position", function()
  fresh()
  local source = R:New("Source", { point = "TOPLEFT", relPoint = "TOPLEFT", x = 400, y = -200 })
  local target = R:New("Target", { point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT",
                                   x = -50, y = 50 })
  R:CopyFrom(target.id, source.id)

  local after = R:Get(target.id)
  -- The whole point of copying settings is to make this panel MATCH another while staying where it
  -- is. Copying position too would land the two exactly on top of each other.
  assertEqual(after.point, "BOTTOMRIGHT")
  assertEqual(after.relPoint, "BOTTOMRIGHT")
  assertEqual(after.x, -50)
  assertEqual(after.y, 50)
end)

test("Registry.CopyFrom: does NOT copy identity", function()
  fresh()
  local source = R:New("Source")
  local target = R:New("Target")
  local frameName = R.FrameName(target)
  R:CopyFrom(target.id, source.id)

  local after = R:Get(target.id)
  assertEqual(after.id, target.id)
  assertEqual(after.name, "Target")
  -- Identity surviving is what keeps external anchors attached.
  assertEqual(R.FrameName(after), frameName)
  -- And the source is untouched.
  assertEqual(R:Get(source.id).name, "Source")
end)

test("Registry.CopyFrom: DOES copy size", function()
  fresh()
  local source = R:New("Source", { width = 800, height = 40 })
  local target = R:New("Target")
  R:CopyFrom(target.id, source.id)
  -- Unlike position, matching dimensions is usually exactly what was wanted, and copying it cannot
  -- make either panel disappear.
  assertEqual(R:Get(target.id).width, 800)
  assertEqual(R:Get(target.id).height, 40)
end)

test("Registry.CopyFrom: colors are deep-copied, not shared", function()
  fresh()
  local source = R:New("Source", { bgColor = { 0.1, 0.2, 0.3, 1 } })
  local target = R:New("Target")
  R:CopyFrom(target.id, source.id)

  R:Get(target.id).bgColor[1] = 0.99
  -- A shared array would mean editing one panel's color silently changed the other's.
  assertNear(R:Get(source.id).bgColor[1], 0.1)
end)

test("Registry.CopyFrom: edge sets are deep-copied too", function()
  fresh()
  local source = R:New("Source", { accentEnabled = true,
                                   accentEdges = { TOP = true, LEFT = true } })
  local target = R:New("Target")
  R:CopyFrom(target.id, source.id)

  R:Get(target.id).accentEdges.BOTTOM = true
  assertEqual(R:Get(source.id).accentEdges.BOTTOM, nil)
end)

test("Registry.CopyFrom: refuses to copy from itself", function()
  fresh()
  local rec = R:New("Lonely")
  local ok, err = R:CopyFrom(rec.id, rec.id)
  assertFalse(ok)
  assertTrue(err:find("itself", 1, true) ~= nil)
end)

test("Registry.CopyFrom: an unknown panel on either side is an error", function()
  fresh()
  local rec = R:New("Real")
  assertFalse((R:CopyFrom(rec.id, "Ghost")))
  assertFalse((R:CopyFrom("Ghost", rec.id)))
end)

test("Registry.CopyFrom: reports the source's name on success", function()
  fresh()
  local source = R:New("Template Panel")
  local target = R:New("Target")
  local ok, name = R:CopyFrom(target.id, source.id)
  assertTrue(ok)
  assertEqual(name, "Template Panel")
end)

test("Registry.CopyFrom: repaints the target", function()
  fresh()
  local source = R:New("Source", { width = 700 })
  local target = R:New("Target")
  R:CopyFrom(target.id, source.id)
  assertEqual(Canvas:FrameFor(target.id):GetWidth(), 700)
end)

test("Registry.CopyFrom: the copy is sanitized", function()
  fresh()
  local source = R:New("Source")
  local target = R:New("Target")
  -- Reach past the write seam to plant a bad value, as an old or hand-edited profile could.
  R:Get(source.id).width = 99999
  R:CopyFrom(target.id, source.id)
  assertEqual(R:Get(target.id).width, C.MAX_SIZE)
end)

-- ── Profile switching ───────────────────────────────────────────────────────────

test("Database: profile callbacks are registered", function()
  -- Without these, switching profiles swaps db.profile wholesale and nothing ever looks at it
  -- again — the previous profile's panels would stay on screen forever.
  assertTrue(T.mocks.__db ~= nil, "the mock DB was never created")
  assertTrue(T.mocks.__switchProfile ~= nil)
end)

test("Database: switching profile re-renders the panels", function()
  fresh()
  local rec = R:New("In Profile A")
  assertTrue(Canvas:FrameFor(rec.id) ~= nil)

  T.mocks.__switchProfile("Other - Realm")

  -- The new profile is empty, so the old panel's frame must have been retired.
  assertEqual(R:Count(), 0)
  assertEqual(Canvas:FrameFor(rec.id), nil, "the old profile's panel stayed on screen")
  T.mocks.__switchProfile("Mock - Realm")
end)

test("Database: an incoming profile is repaired per RECORD, not by re-running migrations", function()
  fresh()
  T.mocks.__switchProfile("Other - Realm")

  -- The version stamp is ACCOUNT-WIDE, so it is already current the moment InitDB ran and a second
  -- NS:RunMigrations from the profile callback could only ever be a no-op. Asserting it here proved
  -- nothing about the switch — it would read current with the callback removed, which it now is.
  assertEqual(NS.db.global.schemaVersion, NS.SCHEMA_VERSION)

  -- What DOES reach a profile the account-wide stamp has already declared current: R.Sanitize, via
  -- Registry:ReloadProfile. Plant exactly what a pre-v2 profile carries — a record with no stored
  -- frame name — and the reload must perform the same backfill the v1 -> v2 body performs.
  local rec = R:New("Legacy Panel")
  rec.frameName = nil
  NS.Registry:ReloadProfile()
  assertEqual(R:Get(rec.id).frameName, "PanelMaster_Panel_Legacy_Panel",
    "an unstamped record survived the profile switch unrepaired")

  R:DeleteAll()
  T.mocks.__switchProfile("Mock - Realm")
end)

test("Database: switching profile sanitizes the incoming records", function()
  fresh()
  T.mocks.__switchProfile("Other - Realm")
  local rec = R:New("Fresh")
  -- Plant a record missing a field a later build added, as a copied profile could carry.
  rec.accentThickness = nil
  NS.Registry:ReloadProfile()
  assertEqual(R:Get(rec.id).accentThickness, C.PANEL_TEMPLATE.accentThickness)
  R:DeleteAll()
  T.mocks.__switchProfile("Mock - Realm")
end)

test("Database: a profile switch drops per-panel unlocks rather than reissuing them", function()
  -- Same id-reuse premise, non-destructive consequence: a panel of the incoming profile came up
  -- individually unlocked, wearing a drag handle nobody asked for, because it inherited an id
  -- someone had unlocked in the profile they left.
  fresh()
  NS.State.unlockedPanels[1] = true

  T.mocks.__switchProfile("Other - Realm")
  local mine = R:New("Innocent")
  NS.Registry:ReloadProfile()

  assertEqual(NS.State.unlockedPanels[mine.id], nil,
    "a panel of the incoming profile inherited someone else's unlock")
  assertEqual(next(NS.State.unlockedPanels), nil, "and the table is empty, not merely repaired")

  R:DeleteAll()
  T.mocks.__switchProfile("Mock - Realm")
end)

test("Database: a profile switch drops a queued per-panel unlock but keeps a queued global one", function()
  -- The combat queue holds panel ids too, so it has the same id-reuse hazard: replayed after the
  -- switch, a per-panel unlock queued in the old profile would unlock whichever incoming panel now
  -- owns that id. The global unlock names no panel, so it survives and fires on leaving combat.
  fresh()
  local old = R:New("Queued")
  T.mocks.__inCombat = true
  NS.Unlock:SetPanelUnlocked(old.id, true)
  NS.Unlock:SetUnlocked(true)
  assertTrue(NS.Unlock.__hasPending(old.id))

  T.mocks.__switchProfile("Other - Realm")
  local mine = R:New("Innocent")
  NS.Registry:ReloadProfile()

  assertFalse(NS.Unlock.__hasPending(old.id), "the queued per-panel unlock survived the switch")
  assertTrue(NS.Unlock.__hasPending(), "the queued global unlock was dropped with it")

  T.mocks.__inCombat = false
  NS.Unlock:ResumePending()
  assertEqual(NS.State.unlockedPanels[mine.id], nil,
    "an incoming panel was unlocked by a request made in the profile the user left")
  assertTrue(NS.State.unlocked, "the queued global unlock did not fire on leaving combat")

  fresh()
  T.mocks.__switchProfile("Mock - Realm")
end)

test("Database: the profile reload goes through Registry, keeping one sender", function()
  -- architecture-§4: `PanelsChanged` must have exactly one sender. The reload lives in Registry
  -- rather than Database precisely so that stays true.
  local f = io.open("core/Database.lua", "r")
  local body = f:read("*a")
  f:close()
  assertEqual(body:find("SendMessage%s*%(%s*[\"']Ka0s_PanelMaster_Panel"), nil,
    "core/Database.lua sends a panel message directly")
  assertTrue(body:find("ReloadProfile", 1, true) ~= nil,
    "the profile callbacks do not delegate to the registry")
end)

test("Profiles: swapping frame names across ids creates no second named frame", function()
  -- Panel ids are per profile, so two profiles can hand the same pair of frame names to the same
  -- pair of ids the other way round. Canvas:RenderAll used to resolve that one id at a time: id 1
  -- wanted the name still held by active[2], found nothing in the pool, and CreateFrame'd a second
  -- frame under that global name -- orphaning one frame on every switch (WoW never collects a frame).
  --
  -- The mock AceDB models ONE live profile table, so the two named profiles are kept here and
  -- swapped in exactly the way __switchProfile does: replace db.profile, then fire OnProfileChanged.
  -- `globals` stands in for the client's _G: every CreateFrame given a name rebinds it, last wins.
  fresh()
  local db = NS.db
  local created, globals = 0, {}
  local realCreate = T.mocks.CreateFrame
  T.mocks.CreateFrame = function(kind, name, ...)
    local f = realCreate(kind, name, ...)
    if name ~= nil then created = created + 1; globals[name] = f end
    return f
  end
  local function switchTo(profile, key)
    db.profile = profile
    db.__fire("OnProfileChanged", db, key)
  end

  local ok, err = pcall(function()
    T.mocks.__switchProfile("Swap P1")
    local a, x = R:New("SwapAlpha"), R:New("SwapXray")
    assertEqual(a.id, 1)
    assertEqual(x.id, 2)
    local p1 = db.profile
    local p2 = NS.Util.DeepCopy(p1)
    local r1, r2 = p2.panels[1], p2.panels[2]
    r1.name, r2.name = r2.name, r1.name
    r1.frameName, r2.frameName = r2.frameName, r1.frameName

    switchTo(p2, "Swap P2")   -- the first render of the swapped layout: the baseline
    created = 0
    local pooled = Canvas.PooledCount()
    local profiles = { p1, p2 }
    for i = 1, 6 do
      local want = profiles[(i - 1) % 2 + 1]
      switchTo(want, "Swap P" .. ((i - 1) % 2 + 1))
      for _, rec in ipairs(want.panels) do
        local name = R.FrameName(rec)
        assertTrue(globals[name] ~= nil and globals[name] == Canvas:FrameFor(rec.id),
          ("switch %d: %s does not name panel %d's frame"):format(i, name, rec.id))
      end
      assertTrue(Canvas.PooledCount() <= pooled,
        ("switch %d: the pool grew to %d"):format(i, Canvas.PooledCount()))
    end
    assertEqual(created, 0, "a profile swap created a second frame under a name already in use")
  end)

  T.mocks.CreateFrame = realCreate
  T.mocks.__switchProfile("Mock - Realm")
  fresh()
  if not ok then error(err, 0) end
end)

-- Unsaved text in the settings boxes was typed under the profile that is gone (options-ui-§36).
test("Profiles: a switch, a copy and a reset each drop the boxes' unsaved text, before the panels reload", function()
  -- red under: no DropSaveDrafts in the profile handler, or one after ReloadProfile, whose rebuild
  -- would have brought the old profile's text back into the new profile's boxes.
  local H, order = NS.Helpers, {}
  local drop, reload = H.DropSaveDrafts, R.ReloadProfile
  H.DropSaveDrafts = function(rows) order[#order + 1] = rows == nil and "drop" or "some"; return drop(rows) end
  R.ReloadProfile = function(...) order[#order + 1] = "reload"; return reload(...) end
  local ok, err = pcall(function()
    T.mocks.__switchProfile("Drafts")
    NS.db.__fire("OnProfileCopied", NS.db, "Elsewhere")
    NS.db:ResetProfile()
  end)
  H.DropSaveDrafts, R.ReloadProfile = drop, reload
  T.mocks.__switchProfile("Mock - Realm")
  fresh()
  if not ok then error(err, 0) end
  assertEqual(table.concat(order, ","), "drop,reload,drop,reload,drop,reload")
end)

-- ── The Profiles settings page ──────────────────────────────────────────────────

test("Panel: the Profiles subcategory is registered", function()
  assertTrue(T.mocks.__settingsPanels["Profiles"] ~= nil)
end)

test("Panel: Profiles registers AceDB's own options table", function()
  -- The page's whole contract. Reimplementing create/switch/copy/reset/delete by hand would only
  -- be distinguished by its own bugs.
  local registered = T.mocks.__profileOptions
  assertTrue(registered ~= nil, "no options table was registered")
  assertEqual(registered.name, "PanelMaster-Profiles")
  assertEqual(registered.opts.__db, NS.db, "the options table was not built from this addon's DB")
end)

test("Panel: the Profiles page carries the framework contract like every other", function()
  local panel = T.mocks.__settingsPanels["Profiles"]
  assertEqual(type(panel.OnCommit), "function")
  assertEqual(type(panel.OnRefresh), "function")
  assertEqual(type(panel.OnDefault), "function")
end)

test("Panel: the Profiles page has NO Defaults button", function()
  -- Profile management carries its own destructive controls; a second "reset" meaning something
  -- different from the page's own Reset Profile would be a trap.
  assertFalse(T.mocks.__settingsPanels["Profiles"].wantsDefaultsButton)
end)

test("Panel: the Profiles page builds lazily on OnShow", function()
  local panel = T.mocks.__settingsPanels["Profiles"]
  assertEqual(type(panel:GetScript("OnShow")), "function")
end)

test("Panel: the Profiles container is inset to the library's PADDING_X on both edges", function()
  -- The AceConfigDialog container is the one widget on this page that is hand-anchored rather than
  -- laid out by the flow engine, so its horizontal inset is the one place the page could drift from
  -- the header and divider the library draws at its own PADDING_X. The kit's AceGUI widget frames
  -- do not record anchors, and the page is built once at registration, so the case builds a fresh
  -- whole-library environment (tests/degraded_env.lua with nothing omitted) whose SimpleGroup frames
  -- record SetPoint before the addon's files load. No production seam is involved.
  local groups = {}
  local ns = dofile("tests/degraded_env.lua").loadPartial({}, function(m)
    local AceGUI = m.LibStub("AceGUI-3.0", true)
    local create = AceGUI.Create
    AceGUI.Create = function(self, wtype)
      local w = create(self, wtype)
      if wtype == "SimpleGroup" and w.frame then
        local f = w.frame
        f.__anchors = {}
        f.ClearAllPoints = function() f.__anchors = {} end
        f.SetPoint = function(_, point, relativeTo, relativePoint, x, y)
          f.__anchors[#f.__anchors + 1] =
            { point = point, relativeTo = relativeTo, relativePoint = relativePoint, x = x, y = y }
        end
        groups[#groups + 1] = w
      end
      return w
    end
  end)
  local body = ns.Panel.profiles and ns.Panel.profiles.body
  assertTrue(body ~= nil, "the Profiles page context was never built")
  local container
  for _, w in ipairs(groups) do
    local a1 = w.frame.__anchors[1]
    if a1 and a1.relativeTo == body then container = w end
  end
  assertTrue(container ~= nil, "no AceGUI container is anchored to the Profiles body")
  local anchors = container.frame.__anchors
  assertEqual(#anchors, 2, "the container is not held by exactly two points")
  local pts = {}
  for _, a in ipairs(anchors) do pts[a.point] = a end
  local tl, br = pts.TOPLEFT, pts.BOTTOMRIGHT
  assertTrue(tl ~= nil and br ~= nil, "the container is not anchored TOPLEFT and BOTTOMRIGHT")
  assertTrue(tl.relativeTo == body and br.relativeTo == body, "a corner is anchored off the body")
  assertEqual(tl.relativePoint, "TOPLEFT")
  assertEqual(tl.x, 16)
  assertEqual(tl.y, -8)
  assertEqual(br.relativePoint, "BOTTOMRIGHT")
  assertEqual(br.x, -16)
  assertEqual(br.y, 8)
  -- Tied to the library's value, not to the literal: a retune of PADDING_X in LibKa0s moves this
  -- container with the header and divider (PanelMaster#56).
  assertEqual(tl.x, ns.Helpers.PADDING_X, "the container's left inset is not the library's PADDING_X")
  assertEqual(br.x, -ns.Helpers.PADDING_X, "the container's right inset is not the library's PADDING_X")
end)

-- ── The AceDB fake ──────────────────────────────────────────────────────────────

test("AceDB fake: OnProfileReset fires with (event, db) and no key, as AceDB-3.0 does", function()
  -- CallbackHandler calls a registered function as fn(eventname, ...), and AceDB-3.0's ResetProfile
  -- ends `self.callbacks:Fire("OnProfileReset", self)`: no key. tests/wow_mock.lua used to pass the
  -- registering target where the event name goes and the profile key after the db, so a handler that
  -- read either would pass here and get something else in the client. The recorder keeps only the
  -- first call, so the resets later cases take cannot disturb it.
  local got
  NS.db.RegisterCallback({}, "OnProfileReset", function(...)
    if not got then got = { n = select("#", ...), ... } end
  end)
  NS.db:ResetProfile()
  assertTrue(got ~= nil, "OnProfileReset never fired")
  assertEqual(got.n, 2, "OnProfileReset carried " .. tostring(got.n) .. " arguments, not (event, db)")
  assertEqual(got[1], "OnProfileReset", "the first argument is not the event name")
  assertTrue(got[2] == NS.db, "the second argument is not the db")
  fresh()
end)
