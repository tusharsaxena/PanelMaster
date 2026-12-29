-- tests/test_fade.lua — the fade (LibKa0s#98, FF-2 of Ka0sAddonsCommonTasks
-- docs/2026-12-15-FADE_AND_FOLDED_MARKER): the General page's Window tab (its fourth row, Tool
-- window scale, is LibKa0s#167's), the config the library reads, and every panel shown and hidden through the fader (show fades in, hide fades out, a show
-- mid-fade-out reverses it, 0 s and the switch off are instant), the unlock view's show, an
-- unlock mid fade-out turning it round and an unlocked faded panel fading in to full, the mouseover
-- driver standing aside mid-fade, a re-render mid-fade, a delete mid-fade, and the debug console
-- following the tab.
--
-- The kit runs every fade instant (LIBKA0S_FADE_MODE, kit revision 76), so these cases put the
-- library in "live" mode and step its clock (W.FadeStep), then restore it with W.FadeMode(nil).

local T = _G.PM_TEST
local NS, mocks = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNear, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNear, T.assertNil
local R, Canvas, U, S = NS.Registry, NS.Canvas, NS.Unlock, NS.Schema
local W = mocks.LibStub("LibKa0s-Widgets-1.0")
local OWNER = "PanelMaster"

local function settings() return NS.db.profile.settings end

local function fresh()
  mocks.__inCombat = false
  U:SetUnlocked(false)
  R:DeleteAll()
  Canvas:RenderAll()
end

-- Run `fn` with the fader live and the Window tab at its defaults, and put everything back after,
-- whether it passed or not.
local function live(fn)
  return function()
    fresh()
    local st = settings()
    st.fade, st.fadeIn, st.fadeOut = true, 0.2, 0.2
    W.FadeMode("live")
    local ok, err = pcall(fn)
    W.FadeFinish()
    W.FadeMode(nil)
    st.fade, st.fadeIn, st.fadeOut = true, 0.2, 0.2
    fresh()
    if not ok then error(err, 0) end
  end
end

-- A panel at opacity 0.6, rendered and settled (its first show is a fade-in too).
local function settledPanel(name, fields)
  local f0 = { alpha = 0.6 }
  for k, v in pairs(fields or {}) do f0[k] = v end
  local rec = R:New(name, f0)
  W.FadeFinish()
  return rec, Canvas:FrameFor(rec.id)
end

-- ── The Window tab ──────────────────────────────────────────────────────────────

test("Window tab: the library's rows sit between New panels and Skin, at settings.fade*", function()
  -- red under: no S:InstallWindow (the rows are absent from the schema and the page).
  local idx, lastNew, firstSkin = {}, 0, nil
  for i, row in ipairs(S.ProfileRows()) do
    idx[row.path] = i
    if row.group == "New panels" then lastNew = i end
    if row.group == "Appearance" and not firstSkin then firstSkin = i end
  end
  local paths = { "settings.fade", "settings.fadeIn", "settings.fadeOut", "settings.toolScale" }
  for n, path in ipairs(paths) do
    local i = idx[path]
    assertTrue(i ~= nil, path .. " is not on the General page")
    assertEqual(i, lastNew + n, path .. " is not in the Window tab's slot after New panels")
    assertEqual(S:FindRow(path).group, "Window")
  end
  assertEqual(firstSkin, lastNew + 5, "the Skin tab's rows do not follow the Window tab")
  assertEqual(S:Default("settings.fade"), true)
  assertNear(S:Default("settings.fadeIn"), 0.2)
  assertNear(S:Default("settings.fadeOut"), 0.2)
  assertEqual(S:FindRow("settings.fadeIn").max, 1)
end)

