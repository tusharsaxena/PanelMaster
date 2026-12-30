local addonName, NS = ...

-- LibKa0s-Options-1.0 seam: the Blizzard settings-canvas shell (options-ui).
--
-- What moves to the library: the canvas factory and its unified header, the breadcrumb, the lazily
-- built Defaults button, the always-shown scrollbar patch, the lazy AceGUI ScrollFrame, section
-- headings and spacers, the tooltip attacher, the five widget makers, the two-column flow engine,
-- the page registry, the refresh fan-out and the combat-gated open.
--
-- What stays this addon's, and why each one is a decision rather than an omission, is documented on
-- the descriptor below and in `settings/Panel.lua`, which keeps the open-dropdown registry, the
-- paired-button width, the landing page and the Profiles page.
--
-- WHERE THIS FILE SITS: after settings/Schema.lua (the descriptor's callbacks read it) and after
-- settings/Slash.lua (`buildMain` renders the command rows through Sl:LandingRows), and BEFORE
-- settings/Panel.lua, which captures this instance at file scope. `settings/PanelEditor.lua` binds
-- its helpers LAZILY inside its own rebuild, so it pins nothing here.

local UNAVAILABLE = NS.LIBKA0S_MISSING .. ", so the settings panel is unavailable."

-- Forward declaration. The landing page's body lives in settings/Panel.lua, which loads AFTER this
-- file, so the descriptor closes over an upvalue that file fills in through the setter below rather
-- than capturing nil forever.
local buildMainBody

local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)

