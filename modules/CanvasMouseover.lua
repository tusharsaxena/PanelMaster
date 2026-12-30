local _, NS = ...
NS.Canvas = NS.Canvas or {}
local Canvas = NS.Canvas

-- The alpha a panel rests at, and the mouseover fade that moves it: the shared OnUpdate driver, its
-- 10Hz poll and the animated steps (#8). Peeled out of modules/Canvas.lua (PM-070, layout-§1) and
-- still published on NS.Canvas, so no caller changed. Loads after it, by convention: Canvas.lua
-- reaches these members only at call time, and this file reaches Compat, State and Unlock at call
-- time too.

-- Panels currently running the mouseover fade, so one shared ticker drives all of them.
local mouseoverPanels = {}
local mouseoverDriver

-- The alpha a fade-in ends at, and the alpha a finished fade-out leaves on the hidden frame: the
-- full alpha while the panel is unlocked (Unlock:Decorate's override: you cannot place a panel you
-- cannot see), else the alpha the mouseover fade has reached, else the spec's own. nil for a frame
-- with no spec (a pooled one), which the fader reads as its own remembered alpha.
function Canvas.RestingAlpha(f)
  local spec = f and f.__spec
  if not spec then return nil end
  if NS.Unlock:IsPanelUnlocked(f.panelID) then return spec.alpha end
  if spec.mouseover and f.__fadeAlpha then return f.__fadeAlpha end
  return spec.alpha
end

-- ── Mouseover fade ──────────────────────────────────────────────────────────────
-- One shared OnUpdate drives every mouseover panel, rather than one script per panel: the work is a
-- MouseIsOver call per tracked panel and a shared ticker keeps that a single scheduled callback no
-- matter how many panels the user has.
--
-- Deliberately polled rather than driven by OnEnter/OnLeave, because those require the frame to take
-- mouse input — and a panel that takes the mouse stops being click-through, which is the one
-- guarantee a backdrop must never break. Polling reads the cursor without claiming it.
local MOUSEOVER_INTERVAL = 0.1   -- 10Hz; well under a frame budget and imperceptible as a delay

-- The fade is animated (#8), and it is done by the same driver, not a second timer. Each panel
-- carries the alpha the fade has reached (`f.__fadeAlpha`), and every visit moves it toward the
-- target at a fixed rate: the whole way between the faded and the hover alpha takes
-- the panel's own `mouseoverFadeIn` rising and `mouseoverFadeOut` falling. Because a visit only ever steps from
-- the alpha already reached, a cursor that leaves halfway through a fade-in turns it round from
-- where it is: no restart, no jump. While any panel is between its two alphas the driver visits
-- every frame, so the fade is smooth; once all have settled it drops back to the 10Hz hover poll.

-- The alpha a render leaves the panel at. A panel without the fade rests at its alpha. A fading
-- panel keeps the alpha its fade had reached, pulled into its (possibly new) range: a re-render
-- while the cursor sits on it -- entering combat, a zone change, a settings drag -- would otherwise
-- drop it to the faded alpha and fade it back in. A panel that is not drawn starts over from rest.
function Canvas.RenderAlpha(f, spec)
  if not spec.mouseover then
    f.__fadeAlpha = nil
    return spec.alpha
  end
  local cur = spec.shown and f.__fadeAlpha or nil
  if cur == nil or cur < spec.mouseoverAlpha then
    cur = spec.mouseoverAlpha
  elseif cur > spec.alpha then
    cur = spec.alpha
  end
  f.__fadeAlpha = cur
  return cur
end

-- One visit of one panel: step its alpha toward the target and report whether it is still moving.
-- A nil `dt` settles at once (the headless seam, which has no frame clock), and so does a length of 0,
-- which would otherwise divide by zero. Allocation-free.
local function stepFade(f, spec, hovered, dt)
  local target = hovered and spec.alpha or spec.mouseoverAlpha
  local cur = f.__fadeAlpha or target
  local length = hovered and spec.mouseoverFadeIn or spec.mouseoverFadeOut
  if dt == nil or length <= 0 then
    cur = target
  elseif cur < target then
    cur = math.min(target, cur + (spec.alpha - spec.mouseoverAlpha) * dt / length)
  elseif cur > target then
    cur = math.max(target, cur - (spec.alpha - spec.mouseoverAlpha) * dt / length)
  end
  f.__fadeAlpha = cur
  f:SetAlpha(cur)
  return cur ~= target
end

-- Visit every tracked panel once, `dt` seconds after the last visit. Returns true while any panel
-- is still between its two alphas, which is what keeps the driver on every frame.
local function updateMouseover(dt)
  local unlocked = NS.State.unlocked
  local moving = false
  for id, f in pairs(mouseoverPanels) do
    local spec = f.__spec
    -- A panel showing or hiding through the fader (LibKa0s#98) is skipped: the alpha is the fader's
    -- until it ends, on Canvas.RestingAlpha, which reads the alpha this fade had reached. Picked up
    -- on the next visit after it ends.
    if not spec then
      mouseoverPanels[id] = nil
    elseif not NS.Compat.FadeIsFading(f) then
      if unlocked or NS.Unlock:IsPanelUnlocked(id) then
        -- Editing this panel: hold it fully visible so it can be found and dragged. On lock it
        -- fades down from here rather than snapping.
        f.__fadeAlpha = spec.alpha
        f:SetAlpha(spec.alpha)
      elseif stepFade(f, spec, NS.Compat.MouseIsOver(f), dt) then
        moving = true
      end
    end
  end
  return moving
end
Canvas.__updateMouseover = updateMouseover   -- test seam: the headless build has no OnUpdate

-- The tick itself, built once at file scope rather than per install: SetMouseoverTracked takes the
-- script off again when the tracked set empties, so this is assigned more than once per session.
-- Settled, it polls at 10Hz; while a fade runs, it visits every frame with that frame's delta. A
-- poll that finds a new hover state also steps by the one frame's delta, not the 0.1 s it waited,
-- so a fade never opens with a jump.
local mouseoverElapsed = 0
local mouseoverFading = false
local mouseoverRunning = false
local function mouseoverTick(_, delta)
  delta = delta or 0
  if not mouseoverFading then
    mouseoverElapsed = mouseoverElapsed + delta
    if mouseoverElapsed < MOUSEOVER_INTERVAL then return end
    mouseoverElapsed = 0
  end
  mouseoverFading = updateMouseover(delta)
end

local function ensureMouseoverDriver()
  if not mouseoverDriver then
    mouseoverDriver = CreateFrame("Frame")
    Canvas.__mouseoverDriver = mouseoverDriver   -- test seam: created once, so never stale
  end
  -- Installed whenever it is not running, not only on creation: the frame outlives the tracked set
  -- but its script does not, so a driver that already exists may well be sitting there scriptless.
  -- It is NOT re-installed while it runs: every render calls this, and resetting the clock on each
  -- one would stall a fade that a settings drag happens to be re-rendering through.
  if not mouseoverRunning then
    mouseoverElapsed, mouseoverFading, mouseoverRunning = 0, false, true
    mouseoverDriver:SetScript("OnUpdate", mouseoverTick)
  end
  return mouseoverDriver
end

-- Add or drop a panel from the mouseover ticker, and start the ticker on first use.
--
-- The frame is never destroyed once created — it is one frame, and re-creating it would leak the old
-- one. Its script is another matter: an OnUpdate over an empty tracked set is not free, it runs every
-- frame to add a delta it will do nothing with, and it would outlive by the whole session the one
-- panel that installed it. So the script comes off when the set empties, and ensureMouseoverDriver
-- puts it back.
function Canvas.SetMouseoverTracked(id, frame, tracked)
  if tracked then
    mouseoverPanels[id] = frame
    ensureMouseoverDriver()
  else
    mouseoverPanels[id] = nil
    if mouseoverDriver and next(mouseoverPanels) == nil then
      mouseoverDriver:SetScript("OnUpdate", nil)
      mouseoverRunning, mouseoverFading = false, false
    end
  end
end

Canvas.__mouseoverPanels = mouseoverPanels   -- test seam
