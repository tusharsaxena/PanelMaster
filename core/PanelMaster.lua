local addonName, NS = ...

local AceAddon = LibStub("AceAddon-3.0")
local addon = AceAddon:NewAddon(NS, addonName, "AceEvent-3.0", "AceTimer-3.0", "AceConsole-3.0")
NS.addon = addon
NS.bus = addon   -- closed message bus: SendMessage / RegisterMessage (architecture-§4)

-- Reclaim NS.Print from AceConsole. NewAddon(NS, …, "AceConsole-3.0") embeds AceConsole's mixins
-- directly onto NS, and its :Print method OVERWRITES the secret-safe, cyan-[PM]-prefixed NS.Print
-- built by core/CoreSetup.lua (the LibKa0s-Core printer) — after which every `local print =
-- NS.Print` call site would render AceConsole's green "|cff33ff99<msg>|r:" form (no tag, trailing
-- colon) and lose secret-safety. The embed never touches NS.Util.print, so restore the real printer
-- from it (architecture-§2).
if NS.Util and NS.Util.print then NS.Print = NS.Util.print end

-- Bus-receiver factory. A module that CONSUMES Ka0s_PanelMaster_* messages must register on its OWN
-- AceEvent target, never on the shared bus-as-self: CallbackHandler keys callbacks by
-- (message, target), so two consumers that share a target silently clobber each other — only the
-- last registrant of a given message ever receives it. Each call returns a fresh AceEvent-embedded
-- table (nil if AceEvent is unavailable); SendMessage on NS.bus still fans out to every target.
function NS.NewBusTarget()
  local AceEvent = LibStub and LibStub("AceEvent-3.0", true)
  if not AceEvent then return nil end
  local t = {}
  AceEvent:Embed(t)
  return t
end

