-- tests/test_surface_parity.lua — every degradation stub carries the whole live surface.
--
-- Eight LibKa0s seams carry a degradation stub here — Core, DebugLog, Launcher, Slash, Options,
-- Schema, Bus and Lifecycle — each an `if not lib then` branch (Schema's is a builder function,
-- `hostSchemaStub`) whose member set is what a library-less install actually runs on. A stub
-- is a second implementation of somebody else's surface, so it drifts the moment the live half
-- grows a member the host starts calling: the live path stays green and the degraded path raises in
-- exactly the install the stub exists for. That is not hypothetical here. `Sl.FormatKV` was
-- assigned at the foot of settings/Slash.lua and not in the degraded branch, so `/pm panel <name>`
-- raised "attempt to call field 'FormatKV' (a nil value)" from `Sl:CliPanel`, which prints every
-- field through it. A presence check over the
-- members somebody remembered misses that exactly as the branch did; only a SET comparison catches
-- it, which is `Kit.assertSurfaceParity`.
--
-- Two rules every case here follows, both from testing-§8:
--
--   * The degraded arm comes from a REAL LOAD with a partial file list (tests/degraded_env.lua),
--     never from a hand-written stub. Hand-stubbing `lib = nil` inside a seam tests a branch rather
--     than an install, and hand-stubbing the member under test asserts the test author's typing.
--   * Where a member is live-only ON PURPOSE it is named in the `ignore` set with its reason,
--     because otherwise a deliberate omission and a bug read identically.
--
-- FIVE SEAMS CALL THE KIT'S BY-NAME FORM AND THREE DO NOT, and which is which is the thing to get
-- right rather than a style choice.
--
-- `assertSurfaceParity(stub, major, ignore)` arrived with kit 15 and was vendored by M4-01. What it
-- changes is which keys of the live half get walked: it compares only `Kit.publicMembers`, which
-- drops LibStub's own MAJOR / MINOR / MODULES and every `__`-prefixed key. Those are the library
-- talking to itself across its own file boundaries — `__bannerBand`, `__layoutTabs`,
-- `__tabPlacement`, `__print` — and a stub is obliged to carry none of them.
--
--   * DebugLog, Options and Launcher use it. Their stubs stand in for an INSTANCE — what
--     `lib:New(descriptor)` returned — and `tests/run.lua` registers those instances by major name
--     with `Kit.setSurfaceSource`, because LibStub answers the LIBRARY TABLE for the same name and
--     that is not the surface the addon's files call.
--   * Bus uses it against the LIBRARY TABLE, which is what core/BusSetup.lua publishes as
--     NS.BusLib; only its dot-called `Catalog` is adopted.
--   * Schema uses BOTH forms, because its stub stands in for both tables: the library by name (the
--     runner registers the library table for that major) and the instance two-table, against the
--     live NS.SchemaRuntime.
--   * Core does not, because it is not a major's surface at all: its two halves are two blocks of
--     `core/CoreSetup.lua`, and what they have in common is a set of names hung on `NS`. There is no
--     name to look up.
--   * Slash does not, for a different reason worth stating plainly: `NS.Slash` is not the library
--     instance either. `settings/Slash.lua` keeps `dispatcher` as a file-scope local and REPUBLISHES
--     its verbs onto the addon's own table beside host-owned ones (`CliResetAll`, `ConfirmResetAll`,
--     `Version`), so the two halves being compared are two versions of this addon's table. Pointing
--     the by-name form at `LibKa0s-Slash-1.0` would compare the stub against a surface it was never
--     mirroring.
--   * Lifecycle does not, because its stub stands in for the INSTANCE `Lifecycle:New` answers and
--     the host holds that instance itself as NS.Lifecycle, so the two-table form compares it
--     directly. tests/run.lua still registers it under the major's name, so a by-name call
--     resolves the instance rather than the library table.

local T = _G.PM_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local assertSurfaceParity = T.assertSurfaceParity

local Env = dofile("tests/degraded_env.lua")
local loadPartial = Env.loadPartial

-- ── Core ───────────────────────────────────────────────────────────────────────

