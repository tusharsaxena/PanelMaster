local _, NS = ...
NS.Unlock = NS.Unlock or {}
local U = NS.Unlock
local C = NS.Constants
local Util = NS.Util
local print = NS.Print   -- secret-safe, [PM]-prefixed shared printer (events-frames-taint-§8)

-- Unlock mode: how a panel becomes visible and grabbable. It is also this addon's test mode
-- (options-ui-§15): unlocking shows every panel, disabled ones included, with its outline and name,
-- so Lock frame is the switch and there is no separate preview.
--
-- A locked panel is deliberately inert scenery — mouse-transparent, unlabeled, often nearly
-- invisible. That is the product, and it is also why it needs an explicit editing mode: you cannot
-- drag what does not take the mouse, and you cannot tell two dark rectangles apart without labels.

-- Unlock requests deferred because they arrived during combat. Replayed from PLAYER_REGEN_ENABLED
-- (core/PanelMaster.lua). `pendingUnlock` is the global one; `pendingPanels` holds per-panel ids.
local pendingUnlock = false
local pendingPanels = {}

-- How many of this addon's own confirmation popups are showing (settings/Slash.lua's four
-- StaticPopupDialogs). A count, not a flag, because two can be up at once; see U:PopupShown.
local popupsUp = 0

-- How many U:Quietly calls are running; SetUnlocked's empty-profile line holds while it is above 0.
local quiet = 0

-- The per-panel lock line's arguments, built only once NS.DebugBuild is past the gate. A plain
-- function taking (id, on) rather than a closure over them: a closure would be created on every
-- per-panel lock change whether or not logging is on, which is the scan this defers.
local function panelName(id)
  local rec = NS.Registry:Get(id)
  return rec and rec.name or id
end

local function describeLock(id, on)
  return panelName(id), on and "unlocked" or "locked"
end

-- Is the addon stood down? Asked by both combat gates, which apply an unlock at once rather than
-- hold it while the answer is yes: a stood-down addon has no frames to hand the player and no
-- PLAYER_REGEN_ENABLED to replay a hold from, so a held request could only fire at some LATER combat
-- exit after a re-enable. Either source counts -- the master switch, or any hold on the latch (the
-- `perf` one included) -- and both are read at call time, because the latch is built after this file.
local function addonDown()
  if NS.IsAddonEnabled and not NS.IsAddonEnabled() then return true end
  return NS.Lifecycle ~= nil and NS.Lifecycle.IsDown ~= nil and NS.Lifecycle:IsDown() == true
end

-- ── Snap ────────────────────────────────────────────────────────────────────────

-- PURE: a dragged position → the position that is actually stored. The whole of the drag maths lives
-- here so it is unit-testable without a frame, and so the CLI and the drag handler can never round
-- differently.
function U.SnapPosition(x, y, settings)
  settings = settings or {}
  if not settings.snapToGrid then
    return Util.Round(x), Util.Round(y)
  end
  local grid = Util.Clamp(settings.gridSize, C.MIN_GRID, C.MAX_GRID, 1)
  return Util.Snap(x, grid), Util.Snap(y, grid)
end

-- ── Layering ────────────────────────────────────────────────────────────────────

-- PURE: the strata the unlock overlay takes for a panel in `panelStrata` — max(panel, CHROME) by
-- the client's draw order (C.STRATA_RANK). The lift makes a LOW panel's outline and name visible
-- over action bars and unit frames while editing (PAN-Z04). It is never BELOW the panel: a flat HIGH
-- would bury the outline under its own panel for any panel at DIALOG or above. The floor is HIGH
-- and not MEDIUM only because the overlay takes no mouse (frame-layering-§2; core/Constants.lua's
-- C.LAYERS header says the same).
function U.ChromeStrata(panelStrata)
  local floor = C.LAYERS.STRATA.CHROME
  local rank = C.STRATA_RANK[panelStrata]
  if rank and rank > C.STRATA_RANK[floor] then return panelStrata end
  return floor
end