function addon:OnInitialize()
  -- Contribute the addon's own media before anything reads a texture name, so the shipped default
  -- ("Solid") resolves on the very first render rather than falling back for one frame.
  NS.Compat.RegisterMedia()
  NS:InitDB()
  -- The fade's config (LibKa0s#98): the General > Window tab's three settings, read by the library
  -- at every show and hide, so a write or a profile switch needs nothing more. A function, so it
  -- always answers the ACTIVE profile's table. The debug console and the skin picker follow it too.
  NS.Compat.RegisterFade(function() return NS.db and NS.db.profile and NS.db.profile.settings end)
  -- The skin the active profile names (core/SkinSetup.lua), right after the store exists: the owner
  -- registered at file load, before AceDB, and has worn Ka0s Default since. Before any page is
  -- built, so the first paint is already the profile's skin.
  NS.ApplySkinChoice()
  if NS.Schema and NS.Schema.Register then NS.Schema:Register() end
  if NS.Slash and NS.Slash.Register then NS.Slash:Register() end
  -- The launcher (launcher-§1), AFTER NS:InitDB() above and for one reason: the descriptor's
  -- `minimap` closure answers `db.global.minimap`, and LibDBIcon is handed that table HERE, at
  -- Register time, so it has to exist by now. Idempotent by the library's own design, so a second
  -- call from anywhere cannot build a second button over the first.
  if NS.Launcher then NS.Launcher:Register() end
  -- Eager settings-category registration (options-ui-§1): the entry is present in the Blizzard
  -- options list from load, even though each panel BODY is built lazily on its first OnShow.
  if NS.Panel and NS.Panel.Register then NS.Panel:Register() end

  -- A SECOND eager attempt at the same registration, not a deferral. P:Register's guard returns
  -- without setting `registered` when Settings or AceGUI are not there yet, and nothing used to try
  -- again — so a load order that lost that race left the addon absent from Blizzard's options list
  -- for the whole session, with `/pm config` doing nothing and saying nothing. Register is
  -- idempotent, so on a normal login (where the call above succeeded) this costs one table lookup.
  --
  -- Subscribed HERE and not from OnEnable, which is the only placement that can be delivered:
  -- AceAddon runs OnEnable from inside its own PLAYER_LOGIN handler, and a frame that subscribes to
  -- an event mid-dispatch does not receive that firing — for a non-LoD addon there is no second one.
  -- OnInitialize runs at ADDON_LOADED, strictly before PLAYER_LOGIN. Registering from a
  -- PLAYER_LOGIN bootstrap is exactly what options-ui-§1 sanctions; waiting for the user's first
  -- /pm config is what anti-pattern #22 forbids.
  --
  -- IT IS SETUP, SO IT SURVIVES THE DISABLED STATE (slash-commands-§7's own survivor list). This
  -- registration is the settings-category registration's deferred half and nothing else -- it
  -- registers a page and reads nothing about panels -- so NS.StandDown leaves it alone. Standing it
  -- down would be the addon deciding, while it is off, to make the one surface a player uses to
  -- switch it back on unreachable on the load order that lost the race. It is one of exactly three
  -- registrations tests/test_disabled.lua names as the survivor set; a fourth fails that suite.
  --
  -- Pcalled through Core like every other registration (events-frames-taint-§1): a refusal lands in
  -- NS.State.rejectedEvents, which /pm diagnostics prints, instead of raising out of OnInitialize.
  NS.SafeRegisterEvent(self, "PLAYER_LOGIN", function()
    if NS.Panel and NS.Panel.Register then NS.Panel:Register() end
  end, NS.State.rejectedEvents)
end

function addon:OnEnable()
  -- Discover user-installed Sunn - Viewport Art packs and add them to the artwork catalog. Here in
  -- OnEnable rather than at file scope because a pack addon is a SEPARATE addon: its Lua has not
  -- necessarily run when modules/SunnArt.lua loads, and the globals it leaves behind are only
  -- guaranteed to exist once every addon has loaded. Adds nothing when no pack is installed.
  --
  -- Above the latch and outside the stand-down on purpose: it mutates an in-memory CATALOG, takes no
  -- registration, arms no timer and draws nothing, so there is nothing here for a stand-down to
  -- reclaim. What reads the catalog is the renderer, and the renderer is what stands down.
  if NS.SunnArt and NS.SunnArt.Inject then NS.SunnArt.Inject() end

  -- THE LATCH, and this is where the addon's features are wired up or not wired up at all
  -- (slash-commands-§7). Everything OnEnable used to do here -- Canvas:Enable and the event
  -- registrations (STAND_UP_EVENTS, core/LifecycleSetup.lua) -- moved into NS.StandUp, because a disabled addon must not register them in the
  -- first place. Registering and then tearing down one frame later would be the draw gate with extra
  -- steps: the addon would still have watched, however briefly.
  --
  -- `Set` then the explicit first stand-up, rather than Reevaluate: the latch starts UP with an
  -- empty hold set and has never fired a callback, so there is no edge for Reevaluate to find. This
  -- is the one moment a host has to say "and if nothing is holding you down, come up".
  NS.Lifecycle:Set(NS.HOLD_DISABLED, not NS.IsAddonEnabled())
  if not NS.Lifecycle:IsDown() then NS.StandUp() end
  -- LAST, and after that stand-up rather than before it. It is what tells NS.StandUp that the boot
  -- one is over: from here on a stand-up repaints immediately, because there is no
  -- PLAYER_ENTERING_WORLD still to come. See NS.StandUp's own note for why it is not "have we seen
  -- that event" -- an addon disabled at login never registers it.
  NS.__booted = true

  -- No [Init] line here: the debug flag is session-only and off at login, so a boot-time summary
  -- would always be gated off and never render. It rides the DebugLog:SetEnabled seam instead,
  -- emitted when capture is actually enabled (debug-logging-§5/§8).
end

-- Panels are drawn on PLAYER_ENTERING_WORLD rather than at OnEnable. Every panel is anchored to
-- UIParent (modules/Canvas.lua), and UIParent's final size and the frame anchors are settled by this
-- event, not at OnEnable — painting earlier would lay panels out against a screen still changing
-- under them. (Off-screen recovery never runs here: it is on demand only, `/pm recover`.)
--
-- Registered by NS.StandUp and unregistered by NS.StandDown, so a disabled addon does not watch for
-- it at all (slash-commands-§7).
--
-- The repaint itself starts a frame later (NS.NextFrame, core/LifecycleSetup.lua): it is one
-- RenderAll, never stepped, but the event's own frame is every addon's (performance-§13).
local function repaintWorld()
  if NS.Canvas and NS.Canvas.RenderAll then NS.Canvas:RenderAll() end
end

function addon:OnEnterWorld()
  -- The loading-screen edge (debug-logging-§8): the renderer's own "rendered" line follows it, so a
  -- pasted log says WHY a repaint ran, not only that it did.
  NS.Debug("Canvas", "entered world: repainting")
  NS.NextFrame("enterWorld", repaintWorld)
  -- The first-run skin picker (core/SkinSetup.lua), once per session, on a profile that has not
  -- closed it: two seconds in, off the login spike, on a timer the stand-down cancels. The stored
  -- skin was applied in OnInitialize; in combat the start holds for PLAYER_REGEN_ENABLED.
  if NS.ArmSkinPicker then NS.ArmSkinPicker() end
end

-- Another addon loaded (#13): a panel attached to a frame that did not exist yet may find it now.
-- Only panels already drawn are retried (PanelAttach.Settle reads the live frames), so an
-- ADDON_LOADED before the first PLAYER_ENTERING_WORLD paint draws nothing early; a profile with
-- no unattached target costs one pass over the panel list.
function addon:OnAddonLoaded()
  if NS.PanelAttach and NS.PanelAttach.Settle then NS.PanelAttach.Settle() end
end

-- Panels are non-secure frames, so nothing here is combat-gated (standalone-windows) — but the
-- UNLOCK overlay deliberately is: it makes panels mouse-interactive, and handing the user draggable
-- frames mid-pull is a UX hazard rather than a taint one. Unlock refuses during combat and is
-- replayed here, which is the events-frames-taint-§2 deferred-write shape (and NOT the options-panel
-- case, which refuses outright and never replays — options-ui-§2). An unlock already up when the
-- pull starts is put away at PLAYER_REGEN_DISABLED onto the same queue (U:LockForCombat), so it is
-- replayed here too.
--
-- The combat repaint runs here, in the event's frame, with `false` passed explicitly: the event is
-- the truth of the transition, so the render does not re-ask a combat API about it. The held unlock is
-- replayed a frame later (NS.NextFrame, performance-§13), and it asks the lockdown again first: a pull
-- in between keeps the queue for the next combat exit.
local function resumeUnlock()
  if InCombatLockdown and InCombatLockdown() then return end
  if NS.Unlock and NS.Unlock.ResumePending then NS.Unlock:ResumePending() end
end

function addon:OnRegenEnabled()
  if NS.Canvas and NS.Canvas.RenderForCombat then NS.Canvas:RenderForCombat(false) end
  NS.NextFrame("resume", resumeUnlock)
end

-- Leaving combat has a second job above, and entering it the mirror of that one (below). Both go through
-- RenderForCombat, which repaints only when a visibility rule actually depends on the combat state:
-- every panel for the general setting, else only the panels whose own Panel visibility does. So the
-- overwhelmingly common "Always" costs one read per panel per pull rather than a repaint of them all.
--
-- `true` is passed EXPLICITLY because PLAYER_REGEN_DISABLED fires before lockdown begins and before
-- the combat flag can be relied on, so a render that re-read the state here drew the out-of-combat
-- look for the whole fight (events-frames-taint-§2: transitions ride the REGEN events).
--
-- Entering it also puts away an unlock made before the pull (U:LockForCombat), first, so the combat
-- repaint draws the locked look.
function addon:OnRegenDisabled()
  if NS.Unlock and NS.Unlock.LockForCombat then NS.Unlock:LockForCombat() end
  if NS.Canvas and NS.Canvas.RenderForCombat then NS.Canvas:RenderForCombat(true) end
end
