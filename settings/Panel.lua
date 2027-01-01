local _, NS = ...
NS.Panel = NS.Panel or {}
local P = NS.Panel
local C = NS.Constants
local print = NS.Print   -- secret-safe, [PM]-prefixed shared printer (events-frames-taint-§8)

-- The LibKa0s-Options-1.0 instance, built in settings/OptionsSetup.lua, which the TOC loads
-- immediately before this file. It IS the helpers table rather than a wrapper around one, so a page
-- builder here and a widget maker inside the library see the same object (options-ui-§1).
local O = NS.Helpers

local AceGUI = LibStub and LibStub("AceGUI-3.0", true)

-- The Ka0s settings-panel pattern (options-ui):
--   * A parent canvas category renders the LANDING PAGE — logo, one-liner, slash-command list —
--     with the same gold header every subcategory uses.
--   * Each settings group is a canvas SUBCATEGORY with a breadcrumb header
--     ("Ka0s Panel Master ▸ General"), a Defaults button, and a gold divider.
--   * Bodies render schema rows into a TWO-COLUMN grid, partitioned into a TAB STRIP pinned in the
--     page's chrome band: one tab per schema `group` on a schema page (General), and a hand-drawn
--     strip over the editor's five subjects on the bespoke one (Panels). The Profiles page has no
--     strip at all -- it is AceDBOptions' own scrolling page and is not this addon's to re-shape.
-- The category is registered EAGERLY at load so the entry is always in the options list; each body
-- is built LAZILY on its first OnShow, because AceGUI lays out against the panel's current width,
-- which is 0 before the panel is first shown.
-- Every settings write routes through NS.Schema:Set; every panel write through NS.Registry.
--
-- This file is the page CHROME — header, scroll frame, tooltip, schema renderer, landing page and
-- registration. The Panels page's body (the create box, the selector and one panel's editor) is
-- settings/PanelEditor.lua, a sibling peeled out of here once this file outgrew a single screenful
-- of responsibilities (layout-§1).

-- The brand ("Ka0s Panel Master") is no longer restated here: it is the LibKa0s-Options-1.0
-- descriptor's `parentTitle` in settings/OptionsSetup.lua, which the library uses for the main
-- page and for every sub-page breadcrumb. One definition rather than two that can disagree.
-- The canonical one-line description of the addon: this is the sentence a player reads on the
-- landing page, so it is the one the other two copies quote. The TOC's `## Notes` and the README's
-- opening line now carry it verbatim.
--
-- ONE LINE IS A CONSTRAINT, NOT A DESCRIPTION OF IT. This used to carry a second clause -- "so a
-- screen full of separate frames reads as a few deliberate groups" -- and at 113 characters it
-- wrapped onto two lines in the client, alone among the nine addons, while this comment went on
-- calling it one-line. Nothing held it to that, so it grew. tests/test_panel.lua does now.
--
-- The shortened wording was already sitting in the TOC, which is why the two are now IDENTICAL
-- rather than one being a trim of the other: a second wording is a second thing that has to be
-- kept true, and this sentence had already drifted into three.
local ADDON_TAGLINE =
  "Draws plain backdrop panels behind your UI, so separate frames read as deliberate groups."

-- Layout constants. The Ka0s values (options-ui-§8) now live in ONE place — LibKa0s-Options-1.0's
-- lib.LAYOUT, re-exported on the instance — rather than being restated here, so this page's spacing
-- and the flow engine's cannot drift apart. HEADER_TOP, HEADER_HEIGHT and DEFAULTS_W are entirely the
-- library's; the one below is read by this file and settings/PanelEditorTabs.lua. PADDING_X is read
-- off the instance where it is used, at the Profiles page's hand-anchored container, so that
-- container moves with the header and divider the library draws at the same inset.
local BUTTON_PAIR_REL   = O.BUTTON_PAIR_REL
-- No LOGO_SIZE: the landing page's 300 is the library's own default, lib.LAYOUT.LANDING_LOGO, and a
-- host SHOULD omit `logoSize` rather than restate it (options-ui-§5).