-- The strata a panel frame is drawn in, as a key C.STRATA_RANK can be indexed with. The panel's own
-- stored strata comes first: modules/Canvas.lua's applySpec wrote it with SetFrameStrata, so it is
-- the answer the frame would give. A live GetFrameStrata read is the fallback for a frame with no spec
-- yet, and only when it is not secret: on WoW Forever a strata read can come back secret, and indexing
-- the rank table with a secret raises (Enum.SecretAspect.FrameStrata). Last, the template's strata, a safe default.
function U.PanelStrata(f)
  local spec = f and f.__spec
  local stored = spec and spec.strata
  if type(stored) == "string" and C.STRATA_RANK[stored] then return stored end
  if f and type(f.GetFrameStrata) == "function" then
    local live = f:GetFrameStrata()
    if not NS.Compat.IsSecret(live) and type(live) == "string" and C.STRATA_RANK[live] then return live end
  end
  return C.PANEL_TEMPLATE.strata
end

-- PURE: does a panel in `strata` draw at or over the addon's own confirmation popups (MODAL, the
-- StaticPopups' DIALOG)? Such a panel, while unlocked, takes the mouse and would swallow the clicks
-- meant for the popup's buttons.
function U.CoversModals(strata)
  local rank = C.STRATA_RANK[strata]
  return rank ~= nil and rank >= C.STRATA_RANK[C.LAYERS.STRATA.MODAL]
end

-- ── Overlay ─────────────────────────────────────────────────────────────────────

-- Give a panel frame its unlock-mode furniture: an outline and a centered name label, in the skin's
-- colors (gold on Ka0s Default; see paintOutline below). Built lazily on first unlock — a user who
-- never unlocks never pays for four textures and a FontString per panel.
local function ensureOverlay(f)
  if f.overlay then return f.overlay end
  local o = { edges = {} }

  -- The furniture lives on its OWN child frame, not on the panel frame itself.
  --
  -- It used to sit directly on `f`, relying on the OVERLAY draw layer to keep it above the panel's
  -- own art. That worked only while every one of those pieces was also a region of `f`. It is not
  -- any more: the fill, border, accent bar and artwork are all child FRAMES now, and WoW orders
  -- regions by strata, then FRAME LEVEL, then draw layer — frame level dominates, so a BACKGROUND
  -- texture on a child at base+2 draws straight over an OVERLAY texture on the parent at base.
  --
  -- Left alone, the gold outline and the panel name would be buried under the panel's own 85%-opaque
  -- fill on every unlock, which is precisely the one thing the overlay exists to
  -- prevent: you cannot drag a panel you cannot find.
  o.frame = CreateFrame("Frame", nil, f)
  o.frame:EnableMouse(false)   -- the PANEL takes the drag, not this; see U:ArmDrag
  o.frame:SetAllPoints(f)

  for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
    -- OVERLAY within that frame, so the outline still beats the label if they ever intersect.
    o.edges[side] = o.frame:CreateTexture(nil, "OVERLAY")
  end
  -- GameFontNormal stays as the string's base font: it is what the label draws without the
  -- library (the degraded facade's Text is a no-op), and its gold is Ka0s Default's text.accent.
  o.label = o.frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  o.label:SetPoint("CENTER")
  -- The skin's accent text role, once: the library records the string and repaints it on a skin
  -- switch by itself, so the label needs no OnLooksChanged of its own (inventory S7).
  NS.Skin.Text(o.label, "accent")
  f.overlay = o
  return o
end

-- The outline's color: the skin's `list.dropLine`, the drag target's marker (rollout D3). Ka0s
-- Default's is the {1, 0.82, 0, 0.9} gold the outline was typed as; every other skin draws its own
-- accent at 0.9. Raw SetColorTexture from a token read, which the facade does not record, so a skin
-- switch repaints it through U:Reskin below. Read here, on a decorate, and never on the 10Hz
-- mouseover path (modules/CanvasMouseover.lua).
local function paintOutline(o)
  local r, g, b, a = NS.Skin.Color("list.dropLine")
  for _, tex in pairs(o.edges) do tex:SetColorTexture(r, g, b, a) end
end

-- The outline's thickness, in UI units: the player's `settings.unlockOutlineSize`, clamped, with
-- C.UNLOCK_OUTLINE_PX standing in when there is no db to read yet.
--
-- CLAMPED HERE and not only in the schema's validate. The slider cannot produce anything outside
-- the bounds, but SavedVariables can: this value is read straight off disk, and a hand-edited 0
-- would draw an outline nobody can see, which reads as unlock mode being broken rather than as a
-- setting being wrong. Published on the module so the headless suite can assert on the arithmetic
-- without a frame (there are no textures in the harness).
function U.OutlineSize()
  local px = tonumber(NS.db and NS.db.profile and NS.db.profile.settings
    and NS.db.profile.settings.unlockOutlineSize) or C.UNLOCK_OUTLINE_PX
  if px < C.MIN_UNLOCK_OUTLINE then return C.MIN_UNLOCK_OUTLINE end
  if px > C.MAX_UNLOCK_OUTLINE then return C.MAX_UNLOCK_OUTLINE end
  return px
end

local function layoutOutline(f, o, px)
  local e = o.edges
  e.TOP:ClearAllPoints()
  e.TOP:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
  e.TOP:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
  e.TOP:SetHeight(px)

  e.BOTTOM:ClearAllPoints()
  e.BOTTOM:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
  e.BOTTOM:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  e.BOTTOM:SetHeight(px)

  e.LEFT:ClearAllPoints()
  e.LEFT:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -px)
  e.LEFT:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, px)
  e.LEFT:SetWidth(px)

  e.RIGHT:ClearAllPoints()
  e.RIGHT:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -px)
  e.RIGHT:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, px)
  e.RIGHT:SetWidth(px)
