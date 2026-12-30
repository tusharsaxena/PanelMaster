-- Headless test runner for Ka0s Panel Master.
-- Run from the repo root:  lua tests/run.lua        (add --list to emit docs/test-cases.md)
--
-- The registry, the assertions, the `--list` renderer and the source loader are the SHARED test kit
-- (tests/_kit/, vendored whole-folder from ../LibKa0s/testkit — never edited here). What stays this
-- addon's is the environment: tests/wow_mock.lua, which extends the kit's mock_base, and the
-- lifecycle call below.

local Kit    = dofile("tests/_kit/framework.lua")
local Loader = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")

Loader.addonName = "PanelMaster"

-- --- build the shared addon environment once (mirrors the in-game TOC load + OnInitialize) ---
local mocks = buildMocks()
local NS = {}

-- The vendored library, loaded FIRST and DERIVED from its own XML. Loader.tocFiles skips every
-- `libs\` line — a vendored library is pulled in through its own XML, which a TOC scan cannot see —
-- so this list used to be re-typed here by hand. It was re-typed SHORT: six of the eight files.
-- A short load list does not raise, it just leaves a module undefined for whichever cases never
-- reach it, which is how the harness ran for a year without Perf.lua or PerfPanel.lua present.
--
-- Loader.xmlFiles reads LibKa0s.xml and returns directory-prefixed paths in XML order, which is
-- load-order-sensitive: Core first, because DebugLog, Slash and Options each resolve
-- LibKa0s-Core-1.0 and return WITHOUT registering when it is absent.
Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, mocks)

-- The addon's own files, IN TOC ORDER, derived from the TOC rather than hand-listed. The list used
-- to be a second copy maintained here, and a second copy of a load order is a second thing that can
-- be wrong: a file added to the TOC but not to this list simply never loaded in the suite, and the
-- suite stayed green while the addon was untested.
Loader.loadAll(Loader.tocFiles("PanelMaster.toc"), NS, mocks)

-- Run the addon's REAL lifecycle entry points, rather than hand-calling the pieces they are
-- supposed to call.
--
-- This is not a style preference. The first version of this harness listed the setup steps itself
-- (InitDB, Schema:Register, Slash:Register, Panel:Register, Canvas:Enable) — and because it called
-- Canvas:Enable() directly, every bus test passed against wiring that OnEnable never actually
-- performed. In-game, no settings change or panel edit ever reached the renderer: only the two paths
-- that call Canvas:RenderAll() directly (lock/unlock and the test mode of the time) repainted anything.
--
-- A harness that reproduces the lifecycle by hand can drift from it silently. Calling the real
-- functions means a step dropped from OnInitialize or OnEnable fails the suite instead of hiding
-- in it.
NS.addon:OnInitialize()
NS.addon:OnEnable()

-- Where Kit.assertSurfaceParity's by-name form looks the LIVE half up (kit 15, vendored by M4-01).
-- Registered explicitly, and the explicitness is the point. Kit.expose auto-wires the mock's
-- LibStub, which is right for a repo whose stubs mirror LIBRARY TABLES; these two mirror an
-- INSTANCE instead -- what `lib:New(descriptor)` returned. Left to the auto-wiring,
-- "LibKa0s-Options-1.0" resolves the small library table (LAYOUT, New, PatchAlwaysShowScrollbar,
-- STRINGS) rather than the surface settings/Panel.lua and settings/PanelEditor.lua actually call,
-- and tests/test_surface_parity.lua goes red naming members no stub was ever meant to carry.
--
-- The other two seams are absent from this table on purpose and tests/test_surface_parity.lua says
-- why: Core is a set of names on NS rather than a major's surface, and NS.Slash is this addon's own
-- republished table rather than the library's dispatcher, which settings/Slash.lua keeps as a
-- file-scope local.
--
-- Set BEFORE Kit.expose, which is what makes it stick: expose registers a source only when none is
-- registered yet, precisely so a runner like this one keeps its own.
--
-- Schema is the one row here that IS the library table, and on purpose: its stub stands in for the
-- library's pure primitives and `New` as well as for the instance, and the by-name call compares
-- the stub LIBRARY (tests/test_surface_parity.lua). The instance half is compared two-table, since
-- the instance surface is not in the library's member manifest.
Kit.setSurfaceSource{
  ["LibKa0s-Options-1.0"]  = NS.Helpers,
  ["LibKa0s-DebugLog-1.0"] = NS.DebugLog,
  ["LibKa0s-Launcher-1.0"] = NS.Launcher,
  ["LibKa0s-Schema-1.0"]   = mocks.LibStub("LibKa0s-Schema-1.0"),
  -- The Bus seam publishes the LIBRARY TABLE (NS.BusLib), whose dot-called Catalog is the one
  -- member adopted, so its row is the library table too.
  ["LibKa0s-Bus-1.0"]      = mocks.LibStub("LibKa0s-Bus-1.0"),
  -- The Lifecycle seam's stub mirrors the INSTANCE core/LifecycleSetup.lua builds with New.
  ["LibKa0s-Lifecycle-1.0"] = NS.Lifecycle,
}

-- The kit's registry and assertions are MERGED into this addon's existing global test table, under
-- its existing name and beside its existing keys, so not one suite file's `local T = _G.PM_TEST`
-- header changes. Kit.expose adds three assertions this repo did not have (fail, assertNil,
-- assertError) and replaces the four it did with byte-compatible equivalents. Since kit revision 73
-- it also carries the secret-value simulator (T.secret, T.installSecretValue, T.installSecretType,
-- tests/_kit/secrets.lua), which tests/test_layers.lua drives, so `Kit` itself no longer rides along.
_G.PM_TEST = Kit.expose({ NS = NS, mocks = mocks })

-- --- the suites ---
-- BASENAMES, not filenames: the kit appends `.lua` itself. Because `dir` is passed explicitly below,
-- Kit.run calls Kit.assertSuiteInventory(dir, suites) BEFORE loading anything, so this list and
-- `tests/test_*.lua` must agree in both directions or the run dies naming every divergence.
-- tests/test_harness.lua states the same gate as a named case, which is what puts it in
-- docs/test-cases.md.
local SUITES = {
  "test_util", "test_compat", "test_constants",
  "test_mediasetup", "test_envsetup",
  "test_registry", "test_panel_schema", "test_canvas", "test_unlock", "test_fade", "test_layers", "test_media",
  "test_accent", "test_artwork", "test_artwork_geometry", "test_label", "test_attach",
  "test_database", "test_debuglog", "test_library_debug", "test_debug_trace", "test_diagnostics",
  "test_schema", "test_slash", "test_slash_profile", "test_panel", "test_panels_page", "test_save_boxes", "test_confirm_combat", "test_profiles",
  -- The LibKa0s-Skin-1.0 seam, after the page and profile suites: it renders the General page's
  -- Skin tab and switches and resets the profile, putting the skin back on Ka0s Default after each case.
  "test_skinsetup", "test_skin_outline", "test_skin_literals", "test_skin_unlock", "test_skin_picker",
  "test_skin_notice", "test_skin_verb", "test_skin_settings", "test_glyphs",
  "test_launcher",
  "test_launcher_skin_entry",
  -- The stand-down conformance suite slash-commands-§7 MUSTs. Listed here like any other suite,
  -- inside the green gate, and placed AFTER test_launcher because step 8 drives the launcher's own
  -- OnClick and reads better beside the file that builds it.
  "test_disabled",
  "test_sunnart",
  "test_libka0s", "test_libka0s_degraded", "test_surface_parity", "test_harness",
  { name = "test_prose", dir = "tests/_kit/" },
  "test_vendor_sync",
  -- The layout-§1 cap gate is the kit's since revision 25, declared by the pair (basename, kit
  -- directory) like the other kit suites. This repo's own tests/test_layout_cap.lua, which also
  -- gated the 1000-1500 band, was retired on that re-vendor: the band is dispositioned in the
  -- release watch list alone (automated-tests-§4), and a bare "test_layout_cap" beside a local
  -- file of that name would now read as a collision with the kit's copy.
  { name = "test_layout_cap", dir = "tests/_kit/" },
  "test_options_groups", "test_settings_guard", "test_settings_layout",
  "test_register", "test_docs", "test_lintconfig", "test_sample_names",
  -- The kit has shipped one suite of its own since revision 15: the working-tree line-ending
  -- gate, over every path `git ls-files` reports. It lives where the rest of the kit lives
  -- rather than being re-typed into nine repositories, so it is declared with its own `dir`.
  -- Kit.assertSuiteInventory fails the run until it is declared, so it cannot arrive with a
  -- re-vendor and then quietly run nothing.
  { name = "test_eol", dir = "tests/_kit/" },
  -- The kit's diagnostics contract (revision 27, debug-logging-§14): the dispatcher half of the
  -- rule, run against this addon's own dispatcher through `Kit.diagnostics` below. The domain
  -- sections are this repo's own tests/test_diagnostics.lua.
  { name = "test_diagnostics_contract", dir = "tests/_kit/" },
  -- The kit's sighted-complexity gate (revision 35, automated-tests-§3): it pins the sanitizer
  -- and the parity reader the complexity suite measures lizard through, and runs lizard on a
  -- hazard fixture when it is on PATH (a declared skip otherwise).
  { name = "test_lizard_sighted", dir = "tests/_kit/" },
  -- Kit revision 50's skin gates (skinning-§1): the typed-value gate and the probe-skin switch test,
  -- run against Kit.skinValues and Kit.skinSwitch below.
  { name = "test_skin_values", dir = "tests/_kit/" },
  { name = "test_skin_switch", dir = "tests/_kit/" },
  { name = "test_client_globals", dir = "tests/_kit/" },
  -- Kit revision 78's ForeverDB load gate (performance-§14): no addon file loads ForeverDB on its
  -- own; the library's scheduler is the one caller.
  { name = "test_foreverdb_loads", dir = "tests/_kit/" },
  -- Kit revision 68's TOC comment-path gate (toc-file-§5): every core\, modules\ or settings\
  -- path a comment line of PanelMaster.toc names must resolve to a tracked file or folder.
  { name = "test_toc_paths", dir = "tests/_kit/" },
}

-- Published so tests/test_harness.lua can state the inventory gate as a NAMED case over the
-- real list. It used to re-read this file and pull the basenames out of the `local SUITES = {`
-- block with a string pattern, which could only see quoted names -- so the kit entry above
-- reached it as the two bare strings "test_eol" and "tests/_kit/", and the case failed over a
-- suite the runner had declared correctly. A parser of one's own source is a second spelling
-- of the list; this is the list.
_G.PM_TEST.suites = SUITES

-- The facts the kit's diagnostics contract runs against (debug-logging-§14). `dispatch` is the
-- addon's REAL slash handler, the one AceConsole hands `/pm` and `/panelmaster` to, so the two forms
-- are asserted exactly as a player types them. `setDisabled` goes through the single write seam the
-- checkbox and `/pm disable` use, so the latch really stands the addon down rather than a flag being
-- faked; `setDebug` writes the session flag directly, because the contract wants no chat line from
-- it. `dump` is this addon's retired name: `/pm debug dump` was the report under another name
-- before §14 made `diagnostics` the only one.
Kit.diagnostics = {
  brand       = NS.BRAND,
  dispatch    = function(line) NS.Slash:OnSlash(line) end,
  console     = function() return NS.DebugLog end,
  setDebug    = function(on) NS.State.debug = on and true or false end,
  setDisabled = function(off) NS.Schema:Set(NS.Schema.ENABLED_PATH, not off) end,
  retired     = { "dump" },
}

-- The typed-value gate and the switch test (kit revision 50, skinning-§1). Every category the old
-- tests/test_skin_literals.lua allow-list named is the kit's now; what is left is this addon's own.
-- A row is { file, substring, why, cause }. No `calls`: no paint helper here takes a color.
Kit.skinValues = {
  rows = {
    { file = "settings/PanelEditorTabs.lua", substring = "UI-DialogBox-Gold-Dragon",
      why = "words in the Custom texture path tooltip, an example of what a player may type for a "
        .. "panel's artwork; nothing draws it", cause = "A8" },
    { file = "settings/PanelEditorTabs.lua", substring = "MyAddon\\\\art\\\\logo.tga",
      why = "the same tooltip's second example of a player's own path; nothing draws it", cause = "A8" },
    -- The new-panel template's colors (kit revision 58 reads tables of numbers). A panel's look is
    -- the player's content and its shipped defaults count as content too: the owner's U-23,
    -- 2026-11-20 (Ka0sAddonsCommonTasks docs/2026-11-20-LIBKA0S_94_97_99_100/SD_RULE.md), so they
    -- stay the addon's own under every skin and the editor composes its groups with fromSkin = false.
    { file = "core/Constants.lua", substring = "bgColor      = { 0.05, 0.05, 0.07, 0.85 }",
      why = "a new panel's background color, copied into the record at creation; the player's "
        .. "content, never repainted by a skin (owner U-23, 2026-11-20)", cause = "A8" },
    { file = "core/Constants.lua", substring = "borderColor  = { 0.35, 0.35, 0.40, 1.00 }",
      why = "a new panel's border color; the player's content (owner U-23, 2026-11-20)", cause = "A8" },
    { file = "core/Constants.lua", substring = "accentColor      = { 1.00, 1.00, 1.00, 1.00 }",
      why = "a new panel's accent bar color under its class color; the player's content "
        .. "(owner U-23, 2026-11-20)", cause = "A8" },
    { file = "core/Constants.lua", substring = "accentBorderColor     = { 0.00, 0.00, 0.00, 1.00 }",
      why = "a new panel's accent bar hairline; the player's content (owner U-23, 2026-11-20)",
      cause = "A8" },
    { file = "core/Constants.lua", substring = "artColor       = { 1, 1, 1, 1 }",
      why = "a new panel's artwork tint, white so the art shows as authored; the player's content "
        .. "(owner U-23, 2026-11-20)", cause = "A8" },
    { file = "core/Constants.lua", substring = "labelColor      = { 1.00, 1.00, 1.00, 1.00 }",
      why = "a new panel's text label color, white under no class color; the player's content "
        .. "(owner U-23, 2026-11-20; PanelMaster#2)", cause = "A8" },
    { file = "core/Constants.lua", substring = "C.LABEL_SHADOW_COLOR = { 0, 0, 0, 1 }",
      why = "the black drop shadow a panel label's Font shadow toggle draws; part of the player's "
        .. "panel, never repainted by a skin (owner U-23, 2026-11-20; PanelMaster#2)", cause = "A8" },
    { file = "core/Util.lua", substring = "or fallback or { 1, 1, 1, 1 }",
      why = "the panel color normalizer's last fallback: a malformed stored color on a player's "
        .. "panel draws white rather than erroring in SetColorTexture; only panel records reach it",
      cause = "A8" },
  },
}
Kit.skinSwitch = dofile("tests/skin_surfaces.lua")(NS, mocks)

Kit.run({ dir = "tests/", suites = SUITES })
