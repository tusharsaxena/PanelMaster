local _, NS = ...

-- modules/PanelAttach.lua — attach a panel to a target frame, with per-side padding (#13).
--
-- A panel whose `attachTo` names a frame that exists is sized AND placed by that frame: its
-- TOPLEFT is pinned to the target's TOPLEFT and its BOTTOMRIGHT to the target's BOTTOMRIGHT, each
-- pushed out by its side's padding (padLeft / padRight / padTop / padBottom, in the panel's own
-- scaled units; negative pulls a side in). Two anchors, so the client itself keeps the panel on the
-- target through every move and resize: nothing here polls.
--
-- The owner's rulings (Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH, PM-13):
--
--   * HIDE WITH THE TARGET. The panel is shown only while the target is visible. The target's
--     OnShow / OnHide are post-hooked (HookScript, taint-safe on a Blizzard secure frame) once per
--     target frame, and a hook repaints the panels attached to it.
--   * AN UNRESOLVED TARGET FALLS BACK to the panel's own width / height / point / x / y, which an
--     attach never touches, and the name is re-resolved on ADDON_LOADED (core/PanelMaster.lua) and
--     on every PLAYER_ENTERING_WORLD repaint, so a target from an addon that loads later is found.
--   * The target is chosen by a typed global name, or with LibKa0s' frame picker
--     (core/Compat.lua's Compat.PickFrame; settings/PanelEditorAttach.lua and `/pm panel <name>
--     pickframe`).
--
-- WHAT IT NEVER ATTACHES TO. Its own frame, and a panel that (through its own target, and so on)
-- is attached to this one: two frames anchored to each other is a loop the client refuses.
-- R:Set refuses such a write up front (A.CycleReason); the render re-asks, for a loop a profile copy
-- or a hand edit built, and pcalls the anchor so a target the client will not anchor to (an anchor
-- loop through some other addon's frame, or a frame that only accepts trusted anchors) falls back
-- to the manual geometry instead of raising out of the paint.
--
-- THE SIZE. The panel's real size is the target's plus the paddings, which BuildSpec (pure) cannot
-- know. The artwork's fit and the label's one-line box are sized by it, so a paint measures the
-- target (A.Measure) and rebuilds those two at the measured size; the target's OnSizeChanged hook
-- repaints a panel that draws either. A measure the client answers with a secret value (a
-- restricted frame on Retail) is not used: the art then fits the panel's stored size instead.
--
-- CLICK-THROUGH STAYS. Attaching touches no mouse state. While unlocked, an attached panel shows
-- its outline but refuses a drag (modules/Unlock.lua): its place is its target's.

NS.PanelAttach = NS.PanelAttach or {}
local A = NS.PanelAttach
local C = NS.Constants

-- ── The record (pure) ───────────────────────────────────────────────────────────────────────

--- The target frame's name, or nil when the panel is not attached.
function A.TargetName(rec)
  local name = type(rec) == "table" and rec.attachTo
  if type(name) ~= "string" or name == "" then return nil end
  return name
end

--- The four paddings, clamped to C.MIN_ATTACH_PAD .. C.MAX_ATTACH_PAD: left, right, top, bottom.
function A.Pads(rec)
  local U, lo, hi = NS.Util, C.MIN_ATTACH_PAD, C.MAX_ATTACH_PAD
  return U.Clamp(rec.padLeft, lo, hi, 0), U.Clamp(rec.padRight, lo, hi, 0),
         U.Clamp(rec.padTop, lo, hi, 0), U.Clamp(rec.padBottom, lo, hi, 0)
end

--- The panel record whose frame carries `frameName`, or nil.
local function panelByFrameName(frameName)
  for _, r in ipairs(NS.Registry:All()) do
    if NS.Registry.FrameName(r) == frameName then return r end
  end
  return nil
end

--- Why `rec` may not be attached to the frame called `name`, or nil when it may. Reads the panel
--- set and nothing else, so R:Set (the write) and the render ask the one question.
function A.CycleReason(rec, name)
  if type(rec) ~= "table" or type(name) ~= "string" or name == "" then return nil end
  if name == NS.Registry.FrameName(rec) then return "a panel cannot be attached to itself" end
  local first
  -- At most one hop per panel: a chain longer than that has already looped without passing here.
  for _ = 1, NS.Registry:Count() + 1 do
    local r = panelByFrameName(name)
    if not r then return nil end
    first = first or r
    if r.id == rec.id then
      return ("'%s' is attached to this panel, so this panel cannot be attached to it")
        :format(tostring(first.name))
    end
    name = A.TargetName(r)
    if not name then return nil end
  end
  return "those panels' attachments already form a loop"
end

-- ── The client reads ────────────────────────────────────────────────────────────────────────

local function secret(v) return NS.Compat.IsSecret(v) end

--- The frame `rec` should be attached to now, or nil (not attached, not found, itself, or a loop).
function A.Resolve(rec, f)
  local name = A.TargetName(rec)
  if not name or A.CycleReason(rec, name) then return nil end
  local target = NS.Compat.ResolveFrame(name)
  if not target or target == f then return nil end
  return target
end

--- Whether the target is visible, or nil for a read the client refuses or answers with a secret.
function A.VisibleState(target)
  if type(target.IsVisible) ~= "function" then return nil end
  local ok, v = pcall(target.IsVisible, target)
  if not ok or secret(v) then return nil end
  return v and true or false
end

--- The paint's question: an answer that cannot be read counts as visible, because a backdrop that
--- stays up is a smaller surprise than one that vanishes.
function A.Visible(target)
  return A.VisibleState(target) ~= false
end

local function number(f, method)
  if type(f) ~= "table" or type(f[method]) ~= "function" then return nil end
  local ok, v = pcall(f[method], f)
  if not ok or secret(v) or type(v) ~= "number" or v ~= v then return nil end
  return v
end

--- The panel's size while attached, in its own units: the target's size carried across the two
--- frames' effective scales, plus the paddings. nil when the target's size cannot be read.
function A.Measure(target, rec, scale)
  local w, h = number(target, "GetWidth"), number(target, "GetHeight")
  if not w or not h then return nil end
  local ratio = 1
  local ts, us = number(target, "GetEffectiveScale"), number(UIParent, "GetEffectiveScale")
  if ts and us and us > 0 and (scale or 0) > 0 then ratio = ts / (us * scale) end
  local l, r, t, b = A.Pads(rec)
  return math.max(1, w * ratio + l + r), math.max(1, h * ratio + t + b)
end

--- Pin `f` to `target` with the paddings: true when both anchors took, else `f` is left with no
--- points (the caller places it by hand).
function A.Anchor(f, target, rec)
  local l, r, t, b = A.Pads(rec)
  f:ClearAllPoints()
  local ok = pcall(f.SetPoint, f, "TOPLEFT", target, "TOPLEFT", -l, t)
    and pcall(f.SetPoint, f, "BOTTOMRIGHT", target, "BOTTOMRIGHT", r, -b)
  if not ok then f:ClearAllPoints() end
  return ok and true or false
end

-- ── The hooks ───────────────────────────────────────────────────────────────────────────────

-- Targets already hooked. Weak keys: a hook cannot be removed, so this only stops a second one.
local hooked = setmetatable({}, { __mode = "k" })

-- Repaint every panel currently attached to `target`. `sizeOnly` (an OnSizeChanged) repaints only a
-- panel whose artwork or label is sized by it: the anchors already moved the rest. Inert while the
-- addon is stood down (a hook cannot be unhooked, so it is gated here, the one place it can be).
function A.TargetChanged(target, sizeOnly)
  if NS.Lifecycle and NS.Lifecycle:IsDown() then return 0 end
  local n = 0
  for _, rec in ipairs(NS.Registry:All()) do
    local f = NS.Canvas:FrameFor(rec.id)
    if f and f.__attached == target then
      local spec = f.__spec
      if not sizeOnly or (spec and (spec.art or (spec.label and spec.label.shown))) then
        NS.Canvas:Render(rec.id)
        n = n + 1
      end
    end
  end
  return n
end

local function onShowHide(target) A.TargetChanged(target, false) end
local function onSize(target) A.TargetChanged(target, true) end

--- Hook `target`'s OnShow, OnHide and OnSizeChanged, once.
function A.Hook(target)
  if hooked[target] or type(target.HookScript) ~= "function" then return end
  hooked[target] = true
  pcall(target.HookScript, target, "OnShow", onShowHide)
  pcall(target.HookScript, target, "OnHide", onShowHide)
  pcall(target.HookScript, target, "OnSizeChanged", onSize)
end

-- ── The paint ───────────────────────────────────────────────────────────────────────────────

--- Attach `f` for this paint, before Canvas's applySpec places it. On success the spec is marked
--- `attached` (applySpec then leaves the size and the anchor alone), its size, artwork and label are
--- refitted to the measured size, and `shown` folds in the target's visibility. Otherwise `f` is
--- marked unattached and the spec is untouched, so the manual geometry draws it.
function A.Prepare(f, spec, rec)
  local target = A.Resolve(rec, f)
  if target then
    -- The scale first, as applySpec sets it first: the paddings are in the panel's scaled units.
    if type(f.SetScale) == "function" then f:SetScale(spec.scale) end
    if not A.Anchor(f, target, rec) then target = nil end
  end
  f.__attached = target
  if not target then return false end
  A.Hook(target)
  spec.attached = A.TargetName(rec)
  spec.shown = spec.shown and A.Visible(target)
  local w, h = A.Measure(target, rec, spec.scale)
  if w then
    spec.width, spec.height = w, h
    spec.art = NS.Artwork and NS.Artwork.BuildArtSpec(rec, w, h) or nil
    spec.label = NS.PanelLabel and NS.PanelLabel.BuildSpec(rec, w) or nil
  end
  return true
end

--- Repaint every drawn panel that names a target it is not attached to, as long as some repaint
--- attaches one: a target that has just appeared (an addon loaded, or another panel drawn after this
--- one in a rebuild). Bounded by the panel count, the longest chain of panels there can be.
--- Answers how many it attached.
function A.Settle()
  local attachedNow = 0
  local records = NS.Registry:All()
  for _ = 1, #records do
    local progress = false
    for _, rec in ipairs(records) do
      local f = NS.Canvas:FrameFor(rec.id)
      if f and not f.__attached and A.TargetName(rec) and A.Resolve(rec, f) then
        NS.Canvas:Render(rec.id)
        if f.__attached then
          attachedNow = attachedNow + 1
          progress = true
        end
      end
    end
    if not progress then break end
  end
  return attachedNow
end

-- ── The log (debug-logging-§8) ──────────────────────────────────────────────────────────────

-- Why a panel that names `name` is not attached to it.
local function waitReason(rec, name)
  local why = A.CycleReason(rec, name)
  if why then return why end
  if not NS.Compat.ResolveFrame(name) then return "no such frame yet" end
  return "the client refused the anchor"
end

--- Say what became of `rec`'s target frame, after its frame `f` was painted: attached, or waiting and
--- why, written when that changes; and hidden with its target, once per panel and target, so a target
--- that comes and goes all evening is one line. An unlocked panel is drawn whatever its target does,
--- and a stood-down one is hidden for another reason, so neither says it. Nothing is read or built
--- while logging is off. The frame's NAME is all that is logged: its size and place can be secret.
function A.Trace(rec, f, inCombat)
  if not (NS.State and NS.State.debug) then return end
  local key = "attach:" .. tostring(rec.id)
  local name = A.TargetName(rec)
  if not name or not f then NS.DebugForget(key) return end
  if not f.__attached then
    NS.DebugChanged(key, "Attach", "'%s' waits for %s: %s", rec.name, name, waitReason(rec, name))
    return
  end
  NS.DebugChanged(key, "Attach", "'%s' attached to %s", rec.name, name)
  if NS.Canvas.HiddenReason(rec, f, inCombat) == NS.Canvas.HIDDEN_WITH_TARGET
    and not NS.Unlock:IsPanelUnlocked(rec.id) then
    NS.DebugOnce("attach hide", key .. name, "Attach", "'%s' hidden with %s (later hides not logged)",
      rec.name, name)
  end
end

-- ── The picker ──────────────────────────────────────────────────────────────────────────────

--- Whether the frame picker may offer `name` to panel `id`: never one of this addon's own frames
--- but another panel, and never a frame that would close a loop.
function A.PickRejects(id, name)
  local own = name:sub(1, #"PanelMaster") == "PanelMaster"
  if own and name:sub(1, #C.PANEL_FRAME_PREFIX) ~= C.PANEL_FRAME_PREFIX then return true end
  local live = NS.Registry:Get(id)
  return not live or A.CycleReason(live, name) ~= nil
end

--- Start a frame pick for panel `id` (the editor's Pick a frame button, `/pm panel <name>
--- pickframe`): the picked frame's name is written through R:Set, as a typed one is. Answers whether
--- the pick started; the caller says why it did not.
function A.Pick(id)
  local print = NS.Print
  local started = NS.Compat.PickFrame({
    owner = "PanelMaster",
    -- The default prefix (the owner) would refuse every panel; PickRejects lets panels through.
    rejectPrefix = {},
    reject = function(_, name) return A.PickRejects(id, name) end,
    onPick = function(name)
      local ok, why = NS.Registry:Set(id, "attachTo", name)
      local rec = NS.Registry:Get(id)
      if ok and rec then
        print(("'%s' is attached to %s."):format(rec.name, name))
      elseif not ok then
        print("error: " .. tostring(why))
      end
    end,
    onCancel = function() NS.Debug("Attach", "frame pick canceled") end,
    onRefuse = function(words) print(words) end,
  })
  if not started then
    NS.Debug("Attach", "frame pick not started: %s", NS.Compat.InCombat() and "in combat" or "not available")
  end
  return started
end

--- Why a pick did not start, for the caller to print: nil in combat, where the picker's own
--- refusal has already been said.
function A.PickRefusal()
  if NS.Compat.InCombat() then return nil end
  return "the frame picker is not available; type the frame's name into Target frame instead."
end
