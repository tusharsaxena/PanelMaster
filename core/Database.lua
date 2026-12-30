local addonName, NS = ...

-- AceDB init, using the SHARED "Default" profile (the `true` third argument, which AceDB maps to the
-- profile named "Default").
--
-- Every character therefore starts on one common layout rather than each getting a private
-- character-keyed profile. That is the right default for this addon: a panel layout is a description
-- of a UI, and most people run one UI. Someone who genuinely wants a per-character layout makes one
-- on the Profiles page in two clicks; under the opposite default, someone who wants a shared layout
-- has to rebuild or copy it on every alt.
--
-- Note AceDB's precedence — `sv.profileKeys[charKey] or defaultProfile or charKey` — so a character
-- that has ALREADY been assigned a profile keeps it. This changes where new characters land, not
-- where existing ones already are.
--
-- `global` holds the schemaVersion stamp and LibDBIcon's minimap table; everything the user
-- configures lives in `profile`.
function NS:InitDB()
  NS.db = LibStub("AceDB-3.0"):New(addonName .. "DB", NS.defaults, true)
  NS:RunMigrations()          -- normalize the persisted schema before any panel is read
  NS:SweepPreviewPanels()     -- sample panels an older build's test mode left behind
  NS:RegisterProfileCallbacks()
end

-- Remove every sample panel an older build's test mode left in the profile, and report how many went.
--
-- Test mode is gone: unlocking already shows every panel, so options-ui-§15 exempts this addon and
-- Lock frame is its switch. But older builds wrote their three samples into the registry as real
-- records and withdrew them on the way out of test mode, and a /reload with it on never got to that
-- exit. The marker on the record (C.PREVIEW_FIELD) is the only thing that can find them, so this
-- sweep, and that one constant, stay after the rest of the machinery went.
--
-- Walks BACKWARDS so removing an entry cannot make the loop skip the one after it. Runs in
-- OnInitialize, i.e. before Canvas:Enable and before the first RenderAll, so no orphan is ever
-- drawn. Idempotent by construction: a second pass finds nothing left to remove.
--
-- Deliberately not routed through NS.Registry:Delete — there is nothing on the bus to tell yet at
-- this point in the lifecycle, and a per-record broadcast here would be N rebuilds of a UI that does
-- not exist.
--
-- Known trade-off: a sample panel an older build let the user reset has lost its marker and
-- survives as a real panel. Strictly better than every sample panel surviving.
function NS:SweepPreviewPanels()
  local p = NS.db and NS.db.profile
  if not (p and p.panels) then return 0 end

  local removed = 0
  for i = #p.panels, 1, -1 do
    if p.panels[i][NS.Constants.PREVIEW_FIELD] then
      table.remove(p.panels, i)
      removed = removed + 1
    end
  end

  if removed > 0 then
    NS.Debug("Preview", "swept %s orphaned preview panel(s)", removed)
  end
  return removed
end