if not lib then
  -- Degrade, never error. `/pm config` is registered unconditionally and says why; everything else
  -- must merely LOAD, because settings/Panel.lua and settings/PanelEditor.lua both run at file
  -- scope against this table. The member set is therefore whatever those two files call, and the
  -- four layout constants are set to ZERO rather than to the library's real values: a stub that
  -- reported plausible geometry would let a caller lay something out against numbers no widget was
  -- ever built from.
  -- Answers EVERY time, and this is the one place in the addon where that is the rule rather than
  -- the exception. The once-per-session latches elsewhere — the Core printer's notice, the
  -- console's — sit on lines that RIDE OTHER OUTPUT, where repeating would drown the line the user
  -- actually asked for. Nothing rides this one: `/pm config` is a verb the user invoked and this
  -- line is its whole answer, so a latch makes the second invocation do nothing at all, which reads
  -- as the command being broken rather than as the panel being unavailable (PM-R-07).
  local function explain()
    NS.Print(UNAVAILABLE)
  end
  local noop = function() end
  NS.Helpers = {
    __degraded = true,
    CreatePanel = function() return { panel = nil, body = nil, refreshers = {} } end,
    EnsureDefaultsButton = noop, EnsureScroll = function() return nil end, ClearScroll = noop,
    Section = noop, AddSpacer = noop, AttachTooltip = noop, InlineButtonPair = noop,
    RenderField = noop, SessionCheckbox = noop, RenderRows = noop, RenderSchema = noop,
    RenderGrid = noop, LSMValues = function() return function() return {} end end,
    RegisterOptionsPage = noop, CreateOptionsPanel = noop,
    OpenOptionsPanel = explain,
    RestoreDefaults = noop, RestoreAllDefaults = noop,
    RefreshAllPanels = noop, RefreshScalars = noop, RefreshPanel = noop, SetRenderer = noop,
    PatchAlwaysShowScrollbar = noop,
    -- Kept tabs (OptionsTabbed 4, LibKa0s v1.137.0): a view switch still runs the host's switch,
    -- so the action it wraps happens; there are no kept bodies to forget.
    ViewSwitch = function(ctx, fn) if fn then return fn(ctx) end end, ForgetTabs = noop,
    -- The tabbed page (options-ui-§13) and the page banner (options-ui-§14). Both of this addon's
    -- tabbed pages call these at render time, so the stub answers them for the same reason it
    -- answers RenderSchema: a missing member is a raise inside a page build rather than a page
    -- that quietly draws nothing.
    SetChromeHeight = noop, TabStrip = noop, PageBanner = noop,
    -- The chrome BLOCK (options-ui-§14) and the secondary strip (options-ui-§13). PageHeader is
    -- called by settings/PanelEditor.lua on every Panels-page build, so the stub has to answer it;
    -- SubTabStrip has no caller here and is present for the parity case, answering the SHAPE its
    -- live counterpart does (the buttons, then the height it occupies).
    PageHeader = function() return nil end,
    SubTabStrip = function() return {}, 0 end,
    -- The schema composers (OptionsCompose). Each answers an EMPTY ROW LIST, and that is a real
    -- degradation rather than an oversight: what they emit is the library's canonical row data --
    -- the order, the labels, the ranges, the defaults -- and a hand-copied set here would be the
    -- one that goes stale, which is anti-pattern #47 and the whole reason the composers exist.
    -- So a library-less install loses the Master controls rows from the schema and keeps every
    -- other row; tests/test_schema.lua pins that count difference by name so it can never widen
    -- silently (options-ui-§1's measurement rule).
    ColorPair = function() return {} end, FontGroup = function() return {} end,
    BorderGroup = function() return {} end, BarGroup = function() return {} end,
    MasterControls = function() return {}, noop end,
    -- The composers' published constants. Empty tables and empty strings rather than the library's
    -- real values, for the reason the three layout constants above are zero: a stub answering
    -- plausible data lets a caller build a dropdown out of a value set no row was composed from.
    FONT_FLAGS = {}, FONT_FLAGS_SORT = {}, VISIBILITY_VALUES = {}, VISIBILITY_SORT = {},
    MASTER_GROUP = "", CLASS_COLOR_NOTE = "",
    -- RenderTabbedSchema answers a LIST on the live path (the group names, in tab order), so the
    -- stub answers an empty one rather than nil: a host that iterates the result gets a page with
    -- no tabs, which is exactly what a degraded install has, instead of an error.
    RenderTabbedSchema = function() return {} end,
    -- The id-list and choice-grid widgets and their resolvers (LibKa0s v1.35.0). No page in this
    -- addon builds one, so each is INERT: the makers draw nothing and the resolvers answer nil,
    -- and ID_NAME_HINT is an empty table for the reason FONT_FLAGS above is -- a copy of the
    -- library's hint text here would be the one that goes stale. They are present for the parity
    -- case, so a future page that does build one degrades to nothing drawn rather than a raise.
    ChoiceGrid = noop, IdInput = noop, IdList = noop,
    ResolveId = function() return nil end, UnnamedCandidates = function() return nil end,
    ID_NAME_HINT = {},
    -- SelectTab, new at LibKa0s v1.36.0: reached only from a tab click on an already-rendered
    -- page. No page here adopts tab-scoped refresh, so the same inert answer applies.
    SelectTab = noop,
    -- NavRail, new at LibKa0s v1.61.0 (OptionsNav minor 1): drawn only by a page render, and no
    -- page here draws a rail (PanelMaster#55, will-not-do), so the same inert answer applies.
    NavRail = noop,
    -- SideTabs, new at LibKa0s v1.100.0 (OptionsNav minor 7): a side-tab group drawn only by a page
    -- render, and no page here draws one, so it answers nil, the live one's answer when it draws
    -- nothing.
    SideTabs = function() return nil end,
    -- Drawer, new at LibKa0s v1.73.0 (OptionsDrawer minor 1): drawn only by a page render, and no
    -- page here draws one, so the same inert answer applies.
    Drawer = noop,
    -- The Keybindings tab (OptionsKeybinds, LibKa0s v1.77.0, options-ui-§20) and the one strata
    -- tooltip (OptionsCompose minor 8, frame-layering-§1). Inert for the reason ID_NAME_HINT is:
    -- KeybindRows answers nil, as the live member does when it cannot draw; KeybindingsTab answers
    -- a tab entry that renders nothing; KEYBINDS_UNCHANGED and StrataTooltip answer an empty string,
    -- because a copy of the library's sentences here would be the one that goes stale.
    KeybindRows = function() return nil end,
    KeybindingsTab = function() return { key = "Keybindings", label = "", render = noop } end,
    KEYBINDS_UNCHANGED = "", StrataTooltip = function() return "" end,
    -- ResetAllTooltip (OptionsCompose minor 11, LibKa0s v1.77.0 after LK-95), the General page's
    -- Reset all settings tooltip: an empty string, for the same reason StrataTooltip answers one.
    ResetAllTooltip = function() return "" end,
    -- The Skin tab (OptionsAppearance, LibKa0s v1.78.0, skinning-§3) and the first-run skin
    -- picker (OptionsSkinPicker, LibKa0s v1.79.0). Inert for the reason KeybindingsTab is:
    -- AppearanceTab answers a tab entry that renders nothing, AppearanceRows answers nil, as the
    -- live member does when it cannot draw, SkinPicker shows nothing and answers nil, and
    -- HideSkinPicker has nothing to take down.
    AppearanceTab = function() return { key = "Appearance", label = "Skin", render = noop } end,
    AppearanceRows = function() return nil end,
    SkinPicker = function() return nil end, HideSkinPicker = noop,
    -- SkinVerb, the act behind `/pm skin` (OptionsSkinPicker minor 3, LibKa0s v1.82.0): nothing to
    -- show, and the reason "absent", on which NS.RunSkinVerb prints the library-absent line.
    SkinVerb = function() return nil, "absent" end,
    SkinNotice = function() return nil, "unavailable" end,
    -- SkinNoticeArm (Options minor 40, LibKa0s v1.129.0): a handle whose Ask answers what
    -- SkinNotice above answers and whose Cancel has no timer to cancel.
    SkinNoticeArm = function()
      return { Ask = function() return nil, "unavailable" end, Cancel = noop }
    end,
    -- PositionBlock (OptionsCompose minor 15, LibKa0s v1.84.0): no rows and an inert hook, the
    -- same two returns the live member gives, because nothing here draws a Position block.
    PositionBlock = function() return {}, noop end,
    -- LabelFont (OptionsWidgets minor 43, LibKa0s v1.85.0): no library, no label to set a font on.
    LabelFont = noop,
    -- The icon chooser row and its shared browser lease (OptionsIconChooser minor 1, Options
    -- minor 39, LibKa0s v1.123.0). Inert for the reason ChoiceGrid is: no page here builds one, so
    -- the chooser draws nothing, the lease answers nil (no browser to lend), stand-down and
    -- stand-up have nothing to take down or bring back, and the stood-down query answers false.
    -- Present for the parity case.
    IconChooser = noop, IconChooserLease = function() return nil end,
    IconChooserStandDown = noop, IconChooserStandUp = noop,
    IconChooserIsStoodDown = function() return false end,
    -- RefuseInCombat (Options minor 41, LibKa0s v1.130.0): false, refusing nothing. With no library
    -- there is no combat lock, no notice to print and no Cfg line to write, and false is what the
    -- live member answers whenever its lock is off.
    RefuseInCombat = function() return false end,
    -- FadeRows (OptionsAppearance minor 9, LibKa0s v1.134.0), the General page's Window tab rows:
    -- an empty row list, for the reason the composers above answer one: the library's words and
    -- ranges are the library's, so a library-less install has no Window tab rather than a copy.
    FadeRows = function() return {} end,
    -- KeepProbe (OptionsTabbed minor 5, LibKa0s v1.138.0): a probe on a kept tab body. With no
    -- library there is no kept body to probe, so it records nothing, the live member's answer
    -- whenever no body is being recorded.
    KeepProbe = noop,
    -- KeepOwn and KeepDefer (OptionsTabbed minor 6, LibKa0s v1.139.0): a host's own objects and a
    -- later fill on a kept tab body. With no library there is no body being recorded, so each
    -- answers what the live member answers then: KeepOwn false (the host keeps its objects' life),
    -- KeepDefer a part that just runs its fill, a done that does nothing, and false.
    KeepOwn = function() return false end,
    KeepDefer = function()
      return function(fn) if type(fn) == "function" then fn() end return true end, noop, false
    end,
    -- The save box (OptionsSaveBox minor 1, LibKa0s v1.151.0). Each answers what the live member
    -- answers with nothing to act on: no box made, no state, no unsaved text to drop. The Panels page,
    -- the one caller of SaveBox, is never drawn on this arm.
    SaveBox = function() return nil end, SaveBoxState = function() return nil end,
    DropSaveDrafts = noop,
    -- NO `__`-PREFIXED LIBRARY INTERNALS BELOW, and their absence is a decision rather than an
    -- oversight. Twelve of them used to sit here -- __pages, __panels, __panelFor, the six chrome
    -- band primitives, __tabArtHeight and __resetTabArtHeight -- and the only reason recorded for
    -- any of them was that the parity case read the WHOLE live surface, so an internal the stub
    -- omitted was indistinguishable from one it forgot. That is no longer how the gate works:
    -- tests/test_surface_parity.lua calls Kit.assertSurfaceParity's by-name form, which compares
    -- Kit.publicMembers and drops the whole `__` prefix, and libs/LibKa0s/Options.lua says the
    -- same thing where it publishes O.__print -- an internal is the library talking to itself
    -- across a file boundary, and a stub does not mirror it. Nothing in this addon calls one:
    --   grep -rn '__pages\|__panels\|__panelFor\|__bannerBand\|__tabBand\|__tabPlacement' \
    --     core modules settings
    -- returns settings/PanelEditor.lua's own unrelated __panelsByName and nothing else. So they
    -- were twelve members with no caller and no gate, which is the copy that goes stale.
    --
    -- `__degraded` above STAYS: it is this addon's own flag, not the library's, and it is how the
    -- suite tells which arm ran.
    -- PADDING_X is read by settings/Panel.lua's Profiles container (PanelMaster#56). That builder
    -- never runs here, because RegisterOptionsPage is a no-op on this arm, but the stub still
    -- answers zero rather than nil, like the other three.
    PADDING_X = 0, ROW_VSPACER = 0, SECTION_HEADING_H = 0, BUTTON_PAIR_REL = 0,
    -- The three chrome heights, ZERO for exactly the reason the four above are: a stub reporting
    -- the library's real band geometry would let a caller lay something out against numbers no
    -- widget was ever built from.
    CHROME_GAP = 0, TAB_H = 0, BANNER_H = 0,
    AceGUI = nil,
  }
  function NS.SetBuildMain() end
  function NS.CreateMediaPicker() return nil end
  -- Called on BOTH arms, because the Master controls block is composed rather than declared
  -- (settings/Schema.lua) and this is the first moment NS.Helpers exists. Here it answers false
  -- and the schema keeps the rows it declared itself, which is the measured degradation the stub
  -- above documents.
  NS.Schema:InstallMaster(NS.Helpers)
  return
end

-- The picker a LibSharedMedia kind is drawn with, for the rows this addon builds itself: the
-- library's public maker (OptionsMedia minor 5, LibKa0s v1.129.0), asked at call time because the
-- asking is what registers the type. It answers nil only for a registry with no stock Dropdown to
-- build on, and the caller then draws the stock Dropdown, which is what the headless suite draws.
function NS.CreateMediaPicker(kind)
  local make = lib.CreateMediaPicker
  return type(make) == "function" and make(kind) or nil
end

NS.Helpers = lib:New({
  -- The brand: shown on the main page and as every sub-page's breadcrumb prefix. The library's
  -- BREADCRUMB_SEP is the same inline forward-arrow atlas this addon composed by hand, so
  -- "Ka0s Panel Master ▸ General" renders byte-for-byte as before.
  parentTitle   = "Ka0s Panel Master",
  -- Names the main canvas so /framestack attributes it to this addon. The old createPanel passed
  -- nil here, so every one of this addon's canvases was anonymous and unattributable.
  mainPanelName = "PanelMasterOptionsPanel",
  -- The FOLDER name (first vararg), not a display label: OptionsIdList builds its help-mark art
  -- path from it (LibKa0s#42) and checks it against the client's loaded-addon list.
  addonName     = addonName,

  print = function(line) NS.Print(line) end,
  debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,

  -- The write seam: the LibKa0s-Schema-1.0 instance's own members, handed over AS VALUES
  -- (settings/Schema.lua builds it and loads before this file). This addon's single write path,
  -- validating, logging once and firing onChange, so a panel write takes exactly the path a slash
  -- write does. Bound straight to the members because nothing sits in front of the seam: the
  -- minimap inversion is that row's own get/set. `applyDefault` is the runtime's, which writes a
  -- copy of the row's default through the same Set and leaves a row with no default alone.
  get          = NS.SchemaRuntime.Get,
  set          = NS.SchemaRuntime.Set,
  applyDefault = NS.SchemaRuntime.ApplyDefault,
  -- The PROFILE view (settings/PanelSchema.lua), so the General page never draws, tabs or resets a
  -- `panel.<field>` row: those are edited on the Panels page, through NS.Registry:Set.
  allRows      = NS.Schema.ProfileRows,

  -- The bulk bracket (debug-logging-§10, Options minor 16), and it is DEFENSIVE. Neither of this
  -- addon's own reset controls reaches a library walk: the global reset is `db:ResetProfile()`
  -- (below), and the Registry's bulk verbs write records. But a page left on the library's own
  -- Defaults would reach O.RestoreDefaults, and unbracketed that is one [Set] line per row. The pair
  -- is the schema runtime's, the same one settings/Schema.lua republishes as S.BulkBegin/BulkEnd.
  bulkBegin    = NS.SchemaRuntime.BulkBegin,
  bulkEnd      = NS.SchemaRuntime.BulkEnd,

  -- RESET ALL SETTINGS IS A PROFILE RESET (options-ui-§12), and these two fields tell the library so.
  -- The reset itself is still Sl:DoResetAll (settings/Slash.lua). `/pm resetall`, the header Defaults
  -- button and the composed Reset all settings button all reach it through Sl:ConfirmResetAll, never
  -- through O.RestoreAllDefaults. What the fields change is that button's tooltip (LibKa0s-Options
  -- minor 18). With `resetProfile` it names the current profile and says the other profiles are not
  -- affected. With `profilesPage` it also names the equivalence with Profiles → Reset Profile, since
  -- this addon ships AceDBOptions' Profiles page (settings/Panel.lua). The library's only other reader
  -- of `resetProfile` is O.RestoreAllDefaults, which nothing in this addon or in the library calls.
  -- The real reset goes there anyway, so the field is accurate if that is ever reached.
  resetProfile = function() NS.db:ResetProfile() end,
  profilesPage = true,

  -- ADAPTER. This addon's schema has no `page` field: every settings row belongs to the one General
  -- page, and the groups within it are section headings rather than pages.
  --
  -- BOTH ARGUMENTS ARE NAMED even though only the first is read. The library calls this as
  -- `rowsForPage(pageKey, ctx.unit)`, and a callback declared one argument short of the seam that
  -- calls it is the forwarder anti-pattern in its quietest form: nothing raises, the second value is
  -- simply gone, and the day a per-unit page appears the filter is dropped by a signature nobody
  -- would think to look at. `filter` is ctx.unit, which this addon never sets — it has no per-unit
  -- pages — so it is ignored HERE, visibly, rather than never arriving.
  rowsForPage = function(pageKey, filter)   -- luacheck: ignore 212/filter
    if pageKey ~= "general" then return {} end
    return NS.Schema.Schema
  end,

  -- Boot validation (architecture-§5): every schema path must resolve against the defaults table,
  -- so a typo in a path is caught loudly at load instead of reading nil forever. The library runs
  -- this once, before the page builders.
  validate = function() if NS.Schema and NS.Schema.Register then NS.Schema:Register() end end,

  -- `onAceGUI` is DELIBERATELY NOT PASSED. It used to stash the handle as `NS.AceGUI` on the claim
  -- that this meant "no page file makes its own LibStub call" — which was never true and had no
  -- reader: the library already publishes the handle on the instance as `O.AceGUI`, which is what
  -- settings/Panel.lua reads where it needs the library's own resolution, and a second addon-side
  -- home for the same singleton is exactly the drift a stash like that invites.
  --
  -- The two remaining `LibStub("AceGUI-3.0", true)` calls each resolve that one singleton once and
  -- keep it as an upvalue — settings/Panel.lua and settings/PanelEditor.lua, both at file scope,
  -- which is BEFORE this descriptor's instance exists. Neither can be served from a build-time
  -- seam, so removing the stash removes a duplicate, not a consumer.

  -- The landing page's body. Through the forward-declared upvalue, so settings/Panel.lua can define
  -- it after this file has loaded.
  buildMain = function(ctx) if buildMainBody then buildMainBody(ctx) end end,

  -- Backs the color picker's and the live slider's 50 ms drag throttle. A descriptor field rather
  -- than an AceTimer embed inside the library, which would be its second dependency-budget breach.
  -- Resolved at CALL time: NS.addon is created in core/PanelMaster.lua, which loads earlier, but a
  -- closure costs nothing and cannot be wrong.
  scheduleTimer = function(fn, delay)
    if NS.addon and NS.addon.ScheduleTimer then return NS.addon:ScheduleTimer(fn, delay) end
  end,

  -- O.LSMValues and the font preload on a panel's show (options-ui-§23). The per-panel pickers
  -- replace their composed `values` with NS.Compat.MediaList, this addon's None and Solid in its
  -- own order, so this lookup is not their list; the preload is what the Skin tab's Font list needs.
  getLSM = function() return LibStub and LibStub("LibSharedMedia-3.0", true) end,

  -- The idle slot (performance-§13/§14; LibKa0s X-7 and X-8, PL-R-PanelMaster fix 6). Every
  -- LibSharedMedia face, and the skin picker's faces, load a step at a time a few seconds after
  -- login, out of combat, once a session for every Ka0s host -- never in the frame a settings page,
  -- the Label tab's font picker (01_AUDIT rank 1, 20-150 ms estimated) or the first-run picker is
  -- drawn in. A show before that moment starts the stepped pass instead of loading in its frame.
  fontPreload    = "idle",
  skinPickerWarm = "idle",

  -- DELIBERATELY NOT PASSED:
  --
  --   colorDecode / colorEncode — this addon has no COLOR schema row. Its colors live on panel
  --                RECORDS, and the composed swatches in settings/PanelEditor.lua reach them
  --                through that file's record-backed `bind`, which converts the record's
  --                { r, g, b, a } arrays to and from the library's named keys itself. There is
  --                nothing left for a codec to translate. If a color schema row is ever added,
  --                both majors take the same pair.
  --   skipRestoreAll / afterRestoreAll — still not passed, although `resetProfile` now is. The
  --                global reset is still `Sl:DoResetAll`, not O.RestoreAllDefaults: `Sl:CliResetAll`
  --                and every control confirm through `Sl:ConfirmResetAll`, which then calls
  --                `Sl:DoResetAll`. That is `db:ResetProfile()` on the active profile and nothing else
  --                (options-ui-§12, and settings/Slash.lua's header states the rule). `resetProfile`
  --                is supplied above for the Reset all settings tooltip. It would also make
  --                O.RestoreAllDefaults a profile reset if anything called it, and nothing does. Both
  --                hooks exist to shape that function's walk of `allRows`. The walk is never taken,
  --                and with `resetProfile` supplied it would visit only the session-only rows, so
  --                there is nothing for either hook to shape.
  --
  --                The session-only rows -- `state.locked` and `state.debugConsole` -- are swept
  --                by the OnProfileReset handler in core/Database.lua (options-ui-§12 restores
  --                them row by row). They store nothing in the DB (settings/Schema.lua's `S:Set`
  --                sends a sessionOnly row to its own `set` and never to WritePath), so
  --                `db:ResetProfile()` cannot reach them; the handler walks the rows flagged
  --                `sessionOnly` and drives each through the runtime's `applyDefault`, inside a
  --                bracket. It is the handler and not `Sl:DoResetAll` because both resets reach
  --                it -- this one and the Profiles page's Reset Profile -- and the rule makes them
  --                the same act. Lock frame relocks (dropping held and per-panel unlocks with it)
  --                and the debug console closes. The durable half is the profile reset's own: `OnProfileReset`
  --                reaches the `reload` closure in core/Database.lua, which sweeps leftover
  --                sample-panel RECORDS (an older build's test mode) out of the profile and
  --                reloads the registry.
  --   sliderCommit — the default (commit on release) is what this addon has always done. Neither
  --                slider drives anything the user can see mid-drag: grid size applies to the next
  --                drag, and default opacity applies to the next panel created.
  --   L          — LibKa0s-Options-1.0 reads no descriptor `L` at all, so there is nothing to pass.
  --                tests/test_libka0s.lua carries a tripwire that goes red the day it grows one.
})

-- The General page's FIRST tab (options-ui-§15), composed out of the instance built just above and
-- spliced at the head of NS.Schema.Schema. It happens HERE rather than in settings/Schema.lua for
-- the reason that file states: the composer lives on this instance, and this file loads after it.
--
-- Before settings/Panel.lua, which reads NS.Schema.MasterAfterGroup at render time — but the
-- ordering that actually binds is NS.addon:OnInitialize's `NS.Schema:Register()`, which validates
-- every path against the defaults and can only reach the composed rows once this has run. Four of
-- the six are db-backed and resolve against defaults/Profile.lua; the other two are
-- session-only (state.locked, state.debugConsole) and Register exempts those by
-- design. Run this any later and the rows are simply not in the array yet — nothing is reported
-- because nothing is checked.
NS.Schema:InstallMaster(NS.Helpers)
-- The Default frame strata row's tooltip is the library's (frame-layering-§1); see the function.
NS.Schema:InstallStrataTooltip(NS.Helpers)
-- The General page's Window tab (LibKa0s#98): the library's three fade rows and Tool window scale,
-- spliced in before the Skin tab's rows; see the function. Live arm only: the stub's FadeRows answers no rows.
NS.Schema:InstallWindow(NS.Helpers)

--- Let settings/Panel.lua install the landing page's body after this file has loaded.
function NS.SetBuildMain(fn) buildMainBody = fn end