end

-- Is this specific panel unlocked? Either the global unlock is on, or the panel has been unlocked on
-- its own from its editor.
--
-- Per-panel unlock exists because the global one is all-or-nothing: with a dozen panels, unlocking
-- everything to nudge one of them puts eleven draggable rectangles in the way of the one you meant.
-- Session-only, like the global flag and for the same reason — an unlocked panel is an editing
-- state, not a preference (see core/State.lua).
function U:IsPanelUnlocked(id)
  if NS.State.unlocked then return true end
  return id ~= nil and NS.State.unlockedPanels[id] == true
end

-- Unlock or lock one panel. Returns the resulting state, or nil when the request was deferred
-- because of combat — the same contract as the global SetUnlocked, and gated for the same reason.
function U:SetPanelUnlocked(id, on)
  on = not not on
  if on and not addonDown() and InCombatLockdown and InCombatLockdown() then
    pendingPanels[id] = true
    print("|cff808080unlock queued \226\128\148 that panel unlocks when you leave combat|r")
    -- The hold half of debug-logging-§8's deferred work; ResumePending logs the flush.
    NS.DebugBuild("Unlock", "'%s' unlock held: in combat", panelName, id)
    return nil
  end
  NS.State.unlockedPanels[id] = on or nil
  if not on then pendingPanels[id] = nil end
  if NS.Canvas then NS.Canvas:Render(id) end
  -- Through DebugBuild rather than Debug: R:Get scans every panel to turn the id into a name, which
  -- is work nobody with logging off should pay for. describeLock runs only past the sink's gate.
  NS.DebugBuild("Unlock", "'%s' %s", describeLock, id, on)
  if NS.PanelEditor and NS.PanelEditor.RefreshUnlock then NS.PanelEditor:RefreshUnlock() end
  return on
end