-- `mainCategoryID` is gone: the library owns the category handle and `O.OpenOptionsPanel` is the
-- only thing that needs it. `registered` stays, because P:Open explains an absent Settings API in
-- this addon's own words and the library simply returns.
local registered

-- ── Open-dropdown tracking ──────────────────────────────────────────────────────
-- A dropdown's open list is NOT a child of the scroll frame — AceGUI parents it to UIParent so it
-- can overflow the panel — which means scrolling slides the control away while its list stays
-- floating exactly where it was, detached and often outside the settings window entirely.
--
-- Nothing in AceGUI closes it, so the page has to: every dropdown it builds is registered here, and
-- any user-driven scroll closes whichever one is open first.
--
-- The registry lives on the RENDER CONTEXT, one per page, not at file level. A single shared list
-- was a bug in both directions: the Panels page's rebuild emptied it wholesale, so the General
-- page's still-live dropdown stopped closing on scroll, while widgets released by an earlier build
-- lingered in it and were handed to `pullout:Close()` after release. A page tracks and forgets its
-- own, because a page is exactly the unit that releases them.
local function trackDropdown(ctx, widget)
  ctx.dropdowns[#ctx.dropdowns + 1] = widget
end

-- Test seams. The headless harness stubs AceGUI out, so no real widget is ever built — these let the
-- close routine be exercised against hand-built stand-ins, which is how the type-dispatch bug below
-- is pinned. Each takes the context whose dropdowns it is talking about.
P.__registerDropdownForTest = trackDropdown
function P.__openDropdownCount(ctx) return #ctx.dropdowns end

-- Forget widgets released by a rebuild. Called at the top of every rebuild rather than on release,
-- because AceGUI has no per-widget "you were released" callback we can hook from here.
local function forgetDropdowns(ctx)
  for i = #ctx.dropdowns, 1, -1 do ctx.dropdowns[i] = nil end
end
P.__forgetDropdownsForTest = forgetDropdowns

-- The AceGUI type of a dropdown this page tracks: the stock one and the library's media pickers
-- (OptionsMedia.lua), which are the stock one under type names of their own. A picker renders a
-- preview swatch of each texture in its list, which for a texture picker is the entire point: a
-- list of names tells you nothing about what they look like.
local IS_DROPDOWN = {
  Dropdown             = true,
  Ka0sMedia_Background = true,
  Ka0sMedia_Border     = true,
  Ka0sMedia_Font       = true,
  Ka0sMedia_Statusbar  = true,
}

-- Close whichever tracked dropdown is open.
--
-- Dispatch is on the widget's `type`, NOT on which fields it happens to have. That distinction is
-- the whole bug this function once had: a field-presence check treated a stock `.dropdown` frame as
-- something else and raised out of `MoveScroll`, which killed mouse-wheel scrolling on the whole
-- page. Every type here owns an AceGUI "Dropdown-Pullout", so they all close the same way.
function P.__closeOpenDropdowns(ctx)
  for _, widget in ipairs(ctx.dropdowns) do
    if IS_DROPDOWN[widget.type] and widget.pullout and widget.pullout.Close then
      widget.pullout:Close()
    end
  end
end
local closeOpenDropdowns = P.__closeOpenDropdowns

-- ── What this file still owns, and what the library now draws ─────────────────
--
-- Deleted from here and taken from LibKa0s-Options-1.0 outright, because every one of them was a
-- hand-transcribed copy of the same thing every Ka0s addon has:
--
--   attachTooltip            -> O.AttachTooltip
--   addSpacer                -> O.AddSpacer
--   section                  -> O.Section
--   installAlwaysShownScrollbar -> O.PatchAlwaysShowScrollbar, called from O.EnsureScroll
--   ensureScroll             -> O.EnsureScroll (wrapped below, for the dropdown-close hooks)
--   createPanel / buildHeader / setDefaultsAction -> O.CreatePanel, which also stamps the Blizzard
--                               canvas contract (OnCommit / OnRefresh inert, OnDefault FORWARDING
--                               to the page's defaultsOnClick so the Settings window's footer
--                               control and the header Defaults button stay one implementation)
--   ensureDefaultsButton     -> O.EnsureDefaultsButton
--   makeCheckbox / makeDropdown / makeSlider -> O.RenderField, dispatching on row.type
--   renderSchema(ctx, companions) -> O.RenderRows(ctx, rows, afterGroup, pairWith)
--
-- ADAPTER 1 — the open-dropdown registry. The library's widget makers know nothing about it, and
-- they should not: it is this addon's own invention, born of a real bug, and no other host has one.
-- O.RenderField is resolved from the instance TABLE at call time by both RenderRows and RenderGrid,
-- so wrapping it here reaches every dropdown the library builds without the library changing.
local baseRenderField = O.RenderField
if baseRenderField then
  function O.RenderField(ctx, row, parent, relWidth)
    local widget = baseRenderField(ctx, row, parent, relWidth)
    -- Only a dropdown needs tracking, and only on a ctx that has a registry — the library's own
    -- suites build ctxs that do not.
    if widget and ctx.dropdowns and IS_DROPDOWN[widget.type] then
      trackDropdown(ctx, widget)
    end
    return widget
  end
end

-- ADAPTER 2 — the scroll frame. The library's patch owns the always-shown scrollbar and the
-- inert-when-it-fits behavior; what it has no notion of is closing an open dropdown when the user
-- scrolls. Layered ON TOP of the library's MoveScroll rather than replacing it, so the gating stays
-- the library's and only the extra gesture is ours.
--
-- Wrapped ON THE INSTANCE, exactly like RenderField above, and for the same reason: O.RenderRows
-- calls O.EnsureScroll itself, so a plain host-side helper beside it would be bypassed by every page
-- the flow engine draws. A test caught precisely that — the hooks were installed on the landing page
-- and on the panel editor, and missing from the one page with a dropdown on it.
local baseEnsureScroll = O.EnsureScroll
function O.EnsureScroll(ctx)
  local scroll = baseEnsureScroll(ctx)
  if not scroll or scroll.__pmDropdownHooks then return scroll end
  scroll.__pmDropdownHooks = true

  -- The wheel path. MoveScroll is only ever called from the wheel handler, so this is a genuine
  -- user gesture and closing a dropdown here can never fight a programmatic scroll.
  local libMoveScroll = scroll.MoveScroll
  scroll.MoveScroll = function(self, value)
    closeOpenDropdowns(ctx)
    if libMoveScroll then return libMoveScroll(self, value) end
  end

  -- The drag path. Hooked on OnMouseDown rather than the slider's OnValueChanged, because
  -- OnValueChanged also fires from FixScroll's own SetValue during layout — closing there would
  -- shut a dropdown the instant it opened, since opening one triggers a relayout.
  local bar = scroll.scrollbar
  if bar and bar.HookScript then
    bar:HookScript("OnMouseDown", function() closeOpenDropdowns(ctx) end)
  end
  return scroll
end
local ensureScroll = O.EnsureScroll

-- ── Widget makers this file still owns ──────────────────────────────────────────

-- The single seam for a paired action button's width — insets to BUTTON_PAIR_REL so the right
-- border isn't shaved by the ScrollFrame clip. Never hand-set 0.5 on a paired button.
--
-- NOT O.InlineButtonPair, which builds its own Flow row and adds it to the scroll: this addon's
-- paired buttons are added into a row somebody ELSE is building — the companion beside Grid size,
-- and the Reset/Delete pair inside the panel editor's own row — so a maker that owned the row would
-- have nowhere to put them.
local function makePairButton(text, onClick)
  local btn = O.AceGUI:Create("Button")
  btn:SetText(text)
  btn:SetRelativeWidth(BUTTON_PAIR_REL)
  if onClick then btn:SetCallback("OnClick", onClick) end
  return btn
end

-- Run one page closure, and let a broken one break only itself. A refresher or rebuilder that
-- raised used to abort every closure queued behind it, leaving half the page showing stale values.
-- Logged once per distinct closure and error (debug-logging-§8): a broken refresher raises on every
-- refresh of an open page, so a plain line here would repeat on every setting write. The closure's
-- tag is the site, so two closures raising the same message are two lines, not one.
local function safeRun(fn, tag)
  local ok, err = pcall(fn)
  if not ok then
    NS.DebugOnce(tag, err, "Panel", "%s failed: %s", tag, err)
  end
end

-- ── What settings/PanelEditor.lua draws with ────────────────────────────────────
-- The panel editor was peeled into a sibling file (C-07), but it is still drawn INTO this page: it
-- emits into this file's scroll frame, under this file's section headings, with this file's tooltip
-- attacher, paired-button width and open-dropdown registry. Those helpers are published here rather
-- than duplicated there, so the two halves cannot drift into two different looks.
--
-- Internal (`__`), not API: nothing outside settings/ may reach for these.
-- Four of the eight are LibKa0s-Options-1.0's; the table keeps its shape and its names so
-- settings/PanelEditor.lua is untouched by the adoption. It binds these LAZILY inside its own
-- rebuild, so nothing here pins the TOC order.
--
-- THREE OF THEM LEFT with the panel editor's "Create" and "Edit" sections. `section`, `addSpacer`
-- and `ROW_VSPACER` drew those two headings and the gaps around them; both sections are in the
-- page's chrome band now (options-ui-§14), where a scroll-anchored heading cannot go, and the
-- editor's remaining in-tab headings go into its own container rather than into the scroll,
-- through the library's own O.Section (`parent`, OptionsWidgets minor 48), so no layout constant
-- for them is published here any longer.
P.__ui = {
  attachTooltip   = O.AttachTooltip,   -- library
  ensureScroll    = ensureScroll,      -- library, plus this file's dropdown-close layer
  makePairButton  = makePairButton,    -- host: adds INTO a caller's row, which O.InlineButtonPair
                                       --       cannot do — it builds and owns the row itself
  BUTTON_PAIR_REL = BUTTON_PAIR_REL,   -- library: the same inset, for a NON-button widget that has
                                       --       to line up with one (the editor's path box)
  trackDropdown   = trackDropdown,     -- host: the open-dropdown registry is this addon's own
  forgetDropdowns = forgetDropdowns,   -- host: same
  safeRun         = safeRun,           -- host: the library pcalls its own closures, not the
                                       --       editor's rebuilders
  createMediaPicker = NS.CreateMediaPicker, -- library: the per-panel media pickers are PanelEditor's, drawn
                                       --       from NS.Registry rather than from a schema row
}

-- ── Landing page: logo + tagline + slash-command list (options-ui-§5) ───────────
-- Through the library's builder, O.BuildLandingPage. This used to be a private body that drew the
-- logo as a texture straight on a pooled AceGUI SimpleGroup frame and never took it off: AceGUI
-- recycles frames, so after a re-render that frame came back as another SimpleGroup (the spacer
-- under the "Slash Commands" heading) still carrying the logo, and the page showed it twice. The
-- builder keeps one texture per frame, hides it in the group's OnRelease, and owns the ClearScroll.
local function buildMainContent(ctx)
  O.BuildLandingPage(ctx, {
    logo     = C.LOGO_PATH,
    notes    = ADDON_TAGLINE,
    sections = { {
      heading = "Slash Commands",
      -- Rendered through the ONE command-row formatter, LibKa0s-Slash-1.0's, rather than this
      -- file's own (options-ui-§5). This page used to carry a SECOND formatter for the same
      -- NS.COMMANDS data, which had already drifted from the chat one. `Sl:LandingRows()` returns
      -- exactly the rows `Sl:HelpRows()` does, minus the two-space chat indent, so the two surfaces
      -- can no longer disagree. A function, so a re-render picks up a command added since.
      rows = function()
        return (NS.Slash and NS.Slash.LandingRows) and NS.Slash:LandingRows() or {}
      end,
    } },
  })
end

-- ── Refresh / Defaults ─────────────────────────────────────────────────────────

-- Scalar re-sync only: run each rendered widget's updater closure. Structural rebuilds are the
-- rebuilders' job and are gated separately (options-ui-§11). A hidden panel is not refreshed — its
-- widget values are re-synced by its own OnShow anyway.
function P:Refresh()
  local ctx = P.general
  if not (ctx and ctx.refreshers and ctx.panel and ctx.panel:IsShown()) then return end
  for i, fn in ipairs(ctx.refreshers) do safeRun(fn, "General refresher " .. i) end
end

-- NOT O.RefreshScalars, and the difference is the reason it survives. The library's version sweeps
-- EVERY registered ctx, which is right for a write that could be showing anywhere; this one is
-- called by name from one page's own code — the console checkbox mirroring the debug window — and
-- sweeping every page for that would refresh three pages to repaint one. Each library widget maker
-- already calls O.RefreshScalars from its own set(), so the fan-out IS wired; this is the targeted
-- path beside it.
--
-- There WAS a second of these, P:RefreshPanels, doing the same for the Panels page's editor. It is
-- gone: its one caller was settings/PanelEditor.lua's MSG.PANEL handler, which now calls the
-- library's O.RefreshPanel(ctx, false) instead — same refresher run, but the shown/hidden decision
-- and the dirty flag belong to the library rather than being hand-rolled here. Nothing else ever
-- called it.

-- The header Defaults button. It IS the global reset here -- one implementation shared with
-- `/pm resetall` (options-ui-§1) -- and since options-ui-§12 made that a PROFILE reset it is now
-- destructive: the player's panels go with it. So it goes through the CONFIRM entry point, not the
-- act: the standard puts the confirmation on the control, and a button that deleted a screen full
-- of panels on a single click would be the exact failure the fixed popup wording exists to prevent.
function P:RestoreDefaults()
  if NS.Slash and NS.Slash.ConfirmResetAll then NS.Slash:ConfirmResetAll(true) end
  P:Refresh()
end

-- ── The Skin tab (skinning-§3) ──────────────────────────────────────────────────
--
-- The General page's LAST tab, after New panels: there is no Keybindings tab here (no Bindings.xml),
-- so skinning-§3 puts it last. The library's own entry (O.AppearanceTab): the skin source, the nine
-- skins, the font and texture, the Scope, "Copy to every Ka0s addon..." and the note, drawn from
-- LibKa0s-Skin-1.0 for the owner core/SkinSetup.lua registered. `get` and `set` are that file's read
-- and write seams, so a pick lands through NS.Schema:Set like every other setting; the tab calls
-- Skin:SetChoice first, so the live repaint is the library's and the rows' onChange finds nothing
-- left to apply. Its key, "Appearance", is the group of the skipRender skin.* rows
-- (settings/Schema.lua), so the entry takes that group's place on the strip; its label is "Skin".
-- Four tabs, under the options-ui-§13 budget of eight. Built once, on the first render; on the
-- degraded path the stub's entry draws nothing, and the tab is still there.
local skinTabEntry
local function skinTab()
  if not skinTabEntry then
    skinTabEntry = O.AppearanceTab({
      owner = NS.Skin and NS.Skin.owner, get = NS.SkinChoice, set = NS.WriteSkinChoice,
    })
  end
  return skinTabEntry
end

-- ── Registration ───────────────────────────────────────────────────────────────
--
-- Four canvas pages, registered through LibKa0s-Options-1.0's page registry rather than by calling
-- Settings.RegisterCanvasLayoutSubcategory four times here. The library owns the queue, runs each
-- builder ONCE and pcalls each one SEPARATELY — so a page that raises costs only itself and is
-- reported by key, where previously one bad builder killed every page after it in the list and the
-- user saw a half-registered options tree with nothing naming the culprit.
--
-- Each body is still built LAZILY on its first OnShow, but through O.SetRenderer rather than a
-- hand-rolled `rendered` flag per page. That is not a simplification: SetRenderer also gives every
-- page the combat guard (the Blizzard AddOns sidebar reaches a panel without going through
-- /pm config, so its guard is bypassed on exactly the path a user is most likely to take mid-fight)
-- and the dirty-re-render, which the Panels page used to hand-roll and the other three did without.
function P:Register()
  if registered then return end
  if not (AceGUI and Settings and Settings.RegisterCanvasLayoutCategory
          and Settings.RegisterCanvasLayoutSubcategory) then return end
  registered = true

  -- The landing page's body lives in this file; the descriptor in settings/OptionsSetup.lua closes
  -- over a forward declaration, which this fills in.
  NS.SetBuildMain(buildMainContent)

  -- General = the addon's own settings.
  O.RegisterOptionsPage("general", "General", function(mainCategory)
    local ctx = O.CreatePanel(nil, "General", {
      pageKey = "general",
      defaultsButton = true,
      -- The library's words for the global reset, the very text Reset all settings carries; the host
      -- writes none of its own around it (options-ui-§12). No key-binding tail: no Bindings.xml.
      defaultsTooltip = O.ResetAllTooltip(),
    })
    -- This addon's own per-page state, added onto the ctx the library hands back: the open-dropdown
    -- registry (see the top of this file), and the two flags the Panels page's editor drives.
    ctx.dropdowns, ctx.rebuilders = {}, {}
    P.general = ctx

    -- Destructive: options-ui-§12 made this a PROFILE reset, and `db.profile.panels` is in the
    -- profile, so the user's panels go with it. It therefore goes through the CONFIRM entry point
    -- rather than the act, which is what keeps Blizzard's un-gated footer control safe.
    -- O.CreatePanel's OnDefault FORWARDS to this, so the footer control and the header Defaults
    -- button are one implementation rather than two. Deleting panels outright stays behind the
    -- Panels page's own confirm-gated KA0S_PANELMASTER_DELETEALL popup.
    ctx.panel.defaultsOnClick = function() P:RestoreDefaults() end

    O.SetRenderer(ctx, function(c)
      O.ClearScroll(c)
      forgetDropdowns(c)
      -- RenderSchema, not RenderRows with an explicit list: the per-page wrapper routes through the
      -- descriptor's `rowsForPage`, which is what makes that field load-bearing rather than
      -- decorative. Handing the flow engine NS.Schema.Schema directly worked identically and left
      -- `rowsForPage` dead — a mutation that emptied it changed nothing and failed no case.
      -- RenderTabbedSchema, not RenderSchema: this page's three groups are TABS now
      -- (options-ui-§13), partitioned out of the row array in declaration order. It still routes
      -- through the descriptor's `rowsForPage`, so that field stays load-bearing.
      --
      -- "Recover panels" is not drawn here any more. It is the Master controls tab's `leadButton`
      -- (settings/Schema.lua, S:InstallMaster), so the composer draws it on its own row above the
      -- reset pair and this page keys no afterGroup of its own (item 020, PAN-L03).
      --
      -- The Master controls tab's closing BUTTON PAIR -- Reset position and Reset all settings --
      -- is the composer's own `afterGroup`, handed back beside the rows and parked on NS.Schema
      -- (options-ui-§15). The GROUP NAME IS THE KEY, so it is read from the composed rows rather
      -- than written out here: a literal that disagreed with the composer would detach the hook
      -- and nothing would error -- the tab would simply lose its buttons.
      local afterGroup = {}
      if NS.Schema.MasterGroup and NS.Schema.MasterAfterGroup then
        afterGroup[NS.Schema.MasterGroup] = NS.Schema.MasterAfterGroup
      end
      --
      -- `untabbedSkipRender` (OptionsTabs minor 8): `rowsForPage` hands over the runtime's whole
      -- array, which also holds the hidden, all-skipRender `panel.*` rows (settings/PanelSchema.lua,
      -- group "Panel"). Without it that group drew an EMPTY "Panel" tab, as it did before this
      -- change; with it the strip is the three groups and the Skin tab, which claims its own
      -- all-skipRender group and so stays.
      O.RenderTabbedSchema(c, "general", afterGroup, nil, { tabs = { skinTab() }, untabbedSkipRender = true })
    end)
    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, "General")
  end)

  -- Panels = create, edit and delete the panels themselves. The page is registered and laid out
  -- here; its BODY is settings/PanelEditor.lua's, which this file only ever drives through the
  -- three calls below.
  O.RegisterOptionsPage("panels", "Panels", function(mainCategory)
    local pctx = O.CreatePanel(nil, "Panels", {
      pageKey = "panels",
      defaultsButton = true,
      defaultsTooltip = "Delete every panel. This cannot be undone.",
    })
    pctx.dropdowns, pctx.rebuilders = {}, {}
    P.panels = pctx
    NS.PanelEditor:WireBus(pctx)

    -- Defaults here = delete every panel, which IS the stock state of this page (a fresh install
    -- has none). Destructive, so it is confirm-gated — on BOTH entry points, since O.CreatePanel's
    -- OnDefault forwards the Settings window's footer control to this same closure.
    pctx.panel.defaultsOnClick = function()
      -- Refused in combat on the press and, through the FROM_SETTINGS data, on the accept
      -- (options-ui-§2, settings/Slash.lua's NS.Slash.RefusedInCombat).
      if NS.Slash.RefusedInCombat("delete", "panels") then return end
      if type(StaticPopup_Show) == "function" then
        StaticPopup_Show("KA0S_PANELMASTER_DELETEALL",
          (NS.Slash and NS.Slash.ActiveProfileName) and NS.Slash.ActiveProfileName() or "current",
          nil, NS.Slash.FROM_SETTINGS)
      else
        NS.Registry:DeleteAll()
      end
    end

    -- The editor's own two-phase build: BuildPage lays down the chrome that never changes, Rebuild
    -- repaints the list. SetRenderer re-runs this whole closure when the page is marked dirty while
    -- hidden — and marking it is the library's job now, through O.RefreshPanel. The host-owned
    -- `pctx.dirty` flag this file used to seed here is GONE: it sat one underscore away from the
    -- library's own `_dirty`, settings/PanelEditor.lua wrote it, the gate read the other one, and a
    -- profile switch left this page showing the previous profile's panels for the rest of the
    -- session. See the bus-policy comment in settings/PanelEditor.lua.
    local built = false
    O.SetRenderer(pctx, function(c)
      if not built then
        built = true
        -- One [TIMING] line for the first open (50 ms): the band, then the strip (the editor is the
        -- "Panels page fill" line a frame later, or a part of this one where the fill is at once).
        local t = NS.DebugLog:OpenTimer("Panels page", "open")
        NS.PanelEditor:BuildPage(c)
        t:Mark("band")
        -- The band and the strip now, the editor a frame later (E:FirstFill).
        NS.PanelEditor:FirstFill(c)
        t:Mark("fill")
        t:Done()
        return
      end
      NS.PanelEditor:Rebuild(c)
    end)
    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, pctx.panel, "Panels")
  end)

  -- Profiles = AceDB's own profile management, rendered into our canvas.
  --
  -- This is the ONE place AceConfigDialog is permitted (anti-patterns forbids it for content, and
  -- explicitly carves out Profiles). AceDBOptions hands back a complete, correct options table for
  -- create / switch / copy / reset / delete plus the per-character/class/realm/faction scopes —
  -- reimplementing that by hand in AceGUI would be a large pile of code whose only distinction
  -- would be its own bugs.
  --
  -- Guarded rather than assumed: both libs are OptionalDeps, and their absence means no Profiles
  -- page rather than a broken one (library-stack-§6). Returning nil from the builder is how the
  -- library is told a page opted out.
  O.RegisterOptionsPage("profiles", "Profiles", function(mainCategory)
    local AceDBOptions    = LibStub and LibStub("AceDBOptions-3.0", true)
    local AceConfig       = LibStub and LibStub("AceConfig-3.0", true)
    local AceConfigDialog = LibStub and LibStub("AceConfigDialog-3.0", true)
    if not (AceDBOptions and AceConfig and AceConfigDialog and NS.db) then return nil end

    AceConfig:RegisterOptionsTable("PanelMaster-Profiles", AceDBOptions:GetOptionsTable(NS.db))

    -- No Defaults button: profile management carries its own destructive controls, and a second
    -- "reset" meaning something different from the page's own Reset Profile would be a trap.
    local prctx = O.CreatePanel(nil, "Profiles", { pageKey = "profiles" })
    prctx.dropdowns, prctx.rebuilders = {}, {}
    P.profiles = prctx

    -- AceConfigDialog renders into any AceGUI container, so it is pointed at a group parented to
    -- our body — the widgets land inside the canvas rather than opening their own window. Guarded
    -- like every other AceGUI create on this page: a container that failed to build must leave the
    -- page inert, not raise during registration and take the whole addon's load with it.
    local container = O.AceGUI:Create("SimpleGroup")
    if container and container.frame then
      container:SetLayout("Fill")
      container.frame:SetParent(prctx.body)
      container.frame:ClearAllPoints()
      container.frame:SetPoint("TOPLEFT",     prctx.body, "TOPLEFT",      O.PADDING_X, -8)
      container.frame:SetPoint("BOTTOMRIGHT", prctx.body, "BOTTOMRIGHT", -O.PADDING_X, 8)
    end

    -- Re-opened on every show, not just the first: after a profile switch the whole options tree is
    -- stale, and AceConfigDialog reuses its existing widget tree, so this is cheap. SetRenderer only
    -- re-runs on first show and on a dirty re-render, so the page marks ITSELF dirty each time —
    -- which is the honest way to say "this page has no cached state worth keeping".
    O.SetRenderer(prctx, function(c)
      c._dirty = true
      if not (container and container.frame) then return end
      AceConfigDialog:Open("PanelMaster-Profiles", container)
      -- AceConfigDialog acquires the manager's widgets from AceGUI itself, past the Options
      -- instance's owner proxy, so the tree is painted for this addon's skin right after it is drawn
      -- (skinning-§3; nothing while the settings panel is ignored). After EVERY Open: each widget
      -- goes back to the shared pool stock when the next Open releases it.
      NS.SkinPaintAceTree(container)
    end)
    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, prctx.panel, "Profiles")
  end)

  -- Resolves AceGUI, hands it to the descriptor's onAceGUI, runs the schema validation, registers
  -- the main canvas, then drains the queue above.
  O.CreateOptionsPanel()
end

function P:Open()
  -- The combat refusal (options-ui-§2) and the open itself are the library's: it REFUSES under
  -- lockdown and never defers-and-replays, because Blizzard's category switch is protected and
  -- calling it under lockdown taints the panel for the rest of the session, while a panel that pops
  -- itself open the instant combat drops steals focus during post-pull recovery.
  if InCombatLockdown and InCombatLockdown() then return O.OpenOptionsPanel() end

  -- What the library does NOT do is explain an ABSENT category — it simply returns. Both eager
  -- registration attempts (OnInitialize's and the PLAYER_LOGIN retry's, core/PanelMaster.lua) can
  -- find no Settings API on an old client, and a command that returns silently reads as broken
  -- where a named prerequisite reads as a missing one.
  if not (Settings and Settings.OpenToCategory and registered) then
    print("settings are not available on this client, so there is no page to open")
    NS.Debug("Cfg", "open refused: no settings page on this client")
    return
  end
  O.OpenOptionsPanel()
end

-- Test seam. `registered` is a file-local written only by Register, so the branch above is
-- unreachable in a suite where registration succeeded — this drives it directly.
function P.__setCategoryIDForTest(id)
  registered = id ~= nil
end
