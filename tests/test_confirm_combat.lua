-- tests/test_confirm_combat.lua — a settings-page confirmation is refused in combat, through the library.
--
-- options-ui-§2 (WowAddonStandards v2.129.0, anti-pattern #132): a StaticPopup a settings-page
-- control opens sits at DIALOG, above the page's combat cover, so it can be accepted after a pull
-- starts, where the library's write seam never sees the act. The act asks the library's refusal,
-- O.RefuseInCombat (Options minor 41, LibKa0s v1.130.0), twice: on the press before StaticPopup_Show
-- and at the top of OnAccept. The library prints its gray notice once per combat and writes its one
-- `Cfg` line; the addon adds no sentence of its own.
--
-- THE SPY IS THE ASSERTION. Every refusal is read off a recorder wrapped round NS.Helpers.RefuseInCombat,
-- by its exact (kind, subject), so a refusal that went through InCombatLockdown() in the host's own
-- words, or no refusal at all, fails the case rather than passing it because nothing happened.
--
-- `/pm resetall` and `/pm deleteall` open the same two shared popups, and a slash verb keeps the
-- addon's own combat rule (options-ui-§2), which refuses neither: the last cases pin that the
-- refusal reaches only a SETTINGS opening (NS.Slash.FROM_SETTINGS as the popup's data).
local T = _G.PM_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local E, P, Sl = NS.PanelEditor, NS.Panel, NS.Slash
local actions = E.__pageActions

--- Run `body` with the combat lock on (or off) and the refusal recorded; restore both after it,
--- whatever happens. Returns the recorded calls, each "<kind> <subject>".
local function withCombat(inCombat, body)
  local O = NS.Helpers
  local real, lockdown = O.RefuseInCombat, M.InCombatLockdown
  local calls = {}
  O.RefuseInCombat = function(kind, subject, ...)
    calls[#calls + 1] = tostring(kind) .. " " .. tostring(subject)
    return real(kind, subject, ...)
  end
  M.InCombatLockdown = function() return inCombat end
  local ok, err = pcall(body)
  O.RefuseInCombat, M.InCombatLockdown = real, lockdown
  if not ok then error(err, 0) end
  return calls
end

local function shown() return #M.__popupsShown end

local function accept(name, data) M.StaticPopupDialogs[name].OnAccept({}, data) end

-- red under: confirmThen without its RefusedInCombat check (the popup is shown in combat).
test("Confirm in combat: the editor's Delete and Reset presses are refused and show nothing", function()
  NS.Registry:DeleteAll()
  local rec = NS.Registry:New("Fight")
  NS.Registry:Set(rec.id, "width", 321)
  local before = shown()
  local calls = withCombat(true, function()
    actions.delete(rec)
    actions.reset(rec)
  end)
  assertEqual(shown(), before, "a confirmation opened in combat")
  assertEqual(table.concat(calls, ", "), "delete panel, reset panel")
  assertTrue(NS.Registry:Get(rec.id) ~= nil, "the panel was deleted in combat")
  assertEqual(NS.Registry:Get(rec.id).width, 321, "the panel was reset in combat")
  NS.Registry:DeleteAll()
end)

-- red under: an OnAccept of _DELETE or _RESET without its refusal (a popup opened before the pull
-- is accepted during it).
test("Confirm in combat: accepting the editor's Delete or Reset popup changes nothing", function()
  NS.Registry:DeleteAll()
  local rec = NS.Registry:New("Open")
  NS.Registry:Set(rec.id, "width", 321)
  local calls = withCombat(true, function()
    accept("KA0S_PANELMASTER_DELETE", rec.id)
    accept("KA0S_PANELMASTER_RESET", rec.id)
  end)
  assertEqual(table.concat(calls, ", "), "delete panel, reset panel")
  assertTrue(NS.Registry:Get(rec.id) ~= nil, "the accept deleted the panel in combat")
  assertEqual(NS.Registry:Get(rec.id).width, 321, "the accept reset the panel in combat")
  NS.Registry:DeleteAll()
end)

-- red under: the press check dropped from Sl:ConfirmResetAll's settings branch, from P:RestoreDefaults
-- passing true, or from the Panels page Defaults (defaultsOnClick).
test("Confirm in combat: Reset all settings, the header Defaults and the Panels Defaults are refused on the press", function()
  NS.Registry:DeleteAll()
  NS.Registry:New("Kept")
  local before = shown()
  local calls = withCombat(true, function()
    Sl:ConfirmResetAll(true)
    P:RestoreDefaults()
    P.panels.panel.defaultsOnClick()
  end)
  assertEqual(shown(), before, "a confirmation opened in combat")
  assertEqual(table.concat(calls, ", "), "reset profile, reset profile, delete panels")
  assertEqual(NS.Registry:Count(), 1, "a panel was lost in combat")
  NS.Registry:DeleteAll()
end)

-- red under: either shared popup's OnAccept acting on a FROM_SETTINGS opening in combat.
test("Confirm in combat: a settings-opened Reset all or Delete all popup accepted in combat changes nothing", function()
  NS.Registry:DeleteAll()
  NS.Registry:New("Kept")
  NS.Schema:Set("settings.gridSize", 16)
  local calls = withCombat(true, function()
    accept("KA0S_PANELMASTER_RESETALL", Sl.FROM_SETTINGS)
    accept("KA0S_PANELMASTER_DELETEALL", Sl.FROM_SETTINGS)
  end)
  assertEqual(table.concat(calls, ", "), "reset profile, delete panels")
  assertEqual(NS.Schema:Get("settings.gridSize"), 16, "the profile was reset in combat")
  assertEqual(NS.Registry:Count(), 1, "the panels were deleted in combat")
  NS.Schema:Set("settings.gridSize", 4)
  NS.Registry:DeleteAll()
end)

-- The settings openings carry the marker their accept is refused on, and the composed Reset all
-- settings button is one of them (settings/Schema.lua's onResetAll).
-- red under: onResetAll, P:RestoreDefaults or defaultsOnClick opening its popup without FROM_SETTINGS.
test("Confirm: out of combat each settings control opens its popup marked as a settings opening", function()
  NS.Registry:DeleteAll()
  local ctx = P.general
  local created = M.LibStub("AceGUI-3.0", true).__created
  local from = #created + 1
  ctx.activeTab = "Master controls"
  ctx._dirty = true
  ctx.panel:GetScript("OnShow")(ctx.panel)
  local button
  for i = from, #created do
    local w = created[i]
    if w.type == "Button" and w.text == "Reset all settings" then button = w end
  end
  assertTrue(button ~= nil, "the Master controls tab drew no Reset all settings button")

  local calls = withCombat(false, function()
    button.__fire(button, "OnClick")
    assertEqual(M.__popupsShown[shown()], "KA0S_PANELMASTER_RESETALL")
    assertEqual(M.__popupData[shown()], Sl.FROM_SETTINGS, "Reset all settings: no settings marker")
    P:RestoreDefaults()
    assertEqual(M.__popupData[shown()], Sl.FROM_SETTINGS, "the header Defaults: no settings marker")
    P.panels.panel.defaultsOnClick()
    assertEqual(M.__popupsShown[shown()], "KA0S_PANELMASTER_DELETEALL")
    assertEqual(M.__popupData[shown()], Sl.FROM_SETTINGS, "the Panels Defaults: no settings marker")
  end)
  assertEqual(table.concat(calls, ", "), "reset profile, reset profile, delete panels",
    "out of combat the presses still ask the library")
end)

-- red under: refusing the shared popups' accept whatever opened them, which would put the settings
-- lock on the slash verbs (options-ui-§2 keeps them on the addon's own rule).
test("Confirm in combat: /pm resetall and /pm deleteall keep their own rule and still act", function()
  NS.Registry:DeleteAll()
  NS.Registry:New("Doomed")
  NS.Schema:Set("settings.gridSize", 16)
  local before = shown()
  local calls = withCombat(true, function()
    Sl:ConfirmResetAll()
    assertEqual(shown(), before + 1, "/pm resetall did not open its confirmation in combat")
    assertEqual(M.__popupData[shown()], nil, "the slash opening carried the settings marker")
    accept("KA0S_PANELMASTER_RESETALL", M.__popupData[shown()])
    NS.Registry:New("Doomed")
    accept("KA0S_PANELMASTER_DELETEALL", nil)
  end)
  assertEqual(#calls, 0, "a slash-opened confirmation asked the settings refusal")
  assertEqual(NS.Schema:Get("settings.gridSize"), 4, "the slash reset did not run")
  assertEqual(NS.Registry:Count(), 0, "the slash delete-all did not run")
end)
