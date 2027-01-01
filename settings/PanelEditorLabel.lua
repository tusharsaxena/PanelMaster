local _, NS = ...

-- settings/PanelEditorLabel.lua — the Panels editor's Label tab (#2): one panel's text label.
--
-- A file of its own rather than a sixth section in settings/PanelEditorTabs.lua, which is near the
-- 1000-line band (layout-§1). The tab is drawn with that file's control makers: buildPanelEditor
-- hands them over in one table, `k`, when the Label tab is the active one, so the controls here are
-- the same makers every other tab uses, with the same refreshers on MSG.PANEL, and nothing is
-- duplicated. Either load order works: this file publishes E.__labelTab at file load and the
-- editor reads it at build time.
--
-- The tab, top to bottom:
--   Enable label           the master switch, unheaded (options-ui-§7), like Enable accent bar
--   -- Text --             the words, one line
--   -- Font --             the canonical font block (options-ui-§16), composed by O.FontGroup
--   -- Position --         the anchor point, then the X | Y offsets from it

NS.PanelEditor = NS.PanelEditor or {}
local E = NS.PanelEditor
local C = NS.Constants

-- k: { ctx, rec, group, O, acquire, attachTooltip, addRefresher, editorRow, editorSpacer, ROW_GAP,
--      heading, numberField, tokenDropdown, boolField, renderBlock, retune, bind, mediaValues,
--      SWATCH_TIP, companionTip, grayWhile, grayRows }
function E.__labelTab(k)
  local rec, ctx, O = k.rec, k.ctx, k.O

  local enableRow = k.editorRow(k.group)
  -- As on the Accent bar tab: the rows below say *Needs Enable label.* and gray while this is off
  -- (options-ui-§32), because nothing reads them then.
  k.boolField(enableRow, "Enable label", "labelEnabled",
    "Draw a line of text inside this panel, styled and placed on its own. Everything below on "
    .. "this tab applies only while this is ticked, and only once the text is not empty.")

  k.heading("Text", true)

  local textRow = k.editorRow(k.group)
  local textBox = k.acquire("EditBox")
  textBox:SetLabel("Label text")
  textBox:SetRelativeWidth(1.0)
  k.grayWhile(E.UNREAD.label, { textBox })
  -- The same focus guard the custom artwork path uses: a MSG.PANEL from anywhere else (a drag, a
  -- CLI set, another control on this tab) must not wipe text the player is still typing.
  local function applyText(live)
    local eb = textBox.editbox
    if eb and eb.HasFocus and eb:HasFocus() then return end
    textBox:SetText(live.labelText or "")
  end
  applyText(rec)
  textBox:SetCallback("OnEnterPressed", function(_, _, text)
    NS.Registry:Set(rec.id, "labelText", text)
  end)
  k.attachTooltip(textBox, "Label text", E.RowTooltip("labelText",
    "The words drawn on the panel. One line: text wider than the panel is cut short with an "
    .. "ellipsis rather than wrapped. Press Enter to apply.\n\nFrom chat, everything after the "
    .. "field name is the text, so /pm panel <name> labelText Damage Meter needs no quotes."))
  textRow:AddChild(textBox)
  k.addRefresher(ctx, rec, applyText)

  k.heading("Font", true)

  -- The canonical font block, composed: face, size, color, its class-color companion, outline and
  -- shadow, in the mandated order. fromSkin = false because a panel is the player's content and no
  -- skin restyles it (A8; owner U-23, 2026-11-20), which also drops the three skin companions.
  --
  -- The tune is structure only (no words; tests/test_options_groups.lua): the live LibSharedMedia
  -- font list, this addon's named size bounds, and the flags row's own three tokens. The composer's
  -- flag list carries Monochrome, which the batch ruled out, and stores the client's flag strings,
  -- whose "none" is the empty string nobody can type at the CLI; the label stores C.LABEL_OUTLINES.
  local fontTune = {
    labelFont     = { values = k.mediaValues("font") },
    labelFontSize = { min = C.MIN_LABEL_FONT_SIZE, max = C.MAX_LABEL_FONT_SIZE },
    labelOutline  = { values = C.LABEL_OUTLINE_LABELS, sorting = C.LABEL_OUTLINES },
  }
  E.__tunes.font = fontTune
  k.renderBlock(k.grayRows(E.UNREAD.label, k.retune(O.FontGroup({
    bind = k.bind,
    needs = "Enable label",
    fromSkin = false,   -- a panel's look is the player's content (A8; owner U-23, 2026-11-20)
    keys = { font = "labelFont", fontSize = "labelFontSize", fontColor = "labelColor",
             useClassColorFont = "labelClassColor", fontFlags = "labelOutline",
             fontShadow = "labelShadow" },
    defaults = { font = C.PANEL_TEMPLATE.labelFont, fontSize = C.PANEL_TEMPLATE.labelFontSize,
                 fontFlags = C.PANEL_TEMPLATE.labelOutline,
                 useClassColorFont = C.PANEL_TEMPLATE.labelClassColor,
                 fontShadow = C.PANEL_TEMPLATE.labelShadow },
    tooltips = {
      font              = "The face the label is drawn in, from your LibSharedMedia fonts. A font "
        .. "that is no longer installed draws in the game's standard face.",
      fontColor         = k.SWATCH_TIP,
      useClassColorFont = k.companionTip("font color"),
      fontFlags         = "An outline around each letter, which keeps the label readable over a "
        .. "busy background or artwork.",
      fontShadow        = "Draw a soft shadow behind the text, for legibility over bright art.",
    },
    classColor = { source = C.COLOR_CLASS_SOURCE.labelColor },
  }), fontTune)))

  k.heading("Position", true)

  local pointRow = k.editorRow(k.group)
  local point = k.tokenDropdown(pointRow, "Label anchor point", "labelPoint", C.POINTS,
    "The point of the label pinned to the same point of the panel, and what the offsets below are "
    .. "measured from. TOPLEFT puts the label's top left corner on the panel's and reads its text from "
    .. "the left edge.")

  k.editorSpacer(k.group, k.ROW_GAP)
  local offsetRow = k.editorRow(k.group)
  local offX = k.numberField(offsetRow, "Label X offset (px)", "labelX",
    C.MIN_LABEL_OFFSET, C.MAX_LABEL_OFFSET, 1,
    "Nudge the label horizontally from its anchor point. Positive moves it right.")
  local offY = k.numberField(offsetRow, "Label Y offset (px)", "labelY",
    C.MIN_LABEL_OFFSET, C.MAX_LABEL_OFFSET, 1,
    "Nudge the label vertically from its anchor point. Positive moves it up.")
  k.grayWhile(E.UNREAD.label, { point, offX, offY })

  k.editorSpacer(k.group, k.ROW_GAP)
end
