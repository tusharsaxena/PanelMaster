local addonName, NS = ...
NS.Compat = NS.Compat or {}
local Compat = NS.Compat

-- Serves Retail and WoW Forever from one codebase, with no client branching (compat, clients-§4). Every
-- varying / deprecated API is gated by a direct C_*/global presence check here, so a shim degrades to
-- nil/false when its API is absent — never by reading a game-flavor project id. Feature modules call
-- NS.Compat.X, never the raw API.

-- LibKa0s-Compat-1.0, for its secret-value guard alone (Compat.IsSecret below). Nothing else in the
-- major has a caller here.
local CompatLib = LibStub and LibStub("LibKa0s-Compat-1.0", true)

-- ── Secret values ───────────────────────────────────────────────────────────────

-- The library-absent arm of Compat.IsSecret. A deliberate, documented duplication of the library's
-- three-line body (LibKa0s docs/api/Compat/version-1-docs.md, "Guards: the stub re-implements the
-- body"): "the library is missing" is not "the client has no secrets system", so a stub answering
-- false would send a secret into a table index on exactly the degraded path it exists to survive.
-- The global is read bare and at call time, as the library reads it, so the harness mock reaches it.
local function isSecretStub(v)
  local fn = issecretvalue
  if not fn then return false end
  return fn(v) and true or false
end

-- Whether `v` is a secret value: false on a client without the secrets system. Asked before a value
-- the client handed back is used as a table key (modules/Unlock.lua's U.PanelStrata).
function Compat.IsSecret(v)
  if CompatLib then return CompatLib.IsSecret(v) end
  return isSecretStub(v)
end

-- ── Frames by name, and the frame picker (#13) ──────────────────────────────────

-- LibKa0s-Widgets-1.0, for its frame picker (WidgetsFramePick.lua, LibKa0s v1.132.0): the overlay
-- that lets a player point at a frame and click it, and the safe name-to-frame read; and for its
-- fader (WidgetsFade.lua, LibKa0s v1.134.0, the fade section below). Nothing else in the major has a
-- caller here, so it is reached through this seam, as IsSecret above is, rather than through a
-- setup file of its own.
local WidgetsLib = LibStub and LibStub("LibKa0s-Widgets-1.0", true)

-- The frame a global name names now, or nil: a table with GetObjectType that is not forbidden. The
-- library-absent arm is the library's own three checks, for the reason isSecretStub duplicates its
-- body: "no library" must still never hand a forbidden frame or a stray global to SetPoint.
function Compat.ResolveFrame(name)
  if WidgetsLib and WidgetsLib.ResolveFrame then return WidgetsLib.ResolveFrame(name) end
  if type(name) ~= "string" or name == "" then return nil end
  local f = _G[name]
  if type(f) ~= "table" or type(f.GetObjectType) ~= "function" then return nil end
  if type(f.IsForbidden) == "function" then
    local ok, forbidden = pcall(f.IsForbidden, f)
    if not ok or forbidden == true then return nil end
  end
  return f
end

-- Start a frame pick (the library's spec: onPick, onCancel, onRefuse, owner, rejectPrefix, reject).
-- False when it did not start: no library to draw the picker, no onPick, or combat lockdown. A
-- player without the library still types the name.
function Compat.PickFrame(spec)
  if not (WidgetsLib and WidgetsLib.FramePick) then return false end
  return WidgetsLib.FramePick(spec) and true or false
end

-- Stop a pick in progress with no callback (the stand-down, and an editor closed mid-pick).
function Compat.StopFramePick()
  if WidgetsLib and WidgetsLib.FramePickStop then WidgetsLib.FramePickStop() end
end

-- ── The loading state (LibKa0s#149) ─────────────────────────────────────────────

-- LibKa0s-Widgets-1.0's LoadingState (WidgetsLoading.lua, LibKa0s v1.137.0), through the same seam:
-- a "Loading..." line over `parent`, hidden until shown, painted as this addon's owner. The Panels
-- page shows it for the one frame between its band and its editor (settings/PanelEditor.lua). nil
-- without the library, where the page fills in one frame and there is nothing to say.
function Compat.LoadingState(parent, opts)
  if not (WidgetsLib and WidgetsLib.LoadingState and parent) then return nil end
  local o = { owner = addonName }
  for k, v in pairs(opts or {}) do o[k] = v end
  return WidgetsLib.LoadingState(parent, o)
end

-- ── The fade (LibKa0s#98) ───────────────────────────────────────────────────────

-- LibKa0s-Widgets-1.0's fader (WidgetsFade.lua, LibKa0s v1.134.0), through the same seam as the
-- frame picker: every panel shows by fading in and hides by fading out, with the General > Window
-- tab's settings, which NS.Compat.RegisterFade hands the library as this addon's config. The
-- library-absent arm is the plain Show and Hide, which is what every panel did before.
local FADE_OWNER = addonName   -- the folder name: the owner the Window tab's rows and the console use

--- Register this addon's fade settings with the library: `source` is a table, or a function
--- answering one, holding `fade`, `fadeIn`, `fadeOut` and `toolScale` (read at every show and hide).
function Compat.RegisterFade(source)
  if WidgetsLib and WidgetsLib.RegisterFade then WidgetsLib.RegisterFade(FADE_OWNER, source) end
end

--- Attach (or update) the fader on `frame` with this addon as its owner; nil without the library.
--- `spec` takes the library's `alpha` (the resting alpha, a number or fn(host)) and `host`.
function Compat.Fader(frame, spec)
  if not (WidgetsLib and WidgetsLib.Fader) then return nil end
  local s = { owner = FADE_OWNER }
  for k, v in pairs(spec or {}) do s[k] = v end
  return WidgetsLib.Fader(frame, s)
end

--- Show or hide `frame` through its fader: a fade in or out, or a reversal of one under way.
function Compat.FadeSetShown(frame, on)
  if WidgetsLib and WidgetsLib.FadeSetShown then
    return WidgetsLib.FadeSetShown(frame, on and true or false, FADE_OWNER)
  end
  frame:SetShown(on and true or false)
  return true
end

--- "in" or "out" while `frame` fades, else nil (always nil without the library).
function Compat.FadeIsFading(frame)
  if WidgetsLib and WidgetsLib.FadeIsFading then return WidgetsLib.FadeIsFading(frame) end
  return nil
end

--- Complete `frame`'s running fade now, before a pooled frame is released (a fade-out ends with
--- its Hide). Nothing to do for a frame that has no fader or is not fading.
function Compat.FadeFinish(frame)
  local fd = WidgetsLib and WidgetsLib.FaderOf and WidgetsLib.FaderOf(frame)
  if fd then fd:Finish() end
end

-- ── Addon roster ────────────────────────────────────────────────────────────────

-- NOTE: the TOC-metadata reader that used to head this file is gone. It now lives in
-- core/EnvSetup.lua as NS.Meta / NS.Version, over LibKa0s-Env-1.0 — it was the same eleven-times
-- duplicated ladder in every addon of this collection, which is what made it the library's rather
-- than ours. The readers below stay: they are PanelMaster's own.

-- Every addon folder present on disk, as a set of folder names, or nil when the roster cannot be
-- read at all.
--
-- Deliberately the INSTALLED list rather than the loaded one: this answers "does this folder exist",
-- which is the only question the Sunn adapter can ask about a pack whose own Lua never ran. A pack
-- is hard-dependent on SunnArt, so a disabled SunnArt means the pack never loads and registers
-- nothing — but its textures are still on disk and still drawable, and this is what tells us so.
--
-- nil, not an empty table, when the API is missing: "cannot tell" and "nothing installed" have to
-- stay distinguishable, or a flavor without the roster would read as a machine with no addons and
-- silently drop every known pack.
function Compat.AddOnFolders()
  local count = C_AddOns and C_AddOns.GetNumAddOns
  local info  = C_AddOns and C_AddOns.GetAddOnInfo
  -- C_AddOns is the only reader: the bare-global roster pair went in the 11.0 AddOns purge and
  -- exists on no Interface 120100 client.
  if type(count) ~= "function" or type(info) ~= "function" then return nil end

  local n = tonumber(count())
  if not n then return nil end

  local folders = {}
  for i = 1, n do
    local name = info(i)
    if type(name) == "string" and name ~= "" then folders[name] = true end
  end
  return folders
end

-- ── Screen geometry ─────────────────────────────────────────────────────────────

-- The effective screen size a panel's position is expressed against, in UI units. Used by the
-- registry's off-screen recovery (Registry.Recover) to decide whether a stored offset still lands
-- somewhere the user can reach.
--
-- Guarded rather than assumed: UIParent is a real frame in-game and a stub headlessly, and the stub
-- reports 0×0. A zero reading must read as "cannot tell" (nil) rather than as a genuinely tiny
-- screen, or recovery would drag every panel to the origin the first time it ran headlessly.
function Compat.GetScreenSize()
  if not (UIParent and UIParent.GetWidth and UIParent.GetHeight) then return nil end
  local w, h = UIParent:GetWidth(), UIParent:GetHeight()
  if type(w) ~= "number" or type(h) ~= "number" or w <= 0 or h <= 0 then return nil end
  return w, h
end

-- The UI scale, for translating a drag in screen pixels into the UI units a panel is stored in.
-- Defaults to 1 when unavailable, which is the identity transform and therefore always safe.
function Compat.GetUIScale()
  if UIParent and UIParent.GetEffectiveScale then
    local s = UIParent:GetEffectiveScale()
    if type(s) == "number" and s > 0 then return s end
  end
  return 1
end

-- Is the player in combat? Defaults to FALSE when the API is unavailable, which is the answer that
-- keeps a panel on screen: a general visibility of "Only out of combat" reading `true` on a client
-- that cannot answer would hide the player's whole backdrop for the session with nothing said.
--
-- It reads the COMBAT FLAG, UnitAffectingCombat("player"), and not InCombatLockdown. This is a
-- display question -- is the player fighting? -- and combat-reactive display reads the combat flag
-- (events-frames-taint-§2). Lockdown is the wrong clock for it: it starts AFTER
-- PLAYER_REGEN_DISABLED, so a render at combat start that asked lockdown drew the out-of-combat
-- look for the whole fight. InCombatLockdown stays as the fallback for a client without the flag.
-- The unlock deferral (modules/Unlock.lua) keeps asking lockdown directly, which is its question.
--
-- Read through this seam rather than calling either API at the render site, so the renderer's spec
-- builder stays pure and the headless suite can drive both answers.
function Compat.InCombat()
  if type(UnitAffectingCombat) == "function" then
    return UnitAffectingCombat("player") and true or false
  end
  if type(InCombatLockdown) == "function" then
    return InCombatLockdown() and true or false
  end
  return false
end

-- ── Class color ────────────────────────────────────────────────────────────────
--
-- GONE, and deliberately: `Compat.GetClassColor` read `RAID_CLASS_COLORS` here, and
-- `LibKa0s-Core-1.0` minor 7 now owns that lookup for the whole collection as `lib.ClassColor`
-- (options-ui-§17: one resolver, never a fifth private copy). This addon's recorded argument is the
-- one the library adopted -- RAID_CLASS_COLORS is the table every other UI on the player's screen
-- is already reading -- so the source did not change, only who owns it. Core also memoizes the
-- PLAYER's answer on success, which this copy never did.
--
-- Reached through `NS.Core.ClassColor` / `NS.Core.ResolveColor`, from `Util.ResolveColor`, which is
-- still this addon's single color seam. Nothing else in the addon asks for a class color.

-- ── Shared media ────────────────────────────────────────────────────────────────

-- Register the addon's own media entries. LibSharedMedia ships a "Solid" BACKGROUND but no solid
-- BORDER, and a plain 1px outline is this addon's default look, so it is contributed rather than
-- depended on. Registering is idempotent and harmless if another addon already did the same.
--
-- Called from OnInitialize. A no-op without LSM, which is the OptionalDep case.
function Compat.RegisterMedia()
  local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
  if not (LSM and LSM.Register) then return false end
  local C = NS.Constants
  LSM:Register("border", C.SOLID_MEDIA_NAME, C.SOLID_TEXTURE)
  LSM:Register("background", C.SOLID_MEDIA_NAME, C.SOLID_TEXTURE)
  -- LSM ships a "Solid" statusbar, but registering is a no-op when the name is taken and this way
  -- the accent bar's default resolves even against a build that drops it.
  LSM:Register("statusbar", C.SOLID_MEDIA_NAME, C.SOLID_TEXTURE)
  return true
end

-- Resolve a LibSharedMedia name of a given media type ("background" / "border") to a texture path.
--
-- Two independent failure modes, both of which must degrade rather than render nothing
-- (library-stack-§6): LibSharedMedia may be absent entirely, and a stored name may belong to an
-- addon the user has since uninstalled. Either way this returns the built-in flat white, which is
-- exactly the stock look — so a panel with a missing texture looks plain, not invisible.
--
-- `nil` is returned only for the explicit "None" entry, which is a real user choice meaning "draw
-- nothing here".
--
-- A FONT (the panel label, #2) takes its own ladder, Compat.FetchFont below: a texture path is no
-- answer to SetFont, and "no font" is not a choice a label's face can make.
function Compat.FetchMedia(mediaType, name)
  if mediaType == "font" then return Compat.FetchFont(name) end
  if name == NS.Constants.NONE_MEDIA_NAME then return nil end
  local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
  if not (LSM and LSM.Fetch) then return NS.Constants.SOLID_TEXTURE end
  local path = name and LSM:Fetch(mediaType, name, true)
  if path then return path end
  -- The fallback is silent on screen by design, so the log is where "why is my panel plain" is
  -- answered: once per media type and name, not once per repaint (debug-logging-§8, §9).
  if NS.DebugOnce then
    NS.DebugOnce(mediaType, name, "Canvas", "%s texture '%s' not found: drawn as Solid", mediaType, name)
  end
  return NS.Constants.SOLID_TEXTURE
end

-- A LibSharedMedia FONT name to a font path, never nil. The stored name first, then
-- C.MEDIA_FALLBACK.font through LibSharedMedia, then C.FONT_FALLBACK, a path the client itself
-- guarantees: SetFont on a path that is not there draws nothing and raises nothing, so every rung
-- of this ladder ends on a face that draws (library-stack-§6).
function Compat.FetchFont(name)
  local C = NS.Constants
  local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
  if not (LSM and LSM.Fetch) then return C.FONT_FALLBACK end
  local path = type(name) == "string" and LSM:Fetch("font", name, true)
  if path then return path end
  if NS.DebugOnce then
    NS.DebugOnce("font", name, "Canvas", "font '%s' not found: drawn as %s", tostring(name),
      C.MEDIA_FALLBACK.font)
  end
  return LSM:Fetch("font", C.MEDIA_FALLBACK.font, true) or C.FONT_FALLBACK
end

-- The names registered for a media type, for the settings dropdowns. Queried at click time rather
-- than cached, because other addons register media throughout the session.
--
-- A FONT list is LibSharedMedia's alone, plus C.MEDIA_FALLBACK.font when the list lacks it: "None"
-- and "Solid" are textures, and a label's face has no "draw nothing" choice.
--
-- "None" is guaranteed to be in the list. LibSharedMedia ships it for both media types today, but
-- "draw no border" / "draw no fill" is a choice this addon's UI must always be able to offer, and
-- depending on a third-party lib's default registrations for it would make that a promise this addon
-- does not control.
function Compat.MediaList(mediaType)
  local out, seen = {}, {}
  local function add(name)
    if name and not seen[name] then
      seen[name] = true
      out[#out + 1] = name
    end
  end
  local isFont = mediaType == "font"

  if not isFont then add(NS.Constants.NONE_MEDIA_NAME) end

  local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
  local list = (LSM and LSM.List) and LSM:List(mediaType) or nil
  if list then
    for _, name in ipairs(list) do add(name) end
  end
  -- Without LSM there is still exactly one real texture to offer: the built-in flat fill, and for a
  -- font the fallback face, which C.FONT_FALLBACK draws whatever LSM holds.
  add(isFont and NS.Constants.MEDIA_FALLBACK.font or NS.Constants.SOLID_MEDIA_NAME)
  return out
end

-- Is the cursor over this frame? Used by the mouseover fade, which deliberately does NOT enable
-- mouse input on the panel: a panel that took the mouse would stop being click-through, which is
-- the one thing a backdrop must never do. `MouseIsOver` answers the question without claiming the
-- input.
function Compat.MouseIsOver(frame)
  if type(MouseIsOver) ~= "function" or not frame then return false end
  local ok, result = pcall(MouseIsOver, frame)
  if ok then return result and true or false end
  -- This runs from the 10Hz mouseover tick, so an error it swallows would repeat ten times a second:
  -- one line per distinct message (debug-logging-§8's errors caught), and the fade reads "not over".
  if NS.DebugOnce then NS.DebugOnce("MouseIsOver", result, "Canvas", "MouseIsOver failed: %s", result) end
  return false
end

-- NOTE: there is deliberately no backdrop-support shim here. Asking whether BackdropTemplateMixin
-- exists says nothing about the frame in hand; modules/Canvas.lua guards on the frame instance's own
-- SetBackdrop method instead, which is the stronger check and the only one it can act on
-- (anti-patterns #10 — no deprecated API is being wrapped, so nothing belongs in Compat).
