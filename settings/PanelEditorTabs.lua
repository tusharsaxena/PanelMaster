local _, NS = ...

-- settings/PanelEditorTabs.lua — the Panels editor's six tabs (the Label tab's body in PanelEditorLabel.lua) and buildPanelEditor, which draws the active one.

NS.PanelEditor = NS.PanelEditor or {}
local E = NS.PanelEditor
local C = NS.Constants
local print = NS.Print   -- secret-safe, [PM]-prefixed shared printer (events-frames-taint-§8)

local AceGUI = LibStub and LibStub("AceGUI-3.0", true)

-- Every AceGUI widget this file acquires, painted for this addon's skin (skinning-§3). The handle
-- above is AceGUI itself, not the Options instance's owner proxy, so nothing else paints them:
-- NS.SkinPaintAce does (core/SkinSetup.lua), nothing while the Scope's Ignore settings panel is on
-- (a new profile's default), and the release hands each back to AceGUI's shared pool stock. The
-- Ka0sMedia_* pickers paint as a Dropdown. The ColorPicker's Blizzard frame has no painter and stays
-- stock.
local function acquire(wtype)
  local w = AceGUI:Create(wtype)
  NS.SkinPaintAce(w)
  return w
end

-- U+2026, the ending options-ui-§21 gives a button that opens a confirmation.
local ELLIPSIS = "\226\128\166"

-- ── The Panels page's editor tabs ───────────────────────────────────────────────
-- What is ON each of the editor's six tabs, for one panel: the tab names and their strip order,
-- the editor's vertical rhythm, and buildPanelEditor, which draws the active tab's controls.
--
-- Peeled out of settings/PanelEditor.lua (layout-§1, PanelMaster#47), which keeps the page: the
-- selection, the page's mutation actions, the control kit these tabs are drawn with, the strip, the
-- chrome band, the rebuilder and the bus. The page reaches this file through one call,
-- buildPanelEditor, plus the strip's two tab tables; this file reaches the page through the control
-- kit and the page's two published seams, E.__pageActions and E.__panelsByName. Each side publishes
-- its half on E and binds the other's on first use, the way both bind settings/Panel.lua's helpers,
-- so the two files may load in either order.

-- ── Helpers shared with the page ────────────────────────────────────────────────
-- Bound on first use rather than captured at load, for the reason settings/PanelEditor.lua gives:
-- settings/Panel.lua loads after both editor files, and the page's own kit may load after this one.
local attachTooltip, makePairButton, trackDropdown, BUTTON_PAIR_REL
local editorRow, editorSpacer, addRefresher
local makeMediaDropdown, makeColorPair, makeEdgeChecks
local pageAction, panelsByName

local function bindHelpers()
  pageAction, panelsByName = E.__pageActions, E.__panelsByName
  local kit = E.__controls
  if kit then
    editorRow,         editorSpacer,  addRefresher                   = kit.editorRow,
      kit.editorSpacer, kit.addRefresher
    makeMediaDropdown, makeColorPair, makeEdgeChecks                 = kit.makeMediaDropdown,
      kit.makeColorPair, kit.makeEdgeChecks
  end
  local ui = NS.Panel and NS.Panel.__ui
  if not ui then return end
  attachTooltip, makePairButton = ui.attachTooltip, ui.makePairButton
  trackDropdown, BUTTON_PAIR_REL = ui.trackDropdown, ui.BUTTON_PAIR_REL
end

-- ── The editor's tabs (options-ui-§13) ──────────────────────────────────────────
-- `General`, then the four subjects one panel's APPEARANCE is edited under, in strip order. This
-- page's content is BESPOKE -- a panel is a registry record, not a set of schema rows with paths --
-- so H.RenderTabbedSchema has nothing here to partition and the strip is drawn directly with
-- H.TabStrip, exactly as the reference implementation draws its own two bespoke pages.
--
-- Named constants rather than repeated literals, because each one is used three times -- the tab
-- button, the section it dispatches to, and the strip's order array -- and a typo in any of the
-- three is a tab that draws an empty editor.
--
-- "Background and border" is one tab: the fill and the edge are two halves of one question, and a
-- two-control tab is not a subject. The panel's opacity and its mouseover fade are not a tab at all:
-- they answer "is this panel shown, and how strongly?", the question Enable this panel answers, so
-- they sit under a *Visibility* subsection on `General` (options-ui-§21, *Shared family names*;
-- docs/settings-rework/2026-12-09 folded the old "Opacity and fade" tab into it).
--
-- `General` holds the acts on the panel WHOLE: the name box, copy-from, Enable this panel, Unlock
-- this panel, Reset panel and Delete panel, with the Visibility block between the toggles and the
-- acts. It is FIRST, and that is what makes it legal. options-ui-§14 (v2.40.0) bounds the chrome
-- band at one row -- the picker and the create box -- and lets a page's other page-wide acts sit
-- on the tab the page OPENS on, where nothing is hidden behind a click. The tab was deleted in
-- v2.38.0 under the older wording of §14 and is back because six acts stacked into the band made
-- a second page above the page.
local TAB_GENERAL  = "General"
local TAB_POSITION = "Size and position"
local TAB_SURFACE  = "Background and border"
local TAB_ACCENT   = "Accent bar"
local TAB_ARTWORK  = "Artwork"
-- The panel's text label (#2), drawn by settings/PanelEditorLabel.lua with this file's makers.
local TAB_LABEL    = "Label"

-- A word a tooltip body picks out (cause L5): the skin's gtip.emphasis with the Scope cleared, the
-- yellow it was typed as while the settings panel is ignored. Text is read at the build, and the
-- library's re-render of an open page rebuilds this editor after a skin or Scope change.
local function emphasis(text)
  return (NS.SkinPanelEscape("gtip.emphasis") or "") .. text .. "|r"
end

-- Strip order: the panel whole and whether it is shown (the tab the page opens on), where it sits,
-- the two surface tabs read together, then the artwork drawn into it, then the label drawn over
-- all of it (it sits on the top rung of the panel's ladder, C.LAYERS.LEVEL.LABEL).
local EDITOR_TABS = {
  TAB_GENERAL, TAB_POSITION, TAB_SURFACE, TAB_ACCENT, TAB_ARTWORK, TAB_LABEL,
}

-- Published for the partition case in tests/test_schema.lua, which is the only reader outside this
-- file: AceGUI is stubbed in the harness, so the strip itself is not observable and the ORDER is
-- the part a test can hold onto.
E.TABS = EDITOR_TABS

-- The slider fields whose drag paints the panel live (#5): the geometry ones, the five that move or
-- resize the frame. The other sliders (opacity, frame level, the artwork's) still commit once per
-- gesture, but show their change on release. Published for tests/test_panels_page.lua.
local PREVIEW_FIELDS = { width = true, height = true, x = true, y = true, scale = true,
  -- The four attach paddings (#13) move the panel's sides too.
  padLeft = true, padRight = true, padTop = true, padBottom = true }
E.PREVIEW_FIELDS = PREVIEW_FIELDS

-- Membership, so a stale `ctx.activeTab` -- one left over from a build before a tab was renamed --
-- heals to the first tab instead of drawing an editor with nothing in it.
local IS_EDITOR_TAB = {}
for _, name in ipairs(EDITOR_TABS) do IS_EDITOR_TAB[name] = true end

-- ── Editor layout constants ─────────────────────────────────────────────────────
-- Vertical rhythm inside the panel editor. Named, never inlined (options-ui-§8), and deliberately
-- two distinct sizes so the spacing itself communicates structure: a big gap means "new part of
-- the page", a small one "still the same thought".
--
-- The middle size came back, and with it a heading. The editor's four appearance SUBJECTS are tabs
-- and are announced by the strip -- that has not changed -- but a tab that covers more than one
-- subject has to say where one stops and the next starts (options-ui-§7), and all six do.
--
-- EDITOR_HEADING_GAP is the gap above General's unheaded acts line, the size of the library's gap
-- above a subsection heading (O.Section's `gapAbove`, which every heading below draws itself). The
-- acts take no heading (options-ui-§7, *No heading over an act*), so the space is the one thing that
-- keeps Reset panel and Delete panel from reading as members of the Visibility block above them, and
-- a row gap there would say "still the same thought".
local EDITOR_ROW_GAP     = 6    -- between rows within one subsection
local EDITOR_HEADING_GAP = 10   -- above the unheaded acts line, a subsection's distance
-- The gap between the content panel's top edge and the editor's first control.
--
-- It used to be EDITOR_ROW_GAP and could afford to be, because the editor was wrapped in a
-- titleless InlineGroup that contributed an inset of its own -- an empty title bar plus the box's
-- padding, near twenty pixels of it. That box is gone (options-ui-§14: a bounded box inside a band
-- the content panel already bounds is a border stating a boundary twice), so the gap is stated here
-- rather than inherited from a widget that happened to have one.
local EDITOR_TOP_GAP     = 16
-- `EDITOR_SELECT_GAP` and `LABEL_ROW_H` went with the same change. The first spaced the panel
-- dropdown from the editor and the second compensated that dropdown for having no label; the picker
-- is in the chrome band now, carries a label, and is not above the editor at all.

-- Why the size and position rows can be gray: the target frame decides both while it is attached (#13).
local NOT_ATTACHED = "Not read while the panel is attached to a frame."

-- One panel's editor: a single group holding the panel's geometry, layer, color and visibility
-- fields. Every control writes through NS.Registry:Set, which is the same seam the CLI and the drag
-- handler use.
local function buildPanelEditor(ctx, parent, rec)
  bindHelpers()
  -- A plain List container, NOT an InlineGroup, and the box is the point rather than the widget.
  -- The editor sits under a tab strip whose content panel already draws a boundary around the whole
  -- page, and a second bounded box inside it was a border stating a boundary the page already
  -- states (options-ui-§14, anti-pattern #72). The InlineGroup was also titleless, so it was never
  -- naming anything -- it was drawing an edge and an inset and nothing else.
  local group = acquire("SimpleGroup")
  group:SetFullWidth(true)
  group:SetLayout("List")

  editorSpacer(group, EDITOR_TOP_GAP)

  -- A subsection heading INSIDE one tab (options-ui-§7, U-05e): the library's O.Section, drawn into
  -- this releasable container through `parent` (OptionsWidgets minor 48, LibKa0s v1.130.0) rather
  -- than into the page scroll, so a rebuild still releases the editor alone. The heading, its
  -- height, its font and the spacer under it are the library's; `gapAbove` draws its 10 px top gap,
  -- the gap EDITOR_HEADING_GAP stated by hand before, for every heading but a tab's first.
  local function heading(text, gapAbove)
    NS.Helpers.Section(ctx, text, { parent = group, gapAbove = gapAbove })
  end

  -- `rel` overrides the half-row default for a slider that has no partner on its line. Passed
  -- rather than inferred, because "is this row full" is not something a widget maker can see.
  --
  -- ONE write per gesture (#5). OnValueChanged fires on every step of a drag, so it never writes:
  -- a geometry field (E.PREVIEW_FIELDS) paints the panel frame alone through NS.Canvas:Preview, with
  -- no record write and no bus traffic, and every field arms the commit debounce. The release
  -- (OnMouseUp, which the edit box's Enter also fires) commits once and disarms it. A change with no
  -- release -- a mouse-wheel nudge -- is committed by the debounce C.EDITOR_COMMIT_DELAY after the
  -- last one, which re-arms rather than commits while the left button is still down, so a drag held
  -- still mid-gesture is not cut in two. While a value is pending the MSG.PANEL refresher leaves
  -- this slider alone, so a repaint from elsewhere cannot snap it back under the player's cursor.
  local function numberField(row, label, field, minV, maxV, step, tooltip, rel)
    local s = acquire("Slider")
    s:SetLabel(label)
    s:SetRelativeWidth(rel or 0.5)
    if E.UNIT[field] == "%" then s:SetIsPercent(true) end
    -- Bounds and value are set together, every time, because the span depends on the value: see
    -- E.SliderSpan. Re-run on refresh too, or a drag that pushes x past the nominal reach would
    -- leave the slider unable to show where the panel actually is.
    local function apply(live)
      local v = tonumber(live[field]) or 0
      local lo, hi = E.SliderSpan(v, minV, maxV)
      s:SetSliderValues(lo, hi, step or 1)
      s:SetValue(v)
    end
    apply(rec)
    local pending, timer   -- the value shown but not yet stored, and its debounce handle
    local function disarm()
      if timer then NS.addon:CancelTimer(timer); timer = nil end
    end
    local function commit(v)
      disarm()
      pending = nil
      -- Through the live record: an editor rebuilt, or a panel deleted, while a commit was pending.
      if not NS.Registry:Get(rec.id) then return end
      -- A refused write sends no MSG.PANEL, so the frame would keep the preview: repaint it from
      -- the record, which is what the slider's refresher will show too.
      if not NS.Registry:Set(rec.id, field, v) and PREVIEW_FIELDS[field] then
        NS.Canvas:Render(rec.id)
      end
    end
    local function arm()
      disarm()
      local addon = NS.addon
      if not (addon and addon.ScheduleTimer) then return commit(pending) end
      timer = addon:ScheduleTimer(function()
        timer = nil
        if pending == nil then return end
        local down = _G.IsMouseButtonDown
        if down and down("LeftButton") then return arm() end
        commit(pending)
      end, C.EDITOR_COMMIT_DELAY)
    end
    s:SetCallback("OnValueChanged", function(_, _, v)
      pending = v
      if PREVIEW_FIELDS[field] then NS.Canvas:Preview(rec.id, field, v) end
      arm()
    end)
    s:SetCallback("OnMouseUp", function(_, _, v) commit(v) end)
    attachTooltip(s, label, E.RowTooltip(field, tooltip))
    row:AddChild(s)
    addRefresher(ctx, rec, function(live)
      if pending == nil then apply(live) end
    end)
    return s
  end

  local function tokenDropdown(row, label, field, tokens, tooltip)
    local dd = acquire("Dropdown")
    trackDropdown(ctx, dd)
    dd:SetLabel(label)
    dd:SetRelativeWidth(0.5)
    local list, order = {}, {}
    for i, token in ipairs(tokens) do list[token] = token; order[i] = token end
    dd:SetList(list, order)
    dd:SetValue(rec[field])
    dd:SetCallback("OnValueChanged", function(_, _, key) NS.Registry:Set(rec.id, field, key) end)
    attachTooltip(dd, label, E.RowTooltip(field, tooltip))
    row:AddChild(dd)
    addRefresher(ctx, rec, function(live) dd:SetValue(live[field]) end)
    return dd
  end

  -- A dropdown over a {value=, label=} option list — the shape C.STRATA_OPTIONS and the four
  -- C.ART_*_OPTIONS already come in.
  --
  -- Kept separate from tokenDropdown rather than folded into it, because the two answer different
  -- questions. A token dropdown SHOWS the stored token, which is right for anchor points and strata:
  -- those tokens are also what you type at the CLI, so displaying them teaches the CLI. An artwork
  -- enum stores "FIT" and has to read "Fit (contain)" — nobody should have to know the token to pick
  -- a fill mode.
  -- `width` is a relative width, defaulting to the half-row every other control uses. Only the
  -- artwork picker asks for a full row, and it needs one: its labels carry the whole derived
  -- category ("Faction -> Expansion -> 12 Midnight: Harati") and truncate to nothing at half width.
  local function optionDropdown(row, label, field, options, tooltip, width)
    local dd = acquire("Dropdown")
    trackDropdown(ctx, dd)
    dd:SetLabel(label)
    dd:SetRelativeWidth(width or 0.5)
    local list, order = {}, {}
    for i, opt in ipairs(options) do list[opt.value] = opt.label; order[i] = opt.value end
    dd:SetList(list, order)
    dd:SetValue(rec[field])
    dd:SetCallback("OnValueChanged", function(_, _, key) NS.Registry:Set(rec.id, field, key) end)
    attachTooltip(dd, label, E.RowTooltip(field, tooltip))
    row:AddChild(dd)
    addRefresher(ctx, rec, function(live) dd:SetValue(live[field]) end)
    return dd
  end

  -- A boolean switch on the record. Same two halves as everything else here: the write goes through
  -- Registry:Set, and the refresher reads the live record back.
  local function boolField(row, label, field, tooltip)
    local cb = acquire("CheckBox")
    cb:SetLabel(label)
    cb:SetRelativeWidth(0.5)
    cb:SetValue(rec[field] and true or false)
    cb:SetCallback("OnValueChanged", function(_, _, v)
      NS.Registry:Set(rec.id, field, v and true or false)
    end)
    attachTooltip(cb, label, E.RowTooltip(field, tooltip))
    row:AddChild(cb)
    addRefresher(ctx, rec, function(live) cb:SetValue(live[field] and true or false) end)
    return cb
  end

  -- Gray `widgets` while nothing reads them: `unread` is one of E.UNREAD's questions about the live
  -- record (options-ui-§32). Now, and again on every MSG.PANEL, after the refreshers the widgets' own
  -- makers registered. A grayed row keeps its value.
  local function grayWhile(unread, widgets)
    local function apply(live)
      local off = unread(live) and true or false
      for i = 1, #widgets do widgets[i]:SetDisabled(off) end
    end
    apply(rec)
    addRefresher(ctx, rec, apply)
  end
  -- The same for composed rows, through the library's own key: the row's refresher asks again.
  local function grayRows(unread, rows)
    local function off() return unread(NS.Registry:Get(rec.id) or rec) and true or false end
    for _, row in ipairs(rows) do row.disabledIf = off end
    return rows
  end

  -- ── The three canonical blocks, COMPOSED (options-ui-§16, PanelMaster#48) ──
  -- The panel's border, the accent bar and its border come from LibKa0s-Options' composers. A
  -- panel is a registry RECORD with no path, so each is composed with `bind` (OptionsCompose minor
  -- 4): rows carry the record `field` and get/set closures, are drawn straight into the editor, and
  -- never enter the schema. Resolved at build time: the library-less stub answers each composer with
  -- an empty row list, so a degraded install draws no block rather than raising (options-ui-§1).
  local O = NS.Helpers

  -- ONE bind for all three. It reads the LIVE record by id (a profile switch replaces the tables)
  -- and writes through NS.Registry:Set, like every control here. Colors are stored as { r, g, b, a }
  -- arrays and the library's codec reads named keys, so the bind converts that one row type.
  local bind = {
    get = function(field, row)
      local v = (NS.Registry:Get(rec.id) or rec)[field]
      if row.type ~= "color" then return v end
      local c = NS.Util.Color(v, C.PANEL_TEMPLATE[field])   -- junk shows the default, not white
      return { r = c[1], g = c[2], b = c[3], a = c[4] }
    end,
    set = function(field, v, row)
      if row.type == "color" and type(v) == "table" then v = { v.r, v.g, v.b, v.a } end
      NS.Registry:Set(rec.id, field, v)
    end,
  }

  -- Composed rows are plain tables, retuned so a player sees what the typed-out blocks showed:
  -- NS.Compat.MediaList's media in its own order (ordered-array `values`), the Constants ranges (a
  -- border reaches C.MAX_BORDER, 32, not 16). STRUCTURE ONLY: a tune
  -- table carries `values`, `min`, `max` and `isPercent` and never a word. This page's tooltips go to
  -- the composer as `tooltips`, keyed by canonical leaf (options-ui-§16, OptionsCompose minor 10),
  -- and tests/test_options_groups.lua holds that no tune table carries a `tooltip`.
  --
  -- The swatch's words stop before the class-color sentence: the composer appends CLASS_COLOR_NOTE
  -- to a color row's override itself, so the player still reads both.
  local SWATCH_TIP = "Sets the color and its opacity."
  local function companionTip(what)
    return "Use your class color for " .. what .. ". The opacity from the color picker still "
      .. "applies \226\128\148 a class color at low opacity looks just as washed out as any other."
  end
  local function mediaValues(kind)
    return function()
      local out = {}
      for i, name in ipairs(NS.Compat.MediaList(kind)) do out[i] = { value = name, text = name } end
      return out
    end
  end
  local function retune(rows, tune)
    for _, row in ipairs(rows) do
      for k, v in pairs(tune[row.field] or {}) do row[k] = v end
    end
    return rows
  end
  -- Both border blocks share everything but their fields: the media list and the range here, and
  -- the four tooltips (two of them naming the outline) through borderTips.
  local function borderTune(f)
    return {
      [f.style] = { values = mediaValues("border") },
      [f.size]  = { min = C.MIN_BORDER, max = C.MAX_BORDER },
    }
  end
  local function borderTips(styleTip, sizeTip)
    return { borderStyle = styleTip, borderSize = sizeTip, borderColor = SWATCH_TIP,
             useClassColorBorder = companionTip("border color") }
  end
  -- Published for tests/test_options_groups.lua: the editor's tune tables, as built, so the case can
  -- hold that none carries a word (APPROVAL amendment 4 of docs/settings-rework/2026-12-09).
  E.__tunes = {}
  local function borderKeys(f)
    return { borderStyle = f.style, borderSize = f.size, borderColor = f.color,
             useClassColorBorder = f.flag }
  end
  -- What a new panel opens on, for the default the library says in each composed row's tooltip
  -- (LibKa0s v1.148.0, LibKa0s#168): the composer's own defaults are the skin's, not a panel's.
  local function borderDefaults(f)
    return { borderStyle = C.PANEL_TEMPLATE[f.style], borderSize = C.PANEL_TEMPLATE[f.size],
             useClassColorBorder = C.PANEL_TEMPLATE[f.flag] }
  end

  -- Two controls to a line IS the canonical layout (rows 1 and 3 carry startsLine). O.RenderField is
  -- settings/Panel.lua's wrap (dropdowns join the scroll-close registry), and its makers push their
  -- refreshers onto ctx.refreshers, the list MSG.PANEL runs.
  local function renderBlock(rows)
    for i = 1, #rows, 2 do
      if i > 1 then editorSpacer(group, EDITOR_ROW_GAP) end
      local line = editorRow(group)
      O.RenderField(ctx, rows[i], line, 0.5)
      if rows[i + 1] then O.RenderField(ctx, rows[i + 1], line, 0.5) end
    end
  end

  -- ── The tabs ──
  -- One function per tab, dispatched on ctx.activeTab below. The strip IS the heading, so
  -- no section draws one of its own any more; and only the active tab is built, which is
  -- why every control registers its refresher from inside its own section rather than
  -- from the top of this function.
  local sections = {}

  -- What the panel IS, whether it is shown, and what can be done to it whole. The six identity
  -- controls and acts were three rows of chrome above the strip until v2.40.0 of the standard let
  -- them come here; the three Visibility controls were a tab of their own until
  -- docs/settings-rework/2026-12-09.
  --
  -- Rows of TWO rather than one row of four: the acts were quarter-width in the band, which put two
  -- checkboxes and two buttons on one line at a size that made none of them scannable -- reported
  -- from the game as "hard to parse", and it was. A pair per row is the same shape every other row on
  -- this page uses.
  --
  -- TWO SUBJECTS, TWO HEADINGS (options-ui-§7). The identity block is not a single leading master
  -- switch, so once Visibility arrives it cannot sit unheaded either. It is *Panel*, the band
  -- picker's own noun, which does not restate the tab's *General*. Both through the library's
  -- O.Section, drawn into this releasable container (`heading` above; LibKa0s v1.130.0, G-38 of
  -- Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH).
  --
  -- No re-pointing: unlike the band, this tab is rebuilt on every selection change, so each control
  -- is created against the current record and reads it directly. The controls a write elsewhere can
  -- change (Enable this panel, Unlock this panel and the Visibility block) also register refreshers.
  sections[TAB_GENERAL] = function()
    heading("Panel")

    local identityRow = editorRow(group)

    -- Renaming changes the selector entry and every label the panel appears under, so it is
    -- structural (the frame name is NOT affected -- it is stamped at create) and R:Rename
    -- broadcasts MSG.PANELS, which rebuilds this tab. Nothing below the rename call may touch
    -- `widget` on the success path, because the rebuild releases it.
    local nameBox = acquire("EditBox")
    nameBox:SetLabel("Panel name")
    nameBox:SetRelativeWidth(0.5)
    nameBox:SetText(rec.name or "")
    nameBox:SetCallback("OnEnterPressed", function(widget, _, text)
      pageAction.rename(widget, rec, text)
    end)
    -- The frame name lives in the TOOLTIP rather than as a second label. It is reference
    -- information you need once, when anchoring something else to this panel.
    attachTooltip(nameBox, "Panel name",
      ("Rename this panel. Frame name: %s\n\nOther addons and WeakAuras can anchor "
       .. "to this frame by name. It is fixed when the panel is created and does not change when "
       .. "you rename the panel, so anything anchored to it keeps working.")
        :format(emphasis(NS.Registry.FrameName(rec))))
    identityRow:AddChild(nameBox)

    -- Copy every setting from another panel but its identity and its position -- see
    -- Registry.CopyFrom, whose COPY_EXCLUDED is exactly id, name, frameName, point, relPoint, x and
    -- y -- so the panel takes on the other's look without moving on top of it. The tooltip names
    -- what that includes (layer, scale, fade and the enabled state as well as the look), because a
    -- copy that changes more than its words promise is the surprise options-ui-§21 forbids.
    --
    -- Deliberately VALUELESS: this is an ACTION, not a stored setting. Showing a "current" entry
    -- would imply an ongoing link between the two panels, when the copy is a one-off.
    local others, order = {}, {}
    for _, other in ipairs(panelsByName()) do
      if other.id ~= rec.id then
        others[other.id] = other.name
        order[#order + 1] = other.id
      end
    end
    local copyFrom = acquire("Dropdown")
    copyFrom:SetLabel("Copy settings from panel")
    copyFrom:SetRelativeWidth(0.5)
    copyFrom:SetList(others, order)
    copyFrom:SetValue(nil)
    copyFrom:SetDisabled(#order == 0)
    copyFrom:SetCallback("OnValueChanged", function(widget, _, sourceID)
      pageAction.copyFrom(widget, rec, sourceID)
    end)
    trackDropdown(ctx, copyFrom)
    attachTooltip(copyFrom, "Copy settings from panel",
      #order == 0
        and "Make another panel first, then you can copy its settings onto this one."
        or ("Copy everything from another panel except its name and its position (anchor and "
            .. "offsets): size and scale, layer, visibility, opacity and fade, background, border, accent "
            .. "bar, artwork, label, and whether it is enabled. This panel stays where it is."))
    identityRow:AddChild(copyFrom)

    local toggleRow = editorRow(group)

    local enabled = acquire("CheckBox")
    enabled:SetLabel("Enable this panel")
    enabled:SetRelativeWidth(0.5)
    -- `~= false`, not truthiness: a record that predates the field is enabled.
    enabled:SetValue(rec.enabled ~= false)
    enabled:SetCallback("OnValueChanged", function(_, _, v)
      NS.Registry:Set(rec.id, "enabled", v and true or false)
    end)
    attachTooltip(enabled, "Enable this panel",
      E.RowTooltip("enabled", "Draw this panel. Unticking hides it without deleting it."))
    toggleRow:AddChild(enabled)
    -- The one control here that wants the scalar tier: `/pm panel <name> enabled false`, a Reset
    -- and a CopyFrom all broadcast MSG.PANEL without rebuilding, and the checkbox has to follow.
    addRefresher(ctx, rec, function(live) enabled:SetValue(live.enabled ~= false) end)

    -- Per-panel unlock. The global unlock is all-or-nothing; this one puts a drag handle on just
    -- the panel being edited, which is what you want with a dozen of them on screen.
    -- Session state no MSG.PANEL describes: its refresher is driven by NS.PanelEditor:RefreshUnlock.
    local unlocked = acquire("CheckBox")
    unlocked:SetLabel("Unlock this panel")
    unlocked:SetRelativeWidth(0.5)
    unlocked:SetValue(NS.Unlock:IsPanelUnlocked(rec.id) and true or false)
    unlocked:SetDisabled(NS.State.unlocked == true)
    addRefresher(ctx, rec, function()
      unlocked:SetValue(NS.Unlock:IsPanelUnlocked(rec.id) and true or false)
      unlocked:SetDisabled(NS.State.unlocked == true)
    end)
    unlocked:SetCallback("OnValueChanged", function(widget, _, v)
      local result = NS.Unlock:SetPanelUnlocked(rec.id, v and true or false)
      -- nil means the unlock was deferred to the end of combat, so the box goes back to unticked
      -- rather than claiming a state the panel is not in.
      if result == nil then widget:SetValue(false) end
    end)
    attachTooltip(unlocked, "Unlock this panel",
      -- Session state, so no template field holds its default: it starts off at every load.
      E.RowTooltip("unlocked", "Give just this panel a drag handle and a name label, so it can be moved. "
        .. "Session-only \226\128\148 always locked again after a reload. Grayed out while Lock "
        .. "frame is unticked \226\128\148 every panel is already unlocked.", false))
    toggleRow:AddChild(unlocked)

    heading("Visibility", true)

    -- The switch leads what it governs (docs/settings/2026-12-30, D-7): Fade unless hovered, then the
    -- faded opacity on its own line, which is gray while the switch is off. The two opacities shared
    -- a line before, with the switch under them; that put the switch after a row that did nothing
    -- until it was ticked.
    --
    -- "Panel opacity", not "Background opacity". It is the FRAME's alpha, so it fades the border,
    -- the accent bars and the artwork as well as the fill, and it multiplies with the alpha already
    -- carried by each color. It is also the value the mouseover fade rises to — which is why it
    -- cannot simply be folded into the background color's alpha, however much the two look alike.
    -- Master opacity on the General page multiplies it in turn, and its tooltip says so
    -- (options-ui-§21, *Rows a Master row multiplies*).
    --
    -- Panel visibility leads the block: whether the panel shows at all comes before how strongly. Its
    -- words and values are General visibility's, without Never (options-ui-§21, *Shared family names*).
    local opacityRow = editorRow(group)
    optionDropdown(opacityRow, "Panel visibility", "visibility", C.PANEL_VISIBILITY_OPTIONS,
      "When this panel is shown. General visibility on the General page > Master controls still applies "
      .. "to every panel.")
    numberField(opacityRow, "Panel opacity", "alpha", 0, 1, 0.05,
      "How visible the whole panel is: background, border, accent bars and artwork together. "
      .. "Multiplies with the opacity set in each color. This is also the opacity a mouseover panel "
      .. "fades up to.")

    editorSpacer(group, EDITOR_ROW_GAP)
    local mouseoverRow = editorRow(group)
    boolField(mouseoverRow, "Fade unless hovered", "mouseover",
      "Keep the panel faded until the cursor is over it. The panel still never takes your clicks.")
    local fadedOpacity = numberField(mouseoverRow, "Faded opacity", "mouseoverAlpha", 0, 1, 0.05,
      "How visible the panel is while the cursor is elsewhere. 0% hides it completely.")

    -- "Hover", so neither reads as the General page's Fade-in and Fade-out duration, which time a panel
    -- showing and hiding altogether (D-3).
    editorSpacer(group, EDITOR_ROW_GAP)
    local fadeRow = editorRow(group)
    local lo, hi, step = C.MIN_MOUSEOVER_FADE, C.MAX_MOUSEOVER_FADE, C.MOUSEOVER_FADE_STEP
    grayWhile(E.UNREAD.fade, { fadedOpacity,
      numberField(fadeRow, "Hover fade-in duration (seconds)", "mouseoverFadeIn", lo, hi, step,
        "How long the panel takes to fade in once the cursor is over it. 0 shows it at once."),
      numberField(fadeRow, "Hover fade-out duration (seconds)", "mouseoverFadeOut", lo, hi, step,
        "How long the panel takes to fade out once the cursor leaves. 0 fades it at once."),
    })

    -- The acts close the tab, unheaded, after a subsection-sized gap (see EDITOR_HEADING_GAP).
    editorSpacer(group, EDITOR_HEADING_GAP)
    local actionRow = editorRow(group)

    -- The acts name their object (options-ui-§21: *Reset <noun>*, *Delete <noun>*), and both end
    -- in "…" because both open a confirmation first. Delete stays last on its line.
    local RESET_LABEL, DELETE_LABEL = "Reset panel" .. ELLIPSIS, "Delete panel" .. ELLIPSIS
    local resetBtn = makePairButton(RESET_LABEL, function() pageAction.reset(rec) end)
    attachTooltip(resetBtn, RESET_LABEL,
      "Put this panel back to how a new one starts \226\128\148 size, position, textures, colors "
      .. "and all. Its name is kept, so anything anchored to it stays anchored. Asks first. "
      .. "New panels start at the size, layer and opacity set on the General page > New panels.")
    actionRow:AddChild(resetBtn)

    local deleteBtn = makePairButton(DELETE_LABEL, function() pageAction.delete(rec) end)
    attachTooltip(deleteBtn, DELETE_LABEL, "Remove this panel. Asks first; this cannot be undone.")
    actionRow:AddChild(deleteBtn)
  end

  -- How big the panel is, where it sits, and which layer it draws in: three subjects, so three
  -- headings (options-ui-§7), in the order every Size and position tab in the collection uses.
  sections[TAB_POSITION] = function()
    -- Attach to a frame (#13) FIRST: while the panel is attached it decides the size and the
    -- position below, which gray out (E.UNREAD.geometry) and stay as the fallback. Drawn by
    -- settings/PanelEditorAttach.lua with this function's makers.
    E.__attachSection({
      ctx = ctx, rec = rec, group = group, acquire = acquire,
      attachTooltip = attachTooltip, addRefresher = addRefresher,
      editorRow = editorRow, editorSpacer = editorSpacer, ROW_GAP = EDITOR_ROW_GAP,
      heading = heading, numberField = numberField, makePairButton = makePairButton,
      grayWhile = grayWhile,
    })
    local geometry = {}
    local function geo(w) geometry[#geometry + 1] = w; return w end

    heading("Size", true)

    local sizeRow = editorRow(group)
    -- Each geometry tooltip says why the row can be gray (options-ui-§32).
    geo(numberField(sizeRow, "Width (px)", "width", C.MIN_SIZE, C.MAX_SIZE, 1,
      "Width of the panel, in pixels. " .. NOT_ATTACHED))
    geo(numberField(sizeRow, "Height (px)", "height", C.MIN_SIZE, C.MAX_SIZE, 1,
      "Height of the panel, in pixels. " .. NOT_ATTACHED))

    editorSpacer(group, EDITOR_ROW_GAP)
    -- Full width, spanning both columns, directly under the Width and Height its tooltip contrasts
    -- it with. Scale is the one control on this tab that acts on everything the panel draws at once
    -- -- width, height, border, accent bars and artwork together -- so pairing it with any single
    -- neighbor would imply a relationship it does not have. It still sits directly above the
    -- Position block its "nudge the offsets afterwards" advice points to.
    local scaleRow = editorRow(group)
    numberField(scaleRow, "Panel scale", "scale",
      C.MIN_PANEL_SCALE, C.MAX_PANEL_SCALE, 0.05,
      "Scales the whole panel \226\128\148 its size, its border, its accent bars and its artwork "
      .. "\226\128\148 as one piece.\n\nThis is not the same as changing Width and Height: those "
      .. "resize the panel and leave the border and bars at the thickness you set, while this "
      .. "magnifies all of it together, the way the game's own UI scale does.\n\nWidth and Height "
      .. "keep reading the numbers you typed; what changes is how big those turn out on screen. The "
      .. "panel is anchored in its own scaled units, so a scaled panel also moves relative to its "
      .. "anchor \226\128\148 nudge the offsets afterwards if it matters.", 1.0)

    heading("Position", true)

    -- The origin first, then the nudge from it. A panel hangs from TWO points, its own (`point`) and
    -- one of the screen's (`relPoint`), so the line holds both (options-ui-§33; docs/settings/2026-12-30,
    -- D-1). Until then there was one dropdown, named for the screen's point and writing the panel's own.
    local anchorRow = editorRow(group)
    geo(tokenDropdown(anchorRow, "Anchor point", "point", C.POINTS,
      "The point of the panel pinned to the screen. " .. NOT_ATTACHED))
    geo(tokenDropdown(anchorRow, "Screen anchor point", "relPoint", C.POINTS,
      "The point of the screen the panel is pinned to, and what the offsets below are measured from. "
      .. NOT_ATTACHED))

    editorSpacer(group, EDITOR_ROW_GAP)
    local offsetRow = editorRow(group)
    geo(numberField(offsetRow, "X offset", "x", -C.EDITOR_OFFSET_RANGE, C.EDITOR_OFFSET_RANGE, 1,
      "Horizontal offset from the anchor, in pixels. " .. NOT_ATTACHED))
    geo(numberField(offsetRow, "Y offset", "y", -C.EDITOR_OFFSET_RANGE, C.EDITOR_OFFSET_RANGE, 1,
      "Vertical offset from the anchor, in pixels. " .. NOT_ATTACHED))

    -- Grayed out while the panel is attached (#13): the target decides its size and place then, and
    -- these are kept, untouched, as what draws it once it is detached or the target goes missing.
    grayWhile(E.UNREAD.geometry, geometry)

    heading("Layer", true)

    -- Frame strata and Frame level on ONE line: one subject, read together. The level's write goes
    -- through NS.Registry:Set, the seam `/pm panel <name> level <n>` uses.
    local layerRow = editorRow(group)
    -- The library's one strata tooltip over this row's own values (frame-layering-§1).
    tokenDropdown(layerRow, "Frame strata", "strata", C.STRATA, O.StrataTooltip(C.STRATA))
    numberField(layerRow, "Frame level", "level", C.MIN_PANEL_LEVEL, C.MAX_PANEL_LEVEL, 1,
      "Orders panels that share a frame strata: a higher level draws entirely in front of a lower "
      .. "one. Panels on the same strata and level can interleave: parts of one may show through "
      .. "the other. Give overlapping panels different levels. Strata decides first; level only "
      .. "orders panels within one strata.")
  end

  -- The panel's own surface: the fill inside it and the edge around it.
  --
  -- The MERGE STAYS. It is argued for at the tab list above -- the fill and the edge are two halves
  -- of one question, and a two-control tab is not a subject -- and options-ui-§7 does not undo a
  -- deliberate merge. What it adds is that a tab holding two kinds of control says where one stops
  -- and the next starts, so each half opens with a heading.
  sections[TAB_SURFACE] = function()
    heading("Background")

    local bgRow = editorRow(group)
    makeMediaDropdown(ctx, bgRow, rec, "bgTexture", "Background texture",
      "The texture the panel is filled with. 'Solid' is a flat color; 'None' draws no fill.")

    editorSpacer(group, EDITOR_ROW_GAP)
    local bgColorRow = editorRow(group)
    -- The fill's own opacity lives in this color's alpha. Panel opacity (General tab, under
    -- Visibility) is a separate, panel-wide multiplier — see the note there.
    --
    -- The swatch and its companion and nothing else. A background is NOT a bar group
    -- (options-ui-§16), so no opacity row is invented for it here: the alpha above and the
    -- panel-wide opacity are already the two controls that decide how solid the fill is.
    makeColorPair(ctx, bgColorRow, rec, "bgColor", "Background color")

    heading("Border", true)

    -- The canonical border block, composed: style, thickness, color, companion, in the mandated
    -- order, and this addon's own offset AFTER all four, never interleaved (options-ui-§16).
    local border = { style = "borderTexture", size = "borderSize", color = "borderColor",
                     flag = "borderClassColor" }
    local tune = borderTune(border)
    E.__tunes.border = tune
    renderBlock(retune(O.BorderGroup({
      bind = bind,
      fromSkin = false,   -- a panel's look is the player's content (A8; owner U-23, 2026-11-20)
      keys = borderKeys(border),
      defaults = borderDefaults(border),
      tooltips = borderTips(
        "The edge style drawn around the panel. 'Solid' is a plain outline; 'None' removes it.",
        "Border thickness. 0 removes the border entirely."),
      classColor = { source = C.COLOR_CLASS_SOURCE.borderColor },
      extra = { { field = "borderOffset", type = "number", label = "Border offset (px)",
                  min = C.MIN_BORDER_OFFSET, max = C.MAX_BORDER_OFFSET, step = 1,
                  tooltip = E.RowTooltip("borderOffset", "How far the border sits from the panel's "
                    .. "edge. Positive pushes it outward, negative pulls it inward.") } },
    }), tune))
  end

  -- The BenikUI-style strip along a panel's edges: whether there is one and along which edges
  -- first, then how its fill looks, then its own border.
  --
  -- *Enable accent bar* leads the tab UNHEADED: it is the one master switch everything below it
  -- depends on, and options-ui-§7 lets exactly one such row sit above the first subsection. Then
  -- three subjects under three headings -- Edges, Fill (the composed bar group) and Border (the
  -- composed border group) -- none restating the tab's own "Accent bar" stem. Edges keeps its
  -- heading: without it "Top / Bottom / Left / Right" have no caption, and a hand-rolled caption is
  -- anti-pattern #71.
  --
  -- The controls are named for what they are within their own subsection -- `Bar texture`, not
  -- `Accent bar texture` -- which is also what lets the bar and border blocks carry the canonical
  -- names options-ui-§16 gives them.
  sections[TAB_ACCENT] = function()
    local accentRow = editorRow(group)
    -- The rows below say *Needs Enable accent bar.* and gray while this is off (options-ui-§32): with
    -- no bar drawn, nothing on the tab is read, its swatches included.
    boolField(accentRow, "Enable accent bar", "accentEnabled",
      "Draw a thin colored strip along the panel's edges, in the style of BenikUI's panels. "
      .. "Everything below on this tab applies only while this is ticked.")

    heading("Edges", true)

    local edgeRow = editorRow(group)
    grayWhile(E.UNREAD.accent, makeEdgeChecks(ctx, edgeRow, rec))

    heading("Fill", true)

    -- The canonical bar block (options-ui-§16), composed: texture, opacity, color, companion, and
    -- this addon's own thickness and offset AFTER the mandated four rather than among them.
    --
    -- `Bar opacity` is a stored field of its own (`accentAlpha`), not a re-labeling of something
    -- that was already here. The panel-wide opacity on the General tab fades the whole
    -- frame — background, border and bars together — so it could not be this row without the
    -- mandated control meaning something different on this page from every other page in the
    -- collection. It multiplies the bar color's own alpha; modules/Canvas.lua does the composition.
    local barTune = {
      accentTexture = { values = mediaValues("statusbar") },
    }
    E.__tunes.bar = barTune
    renderBlock(grayRows(E.UNREAD.accent, retune(O.BarGroup({
      bind = bind,
      needs = "Enable accent bar",
      fromSkin = false,   -- a panel's look is the player's content (A8; owner U-23, 2026-11-20)
      keys = { barTexture = "accentTexture", barAlpha = "accentAlpha", barColor = "accentColor",
               useClassColorBar = "accentClassColor" },
      defaults = { barTexture = C.PANEL_TEMPLATE.accentTexture, barAlpha = C.PANEL_TEMPLATE.accentAlpha,
                   useClassColorBar = C.PANEL_TEMPLATE.accentClassColor },
      tooltips = {
        barTexture       = "The texture the accent bar is drawn with, from your LibSharedMedia "
          .. "status-bar textures. 'Solid' is a flat color.",
        barAlpha         = "How solid the accent bar's fill is. Multiplies with the opacity in the "
          .. "bar color below and with the panel's own opacity, so a faded panel fades its bars with "
          .. "it.",
        barColor         = SWATCH_TIP,
        useClassColorBar = companionTip("bar color"),
      },
      classColor = { source = C.COLOR_CLASS_SOURCE.accentColor },
      extra = {
        { field = "accentThickness", type = "number", label = "Bar thickness (px)",
          min = C.MIN_ACCENT_THICKNESS, max = C.MAX_ACCENT_THICKNESS, step = 1,
          tooltip = E.RowTooltip("accentThickness", "How thick the accent bar is, in pixels.") },
        { field = "accentOffset", type = "number", label = "Bar offset (px)",
          min = C.MIN_ACCENT_OFFSET, max = C.MAX_ACCENT_OFFSET, step = 1,
          tooltip = E.RowTooltip("accentOffset", "How far the bar sits from the panel's edge. Positive "
            .. "detaches it from the panel, which is the look this is modeled on; 0 sits flush; "
            .. "negative overlaps the panel.") },
      },
    }), barTune)))

    heading("Border", true)

    -- The bar's own border. The same composer, so the same canonical four in the same order as
    -- the panel's, and the two read alike — the only difference is what they outline.
    local barBorder = { style = "accentBorderTexture", size = "accentBorderSize",
                        color = "accentBorderColor", flag = "accentBorderClassColor" }
    local barBorderTune = borderTune(barBorder)
    E.__tunes.barBorder = barBorderTune
    renderBlock(grayRows(E.UNREAD.accent, retune(O.BorderGroup({
      bind = bind,
      needs = "Enable accent bar",
      fromSkin = false,   -- a panel's look is the player's content (A8; owner U-23, 2026-11-20)
      keys = borderKeys(barBorder),
      defaults = borderDefaults(barBorder),
      tooltips = borderTips(
        "The edge style drawn around the accent bar. 'None' removes it, as does a thickness of 0.",
        "Thickness of the accent bar's own border. 0 removes it entirely."),
      classColor = { source = C.COLOR_CLASS_SOURCE.accentBorderColor },
      extra = { { field = "accentBorderOffset", type = "number", label = "Border offset (px)",
                  min = C.MIN_BORDER_OFFSET, max = C.MAX_BORDER_OFFSET, step = 1,
                  tooltip = E.RowTooltip("accentBorderOffset", "How far the bar's border sits from "
                    .. "the bar. Positive pushes it outward, negative inward.") } },
    }), barBorderTune)))
  end

  -- Artwork is drawn INTO the panel the three tabs before it describe, which is why it sits
  -- after them: it is the decision you make once the panel itself looks right.
  sections[TAB_ARTWORK] = function()
    -- The dropdowns are all label-carrying option lists rather than raw tokens — see optionDropdown.
    --
    -- The longest tab on the page, and four subjects deep: which image, where it sits, which way
    -- it faces, and how its color blends. options-ui-§7 wants a heading per subject: Image, Layout,
    -- Orientation, then Color and blending (item 020: the old "Appearance" named nothing on a tab
    -- that is all appearance, and Draw layer moved up beside the anchor point, where stacking
    -- belongs with placement).
    --
    -- Everything under *Artwork* grays while it is None, and the scale and the placement rows while the
    -- chosen fill ignores them (E.UNREAD; docs/settings/2026-12-30, D-11). One group per question.
    local whole, sized, placed = {}, {}, {}
    local function art(w) whole[#whole + 1] = w; return w end
    heading("Image")

    -- Full width. Catalog labels carry their whole derived category, so a row reads
    -- "Faction -> Expansion -> 12 Midnight: Harati" — half a row truncates that to uselessness.
    local artRow = editorRow(group)

    -- Built from Artwork.List() rather than from the catalog, because that function already places
    -- the two reserved entries where they were agreed to go ("None" first, "Custom path" last) and
    -- prefixes each catalog row with its category. Rebuilt per editor build for the same reason the
    -- media lists are: an art pack appending to the catalog may well have loaded after this addon.
    local artOptions = {}
    for i, entry in ipairs(NS.Artwork.List()) do
      artOptions[i] = { value = entry.id, label = entry.label }
    end
    optionDropdown(artRow, "Artwork", "artTexture", artOptions,
      "The image drawn inside this panel. 'None' draws nothing at all, which is what every panel "
      .. "starts as. 'Custom path\226\128\166' uses the file you name below instead of a bundled "
      .. "piece.", 1.0)

    editorSpacer(group, EDITOR_ROW_GAP)
    -- Half a row each, sharing the line with Fit to artwork. The path box was full width once, on the
    -- reasoning that a texture path is long — which is true, and it still scrolls horizontally when it
    -- has to. Pairing them costs the box some visible characters and buys the button a home beside the
    -- other artwork controls rather than a row of its own with empty space next to it.
    local artPathRow = editorRow(group)
    local pathBox = acquire("EditBox")
    pathBox:SetLabel("Custom texture path")
    pathBox:SetRelativeWidth(BUTTON_PAIR_REL)
    local function applyArtPath(live)
      -- The disabled state is pushed unconditionally: it tracks artTexture, and a stale one would let
      -- you type into a box whose contents nothing reads.
      pathBox:SetDisabled(E.UNREAD.artPath(live))
      -- The TEXT is not, while the box has focus. This is the one control in the editor holding a
      -- half-typed value, and a MSG.PANEL from somewhere else entirely — a drag, a `/pm panel set`,
      -- another field in this very editor — would otherwise wipe the path mid-keystroke. The rename
      -- box solves the same problem by having no refresher at all; this one cannot, because it has a
      -- disabled state to keep honest.
      local eb = pathBox.editbox
      if eb and eb.HasFocus and eb:HasFocus() then return end
      pathBox:SetText(live.artCustomPath or "")
    end
    applyArtPath(rec)
    pathBox:SetCallback("OnEnterPressed", function(_, _, text)
      NS.Registry:Set(rec.id, "artCustomPath", text)
    end)
    attachTooltip(pathBox, "Custom texture path", E.RowTooltip("artCustomPath",
      "A texture file of your own, given as a full path \226\128\148 either one of the game's own, "
      .. "like " .. emphasis("Interface\\DialogFrame\\UI-DialogBox-Gold-Dragon") .. ", or your own, like "
      .. emphasis("Interface\\AddOns\\MyAddon\\art\\logo.tga") .. ". Only used while Artwork is set "
      .. "to 'Custom path\226\128\166'.\n\nWoW loads TGA and BLP files whose width and height are "
      .. "both powers of two. Anything else draws as a green square or as nothing, with no error."))
    artPathRow:AddChild(pathBox)
    addRefresher(ctx, rec, applyArtPath)

    -- A BUTTON rather than a checkbox, because fitting a panel to its art is something you do once,
    -- not a mode you leave running. As a stored flag it reshaped the panel on every width change and
    -- overwrote a height typed by hand, which is why it shipped off by default and why `height` needed
    -- an explicit carve-out to stop the two fighting. Pressed once, the height is an ordinary field
    -- again and stays where it is put.
    local fitBtn = makePairButton("Fit to artwork", function()
      local ok, w, h = NS.Registry:FitToArtwork(rec.id)
      -- Said out loud either way. The two failures — no artwork, or art that is not installed — look
      -- identical to a silent no-op, and a button that does nothing without saying why reads as
      -- broken. On failure the second return is the reason, not a width.
      if ok then
        print(("fitted '%s' to its artwork (%dx%d)."):format(rec.name, w, h))
      else
        print(w)
      end
    end)
    art(fitBtn)
    attachTooltip(fitBtn, "Fit to artwork",
      "Overwrites this panel's Width and Height (Panels > Size and position) with the artwork's "
      .. emphasis("exact pixel size") .. ".\n\nA bundled piece is "
      .. "1024x1024 and gives a square panel that big; a three-section Sunn bar is 1536x256 and gives "
      .. "a long thin one. A composed bar uses the size of the WHOLE bar, not one section.\n\nOnly "
      .. "when you press this \226\128\148 nothing resizes on its own. Very large art gives a very "
      .. "large panel, so drag it back to a size you want afterwards; press this again any time to "
      .. "return to the artwork's own size.")
    artPathRow:AddChild(fitBtn)

    heading("Layout", true)

    -- Sizing pair first (each one's tooltip names the other), then where the art sits with the
    -- draw layer beside it -- a stacking choice, so it belongs with placement -- and then the
    -- offsets, directly under the position they are measured from.
    local artFillRow = editorRow(group)
    art(optionDropdown(artFillRow, "Fill", "artFill", C.ART_FILL_OPTIONS,
      "How the image is sized inside the panel.\n\n"
      .. emphasis("Native size") .. " draws it at its authored pixel size, aspect intact.\n"
      .. emphasis("Stretch") .. " matches the panel exactly and distorts the aspect to do it.\n"
      .. emphasis("Fill (crop)") .. " covers the panel with the aspect intact, cropping whatever "
      .. "overflows.\n"
      .. emphasis("Fit (contain)") .. " shows the whole image with the aspect intact, leaving space on "
      .. "two sides.\n"
      .. emphasis("Tile") .. " repeats it at native size across the panel.\n\n"
      .. "Stretch ignores Artwork scale \226\128\148 a scaled stretch is really Fill or Native size."))
    sized[1] = numberField(artFillRow, "Artwork scale", "artScale", C.MIN_ART_SCALE, C.MAX_ART_SCALE, 0.05,
      "Size multiplier for the artwork.\n\nIgnored entirely by Stretch, which always matches the "
      .. "panel exactly. Under Fill and Tile the art still covers the panel, so this changes what you "
      .. "SEE rather than how big the art is drawn: above 1 Fill crops tighter (it zooms in) and Tile "
      .. "lays down fewer, larger copies.")

    editorSpacer(group, EDITOR_ROW_GAP)
    local artPointRow = editorRow(group)
    placed[1] = tokenDropdown(artPointRow, "Artwork anchor point", "artPoint", C.POINTS,
      "The point of the artwork pinned to the same point of the panel, and what the offsets below are "
      .. "measured from.\n\nIgnored by Stretch, Fill and Tile: those three cover the panel exactly, so there "
      .. "is nowhere for the art to move to.")
    art(optionDropdown(artPointRow, "Draw layer", "artLayer", C.ART_LAYER_OPTIONS,
      "Where the artwork sits in the panel's stack.\n\n"
      .. emphasis("Behind background") .. " puts it under the fill, so it only shows through a "
      .. "background that is transparent or partly so \226\128\148 with a solid background it is "
      .. "invisible.\n"
      .. emphasis("Above background") .. " is the default: over the fill, under the border and accent "
      .. "bar.\n"
      .. emphasis("Above border and accent") .. " draws it over everything, which is what a logo wants."))

    editorSpacer(group, EDITOR_ROW_GAP)
    local artOffsetRow = editorRow(group)
    -- The same span as the panel's own X/Y, and for the same reason: C.EDITOR_OFFSET_RANGE is a
    -- reach, not a clamp, and E.SliderSpan widens it to whatever the record actually holds.
    placed[2] = numberField(artOffsetRow, "Artwork X offset (px)", "artX",
      -C.EDITOR_OFFSET_RANGE, C.EDITOR_OFFSET_RANGE, 1,
      "Nudge the art horizontally from its anchor point. Ignored by Stretch, Fill and Tile, which "
      .. "have no room to move in.")
    placed[3] = numberField(artOffsetRow, "Artwork Y offset (px)", "artY",
      -C.EDITOR_OFFSET_RANGE, C.EDITOR_OFFSET_RANGE, 1,
      "Nudge the art vertically from its anchor point. Ignored by Stretch, Fill and Tile, which "
      .. "have no room to move in.")

    heading("Orientation", true)

    -- Rotation and the two flips are one subject: the flips apply before the turn, so the three
    -- are read together. Rotation alone on its line, the flips paired below it.
    local artRotationRow = editorRow(group)
    art(optionDropdown(artRotationRow, "Rotation", "artRotation", C.ART_ROTATION_OPTIONS,
      "Turn the artwork. Quarter turns only: those are an exact swap of the texture's corners, with "
      .. "no blurring and no smeared edges. An arbitrary angle cannot be drawn that cleanly on a "
      .. "cropped image, so it is not offered."))

    editorSpacer(group, EDITOR_ROW_GAP)
    local artFlipRow = editorRow(group)
    art(boolField(artFlipRow, "Flip horizontal", "artFlipH",
      "Mirror the artwork left to right. Applied BEFORE the rotation, so flipping and then turning "
      .. "is not the same result as turning and then flipping."))
    art(boolField(artFlipRow, "Flip vertical", "artFlipV",
      "Mirror the artwork top to bottom. Applied before the rotation, like the horizontal flip."))

    heading("Color and blending", true)

    local artOpacityRow = editorRow(group)
    art(numberField(artOpacityRow, "Artwork opacity", "artAlpha", 0, 1, 0.05,
      "How visible the artwork is. Multiplies with the opacity in the artwork color AND with the "
      .. "panel's own opacity, so a faded panel fades its art with it."))
    art(optionDropdown(artOpacityRow, "Blend mode", "artBlend", C.ART_BLEND_OPTIONS,
      "How the artwork's pixels combine with what is behind them.\n\n"
      .. emphasis("Normal") .. " paints over the panel, obeying the image's transparency.\n"
      .. emphasis("Glow") .. " ADDS the artwork's light to the panel instead: it can only brighten, "
      .. "never darken, and reads as a lit emblem. Strongest over a dark panel."))

    editorSpacer(group, EDITOR_ROW_GAP)
    -- The color pair gets a row to ITSELF, because makeColorPair emits TWO half-width widgets — the
    -- swatch and its Class color companion. Sharing the row with anything else puts three half-width
    -- controls on one line and the third wraps under, which is exactly how it looked in game.
    --
    -- The pair is also unconditional now. It used to exist only while the selected art was "tintable",
    -- so it appeared and vanished as you paged the dropdown and shoved every row below it up and down.
    -- Every piece takes a tint, and the default tint is white, so the control is always honest.
    local artColorRow = editorRow(group)
    local swatch, classCheck = makeColorPair(ctx, artColorRow, rec, "artColor", "Artwork color")
    art(swatch)
    art(classCheck)

    editorSpacer(group, EDITOR_ROW_GAP)
    -- Desaturate directly under the color it pre-conditions (its tooltip says why).
    local artToneRow = editorRow(group)
    art(boolField(artToneRow, "Desaturate", "artDesaturate",
      "Drains the color out of the artwork before the tint is applied.\n\nThis is what makes "
      .. emphasis("Artwork color") .. " work properly on full-color art: tinting a gold-and-crimson crest "
      .. "blue only drags every hue toward blue and muddies it, but draining it to grayscale first "
      .. "means the tint comes back as a clean blue."))

    editorSpacer(group, EDITOR_ROW_GAP)
    grayWhile(E.UNREAD.artwork, whole)
    grayWhile(E.UNREAD.artScale, sized)
    grayWhile(E.UNREAD.artPlace, placed)
  end

  -- The text label (#2): its own file, drawn with this function's makers, handed over in one table.
  sections[TAB_LABEL] = function()
    E.__labelTab({
      ctx = ctx, rec = rec, group = group, O = O, acquire = acquire,
      attachTooltip = attachTooltip, addRefresher = addRefresher,
      editorRow = editorRow, editorSpacer = editorSpacer, ROW_GAP = EDITOR_ROW_GAP,
      heading = heading, numberField = numberField, tokenDropdown = tokenDropdown,
      boolField = boolField, renderBlock = renderBlock, retune = retune, bind = bind,
      mediaValues = mediaValues, SWATCH_TIP = SWATCH_TIP, companionTip = companionTip,
      grayWhile = grayWhile, grayRows = grayRows,
    })
  end

  -- A stale pointer heals to the first tab rather than leaving the editor blank, the same
  -- way the library's own RenderTabbedSchema heals one. Cheap on every build, and the
  -- alternative is a page that shows nothing until the user clicks something.
  --
  -- Keyed off EDITOR_TABS[1], which is the same expression drawTabStrip heals `ctx.activeTab`
  -- with. It used to name TAB_GENERAL, and that constant is gone; naming a different one here
  -- would put the rule in two places and let the fallback and the strip disagree about which tab
  -- is first.
  local build = sections[ctx.activeTab] or sections[EDITOR_TABS[1]]
  build()

  parent:AddChild(group)
  -- Answered so the page can keep this body when a tab click leaves it (settings/PanelEditor.lua).
  return group
end

-- ── What the page drives this file with ─────────────────────────────────────────
-- The strip's order and membership tables (settings/PanelEditor.lua's drawTabStrip heals
-- `ctx.activeTab` with them) and the editor itself. EDITOR_TABS is also E.TABS, above.
E.__editorTabs = {
  EDITOR_TABS      = EDITOR_TABS,
  IS_EDITOR_TAB    = IS_EDITOR_TAB,
  buildPanelEditor = buildPanelEditor,
}