test("Parity: the Core seam's degraded surface matches the live one", function()
  -- Core publishes onto NS itself rather than onto one table, so both arms are PROJECTED over the
  -- names the seam assigns. The names are DERIVED FROM THE SOURCE rather than typed here — the list
  -- used to be five hand-kept strings with a comment telling the next reader to re-run the grep,
  -- which is the hand-maintenance this whole file exists to end. The live arm's publications sit at
  -- column zero; the degradation branch's are indented inside `if not lib then`, so anchoring on a
  -- newline separates the two halves of the file without a parser:
  --   grep -nE "^NS\.[A-Za-z_]+ *=" core/CoreSetup.lua
  local f = io.open("core/CoreSetup.lua", "r")
  assertTrue(f ~= nil, "cannot open core/CoreSetup.lua (tests run from the repo root)")
  local src = f:read("*a")
  f:close()

  local degradedNS = loadPartial({ Core = true })
  local live, degraded = {}, {}
  local n = 0
  for name in src:gmatch("\nNS%.([A-Za-z_]+)%s*=") do
    if NS[name] ~= nil then
      live[name], degraded[name] = NS[name], degradedNS[name]
      n = n + 1
    end
  end
  -- A pattern that matches nothing passes this case without looking at anything, so the derivation
  -- states its own floor. Five names is what core/CoreSetup.lua published when this was written.
  assertTrue(n >= 5, "the derivation found only " .. n .. " NS publications in core/CoreSetup.lua " ..
    "— fix the pattern rather than lowering this floor")

  assertSurfaceParity(live, degraded, "Core stub", {
    -- The library instance itself. Its absence IS the degraded state; a stub standing in for it
    -- would be a second LibKa0s.
    "Core",
    -- The close-button wrapper. Its whole body is a call into the library that is not there, and
    -- nothing in this addon calls it yet — a stub answering it would be a frame factory that
    -- cannot make a frame.
    "MakeCloseButton",
  })
  -- NS.Util.print is the real name NS.Print is reclaimed from after the AceConsole embed, and it
  -- has to survive on both paths or the reclaim in core/PanelMaster.lua restores nil.
  assertTrue(type(degradedNS.Util.print) == "function", "the degraded NS.Util.print is missing")
  assertEqual(degradedNS.Util.print, degradedNS.Print)
end)

-- ── DebugLog ───────────────────────────────────────────────────────────────────

test("Parity: the DebugLog seam's degraded surface matches the live one", function()
  -- The live half is the LibKa0s-DebugLog-1.0 instance core/DebugLogSetup.lua builds as NS.DebugLog,
  -- which tests/run.lua registers under that name. The addon's own call sites are
  --   grep -rn "NS\.DebugLog[:.]" core modules settings
  local degradedNS = loadPartial({ DebugLog = true })
  assertTrue(degradedNS.DebugLog ~= nil, "the DebugLog degradation arm is missing")
  assertSurfaceParity(degradedNS.DebugLog, "LibKa0s-DebugLog-1.0", {
    -- Window internals with no addon caller: the console is what went away, so a stub that
    -- answered them would be pretending to own a frame it never built.
    "ConsoleCheckbox", "CopyText", "MakeCloseButton",
    -- The library's line formatters. Reproducing them in the branch is the debug-logging-§7
    -- defect, not the fix — a stub with the right member set and a hand-copied line format is
    -- exactly what a parity case cannot catch, so it is kept out rather than faked.
    "FormatColored", "FormatPlain",
    -- D.Debug is the instance method; the addon calls the BARE NS.Debug, which the branch assigns
    -- itself (core/DebugLogSetup.lua) and which is asserted below.
    "Debug",
    -- The descriptor's string accessor, forwarded on the live path for the L-trap probe in
    -- tests/test_libka0s.lua. No addon code path calls it; a stub member with no caller is the
    -- anti-pattern.
    "Text",
    -- The library's own test affordances, which it attaches to the live instance the first time the
    -- console is built — so they are present here only because tests/test_debuglog.lua ran Show()
    -- earlier in the same process. They are hooks for a test, not members the addon calls. SINGLE
    -- underscore, so Kit.publicMembers does not filter them: that exclusion is the `__` prefix.
    "_frameForTest", "_toggleClickForTest",
  })
  assertTrue(type(degradedNS.Debug) == "function", "the degraded NS.Debug is missing")
  assertTrue(type(degradedNS.DebugBuild) == "function", "the degraded NS.DebugBuild is missing")
  -- core/Compat.lua and settings/Panel.lua call it from the mouseover tick, the media fallback and
  -- the page closures; a stub without it is a crash moved to the first swallowed error.
  assertTrue(type(degradedNS.DebugOnce) == "function", "the degraded NS.DebugOnce is missing")
end)