-- The name the unlock overlay draws: the panel's name, and for a panel that names a target frame
-- (#13) the state the player will meet on lock (TS-1 of docs/test-sim/2026-12-14/):
--   "<name> (attached to <target>)"                  placed and sized by the target
--   "<name> (attached to <target>, which is hidden)" shown only because it is unlocked; gone on lock
--   "<name> (waiting for <target>)"                  the target is missing, a loop, or refused the
--                                                    anchor: drawn and dragged on its own geometry
-- Reads f.__attached, which PanelAttach.Prepare set earlier in the same paint, so it answers what
-- this paint drew. Published for tests/test_attach.lua. English literals, like the drag-refusal line.
function U.OverlayName(f, rec)
  local name = tostring(rec and rec.name)
  local A = NS.PanelAttach
  local target = A and A.TargetName(rec)
  if not target then return name end
  local attached = f and f.__attached
  if not attached then return ("%s (waiting for %s)"):format(name, target) end
  if not A.Visible(attached) then
    return ("%s (attached to %s, which is hidden)"):format(name, target)
  end
  return ("%s (attached to %s)"):format(name, target)
end

-- Called by Canvas after every render, so a panel repainted while unlocked keeps its handles.
-- Locked is the common case and returns before building anything.
function U:Decorate(f, rec)
  if not U:IsPanelUnlocked(rec and rec.id) then
    if f.overlay then U:StripOverlay(f) end
    return
  end
  local o = ensureOverlay(f)
  -- Re-asserted on every decorate rather than once at creation: the panel's own frame level is a
  -- user setting, so `base` moves whenever they change it, and a level set at creation time would
  -- silently stop being above the ladder the moment it did.
  --
  -- The overlay gets a strata of its OWN while unlocked (U.ChromeStrata), fixed so the panel's next
  -- SetFrameStrata does not take it back, and re-lifted here because Canvas calls Decorate after
  -- every applySpec, the one place the panel's strata moves. Unfixed for the write itself, then fixed
  -- again. The level is set after the strata, as a rung over the panel's own base.
  o.frame:SetFixedFrameStrata(false)
  o.frame:SetFrameStrata(U.ChromeStrata(U.PanelStrata(f)))
  o.frame:SetFixedFrameStrata(true)
  o.frame:SetFrameLevel((f:GetFrameLevel() or 0) + C.LAYERS.LEVEL.UNLOCK)

  layoutOutline(f, o, U.OutlineSize())
  paintOutline(o)
  for _, tex in pairs(o.edges) do tex:Show() end

  local labels = (NS.db and NS.db.profile and NS.db.profile.settings.showLabels) ~= false
  o.label:SetText(labels and U.OverlayName(f, rec) or "")
  o.label:SetShown(labels)

  -- An unlocked panel is always shown regardless of its own enabled flag: you cannot move a panel
  -- you cannot see, and a disabled panel is exactly the one a user is most likely to be looking for.
  -- The same applies to the mouseover fade — a panel resting at 0 alpha would be invisible to place,
  -- so editing holds it at its full alpha and the fade resumes when it is locked again.
  -- The show goes through the fader (LibKa0s#98), as every show of a panel must: a plain Show
  -- during a fade-out is invisible to it and the fade-out would still hide the panel. While it fades,
  -- the alpha is the fader's, ending on Canvas.RestingAlpha, which answers the full alpha here.
  if f.__spec and not NS.Compat.FadeIsFading(f) then f:SetAlpha(f.__spec.alpha) end
  NS.Compat.FadeSetShown(f, true)
  U:ArmDrag(f)
  -- While one of the addon's own popups is up, a panel that covers it stays mouse-off, so a repaint
  -- under the popup (an accept that renders, a settings write) cannot re-arm it (PAN-Z05).
  if popupsUp > 0 and U.CoversModals(U.PanelStrata(f)) then f:EnableMouse(false) end
end

-- Remove the unlock furniture and make the panel inert again.
function U:StripOverlay(f)
  if not f then return end
  if f.overlay then
    for _, tex in pairs(f.overlay.edges) do tex:Hide() end
    f.overlay.label:Hide()
    -- Back into the panel's strata, unfixed, so a locked panel's overlay is an ordinary child again.
    local o = f.overlay.frame
    o:SetFixedFrameStrata(false)
    o:SetFrameStrata(U.PanelStrata(f))
  end
  f:EnableMouse(false)
  f:SetMovable(false)
  f:RegisterForDrag()
end

-- Repaint the outline of every unlocked panel in the current skin, and answer how many it painted.
-- NS.Skin.OnLooksChanged runs it after a skin switch, once the new skin is resolved: the label is
-- the library's to repaint (S.Text recorded it), the edges are this file's. A locked panel is left
-- alone, because its next unlock decorates it, and so is the rest of the panel: the fill, border,
-- accent and artwork are the player's (rollout E8, D1) and no skin repaints them.
function U:Reskin()
  if not (NS.Registry and NS.Canvas) then return 0 end
  local n = 0
  for _, rec in ipairs(NS.Registry:All()) do
    local f = NS.Canvas:FrameFor(rec.id)
    if f and f.overlay and U:IsPanelUnlocked(rec.id) then
      paintOutline(f.overlay)
      n = n + 1
    end
  end
  return n
end

NS.Skin.OnLooksChanged(function() U:Reskin() end)

-- ── The addon's own popups stay answerable (PAN-Z05, frame-layering-§1) ──────────

-- Each unlocked panel that covers the popups (U.CoversModals), with its frame. A plain loop over the
-- registry: the popups are rare and the panel count is the player's.
local function coveringPanels(fn)
  if not (NS.Registry and NS.Canvas) then return 0 end
  local n = 0
  for _, rec in ipairs(NS.Registry:All()) do
    local f = NS.Canvas:FrameFor(rec.id)
    if f and U:IsPanelUnlocked(rec.id) and U.CoversModals(U.PanelStrata(f)) then
      n = n + 1
      fn(rec, f)
    end
  end
  return n
end

local function yieldMouse(_, f) f:EnableMouse(false) end
local function rearm(rec) NS.Canvas:Render(rec.id) end

-- A confirmation popup opened (its OnShow). A player may put a panel at DIALOG or above, and an
-- UNLOCKED panel takes the mouse, so it would swallow the clicks meant for the popup's Yes and No.
-- Every such panel goes mouse-off until the last popup closes. The popup's own strata is NOT
-- touched: the StaticPopup frames are Blizzard's and shared with every other addon. The panel still
-- DRAWS over the popup; the Frame strata tooltip says that DIALOG and above cover confirmations.
-- Does not cover the debug console or the Settings window, whose escape is `/pm lock`.
function U:PopupShown()
  popupsUp = popupsUp + 1
  local n = coveringPanels(yieldMouse)
  if n > 0 then NS.Debug("Unlock", "popup shown: %d covering panels yield the mouse", n) end
end

-- A confirmation popup closed (its OnHide). When the last one goes, every covering panel is re-armed
-- THROUGH A RENDER (Canvas:Render -> Decorate -> ArmDrag), not a bare EnableMouse(true): the render
-- is the one place that decides what an unlocked panel is, so a panel locked while the popup was up
-- stays inert. An unmatched hide never drives the count below zero.
function U:PopupHidden()
  if popupsUp > 0 then popupsUp = popupsUp - 1 end
  if popupsUp > 0 then return end
  local n = coveringPanels(rearm)
  if n > 0 then NS.Debug("Unlock", "popup closed: %d covering panels re-armed", n) end
end

-- ── Drag ────────────────────────────────────────────────────────────────────────

-- Wire a frame for dragging, once. The stored position is read back from the FRAME after the drag
-- (GetPoint), not accumulated from mouse deltas: the frame is the thing the user actually
-- positioned, and re-deriving it from deltas would drift by a rounding error per drag.
function U:ArmDrag(f)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  if f.__dragArmed then return end
  f.__dragArmed = true

  -- The handler's frame argument is named `frame`, not `self`: `self` here would shadow ArmDrag's
  -- own `f` upvalue and read as though the module were the frame.
  --
  -- An ATTACHED panel (#13) refuses the drag, and says so: its place is its target frame's, and a
  -- drag would only rewrite the manual offsets it falls back to, against the target's anchor. The
  -- stop is refused as well, so no stray stop reads a target-relative point back into the record.
  f:SetScript("OnDragStart", function(frame)
    if frame.__attached then
      local rec = NS.Registry:Get(frame.panelID)
      print(("'%s' is attached to %s and moves with it. Detach it (Panels > Size and position > Attach "
        .. "to a frame, or /pm panel <name> attachTo none) to drag it."):format(
        tostring(rec and rec.name), tostring(rec and rec.attachTo)))
      NS.Debug("Unlock", "drag of '%s' refused: attached to %s", rec and rec.name, rec and rec.attachTo)
      return
    end
    frame:StartMoving()
  end)
  f:SetScript("OnDragStop", function(frame)
    if frame.__attached then return end
    frame:StopMovingOrSizing()
    local rec = NS.Registry:Get(frame.panelID)
    if not rec then return end
    local point, _, relPoint, x, y = frame:GetPoint(1)
    if not point then return end
    local settings = (NS.db and NS.db.profile and NS.db.profile.settings) or {}
    x, y = U.SnapPosition(x, y, settings)
    -- The anchor point can change during a drag (StartMoving re-anchors to whichever corner the
    -- frame ends up nearest), so both the point and the offset are written back — storing only the
    -- offset against a stale point would teleport the panel on the next login. All four go in ONE
    -- act through the schema seam: one write path, one repaint for one gesture.
    NS.Registry:SetPosition(rec.id, x, y, point, relPoint)
  end)
end

-- ── Lock / unlock ───────────────────────────────────────────────────────────────

-- The held-request half of every drop: both queues emptied, the global request counting as one.
-- Returns how many were dropped. Touches no applied unlock -- NS.State is the caller's business.
local function dropHeld()
  local dropped = pendingUnlock and 1 or 0
  pendingUnlock = false
  for id in pairs(pendingPanels) do
    pendingPanels[id] = nil
    dropped = dropped + 1
  end
  return dropped
end

-- The lock half of SetUnlocked: every per-panel unlock and every held request goes. Returns how
-- many HELD requests were dropped (the global one counts as one), which the lock line reports.
local function dropAllUnlocks()
  for id in pairs(NS.State.unlockedPanels) do NS.State.unlockedPanels[id] = nil end
  return dropHeld()
end

-- SetUnlocked's empty-profile test for an applied unlock: true when the line is owed -- not inside
-- U:Quietly, the addon is up, the words exist, and the registry holds no panel. Hoisted out of
-- SetUnlocked so the handler stays within the release gate's CCN budget (automated-tests-§3).
local function owesEmptyLine()
  if quiet ~= 0 or addonDown() then return false end
  if not (NS.Slash and NS.Slash.NO_PANELS_LINE and NS.Registry) then return false end
  return #NS.Registry:All() == 0
end

-- Enter or leave unlock mode. Returns the resulting state, or nil when the request was deferred.
--
-- Combat gate: unlocking hands the user draggable frames, which is a bad thing to do mid-pull, so
-- the request is DEFERRED to PLAYER_REGEN_ENABLED (events-frames-taint-§2) rather than refused.
-- Locking is never deferred — it only ever makes the UI quieter, and refusing to lock during combat
-- would be the one case where the gate made things worse. Nothing bypasses the gate: the CLI, the
-- schema switch and Toggle all come through here.
--
-- It asks InCombatLockdown, NOT NS.Compat.InCombat (the combat flag): an unlock is a lockdown
-- question, not a display one.
--
-- The gate stands aside while the addon is stood down (addonDown above): there is nothing to hand
-- the player and nothing to replay a hold, so the session state is written at once and the stand-up
-- draws it from state as it is then.
function U:SetUnlocked(on)
  on = not not on
  if on and not addonDown() and InCombatLockdown and InCombatLockdown() then
    pendingUnlock = true
    print("|cff808080unlock queued \226\128\148 panels unlock when you leave combat|r")
    NS.Debug("Unlock", "unlock all held: in combat")
    return nil
  end
  NS.State.unlocked = on
  -- A global lock is an unambiguous "put everything away", so it clears the per-panel unlocks too.
  -- Leaving one panel unlocked after the user pressed lock would be a draggable frame they thought
  -- they had dismissed.
  local dropped = on and 0 or dropAllUnlocks()
  -- Stepped above C.RENDER_STEP_ABOVE panels (Canvas:RenderAllSoon): the first unlock makes an
  -- overlay frame per panel.
  if NS.Canvas then NS.Canvas:RenderAllSoon() end
  -- Unlocking is this addon's preview (preview-mode's unlock exception), and on a profile with no
  -- panels it draws nothing at all, which reads as a broken switch. Said here, in the one handler, so
  -- the verbs, the Lock frame row, the launcher and the picker's eye all get it; only on an APPLIED
  -- global unlock (a held one printed its own line above, and a stood-down addon draws nothing), and
  -- never inside U:Quietly (the picker opening itself). The words are `/pm panels`' for the same
  -- state (NS.Slash.NO_PANELS_LINE; TS-1 of docs/test-sim/2026-12-09/).
  if on and owesEmptyLine() then print(NS.Slash.NO_PANELS_LINE) end
  if dropped > 0 then
    -- A hold that ends in a lock is never flushed, so its line has to say where it went.
    -- The plain lock and unlock have no line here: the write seam's `[Set] state.locked` is the act's one
    -- line (debug-logging-§10), and a replayed hold is ResumePending's.
    NS.Debug("Unlock", "panels locked, %d held unlock(s) dropped", dropped)
  end
  if NS.PanelEditor and NS.PanelEditor.RefreshUnlock then NS.PanelEditor:RefreshUnlock() end
  return on
end

function U:Toggle()
  return U:SetUnlocked(not NS.State.unlocked)
end

-- Run `fn` with SetUnlocked's empty-profile line held back, and answer what `fn` answers. For an
-- unlock the player did not ask for: the skin picker opening at login or after a profile event
-- unlocks as its preview (core/SkinSetup.lua's previewEnter), and that has no business putting a
-- line in chat, as it has none putting the verb's echo there. A counter, so a nested call cannot
-- end the hold early; pcall, so an error in `fn` cannot leave the line held for the session.
function U:Quietly(fn)
  quiet = quiet + 1
  local ok, result = pcall(fn)
  quiet = quiet - 1
  if not ok then error(result, 0) end
  return result
end

-- Discard every combat-deferred PER-PANEL unlock without replaying it. Called by
-- NS.Registry:ReloadProfile, which is the one moment the ids in this table stop meaning anything:
-- panel ids are allocated per profile, so replaying them after a switch would unlock whichever
-- panels of the INCOMING profile happen to hold those ids. `pendingUnlock` — the global request — is
-- left alone on purpose: it names no panel, so a switch does not invalidate it and the user still
-- gets the unlock they asked for when they leave combat.
--
-- A named entry point rather than the registry reaching into this file's local: `pendingPanels` is
-- private to the unlock module and stays that way.
function U:ForgetPending()
  local n = 0
  for id in pairs(pendingPanels) do
    pendingPanels[id] = nil
    n = n + 1
  end
  -- A held unlock discarded rather than flushed: without this line the hold would read as lost.
  if n > 0 then NS.Debug("Unlock", "dropped %d held panel unlock(s): profile changed", n) end
end

-- Discard EVERY combat-deferred unlock, the global request and the per-panel ones alike, without
-- replaying any of them. Called by NS.StandDown (core/LifecycleSetup.lua): PLAYER_REGEN_ENABLED goes
-- down with the rest of the addon, so a held request could not flush at the combat exit it was
-- queued for, and left here it would fire at the next combat exit after a re-enable -- unlocking
-- every panel in a fight the player never asked about. Applied unlocks (NS.State) are left alone:
-- they are session state the stand-up redraws, not a pending action. Returns the number dropped.
function U:DropPending(reason)
  local n = dropHeld()
  -- A hold discarded rather than flushed: the line says where it went (debug-logging-§8).
  if n > 0 then NS.Debug("Unlock", "dropped %d held unlock(s): %s", n, reason) end
  return n
end

-- Put away every unlock that is up when combat starts, and hold it for the combat exit. Called
-- from PLAYER_REGEN_DISABLED (core/PanelMaster.lua), BEFORE lockdown begins. The combat gate above
-- only defers an unlock REQUESTED in combat; an unlock made before the pull would otherwise stay
-- draggable and mouse-enabled for the whole fight, which is the hazard the gate exists for. Each
-- applied unlock moves onto the same queue a combat-time request uses, so ResumePending replays it
-- at PLAYER_REGEN_ENABLED and a lock made in combat drops it as it drops any held request. Does
-- nothing on a stood-down addon, which has no PLAYER_REGEN_ENABLED to replay from. Returns how many
-- unlocks were held (the global one counts as one).
function U:LockForCombat()
  if addonDown() then return 0 end
  local held = 0
  if NS.State.unlocked then
    NS.State.unlocked = false
    pendingUnlock = true
    held = held + 1
  end
  for id in pairs(NS.State.unlockedPanels) do
    NS.State.unlockedPanels[id] = nil
    pendingPanels[id] = true
    held = held + 1
  end
  if held == 0 then return 0 end
  if NS.Canvas then NS.Canvas:RenderAll() end
  print("|cff808080panels locked for combat \226\128\148 they unlock again when you leave combat|r")
  -- The hold half of debug-logging-§8's deferred work; ResumePending logs the flush.
  NS.Debug("Unlock", "combat started: %d unlock(s) locked and held", held)
  if NS.PanelEditor and NS.PanelEditor.RefreshUnlock then NS.PanelEditor:RefreshUnlock() end
  return held
end

-- Replay every combat-deferred unlock. Called from PLAYER_REGEN_ENABLED (core/PanelMaster.lua).
function U:ResumePending()
  local resumed = false
  local all, flushed, gone = pendingUnlock, 0, 0

  if pendingUnlock then
    pendingUnlock = false
    U:SetUnlocked(true)
    print("panels unlocked")
    resumed = true
  end

  -- Per-panel unlocks queued during the same fight. Collected before applying, because
  -- SetPanelUnlocked writes to the very table being iterated.
  local ids = {}
  for id in pairs(pendingPanels) do ids[#ids + 1] = id end
  for _, id in ipairs(ids) do
    pendingPanels[id] = nil
    -- Skip a panel deleted mid-combat: replaying it would resurrect an entry for a record that has
    -- gone, and the unlock set would never be cleaned up.
    if NS.Registry:Get(id) then
      U:SetPanelUnlocked(id, true)
      resumed = true
      flushed = flushed + 1
    else
      gone = gone + 1
    end
  end
  -- The flush half of debug-logging-§8's deferred work, once per combat exit and only when
  -- something was held, so a fight with nothing queued writes nothing.
  if all or flushed + gone > 0 then
    NS.Debug("Unlock", "combat over: flushed held unlocks (all=%s, %d panel(s), %d gone)",
      all and "yes" or "no", flushed, gone)
  end

  if NS.PanelEditor and NS.PanelEditor.RefreshUnlock then NS.PanelEditor:RefreshUnlock() end
  return resumed
end

-- Read-only view of the combat unlock queue, for the diagnostics report (debug-logging-§14): a
-- fresh table every call, `unlock` the global request and `panels` the queued per-panel ids in
-- ascending order. A copy rather than the live table so no reader can flush or edit the queue, and
-- reading it never replays anything; only ResumePending and the lock paths change the queue.
function U:PendingSnapshot()
  local ids = {}
  for id in pairs(pendingPanels) do ids[#ids + 1] = id end
  table.sort(ids, function(a, b)
    if type(a) == "number" and type(b) == "number" then return a < b end
    return tostring(a) < tostring(b)
  end)
  return { unlock = pendingUnlock, panels = ids }
end

-- Test seam. `pendingUnlock` and `pendingPanels` are file-locals with no other way in, and the
-- combat-deferral rules are worth asserting, so the state is readable rather than guessed at from
-- its side effects.
--
-- Named with the `__` prefix every other seam in the addon uses (Canvas.__pool,
-- Canvas.__updateMouseover, Panel.__openDropdownCount) precisely BECAUSE it has no production
-- caller: without the prefix it reads as public API that nothing uses, and the next person to sweep
-- for dead exports deletes it along with the eight assertions it holds up.
function U.__hasPending(id)
  if id ~= nil then return pendingPanels[id] == true end
  return pendingUnlock
end