-- React to the Profiles page switching, copying into, or resetting the active profile.
--
-- Without this, switching profiles leaves the previous profile's panels on screen: `NS.db.profile`
-- is swapped wholesale by AceDB, and nothing else would ever look at it again. All three events mean
-- the same thing to this addon — "the panel set you were showing is no longer the panel set that is
-- stored" — so all three take the same path.
--
-- They are LOGGED by event, once each (debug-logging-§10): AceDB replacing the profile is wholesale
-- replacement, not a batch through the write seam, so the handler says what happened. A reset is
-- `[Set] reset profile 'X' to defaults (N rows)`, N being the persisted settings rows the reset
-- changed, and the count omitted when no snapshot was taken (the Profiles page's own Reset
-- Profile); a copy is `[Set] copied profile 'A' → 'B'`; a switch rewrites no rows and keeps the
-- `[Profile]` trace. The global reset (`Sl:DoResetAll`, the Profiles page's Reset Profile) logs
-- nothing else.
--
-- The reload is delegated to NS.Registry so that the panels message keeps a single sender
-- (architecture-§4).
--
-- NS:RunMigrations is deliberately NOT called from here. The stamp it gates on lives in `db.global`,
-- which is ACCOUNT-WIDE and already written by InitDB before any profile can be switched — so a
-- second call could only ever be a no-op, and a no-op that reads as a safety net is worse than
-- none. Nor does a switch need it: the v1 → v2 body walks EVERY profile the SavedVariables file
-- stores, so an inactive profile was already migrated at init. What a profile that arrives LATER
-- needs — one imported or copied in from a file this runner never saw — is the per-RECORD repair,
-- and that is R.Sanitize's: NS.Registry:ReloadProfile sanitizes every record it finds, which
-- includes the same frame-name backfill the v1 → v2 body performs (R.Sanitize in
-- modules/Registry.lua).
function NS:RegisterProfileCallbacks()
  if not (NS.db and NS.db.RegisterCallback) then return end
  local function reload()
    -- Text typed into a settings box and not saved goes first (options-ui-§36): it was typed under the
    -- profile that is gone, and the rebuild ReloadProfile starts below would bring it back into a box
    -- of the new one, whose panels can carry the same ids.
    if NS.Helpers and NS.Helpers.DropSaveDrafts then NS.Helpers.DropSaveDrafts() end
    -- A shown first-run skin picker goes down FIRST, unseen (core/SkinSetup.lua): its pending
    -- preview is put back before the new profile's skin is applied, so that profile's whole choice
    -- is what ApplySkinChoice leaves worn. It shows again below when the new profile has not seen it.
    if NS.HideSkinPicker then NS.HideSkinPicker() end
    -- Then the new profile's skin (core/SkinSetup.lua), before anything rebuilds: Skin:SetChoice
    -- repaints every frame recorded for this owner and fires OnLooksChanged whether or not a page
    -- was ever built, and the settings pages re-render under it on the next frame. With it the
    -- profile's stored exceptions and overrides (skinning-§2: a switch, copy or reset re-applies
    -- the choice). Ahead of the latch because the latch can stand the addon down, and the skin is
    -- worn by the settings pages a stood-down addon still shows.
    if NS.ApplySkinChoice then NS.ApplySkinChoice() end
    -- THE LATCH FIRST, and before anything repaints (slash-commands-§7). `settings.enabled` is a
    -- stored setting like any other, so a profile switch can flip it with no checkbox and no verb
    -- being touched -- a player switching to a profile where the addon is enabled expects it to come
    -- up, and one switching away from it expects it to go down. This is why AceDB's three callbacks
    -- are on the disabled state's SURVIVOR list: drop them and the addon cannot re-evaluate the
    -- switch at all. NS.RefreshEnabled re-reads the path and fires a callback only on an actual
    -- edge, so a switch between two profiles that agree is silent.
    NS.RefreshEnabled()
    -- The first-run skin picker: a new or reset profile starts from the defaults, `pickerSeen`
    -- false, so it shows over the new profile's skin; one that has seen it stays down. After the
    -- latch, so a profile with the addon switched off shows nothing.
    if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end
    NS:SweepPreviewPanels()   -- a copied profile can carry someone else's preview orphans
    if NS.Registry and NS.Registry.ReloadProfile then NS.Registry:ReloadProfile() end
    -- An open General page re-reads its values in place (options-ui-§11). A switch from the
    -- Profiles page never has it on screen, but `/pm profile` can land with it open. Scalar only,
    -- and a hidden page is skipped: P:Refresh gates on IsShown itself.
    if NS.Panel and NS.Panel.Refresh then NS.Panel:Refresh() end
  end
  local function current()
    return (NS.db.GetCurrentProfile and NS.db:GetCurrentProfile()) or "?"
  end
  NS.db.RegisterCallback(NS, "OnProfileChanged", function()
    reload()
    NS.Debug("Profile", "switched to '%s', %s panels", current(), NS.Registry:Count())
  end)
  -- AceDB passes (event, db, key) to OnProfileChanged and OnProfileCopied, where for a copy the key is
  -- the SOURCE profile, and (event, db) alone to OnProfileReset. No handler here reads the reset's.
  NS.db.RegisterCallback(NS, "OnProfileCopied", function(_, _, source)
    NS.Debug("Set", "copied profile '%s' \226\134\146 '%s'", source, current())
    reload()
  end)
  -- THE SESSION-ONLY ROWS (options-ui-§12). AceDB never stores `state.locked` or
  -- `state.debugConsole`, so the profile reset itself cannot reach them, and a reset that left the
  -- screen unlocked and the console open would not be the fresh profile the rule promises. Every
  -- row flagged `sessionOnly` is driven to its default through its own `set` (the runtime's
  -- ApplyDefault): Lock frame relocks, which also drops held and per-panel unlocks, and the console
  -- closes. Found by flag, so a session-only row added later is swept with no change here.
  --
  -- HERE, in the reset handler, because this is the one place BOTH resets arrive: Sl:DoResetAll and
  -- the Profiles page's own Reset Profile, which calls db:ResetProfile() straight. The rule makes
  -- them the same act, so neither may sweep more than the other. Nothing reaches the DB (a session
  -- row's write is its `set`), and the bracket reports `profileReset`, so the reset keeps its one
  -- `[Set] reset profile ...` line above: nested in DoResetAll's own bracket it is silent, and alone
  -- (the Profiles page) it is silent too. Locking is never combat-deferred (modules/Unlock.lua).
  local function sweepSessionRows(S)
    local R = NS.SchemaRuntime
    if not (S and R and type(R.ApplyDefault) == "function") then return end
    S.BulkBegin("reset", "session")
    local ok, err = pcall(function()
      for _, row in ipairs(S.ProfileRows()) do
        -- The composed console row is wired by path and carries no flag of its own.
        if row.sessionOnly or row.path == "state.debugConsole" then R.ApplyDefault(row) end
      end
    end)
    S.BulkEnd("reset", "session", nil, err, { profileReset = true })
    if not ok then error(err, 0) end
  end
  -- The counted line's values, built only past the debug gate (NS.DebugBuild): the count compares
  -- every setting.
  local function resetCounts(S, snap) return current(), S:CountChangedSince(snap) end
  NS.db.RegisterCallback(NS, "OnProfileReset", function()
    local S = NS.Schema
    -- `resetSnapshot` is there only while logging is on; `resetPending` always, and clearing it is
    -- what tells Sl:DoResetAll that the reset landed here.
    local snap = S and S.resetSnapshot
    if S then S.resetSnapshot, S.resetPending = nil, nil end
    if snap then
      NS.DebugBuild("Set", "reset profile '%s' to defaults (%d rows)", resetCounts, S, snap)
    else
      NS.Debug("Set", "reset profile '%s' to defaults", current())
    end
    reload()
    sweepSessionRows(S)
  end)
end

-- v1 → v2 for ONE profile: stamp each panel's frame name onto its record, and return how many rows
-- it touched.
--
-- Before v2 the frame name was derived from the panel's name on every read, so a rename produced a
-- DIFFERENT frame name — which abandoned the old frame and silently orphaned every external anchor
-- pointed at it. Storing it makes it identity, like the id, and a rename becomes a relabel.
--
-- Deriving it here from the name is what makes the upgrade invisible: it reproduces exactly the name
-- the previous build already gave that panel's frame, so nothing anchored to it moves. Guarded on
-- the key being absent rather than rewritten unconditionally, so this is idempotent and so a record
-- already stamped by R.Sanitize on some earlier path is left alone.
local function stampFrameNames(profile)
  local rows = 0
  local panels = type(profile) == "table" and profile.panels
  if type(panels) ~= "table" then return 0 end
  for _, rec in ipairs(panels) do
    if type(rec) == "table" and (type(rec.frameName) ~= "string" or rec.frameName == "") then
      rec.frameName = NS.Util.FrameName(rec.name)
      rows = rows + 1
    end
  end
  return rows
end

-- The v1 → v2 step over EVERY profile the SavedVariables file stores, not only the active one. The
-- stamp that gates it is account-wide, so once it is written no later run reaches an inactive
-- profile again; a step that touched only `db.profile` would declare every other profile current
-- without migrating it. AceDB keeps the active profile as one of `sv.profiles`' own tables, so the
-- identity check only adds `db.profile` when it is somewhere else (a fresh, never-stored profile).
local function stampEveryProfile(db)
  local rows, sawActive = 0, false
  for _, prof in pairs((db.sv and db.sv.profiles) or {}) do
    if prof == db.profile then sawActive = true end
    rows = rows + stampFrameNames(prof)
  end
  if not sawActive then rows = rows + stampFrameNames(db.profile) end
  return rows
end

-- v2 → v3 (R3-FRIZ): LibKa0s v1.85.0 deleted Ka0s Friz Quadrata TT (R3-L7) and WoW Default draws Ka0s
-- Ubuntu in its place (R3-L6). Every stored string naming the deleted face, at any depth (the skin's
-- Font override, a panel's own), moves to its successor. Blizzard's own "Friz Quadrata TT" stays.
local RETIRED_FONTS = { ["Ka0s Friz Quadrata TT"] = "Ka0s Ubuntu" }

--- Moves every string naming a retired face, at any depth of `t`, to its successor. Answers how many moved.
function NS.RetireFonts(t)
  local n = 0
  for k, v in pairs(t) do
    if type(v) == "table" then
      n = n + NS.RetireFonts(v)
    elseif RETIRED_FONTS[v] then
      t[k], n = RETIRED_FONTS[v], n + 1
    end
  end
  return n
end

-- The v2 → v3 step over every stored profile, for the reason stampEveryProfile gives.
local function retireFontsEveryProfile(db)
  local rows, sawActive = 0, false
  for _, prof in pairs((db.sv and db.sv.profiles) or {}) do
    if prof == db.profile then sawActive = true end
    if type(prof) == "table" then rows = rows + NS.RetireFonts(prof) end
  end
  if not sawActive and type(db.profile) == "table" then rows = rows + NS.RetireFonts(db.profile) end
  return rows
end

-- Schema-migration runner (savedvariables-§1). The runner OWNS the stamp: defaults/Global.lua
-- declares `schemaVersion = 0` as the floor, an unstamped account reads that 0 and the gate opens,
-- and the runner writes the real stamp into the SavedVariables file. Future schema changes get a
-- single, idempotent upgrade path invoked once at init, before any read of db.profile.panels. The
-- stamp is written only after every step has returned, so a step that raises leaves the file
-- unstamped and the next load retries it. Safe no-op when the DB isn't ready yet.
function NS:RunMigrations()
  local g = NS.db and NS.db.global
  if not g then return end
  local from = tonumber(g.schemaVersion) or 0
  if from >= NS.SCHEMA_VERSION then return end

  local rows = 0
  if from < 2 then rows = rows + stampEveryProfile(NS.db) end
  if from < 3 then rows = rows + retireFontsEveryProfile(NS.db) end

  g.schemaVersion = NS.SCHEMA_VERSION
  NS.DebugBuild("Migrate", "%s", NS.MigrationSummary, from, NS.SCHEMA_VERSION, rows)
end

-- Pure migration summary for the [Migrate] debug line.
function NS.MigrationSummary(from, to, rows)
  return ("v%s -> v%s, %s panels touched"):format(tostring(from), tostring(to), tostring(rows))
end

-- Pure [Init] session summary for the SetEnabled seam (debug-logging-§5/§8): addon name + version,
-- schema version, active profile, and panel count — e.g.
-- "PanelMaster v2.2.0, schema v3, profile 'Mock - Realm', 3 panels, LSM yes, LibDBIcon yes,
-- Sunn themes 0" (the last three from NS.DependencySummary below).
-- Guarded so it can't error before the DB is ready. All values are plain constants, counts or the
-- addon's own manifest strings, so a raw tostring is secret-safe here.
--
-- The version comes through NS.Version() (core/EnvSetup.lua), which prefers the packaged TOC's
-- `## Version` over core/Namespace.lua's fallback constant. Not the constant directly, and the
-- distinction is the whole point of this line: it is what a user pastes into a bug report, so on a
-- build whose TOC has moved ahead of the constant it has to name the version the player installed,
-- not the one somebody forgot to edit. core/EnvSetup.lua's header has always listed "the database's
-- debug summary" among the surfaces that resolve through the seam; until M4-19 this was the one
-- that did not.
function NS.InitSummary()
  local g = NS.db and NS.db.global
  local schema = (g and g.schemaVersion) or 0
  local profile = (NS.db and NS.db.GetCurrentProfile and NS.db:GetCurrentProfile()) or "?"
  local panels = (NS.db and NS.db.profile and NS.db.profile.panels and #NS.db.profile.panels) or 0
  return ("%s v%s, schema v%s, profile '%s', %s panels, %s"):format(
    tostring(NS.name), tostring(NS.Version()), tostring(schema), tostring(profile), tostring(panels),
    NS.DependencySummary())
end

--- The optional dependencies, found or missing, as the [Init] summary's last clause
--- (debug-logging-§8's dependencies, once at enable). Once at LOGGING enable rather than addon
--- enable, because the flag is session-only and off at login: a line written from OnEnable would
--- never render. LibSharedMedia decides whether a stored texture name can resolve at all; LibDBIcon
--- whether there is a minimap button; the Sunn count is what SunnArt.Inject found at OnEnable.
local function has(lib) return (LibStub and LibStub(lib, true)) and "yes" or "no" end

function NS.DependencySummary()
  local sunn = NS.SunnArt and NS.SunnArt.themeCount
  return ("LSM %s, LibDBIcon %s, Sunn themes %s"):format(
    has("LibSharedMedia-3.0"), has("LibDBIcon-1.0"), tostring(sunn or 0))
end