-- ── Launcher ────────────────────────────────────────────────────────────

test("Parity: the Launcher seam's degraded surface matches the live one", function()
  -- The live half is the LibKa0s-Launcher-1.0 instance core/LauncherSetup.lua builds, which
  -- tests/run.lua registers under that name. The addon's own call sites are
  --   grep -rn "NS\.Launcher[:.]" core modules settings
  -- and there are two of them: Register from OnInitialize and SetShown from the Minimap button
  -- row's write. The other three are published beside them by the library, and the stub answers
  -- them so a future caller degrades to nothing happening rather than to a raise.
  --
  -- NO EXEMPTIONS, and that is worth saying: this is the one seam in the addon whose live surface
  -- is small enough to mirror whole, so a member the stub is missing is a real gap rather than a
  -- window internal with no caller.
  local degradedNS = loadPartial({ Launcher = true })
  assertTrue(degradedNS.Launcher ~= nil, "the Launcher degradation arm is missing")
  assertSurfaceParity(degradedNS.Launcher, "LibKa0s-Launcher-1.0", {})
end)

-- ── Slash ──────────────────────────────────────────────────────────────────────

test("Parity: the Slash seam's degraded surface matches the live one", function()
  -- Both halves are THIS ADDON'S NS.Slash, not the library's dispatcher — see the header. Members
  -- from:
  --   grep -rn "Slash[:.]\|Sl[:.]" core modules settings \
  --     | grep -oE "(NS\.Slash|Sl)[:.][A-Za-z_]+" | sort -u
  local degradedNS = loadPartial({ Slash = true })
  local Sl = degradedNS.Slash
  assertTrue(NS.Slash ~= nil and Sl ~= nil, "a Slash arm is missing")
  assertSurfaceParity(NS.Slash, Sl, "Slash stub", {
    -- The descriptor's string accessor, forwarded on the live path for the L-trap probe in
    -- tests/test_libka0s.lua and called by no addon code path.
    "Text",
  })

  -- The other direction, which the primitive does not walk: a stub that grew a member the live
  -- path does not have is a divergence too, and it is how a branch quietly re-implements the
  -- library.
  local extra = {}
  for name, value in pairs(Sl) do
    if type(value) == "function" and NS.Slash[name] == nil then extra[#extra + 1] = name end
  end
  table.sort(extra)
  assertEqual(#extra, 0, "the degraded slash surface grew members the live one lacks (" ..
    table.concat(extra, ", ") .. ")")

  -- And the limit the primitive states in its own docs: it cannot see a stub with the right member
  -- set and a WRONG implementation. FormatKV must exist on this arm (the PANEL verbs call it), but
  -- it is deliberately NOT the library's colored format: slash-commands-§1 lets a stub carry only
  -- DISABLED_LINE_FORMAT, so the degraded line is plain `path = value`, with no |c escape to copy.
  local line = Sl.FormatKV("a.b", "7")
  assertEqual(type(line), "string", "the degraded FormatKV did not return a line")
  assertTrue(line:find("a.b", 1, true) ~= nil, "the degraded line lost the path: " .. line)
  assertTrue(line:find("7", 1, true) ~= nil, "the degraded line lost the value: " .. line)
  assertTrue(line:find(" = ", 1, true) ~= nil, "the degraded line lost ' = ': " .. line)
  assertTrue(line:find("|c", 1, true) == nil, "the degraded line copies the library's colors: " .. line)

  -- The one library string a Slash stub may carry (slash-commands-§1, kit 26), pinned byte for byte
  -- against the live library's, and the stub's refusal line built from it.
  T.assertLibraryConstant(Sl.DISABLED_LINE_FORMAT, "LibKa0s-Slash-1.0", "DISABLED_LINE_FORMAT")
  assertEqual(Sl:DisabledLine(), Sl.DISABLED_LINE_FORMAT:format(degradedNS.BRAND, "/pm enable"))
end)

-- ── Options ────────────────────────────────────────────────────────────────────

test("Parity: the Options seam's degraded surface matches the live one", function()
  -- The live half is the LibKa0s-Options-1.0 instance the live arm of settings/OptionsSetup.lua
  -- assigns to NS.Helpers, registered under that name by tests/run.lua. Options is ONE major over
  -- THREE files, so all three come out of the partial list together: omitting one and keeping the
  -- others leaves the major registered and half-built, which is not a state any install is in.
  --   grep -rn "NS\.Helpers[:.]\|\bO[:.]" core modules settings   names the addon's call sites.
  local degradedNS = loadPartial({ Options = true, OptionsWidgets = true, OptionsScroll = true })
  assertTrue(degradedNS.Helpers ~= nil, "the Options degradation arm is missing")
  assertTrue(degradedNS.Helpers.__degraded == true, "the Options arm did not take its stub branch")
  assertSurfaceParity(degradedNS.Helpers, "LibKa0s-Options-1.0", {
    -- The library's AceGUI handle. The branch sets the key to nil ON PURPOSE: handing back a real
    -- AceGUI with no panel to build into is worse than a nil a caller must guard.
    "AceGUI",
    -- Library-side page builders this addon never calls: its landing page is its own
    -- (settings/Panel.lua). The four layout constants it DOES read, PADDING_X among them since
    -- PanelMaster#56, are answered by the branch as zero rather than as plausible geometry.
    "BuildLandingPage", "TextRow",
    -- WHAT IS NO LONGER ON THIS LIST, and why the change made the STUB shorter rather than this
    -- file laxer. `__print` was exempted here by hand when LibKa0s v1.27.0 published it, and the
    -- library's own comment at O.__print says a degradation stub does not mirror it BECAUSE
    -- Kit.assertSurfaceParity skips the `__` prefix — which was true of the kit's by-name form and
    -- not of the four-argument form this case used to call. On the other side of the same rule,
    -- settings/OptionsSetup.lua's stub carried twelve `__` members of its own whose only stated
    -- reason was "the parity case reads the WHOLE live surface". It does not any more, and they
    -- went with this change.
  })
  -- The four layout constants the addon reads are present and are ZERO, not the library's values:
  -- a stub reporting plausible geometry lets a caller lay something out against numbers no widget
  -- was ever built from.
  for _, k in ipairs({ "PADDING_X", "ROW_VSPACER", "SECTION_HEADING_H", "BUTTON_PAIR_REL" }) do
    assertEqual(degradedNS.Helpers[k], 0, "the Options stub reports a real-looking " .. k)
  end
end)

-- ── Schema ─────────────────────────────────────────────────────────────────────

test("Parity: the Schema seam's degraded surface matches the live one, on both levels", function()
  -- settings/Schema.lua resolves `LibStub("LibKa0s-Schema-1.0", true) or hostSchemaStub()`, and the
  -- stub stands in for TWO tables: the library (its pure primitives and `New`) and the instance
  -- `New` answers. Both are pinned. The instance by the kit's two-table form, against the live
  -- NS.SchemaRuntime, because the instance surface is not in the library's member manifest; the
  -- library by name, against the table tests/run.lua registers for the major.
  --
  -- The degraded arm is a REAL LOAD with Schema.lua alone left out of the payload, so every other
  -- major is live and the stub is the only thing that changed.
  local degradedNS = loadPartial({ Schema = true })
  assertTrue(degradedNS.SchemaLib ~= nil, "the Schema degradation arm published no library")
  assertTrue(degradedNS.SchemaLib ~= NS.SchemaLib, "the degraded load resolved the live library")
  assertSurfaceParity(NS.SchemaRuntime, degradedNS.SchemaRuntime, "schema instance vs host stub")
  assertSurfaceParity(degradedNS.SchemaLib, "LibKa0s-Schema-1.0", {
    -- The library's default refusal texts. The stub refuses in this addon's own words, the same
    -- ones the live instance is handed through its descriptor's `L`, so a copy of the library's
    -- constants here would be a string table with no reader.
    "STRINGS",
  })
end)

-- ── Bus ────────────────────────────────────────────────────────────────────────

test("Parity: the Bus seam's degraded surface matches the live one", function()
  -- core/BusSetup.lua publishes the LibKa0s-Bus-1.0 LIBRARY TABLE as NS.BusLib, registered under
  -- that name by tests/run.lua. The addon's own call sites are
  --   grep -rn "NS\.BusLib[:.]" core modules settings
  -- and both are `Catalog`, dot-called at FILE LOAD by modules/Registry.lua and settings/Schema.lua.
  local degradedNS = loadPartial({ Bus = true })
  assertTrue(degradedNS.BusLib ~= nil, "the Bus degradation arm is missing")
  assertTrue(degradedNS.BusLib ~= NS.BusLib, "the degraded load resolved the live library")
  assertSurfaceParity(degradedNS.BusLib, "LibKa0s-Bus-1.0", {
    -- The record half: `Bus:New` and its tracked targets. NOT adopted here -- NS.NewBusTarget in
    -- core/PanelMaster.lua stays this addon's receiver factory -- so a stub answering it would be a
    -- member with no caller.
    "New",
  })
  -- Same wire names on both arms: the stub hands back the host's own table, so a library-less
  -- install broadcasts exactly what a live one does.
  assertEqual(degradedNS.Registry.MSG.PANELS, NS.Registry.MSG.PANELS)
  assertEqual(degradedNS.Registry.MSG.PANEL, NS.Registry.MSG.PANEL)
  assertEqual(degradedNS.Schema.MSG.SETTINGS, NS.Schema.MSG.SETTINGS)
end)

-- ── Lifecycle ──────────────────────────────────────────────────────────────────

test("Parity: the Lifecycle seam's degraded surface matches the live one", function()
  -- core/LifecycleSetup.lua's stub is the stand-down latch itself, not a no-op, so what it must
  -- carry is the whole instance `Lifecycle:New(descriptor)` answers. Two-table form against the
  -- live NS.Lifecycle, as the Schema instance is compared: the instance surface is not the library
  -- table LibStub answers for the major.
  --
  -- Only Lifecycle.lua comes out of the partial list. Perf.lua depends on the Lifecycle major, but
  -- its NEEDS_LIFECYCLE floor is a silent `return` before NewLibrary, not a raise, so the load
  -- stays whole and Perf simply does not register -- which is what a Lifecycle-less payload does in
  -- the client too. PerfPanel.lua then finds no Perf and returns the same way.
  local degradedNS = loadPartial({ Lifecycle = true })
  local LC = degradedNS.Lifecycle
  assertTrue(LC ~= nil, "the Lifecycle degradation arm is missing")
  assertTrue(LC ~= NS.Lifecycle, "the degraded load resolved the live instance")
  -- NO EXEMPTIONS. The two-table form walks every key of the live instance, `name` included, and
  -- the stub carries each one, so there is no live-only member to excuse. The addon's own call
  -- sites are
  --   grep -rn "NS\.Lifecycle[:.]" core modules settings
  -- (Holds, Set, Reevaluate, IsDown); the rest are answered so a future caller degrades to the
  -- latch rather than to a raise.
  assertSurfaceParity(NS.Lifecycle, LC, "Lifecycle stub", {})

  -- The other direction, as the Slash case checks it: a stub member the live instance lacks is how
  -- a degradation branch grows into a second lifecycle mechanism (anti-pattern #85).
  local extra = {}
  for name, value in pairs(LC) do
    if type(value) == "function" and NS.Lifecycle[name] == nil then extra[#extra + 1] = name end
  end
  table.sort(extra)
  assertEqual(#extra, 0, "the degraded Lifecycle surface grew members the live one lacks (" ..
    table.concat(extra, ", ") .. ")")
end)

-- ── Skin ───────────────────────────────────────────────────────────────────────

test("Parity: the Skin seam's degraded facade answers every name of the library's VOCAB", function()
  -- core/SkinSetup.lua's degraded arm builds NS.Skin from its own copy of LibKa0s-Skin-1.0's VOCAB,
  -- and this case is what holds that copy to the live list: a primitive the library adds (v1.82.0's
  -- FontFlags and HudFontSize, PM-01) and the copy misses is a nil call on a load without Skin.lua.
  -- Two of them must answer a VALUE, not the no-op's nil, because their answers reach SetFont:
  -- FontFlags (a picked flag as is; From skin or nil "OUTLINE" for the HUD and "" for window text,
  -- the live library's ignored-fonts answer) and HudFontSize (a positive
  -- stored size as is, else 12).
  local live = T.mocks.LibStub("LibKa0s-Skin-1.0")
  local degradedNS = loadPartial({ Skin = true })
  local S = degradedNS.Skin
  assertTrue(S ~= nil and S ~= NS.Skin, "the Skin degradation arm is missing")
  local missing = {}
  for _, name in ipairs(live.VOCAB) do
    if type(S[name]) ~= "function" then missing[#missing + 1] = name end
  end
  assertEqual(table.concat(missing, ", "), "", "the degraded facade lacks VOCAB names")
  assertEqual(S.FontFlags(S.FROM_SKIN), "OUTLINE")
  assertEqual(S.FontFlags(nil), "OUTLINE")
  assertEqual(S.FontFlags(S.FROM_SKIN, "window"), "", "From-skin window text keeps its stock flags")
  assertEqual(S.FontFlags(nil, "window"), "")
  assertEqual(S.FontFlags("OUTLINE", "window"), "OUTLINE", "a picked flag wins in a window too")
  assertEqual(S.FontFlags("THICKOUTLINE"), "THICKOUTLINE", "a picked flag is kept")
  assertEqual(S.FontFlags(""), "", "a picked 'no flags' is kept")
  assertEqual(S.HudFontSize(14), 14)
  assertEqual(S.HudFontSize(nil), 12)
  assertEqual(S.HudFontSize(0), 12)
  -- MarkText is concatenated by its caller, so it answers the markup at the size asked, 14 unasked.
  assertEqual(S.MarkText("art\\mark", 20), "|Tart\\mark:20:20|t")
  assertEqual(S.MarkText("art\\mark"), "|Tart\\mark:14:14|t")
  -- HudFont is the one member that must draw, and "@skin" must never reach SetFont.
  local function recorder()
    local fs = {}
    function fs:SetFont(...) self.font = { ... } end
    function fs:SetShadowColor(...) self.shadowColor = { ... } end
    function fs:SetShadowOffset(...) self.shadowOffset = { ... } end
    return fs
  end
  assertEqual(S.FROM_SKIN, "@skin", "the sentinel this case passes as flags")
  local fs = recorder()
  S.HudFont(fs, { face = "Fonts\\TEST.TTF", size = 16, flags = "@skin", shadow = true })
  assertEqual(fs.font[1], "Fonts\\TEST.TTF")
  assertEqual(fs.font[2], 16)
  assertEqual(fs.font[3], S.FontFlags(S.FROM_SKIN), "HudFont resolves its flags through FontFlags")
  assertEqual(fs.shadowColor[4], 1)
  assertEqual(table.concat(fs.shadowOffset, ","), "1,-1")
  local bare = recorder()
  S.HudFont(bare, { flags = "THICKOUTLINE" })
  assertEqual(bare.font[1], _G.STANDARD_TEXT_FONT, "no face falls back to the client's")
  assertEqual(bare.font[2], 12)
  assertEqual(bare.font[3], "THICKOUTLINE")
  assertEqual(bare.shadowColor[4], 0)
  assertEqual(table.concat(bare.shadowOffset, ","), "0,0")
  -- BarBorder answers its stored three: with no skin the stored border stands.
  local style, show, size = S.BarBorder("Solid", true, 2, true)
  assertEqual(style, "Solid")
  assertEqual(show, true)
  assertEqual(size, 2)
  -- The outline apply is the degraded arm's quiet no-op.
  assertEqual(degradedNS.ApplySkinOutline(), false)
end)
