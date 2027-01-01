local _, NS = ...

-- settings/PanelEditorAttach.lua — the Size and position tab's Attach to a frame block (#13).
--
-- A file of its own for the reason settings/PanelEditorLabel.lua is one: settings/PanelEditorTabs.lua
-- is near the 1000-line band (layout-§1). Drawn with that file's control makers, handed over in one
-- table, `k`, so the controls here are the same makers every tab uses, with the same refreshers on
-- MSG.PANEL. Either load order works: this file publishes E.__attachSection at file load and the
-- editor reads it at build time.
--
-- The block, top to bottom:
--   Target frame           the typed global name (Enter applies; empty detaches)
--   Pick a frame | Detach  LibKa0s' frame picker, and the clear
--   (status)               attached, waiting for the frame, or not attached
--   Left | Right padding   how far each side reaches past the target's, gray while not attached
--   Top | Bottom padding
--
-- E.IsAttached answers whether the panel is attached, which the tab uses to gray out the size, the two
-- anchor points and the two offsets (and, the other way round, the paddings). The render's own resolve, not the record's name alone,
-- because a target that does not exist yet leaves the panel on exactly that manual
-- geometry, and it stays editable then.

NS.PanelEditor = NS.PanelEditor or {}
local E = NS.PanelEditor
local C = NS.Constants

--- Whether panel `id` is attached to its target: the render's own resolve (PanelAttach.Resolve),
--- asked here rather than read off the frame, because this editor's MSG.PANEL refresher and the
--- renderer's are two subscribers to one message and either may run first.
function E.IsAttached(id)
  local rec = NS.Registry:Get(id)
  if not rec then return false end
  return NS.PanelAttach.Resolve(rec, NS.Canvas and NS.Canvas:FrameFor(id)) ~= nil
end

-- The status line's words for a record: attached, waiting for its frame, or not attached.
local function statusText(live)
  local name = NS.PanelAttach.TargetName(live)
  if not name then
    return "Not attached: the panel uses the size and position below."
  end
  if E.IsAttached(live.id) then
    return ("Attached to %s: the panel is sized and placed by it, and hides while it is hidden.")
      :format(name)
  end
  local why = NS.PanelAttach.CycleReason(live, name)
  if why then return ("Not attached: %s."):format(why) end
  return ("Waiting for %s: until that frame exists, the panel uses the size and position below.")
    :format(name)
end

-- k: { ctx, rec, group, acquire, attachTooltip, addRefresher, editorRow, editorSpacer, ROW_GAP,
--      heading, numberField, makePairButton, grayWhile }
function E.__attachSection(k)
  local rec, ctx = k.rec, k.ctx
  local print = NS.Print

  k.heading("Attach to a frame")

  local nameRow = k.editorRow(k.group)
  local nameBox = k.acquire("EditBox")
  nameBox:SetLabel("Target frame")
  nameBox:SetRelativeWidth(1.0)
  -- The focus guard the label text and the custom artwork path use: a MSG.PANEL from anywhere else
  -- must not wipe a name the player is still typing.
  local function applyName(live)
    local eb = nameBox.editbox
    if eb and eb.HasFocus and eb:HasFocus() then return end
    nameBox:SetText(live.attachTo or "")
  end
  applyName(rec)
  nameBox:SetCallback("OnEnterPressed", function(_, _, text)
    local ok, why = NS.Registry:Set(rec.id, "attachTo", text)
    if not ok then
      print("error: " .. tostring(why))
      applyName(NS.Registry:Get(rec.id) or rec)
    end
  end)
  k.attachTooltip(nameBox, "Target frame", E.RowTooltip("attachTo",
    "The name of a frame for this panel to sit behind, such as ChatFrame1 or another panel's "
    .. "frame name. While that frame exists, the panel is sized and placed by it, follows it when it "
    .. "moves or resizes, and hides while it is hidden. Press Enter to apply; clear the box to "
    .. "detach.\n\nUntil the frame exists (its addon not loaded yet, or a mistyped name) the panel "
    .. "uses its own size and position, and it looks again whenever an addon loads."))
  nameRow:AddChild(nameBox)
  k.addRefresher(ctx, rec, applyName)

  k.editorSpacer(k.group, k.ROW_GAP)
  local actRow = k.editorRow(k.group)
  local pickBtn = k.makePairButton("Pick a frame", function()
    if not NS.PanelAttach.Pick(rec.id) then
      local why = NS.PanelAttach.PickRefusal()
      if why then print(why) end
    end
  end)
  k.attachTooltip(pickBtn, "Pick a frame",
    "Point at a frame on screen and left-click it to attach this panel to it. Right-click or "
    .. "Escape cancels. A frame is picked by its name, so an unnamed one offers the nearest named "
    .. "frame that holds it. Another panel can only be picked while it is unlocked, since a locked "
    .. "panel never takes the mouse; its frame name works in Target frame either way.")
  actRow:AddChild(pickBtn)
  local detachBtn = k.makePairButton("Detach", function()
    NS.Registry:Set(rec.id, "attachTo", "")
  end)
  k.attachTooltip(detachBtn, "Detach",
    "Stop following the target frame. The panel goes back to its own size and position below, "
    .. "which attaching never changed.")
  actRow:AddChild(detachBtn)
  local function applyDetach(live)
    detachBtn:SetDisabled(NS.PanelAttach.TargetName(live) == nil)
  end
  applyDetach(rec)
  k.addRefresher(ctx, rec, applyDetach)

  k.editorSpacer(k.group, k.ROW_GAP)
  local statusRow = k.editorRow(k.group)
  local status = k.acquire("Label")
  status:SetRelativeWidth(1.0)
  local function applyStatus(live) status:SetText(statusText(live)) end
  applyStatus(rec)
  statusRow:AddChild(status)
  k.addRefresher(ctx, rec, applyStatus)

  local PAD_TIP = "How far this side of the panel reaches past the same side of the target frame. "
    .. "Positive makes a margin around the frame; negative pulls the side in."
  k.editorSpacer(k.group, k.ROW_GAP)
  local padRowH = k.editorRow(k.group)
  local function pad(row, label, field)
    return k.numberField(row, label, field, C.MIN_ATTACH_PAD, C.MAX_ATTACH_PAD, 1, PAD_TIP)
  end
  local left = pad(padRowH, "Left padding (px)", "padLeft")
  local right = pad(padRowH, "Right padding (px)", "padRight")
  k.editorSpacer(k.group, k.ROW_GAP)
  local padRowV = k.editorRow(k.group)
  local top = pad(padRowV, "Top padding (px)", "padTop")
  local bottom = pad(padRowV, "Bottom padding (px)", "padBottom")
  k.grayWhile(E.UNREAD.attach, { left, right, top, bottom })
end