-- LibKa0s#167 (v1.148.0): FadeRows' opt-in fourth row.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
  -- red under: FadeRows without `toolScale = true` (three rows), or no `settings.toolScale` default.
  local rows = {}
  for _, r in ipairs(S.ProfileRows()) do
    if r.group == "Window" then rows[#rows + 1] = r end
  end
  assertEqual(#rows, 4)
  local row = rows[4]
  assertEqual(row.path, "settings.toolScale"); assertEqual(row.type, "number")
  assertEqual(row.label, "Tool window scale")
  assertEqual(row.default, 1); assertEqual(row.min, 0.5); assertEqual(row.max, 2)
  assertNear(row.step, 0.05)
  assertNil(row.disabledIf, "the fade switch does not dim it")
  assertEqual(row.fmt, "%.2f", "a factor, not seconds")
  assertEqual(rows[3].fmt, "%.2f s", "the durations keep their unit")
  assertEqual(settings().toolScale, 1, "the profile default")
  assertEqual(W.ToolScale(OWNER), 1)
  local ok, err = pcall(function()
    assertTrue((S:Set("settings.toolScale", 1.5)))
    assertNear(W.ToolScale(OWNER), 1.5)
    assertFalse((S:Set("settings.toolScale", 3)), "a scale of 3 was accepted")
  end)
  S:Set("settings.toolScale", 1)
  if not ok then error(err, 0) end
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
  -- red under: a host onChange put over the library's (the console keeps its size until reopened).
  NS.DebugLog:Show()
  local f = NS.DebugLog._frameForTest
  assertTrue(f ~= nil and f:IsShown(), "the console is open")
  local setScale, getScale, got = rawget(f, "SetScale"), rawget(f, "GetScale"), {}
  f.SetScale = function(_, s) got[#got + 1] = s end
  f.GetScale = function() return got[#got] or 1 end
  S:Set("settings.toolScale", 1.5)
  S:Set("settings.toolScale", 1)
  f.SetScale, f.GetScale = setScale, getScale
  NS.DebugLog:Hide()
  assertEqual(#got, 2, "resized on each write, while open")
  assertNear(got[1], 1.5); assertNear(got[2], 1)
end)

-- LibKa0s#179 (v1.149.0): the tooltip is composed from the windows settings/Schema.lua names. This addon
-- opens three of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
  -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
  -- opens left out, or masterScale left out.
  local tip = S:FindRow("settings.toolScale").desc
  for word, here in pairs({ ["debug console"] = true, copy = true, ["skin picker"] = true, simulator = false,
                            performance = false, export = false, icon = false }) do
    assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
  end
  assertEqual(S:FindRow("settings.scale").label, "Master scale", "the row the last sentence speaks of")
  assertEqual(tip, "Scales this addon's debug console, copy and skin picker windows. Separate from Master scale.")
end)

-- LibKa0s#168 (v1.148.0): the library adds "Default: <value>." to a composed row's tooltip at the hover.
test("window tab: a composed row's tooltip says its default once", function()
  -- red under: a row rebuilt without the library's stamp, or words that already say the default.
  local H = NS.Helpers
  local ctx, tip = H.__panelFor("general"), mocks.GameTooltip
  for path, want in pairs({ ["settings.scale"] = "Default: 1.", ["settings.fadeIn"] = "Default: 0.2 seconds.",
                            ["settings.toolScale"] = "Default: 1." }) do
    local widget, body = H.RenderField(ctx, S:FindRow(path), H.EnsureScroll(ctx)), ""
    local saved = rawget(tip, "AddLine")
    tip.AddLine = function(_, text) body = body .. tostring(text) end
    widget:__fire("OnEnter")
    tip.AddLine = saved
    local _, n = body:gsub("Default: ", "")
    assertEqual(n, 1, path .. ": " .. body)
    assertTrue(body:find(want, 1, true) ~= nil, path .. ": " .. body)
  end
end)

test("Window tab: the fader reads the active profile's three settings, and the range holds", function()
  -- red under: no NS.Compat.RegisterFade in OnInitialize (W.FadeConfig answers the library's
  -- defaults whatever the profile says).
  local ok, err = pcall(function()
    local on, fin, fout = W.FadeConfig(OWNER)
    assertTrue(on); assertNear(fin, 0.2); assertNear(fout, 0.2)
    assertTrue((S:Set("settings.fade", false)))
    assertTrue((S:Set("settings.fadeIn", 0.5)))
    assertTrue((S:Set("settings.fadeOut", 0)))
    on, fin, fout = W.FadeConfig(OWNER)
    assertFalse(on, "the switch did not reach the fader")
    assertNear(fin, 0.5); assertNear(fout, 0)
    assertFalse((S:Set("settings.fadeIn", 5)), "a fade of 5 s was accepted")
    assertNear(settings().fadeIn, 0.5)
  end)
  local st = settings()
  st.fade, st.fadeIn, st.fadeOut = true, 0.2, 0.2
  if not ok then error(err, 0) end
end)

test("Window tab: the General page's Defaults puts the four rows back", function()
  -- red under: no S:InstallWindow (the rows never join the General page's rows, so the page's
  -- Defaults walk never reaches them and a changed fade survives the reset).
  local ok, err = pcall(function()
    local st = settings()
    st.fade, st.fadeIn, st.fadeOut, st.toolScale = false, 0.75, 0, 1.5
    NS.Helpers.RestoreDefaults("general", nil)
    assertEqual(st.toolScale, 1, "the page reset left the tool windows scaled")
    assertEqual(st.fade, true, "the page reset left the fade switched off")
    assertNear(st.fadeIn, 0.2); assertNear(st.fadeOut, 0.2)
  end)
  local st = settings()
  st.fade, st.fadeIn, st.fadeOut = true, 0.2, 0.2
  if not ok then error(err, 0) end
end)

-- ── Panels ──────────────────────────────────────────────────────────────────────

test("Panels fade: a hide fades the panel out, then hides it and puts its resting alpha back", live(function()
  -- red under: applySpec's plain f:SetShown (the panel is hidden at once).
  local rec, f = settledPanel("FadeOut")
  assertTrue(f:IsShown()); assertNear(f:GetAlpha(), 0.6)
  R:Set(rec.id, "enabled", false)
  assertTrue(f:IsShown(), "the panel vanished without a fade")
  assertFalse(W.FadeShown(f), "a fading-out panel still reads as shown")
  assertEqual(W.FadeIsFading(f), "out")
  W.FadeStep(0.1)
  assertNear(f:GetAlpha(), 0.3, 0.02)
  W.FadeStep(0.2)
  assertFalse(f:IsShown(), "the fade-out never hid the panel")
  assertNear(f:GetAlpha(), 0.6, nil, "the hidden panel did not get its resting alpha back")
end))

test("Panels fade: a show fades in from 0 to the panel's own opacity", live(function()
  -- red under: applySpec's plain f:SetShown (the panel appears at full opacity at once).
  local rec, f = settledPanel("FadeIn")
  R:Set(rec.id, "enabled", false); W.FadeFinish()
  assertFalse(f:IsShown())
  R:Set(rec.id, "enabled", true)
  assertTrue(f:IsShown())
  assertEqual(W.FadeIsFading(f), "in")
  assertNear(f:GetAlpha(), 0)
  W.FadeStep(0.1)
  assertNear(f:GetAlpha(), 0.3, 0.02)
  W.FadeStep(0.2)
  assertEqual(W.FadeIsFading(f), nil)
  assertNear(f:GetAlpha(), 0.6)
end))

test("Panels fade: a first show fades in too, the frame is built hidden", live(function()
  -- red under: newFrame without its f:Hide() (CreateFrame's frame is already shown, so the fader
  -- has nothing to show and the new panel pops in).
  local rec = R:New("Fresh", { alpha = 0.6 })
  local f = Canvas:FrameFor(rec.id)
  assertEqual(W.FadeIsFading(f), "in")
  W.FadeFinish()
  assertNear(f:GetAlpha(), 0.6)
end))

test("Panels fade: showing a panel again mid-fade-out reverses it, it never hides", live(function()
  -- red under: applySpec's plain f:SetShown (the hide is immediate, so there is nothing to reverse).
  local rec, f = settledPanel("Reversed")
  R:Set(rec.id, "enabled", false)
  W.FadeStep(0.1)
  R:Set(rec.id, "enabled", true)
  assertEqual(W.FadeIsFading(f), "in", "the show restarted or ignored the fade-out")
  assertTrue(W.FadeShown(f))
  local a = f:GetAlpha()
  assertTrue(a > 0.2 and a < 0.4, "the reversal did not start from the alpha reached: " .. tostring(a))
  W.FadeStep(0.5)
  assertTrue(f:IsShown(), "the reversed panel hid")
  assertNear(f:GetAlpha(), 0.6)
end))

test("Panels fade: 0 s and the switch off are both instant", live(function()
  -- red under: no NS.Compat.RegisterFade (the library's default 0.2 s applies whatever the tab says).
  local rec, f = settledPanel("Instant")
  settings().fadeOut = 0
  R:Set(rec.id, "enabled", false)
  assertFalse(f:IsShown(), "a 0 s fade-out still faded")
  settings().fadeOut, settings().fade = 0.2, false
  R:Set(rec.id, "enabled", true)
  assertTrue(f:IsShown())
  assertEqual(W.FadeIsFading(f), nil, "a fade ran with the switch off")
  assertNear(f:GetAlpha(), 0.6)
  R:Set(rec.id, "enabled", false)
  assertFalse(f:IsShown(), "the switch off still faded out")
end))

test("Panels fade: unlocking shows a hidden panel through the fader, locking fades it out", live(function()
  -- red under: Unlock:Decorate's plain f:Show() (the disabled panel appears at once, and the
  -- fader never knew it was shown).
  local rec, f = settledPanel("Unlocked")
  R:Set(rec.id, "enabled", false); W.FadeFinish()
  assertFalse(f:IsShown())
  U:SetUnlocked(true)
  assertTrue(f:IsShown())
  assertEqual(W.FadeIsFading(f), "in", "the unlock view showed the panel without a fade")
  W.FadeFinish()
  assertNear(f:GetAlpha(), 0.6)
  U:SetUnlocked(false)
  assertEqual(W.FadeIsFading(f), "out")
  W.FadeFinish()
  assertFalse(f:IsShown())
end))

test("Panels fade: unlocking mid fade-out reverses it, the panel stays with its outline", live(function()
  -- red under: Unlock:Decorate's NS.Compat.FadeSetShown(f, true) replaced by a plain f:Show() (the
  -- running fade-out is invisible to it and still hides the panel at its end, under the unlock view).
  -- TS-1 of docs/test-sim/2026-12-16/; smoke FADE-10.
  local rec, f = settledPanel("UnlockedMidFade")
  R:Set(rec.id, "enabled", false)
  W.FadeStep(0.1)
  assertEqual(W.FadeIsFading(f), "out")
  U:SetUnlocked(true)
  assertEqual(W.FadeIsFading(f), "in", "the unlock did not turn the fade-out round")
  local a = f:GetAlpha()
  assertTrue(a > 0.2 and a < 0.4, "the unlock did not turn round from the alpha reached: " .. tostring(a))
  W.FadeFinish()
  assertTrue(f:IsShown(), "the fade-out hid the panel under the unlock view")
  assertNear(f:GetAlpha(), 0.6)
  assertTrue(f.overlay ~= nil, "the unlocked panel has no overlay")
  for _, tex in pairs(f.overlay.edges) do assertTrue(tex:IsShown(), "an outline edge is hidden") end
  U:SetUnlocked(false)
  assertEqual(W.FadeIsFading(f), "out", "locking did not fade the disabled panel out")
  W.FadeFinish()
  assertFalse(f:IsShown())
end))

test("Panels fade: unlocking a hidden faded panel fades it in to its full opacity, globally and on its own", live(function()
  -- red under: Canvas.RestingAlpha without its NS.Unlock:IsPanelUnlocked branch (the fade-in ends at
  -- the faded rest, 0, and a hidden panel is not tracked by the mouseover driver, so nothing lifts it:
  -- the unlock view draws a panel nobody can see). TS-2 of docs/test-sim/2026-12-16/; smoke FADE-11.
  local rec, f = settledPanel("FadedHidden", { alpha = 1, mouseover = true, mouseoverAlpha = 0 })
  assertNear(f.__fadeAlpha, 0, nil, "the panel is not resting at its faded alpha")
  R:Set(rec.id, "enabled", false); W.FadeFinish()
  assertFalse(f:IsShown())
  U:SetUnlocked(true)
  assertEqual(W.FadeIsFading(f), "in", "the global unlock showed the panel without a fade")
  W.FadeFinish()
  assertTrue(f:IsShown())
  assertNear(f:GetAlpha(), 1, nil, "the global unlock left the panel at its faded alpha")
  U:SetUnlocked(false); W.FadeFinish()
  assertFalse(f:IsShown(), "locking left the disabled panel shown")
  U:SetPanelUnlocked(rec.id, true)
  assertEqual(W.FadeIsFading(f), "in", "the panel's own unlock showed it without a fade")
  W.FadeFinish()
  assertTrue(f:IsShown())
  assertNear(f:GetAlpha(), 1, nil, "the panel's own unlock left it at its faded alpha")
  U:SetPanelUnlocked(rec.id, false); W.FadeFinish()
  assertFalse(f:IsShown())
end))

test("Panels fade: the mouseover driver leaves a fading panel's alpha to the fader", live(function()
  -- red under: updateMouseover without its FadeIsFading branch (the driver writes the mouseover
  -- alpha over the fade-in).
  local rec, f = settledPanel("Hovered", { alpha = 1, mouseover = true, mouseoverAlpha = 0.2 })
  R:Set(rec.id, "enabled", false); W.FadeFinish()
  R:Set(rec.id, "enabled", true)
  assertNear(f:GetAlpha(), 0)
  Canvas.__updateMouseover(0.05)
  assertNear(f:GetAlpha(), 0, nil, "the mouseover driver wrote over the fade-in")
  W.FadeFinish()
  assertNear(f:GetAlpha(), 0.2, nil, "the fade-in did not end at the mouseover rest")
end))

test("Panels fade: a re-render mid-fade-out keeps the fade's alpha, no flash", live(function()
  -- red under: applySpec writing SetAlpha while the fader runs (the panel jumps back to 0.6).
  local rec, f = settledPanel("Rerendered")
  R:Set(rec.id, "enabled", false)
  W.FadeStep(0.1)
  local a = f:GetAlpha()
  Canvas:Render(rec.id)
  assertNear(f:GetAlpha(), a, nil, "the re-render flashed the fading panel")
  assertEqual(W.FadeIsFading(f), "out")
end))

test("Panels fade: a panel deleted mid-fade is retired at once, its fade completed", live(function()
  -- red under: release without NS.Compat.FadeFinish (the pooled frame keeps a running fade).
  local rec = R:New("Deleted", { alpha = 0.6 })
  local f = Canvas:FrameFor(rec.id)
  assertEqual(W.FadeIsFading(f), "in")
  R:Delete(rec.id)
  assertEqual(W.FadeActive(), 0, "a fade still runs on the retired frame")
  assertFalse(f:IsShown())
end))

-- ── Library windows ─────────────────────────────────────────────────────────────

test("Library windows: the debug console follows the Window tab", live(function()
  -- red under: no NS.Compat.RegisterFade (the console fades with the library's defaults while the
  -- tab says off).
  local D = NS.DebugLog
  settings().fade = false
  D:Show()
  assertEqual(W.FadeActive(), 0, "the console faded in with the fade switched off")
  D:Hide()
  assertFalse(D:IsShown())
  assertEqual(W.FadeActive(), 0, "the console faded out with the fade switched off")
  settings().fade = true
  D:Show()
  assertEqual(W.FadeActive(), 1, "the console did not fade in with the fade on")
  W.FadeFinish()
  D:Hide()
  assertFalse(D:IsShown(), "a fading-out console still reads as shown")
  W.FadeFinish()
end))
