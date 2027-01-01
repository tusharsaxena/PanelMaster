local addonName, NS = ...
NS.Registry = NS.Registry or {}
local R = NS.Registry
local C = NS.Constants
local Util = NS.Util

-- The panel registry: the one owner of `db.profile.panels`. Every create, delete, rename and field
-- edit goes through here, so validation, clamping and the change broadcast can never be skipped by a
-- caller. The settings panel, the CLI and unlock-mode dragging are all just callers.
--
-- The panel SET is a structural registry and this module is its one runtime writer (architecture-§5;
-- the load pass is core/Database.lua): create, delete and rename edit the record list directly.
-- Per-panel FIELDS are schema rows -- `panel.<field>`, generated in settings/PanelSchema.lua and
-- addressed by the panel id -- so R:Set, R:SetPosition and every whole-record and bulk verb below
-- write them through SchemaRuntime.Set/SetMany, the one seam every profile setting already takes:
-- one validation, one `[Set]` line shape, one announce (PanelMaster#54).

-- Sole senders (architecture-§4): the two panel messages below are sent from this file and nowhere
-- else. `PanelsChanged` means the SET changed (a panel was added, deleted or renamed) and the whole
-- view must be rebuilt; `PanelChanged` means one panel's fields changed and only it needs
-- repainting. Keeping them distinct is what lets a drag repaint one frame instead of all of them.
-- Declared through LibKa0s-Bus-1.0's Catalog (core/BusSetup.lua): a STRICT table, so a mistyped
-- key raises at the read rather than sending nil. Receivers read R.MSG.PANELS / R.MSG.PANEL.
local MSG = NS.BusLib.Catalog(addonName, {
  PANELS = "Ka0s_PanelMaster_PanelsChanged",
  PANEL  = "Ka0s_PanelMaster_PanelChanged",
})
R.MSG = MSG

local function fire(message, ...)
  if NS.bus then NS.bus:SendMessage(message, ...) end
end

-- A refused verb, logged once with the guard's own reason and handed straight back to the caller
-- (debug-logging-§8's refusals, with the reason). The reason is the string the caller prints
-- anyway, so logging it builds nothing extra. The editor and the slash both reach these verbs, so
-- one line here covers "I pressed it and nothing happened" for every refusal the Registry makes.
-- A refusal the slash makes BEFORE it reaches a verb (`/pm panel` naming no panel, or an unknown
-- field) is not the Registry's, so settings/Slash.lua calls this same helper as R.Refuse: one
-- wording for every `[Panel] <verb> refused:` line, whichever file said no.
local function refuse(verb, fail, reason)
  NS.Debug("Panel", "%s refused: %s", verb, reason)
  return fail, reason
end
R.Refuse = refuse

-- ── The write seam (architecture-§5) ─────────────────────────────────────────────

-- The schema runtime, read at CALL time: settings/Schema.lua builds it after this file loads.
local function seam() return NS.SchemaRuntime end

-- Depth of the record-to-record writes in flight: Reset, CopyFrom, FitToArtwork, SetPosition,
-- Recover and ResetPositions. Their values come from a record, the template or the geometry, never
-- from a player's keyboard, so the `panel.<field>` rows' normalize REPAIRS them (R.SanitizeField)
-- instead of parsing them (settings/PanelSchema.lua's coercers): a texture copied from a panel
-- whose media addon has not loaded yet must copy, exactly as the raw copy and Sanitize always did,
-- rather than refuse the whole act. A value a player typed (R:Set) is parsed and repaired.
local recordWrites = 0

--- True while a record-to-record write is in flight (read by settings/PanelSchema.lua).
function R.InRecordWrite() return recordWrites > 0 end

-- Write `entries` onto one record as ONE act through SetMany: every entry validated first, then
-- stored, then one announce. `opts` is SetMany's (act, scope); the instance id is always the
-- record's own.
local function writeRecord(rec, entries, opts)
  opts = opts or {}
  opts.instanceId = rec.id
  recordWrites = recordWrites + 1
  local ok, done, err, why = pcall(seam().SetMany, entries, opts)
  recordWrites = recordWrites - 1
  if not ok then error(done, 0) end
  return done, err, why
end

-- The name a bulk act's one `[Set]` line gives its scope, or nil while logging is off: nothing else
-- reads it, so nothing builds it then (debug-logging-§4).
local function actScope(fmt, ...)
  if not (NS.State and NS.State.debug) then return nil end
  return fmt:format(...)
end

-- Depth of the multi-record sweeps in flight (Recover, ResetPositions). While one runs, the
-- per-record announce is held back, and the sweep sends ONE PanelsChanged at the end: a repaint per
-- record before the repaint of all of them would be a storm for one button press.
local sweeping = 0

-- Run `fn` as one multi-record act: one bracket, so ONE `[Set] <act> <scope>: N rows` line with N
-- the fields that actually changed, and no per-record announce.
local function sweepRecords(act, scope, fn)
  sweeping = sweeping + 1
  local ok, err = pcall(seam().BulkRun, act, scope, fn)
  sweeping = sweeping - 1
  if not ok then error(err, 0) end
end

-- The tail of a write to one panel's rows: the record-level repair every single-record verb has
-- always ended on, then the targeted repaint.
local function announceRecord(rid)
  local rec = R:Get(rid)
  if not rec then return end
  R.Sanitize(rec)
  fire(MSG.PANEL, rid)
end

--- The schema descriptor's `announce` (settings/Schema.lua): one write landed. Only a panel row
--- repaints a panel; a profile row's reaction is its own onChange, as it always was.
function R.AnnounceWrite(row, _, _, rid)
  if row.scope ~= "panel" or sweeping > 0 then return end
  announceRecord(rid)
end

--- The schema descriptor's `announceBatch`: one SetMany landed, all of it on one instance, so one
--- repaint for the whole act (a drag's four fields, a reset's fifty).
function R.AnnounceBatch(writes, rid)
  if sweeping > 0 then return end
  for _, w in ipairs(writes) do
    if w.row.scope == "panel" then return announceRecord(rid) end
  end
end

-- Match a value against the closed list a field belongs to (C.PANEL_FIELD_ENUM), returning the
-- CANONICAL member and the list itself: the member to store, the list for the rejection message.
--
-- One generic enum seam rather than a branch per field: artFill, artRotation and artLayer
-- are all closed sets that differ only in their contents, so four near-identical `elseif` arms in
-- R:Set would be four places to keep the coercion, the membership test and the error text agreeing.
-- Driven off the table instead, a fifth enum field later costs one C.PANEL_FIELD_ENUM row and
-- nothing else — the CLI, the validation and the sanitizer all pick it up untouched.
--
-- The coercion is chosen from the list's OWN element type rather than declared per field, because
-- the two cases already in play need different ones: artRotation stores numbers (`90`, so that
-- `artRotation / 90` is arithmetic rather than a parse) and the rest store tokens, matched in any case
-- (`visibility` stores General visibility's `inCombat`, the others upper-case words). A CLI
-- argument is always a string, so without this a typed `90` could never equal the stored 90.
local function enumMatch(field, value)
  local list = C.PANEL_FIELD_ENUM[field]
  if not list then return nil, nil end

  local tokens = type(list[1]) ~= "number"
  local wanted
  if tokens then wanted = tostring(value):upper() else wanted = tonumber(value) end

  for _, candidate in ipairs(list) do
    if (tokens and candidate:upper() or candidate) == wanted then return candidate, list end
  end
  return nil, list
end
R.EnumMatch = enumMatch

-- The live registry array. Returns an empty table (not nil) before the DB exists, so every caller
-- can iterate unconditionally.
function R:All()
  local p = NS.db and NS.db.profile
  return (p and p.panels) or {}
end

function R:Count()
  return #R:All()
end

-- ── Sanitize ────────────────────────────────────────────────────────────────────

-- The repair rules, as data. Almost every field in a panel record is repaired by one of five
-- identical shapes, so they are DECLARED here and applied by a loop below rather than written out
-- as fifty near-identical statements: a field added to C.PANEL_TEMPLATE later costs one row, and
-- the fallback is always the template's own value, which is the one thing that must never diverge.
-- The fields whose repair carries a real decision are written out by name, after the lists.

-- {field, min, max} — clamped into range, falling back to t[field].
local CLAMPED = {
  { "width",              C.MIN_SIZE,             C.MAX_SIZE },
  { "height",             C.MIN_SIZE,             C.MAX_SIZE },
  { "level",              C.MIN_PANEL_LEVEL,      C.MAX_PANEL_LEVEL },
  { "scale",              C.MIN_PANEL_SCALE,      C.MAX_PANEL_SCALE },
  { "borderSize",         C.MIN_BORDER,           C.MAX_BORDER },
  { "borderOffset",       C.MIN_BORDER_OFFSET,    C.MAX_BORDER_OFFSET },
  { "alpha",              0,                      1 },
  { "mouseoverAlpha",     0,                      1 },
  { "mouseoverFadeIn",    C.MIN_MOUSEOVER_FADE,   C.MAX_MOUSEOVER_FADE },
  { "mouseoverFadeOut",   C.MIN_MOUSEOVER_FADE,   C.MAX_MOUSEOVER_FADE },
  { "accentAlpha",        0,                      1 },
  { "accentThickness",    C.MIN_ACCENT_THICKNESS, C.MAX_ACCENT_THICKNESS },
  { "accentOffset",       C.MIN_ACCENT_OFFSET,    C.MAX_ACCENT_OFFSET },
  -- The accent bar's own border shares the panel border's bounds, so a value legal on one is legal
  -- on the other.
  { "accentBorderSize",   C.MIN_BORDER,           C.MAX_BORDER },
  { "accentBorderOffset", C.MIN_BORDER_OFFSET,    C.MAX_BORDER_OFFSET },
  { "artAlpha",           0,                      1 },
  { "artScale",           C.MIN_ART_SCALE,        C.MAX_ART_SCALE },
  { "labelFontSize",      C.MIN_LABEL_FONT_SIZE,  C.MAX_LABEL_FONT_SIZE },
  { "labelX",             C.MIN_LABEL_OFFSET,     C.MAX_LABEL_OFFSET },
  { "labelY",             C.MIN_LABEL_OFFSET,     C.MAX_LABEL_OFFSET },
  -- Attach to a frame (#13): the four sides' paddings share one bound.
  { "padLeft",            C.MIN_ATTACH_PAD,       C.MAX_ATTACH_PAD },
  { "padRight",           C.MIN_ATTACH_PAD,       C.MAX_ATTACH_PAD },
  { "padTop",             C.MIN_ATTACH_PAD,       C.MAX_ATTACH_PAD },
  { "padBottom",          C.MIN_ATTACH_PAD,       C.MAX_ATTACH_PAD },
}

-- Numbers deliberately left UNBOUNDED. The panel's own offsets are not clamped to the screen: a
-- legitimate multi-monitor or high-resolution layout can carry offsets far outside the current
-- UIParent, and clamping on every write would quietly destroy that layout the first time the user
-- logged in at a lower resolution. Recovering a genuinely unreachable panel is R.Recover's job, and
-- it runs on demand. The art offset is unbounded for the same reason: it is measured against a panel
-- whose size is not known here, and a bound invented at this point would clamp a perfectly good
-- placement on a large panel the first time the record was touched.
local FREE_NUMBERS = { "x", "y", "artX", "artY" }

-- Names that must be a NON-EMPTY string; an empty one is a dropped key rather than a choice.
--
-- Media names are kept as free strings and NOT validated against the live LibSharedMedia list: an
-- addon that registers a texture may load after this one, so a name that resolves to nothing right
-- now can be perfectly valid a second later. Compat.FetchMedia degrades at render time instead,
-- which keeps the user's choice in the file rather than silently rewriting it to the default.
--
-- artTexture is NOT validated against the live catalog here for the same reason: an id that resolves
-- to nothing right now can be perfectly valid a moment later (an art pack appending to the artwork
-- catalog loads after this addon), and BuildArtSpec already degrades an unresolvable id to "draw
-- nothing" at render time. Rewriting it to "None" on the first touch would destroy the user's choice
-- permanently to fix a problem that fixes itself. R:Set still refuses a typo up front, which is when
-- there is somebody to tell. artCustomPath is NOT on this list — see REPAIR.artCustomPath.
local NONEMPTY_STRINGS = {
  "bgTexture", "borderTexture", "accentTexture", "accentBorderTexture", "artTexture", "labelFont",
}

local POINT_FIELDS = { "point", "relPoint", "artPoint", "labelPoint" }

-- The closed lists snap back to their template default when what is stored is not a member.
-- A hand-edited SavedVariables file carrying artFill = "COVER" must not reach the renderer: every
-- fill branch computes a different rectangle and a different set of texture coordinates, so an
-- unknown token would either fall through to whichever branch happens to be last or produce a nil
-- size that lands in SetSize — a Lua error inside a paint, which aborts the rest of that panel's
-- render and leaves it half-drawn. Snapping to the default here means the worst outcome of a
-- corrupt file is artwork that looks wrong, which the user can see and re-pick.
--
-- enumMatch also normalizes case, so a lower-case token typed straight into the file is repaired
-- rather than discarded. artBlend is one of them: BuildArtSpec also guards it, but the stored value
-- must be a member too, or CopyFrom carries the junk on to the next panel.
local ENUM_FIELDS = { "visibility", "artFill", "artRotation", "artLayer", "artBlend", "labelOutline" }

-- Flags coerced to a real boolean. `enabled` is NOT one of them — nil means enabled there, which is
-- the opposite default and is written out as REPAIR.enabled below.
local BOOL_FIELDS = { "mouseover", "accentEnabled", "artFlipH", "artFlipV", "artDesaturate",
                      "labelEnabled", "labelShadow" }

-- field -> repair(value, templateValue) -> the value to store. Built ONCE from the rule lists above,
-- plus the handful of fields whose repair is a decision of its own, so the whole-record repair
-- (R.Sanitize) and the per-field one every schema write runs (R.SanitizeField, the `panel.<field>`
-- rows' normalize in settings/PanelSchema.lua) are one table and cannot diverge.
local REPAIR = {}

for _, rule in ipairs(CLAMPED) do
  local lo, hi = rule[2], rule[3]
  REPAIR[rule[1]] = function(v, t) return Util.Clamp(v, lo, hi, t) end
end

local function freeNumber(v, t)
  v = tonumber(v)
  if Util.IsFinite(v) then return v end
  return t
end
local function nonEmptyString(v, t)
  if type(v) ~= "string" or v == "" then return t end
  return v
end
local function anchorPoint(v, t)
  if Util.IsPoint(v) then return v end
  return t
end
local function flag(v) return v and true or false end
local function color(v, t) return Util.Color(v, t) end

for _, field in ipairs(FREE_NUMBERS) do REPAIR[field] = freeNumber end
for _, field in ipairs(NONEMPTY_STRINGS) do REPAIR[field] = nonEmptyString end
for _, field in ipairs(POINT_FIELDS) do REPAIR[field] = anchorPoint end
for _, field in ipairs(ENUM_FIELDS) do
  REPAIR[field] = function(v, t) return enumMatch(field, v) or t end
end
for _, field in ipairs(BOOL_FIELDS) do REPAIR[field] = flag end
-- Class-color flags, driven off C.COLOR_FIELDS so a color added later needs no edit here.
for _, companion in pairs(C.COLOR_FIELDS) do REPAIR[companion] = flag end

-- Anything but an explicit false means enabled.
function REPAIR.enabled(v) return v ~= false end

-- Strata has its own predicate rather than a rule table row: it is the one token field that is not
-- a point.
function REPAIR.strata(v, t)
  if Util.IsStrata(v) then return v end
  return t
end

REPAIR.bgColor, REPAIR.borderColor, REPAIR.artColor = color, color, color
REPAIR.accentColor, REPAIR.accentBorderColor = color, color
REPAIR.labelColor = color

-- The accent edge set is normalized rather than defaulted: an EMPTY set is a legitimate state
-- (the user unticked every edge) and must not be quietly repopulated with TOP, so only a
-- non-table falls back to the template's.
function REPAIR.accentEdges(v, t) return Util.EdgeSet(type(v) == "table" and v or t) end

-- An EMPTY custom path is a legitimate state — the user has picked Custom and has not typed the
-- path yet — so only a non-string falls back, the same distinction the accent edge set makes.
function REPAIR.artCustomPath(v, t)
  if type(v) ~= "string" then return t end
  return v
end

-- The label's text (#2). An EMPTY string is a legitimate state, as artCustomPath's is: the switch
-- is what turns the label off, and a player who has ticked it and not typed yet holds "". A
-- non-string falls back. The label is one line, so a line break or a tab (pasted, or written into
-- the file) becomes a space rather than wrapping the text past the panel, and the text is held to
-- C.MAX_LABEL_TEXT bytes, cut back to the last whole UTF-8 character so a multi-byte name is never
-- left with half a character at the end.
function REPAIR.labelText(v, t)
  if type(v) ~= "string" then return t end
  v = v:gsub("[%c]", " ")
  if #v <= C.MAX_LABEL_TEXT then return v end
  v = v:sub(1, C.MAX_LABEL_TEXT)
  -- Drop a trailing partial sequence: continuation bytes (0x80-0xBF) after a lead byte whose
  -- sequence the cut ended early.
  local i = #v
  while i > 0 and v:byte(i) >= 0x80 and v:byte(i) < 0xC0 do i = i - 1 end
  if i > 0 and v:byte(i) >= 0xC0 then
    local lead = v:byte(i)
    local need = lead >= 0xF0 and 4 or lead >= 0xE0 and 3 or 2
    if #v - i + 1 < need then v = v:sub(1, i - 1) end
  end
  return v
end

-- The target frame's name (#13). EMPTY is the off state, as labelText's is, so only a non-string
-- falls back. Whitespace round it is trimmed (a global name never carries any, and a pasted name
-- often does), and a name past C.MAX_ATTACH_NAME bytes is no frame's name, so it is dropped rather
-- than cut into a different one. Not checked against the live globals here: the frame may belong to
-- an addon that has not loaded yet, and modules/PanelAttach.lua re-resolves the name when one does.
function REPAIR.attachTo(v, t)
  if type(v) ~= "string" then return t end
  v = v:match("^%s*(.-)%s*$")
  if #v > C.MAX_ATTACH_NAME then return t end
  return v
end

--- The record keys with NO rule, stored as given: identity, not preferences. `name` is cleaned by
--- R.Sanitize and the rename verb, `frameName` and `id` are stamped once at create. Read-only; the
--- headless property case proves every other C.PANEL_TEMPLATE key has a rule.
R.UNREPAIRED_FIELDS = { "name", "frameName", "id" }

--- One field's repair: the value a stored `field` must hold, given `value`. A field with no rule is
--- stored as given. PURE, and the per-field half of R.Sanitize below.
function R.SanitizeField(field, value)
  local repair = REPAIR[field]
  if not repair then return value end
  return repair(value, C.PANEL_TEMPLATE[field])
end

-- Fill every missing field from the template and clamp every numeric one into range. PURE with
-- respect to the DB — it mutates the record it is handed and returns it, so it is equally usable on
-- a stored record, on a candidate that has not been stored yet, and in a headless test.
--
-- The whole-record repair: at create, on a profile switch, and once after every single-record write
-- (R.AnnounceWrite below), so an old record missing a field added in a later build is repaired the
-- first time it is touched and a hand-edited SavedVariables file cannot feed a string width into
-- SetWidth. The written field itself was already repaired by its row's normalize.
function R.Sanitize(rec)
  if type(rec) ~= "table" then return nil end
  local t = C.PANEL_TEMPLATE

  rec.name = Util.CleanName(rec.name) or t.name

  -- The stored frame name is stamped at create and NEVER recomputed from the name afterwards — that
  -- is the whole point of storing it (see R.FrameName). So this fills it only when it is missing:
  -- a record from a build before frame names were stored, or a hand-edited SavedVariables file that
  -- dropped the key. Deriving it from the current name is exactly what the old build would have
  -- rendered it as, so an upgrade is invisible.
  --
  -- NS:RunMigrations stamps the whole profile at login; this is the same repair reached from the
  -- write seam, for a record that arrives by some other route (an imported profile, a test).
  if type(rec.frameName) ~= "string" or rec.frameName == "" then
    rec.frameName = Util.FrameName(rec.name)
  end

  for field, repair in pairs(REPAIR) do rec[field] = repair(rec[field], t[field]) end
  return rec
end

-- ── Frame name ──────────────────────────────────────────────────────────────────

-- The global frame name this panel's frame carries, e.g. `PanelMaster_Panel_Chat_BG`. Part of the
-- addon's public contract: other addons anchor to it by name (see C.FRAME_NAME_PREFIX).
--
-- STORED on the record and stamped once at create time, rather than derived from the name on every
-- read. A frame's name is immutable after CreateFrame, so a name-derived frame name meant a rename
-- had to abandon the old frame and stand up a new one — which orphaned every external anchor
-- silently and leaked one frame per rename. Stamping it at create makes the frame name a property of
-- the panel's IDENTITY, like its id, so a rename is a relabel and nothing else.
--
-- The fallback is the migration path in one expression: a record written before this build carries
-- no `frameName`, and deriving it from the name reproduces exactly the name its frame already has.
function R.FrameName(rec)
  if not rec then return Util.FrameName(nil) end
  if type(rec.frameName) == "string" and rec.frameName ~= "" then return rec.frameName end
  return Util.FrameName(rec.name)
end

-- Is `frameName` already carried by a panel other than `exceptID`?
--
-- Two frames cannot share a global name: the second would either fail to be created or silently
-- steal the first's global, and anything anchored to it would end up attached to the wrong panel.
-- Names are unique, but frame names are COARSER than names — "Chat BG" and "Chat-BG" are two legal
-- panel names that slugify to one frame name — so this is a check of its own, not a corollary of the
-- name check.
--
-- Compares against the STORED frame name rather than re-slugifying each name, because after a rename
-- the two no longer agree and it is the stored one that a frame actually answers to.
local function frameNameTaken(frameName, exceptID)
  for _, rec in ipairs(R:All()) do
    if rec.id ~= exceptID and R.FrameName(rec) == frameName then return rec end
  end
  return nil
end

-- ── Lookup ──────────────────────────────────────────────────────────────────────

function R:Get(id)
  for _, rec in ipairs(R:All()) do
    if rec.id == id then return rec end
  end
  return nil
end

-- Find by name, case-insensitively. Names are what the user types at the CLI, and requiring them to
-- reproduce the exact casing of a name they chose themselves is friction with no upside. Returns the
-- record and its index. Util.FoldName, not string.lower: the latter is ASCII-only, so an accented,
-- Greek or Cyrillic name in another case was a second panel (PM-R-01). This is also the duplicate
-- check create and rename rely on, independent of the frame-name slug.
function R:FindByName(name)
  name = Util.CleanName(name)
  if not name then return nil end
  local folded = Util.FoldName(name)
  for i, rec in ipairs(R:All()) do
    if Util.FoldName(rec.name) == folded then return rec, i end
  end
  return nil
end

-- Resolve whatever the user typed — a name or a numeric id — to a record. The CLI accepts both, so
-- this is the one place that decides which is which. A name wins over an id: a user who names a
-- panel "2" means that panel, not the one whose id happens to be 2.
function R:Resolve(key)
  if key == nil then return nil end
  local byName = R:FindByName(key)
  if byName then return byName end
  local id = tonumber(key)
  if id then return R:Get(id) end
  return nil
end

-- ── Create / delete / rename ────────────────────────────────────────────────────

-- The four "new panel" settings, applied over C.PANEL_TEMPLATE.
--
-- ONE function with two callers, because the two callers must not be able to disagree: R:Reset's
-- own comment is that "reset this panel" and "make a new one" land on the same state, and that was
-- true only for as long as both were two hand-written lines. Size joined strata and opacity as a
-- setting in the tabbed-panel pass, and two more hand-written lines in each place is exactly how
-- the drift the comment forbids gets in.
--
-- A field falls back to whatever C.PANEL_TEMPLATE already put there, so a profile written before
-- these settings existed (or one hand-edited to nonsense) still creates the panel this addon has
-- always created rather than one with a nil width. Sanitize clamps afterwards either way.
local function applyNewPanelDefaults(rec, p)
  local s = p.settings or {}
  rec.width  = tonumber(s.defaultWidth)  or rec.width
  rec.height = tonumber(s.defaultHeight) or rec.height
  rec.strata = s.defaultStrata or rec.strata
  rec.alpha  = tonumber(s.defaultAlpha)  or rec.alpha
end

-- Create a panel. Returns (record) on success, or (nil, reason) — never a bare nil, so every caller
-- has something to print.
--
-- `overrides` is an optional partial record (the CLI passes one). New panels pick up the profile's
-- four new-panel defaults (size, strata, opacity), which is what makes those settings meaningful; an
-- override still wins, because it is applied afterwards.
-- The create itself, WITHOUT the broadcast, which R:New sends.
local function create(name, overrides)
  local p = NS.db and NS.db.profile
  if not p then return nil, "database not ready" end

  name = Util.CleanName(name)
  if not name then return nil, "a panel needs a name" end
  if R:FindByName(name) then return nil, ("a panel named '%s' already exists"):format(name) end
  -- The frame name this panel would be born with. Checked BEFORE the record is made, because the
  -- stamp is permanent: unlike the old derived name, a clash discovered later cannot be fixed by
  -- renaming the panel.
  local frameName = Util.FrameName(name)
  local clash = frameNameTaken(frameName)
  if clash then
    return nil, ("'%s' would share the frame name %s with '%s' \226\128\148 pick another name")
      :format(name, frameName, clash.name)
  end

  local rec = Util.DeepCopy(C.PANEL_TEMPLATE)
  rec.name = name
  applyNewPanelDefaults(rec, p)

  if type(overrides) == "table" then
    for k, v in pairs(overrides) do
      if k ~= "id" then rec[k] = Util.DeepCopy(v) end   -- the id is ours to assign, never theirs
    end
  end

  rec.id = p.nextID or 1
  p.nextID = rec.id + 1
  -- Stamped AFTER the overrides loop, alongside the id and for the same reason: both are identity,
  -- and neither is a caller's to supply. A CLI override that carried a frameName
  -- would otherwise hand this panel another panel's global.
  rec.frameName = frameName

  R.Sanitize(rec)
  p.panels[#p.panels + 1] = rec

  NS.Debug("Panel", "created '%s' (id %s)", rec.name, rec.id)
  return rec
end

function R:New(name, overrides)
  local rec, reason = create(name, overrides)
  if not rec then return refuse("create", nil, reason) end
  fire(MSG.PANELS)
  return rec
end

-- The delete itself, WITHOUT the broadcast, which R:Delete sends — the mirror of `create`.
local function destroy(p, rec)
  for i, candidate in ipairs(p.panels) do
    if candidate.id == rec.id then
      table.remove(p.panels, i)
      break
    end
  end

  -- Drop any session state keyed on this id. Ids are never reused, so a stale entry would never be
  -- read again — but it would accumulate for the session and show up in a `/pm diagnostics` report
  -- as an unlocked panel that does not exist.
  NS.State.unlockedPanels[rec.id] = nil

  NS.Debug("Panel", "deleted '%s' (id %s)", rec.name, rec.id)
end

function R:Delete(key)
  local p = NS.db and NS.db.profile
  if not p then return refuse("delete", false, "database not ready") end
  local rec = R:Resolve(key)
  if not rec then return refuse("delete", false, ("no panel called '%s'"):format(tostring(key))) end

  destroy(p, rec)
  fire(MSG.PANELS)
  return true, rec.name
end

-- Restore one panel to how a freshly created panel would look, keeping only its identity.
--
-- "Reset" means the whole record — size, position, anchor, strata, textures, colors, mouseover —
-- not just appearance. A partial reset that left the panel where it was would be a different,
-- fuzzier promise, and the user would have to work out which half it covered.
--
-- `id`, `name` and `frameName` survive, because they are what the panel IS rather than how it looks:
-- resetting must not change the frame name and break anything anchored to it.
--
-- The profile's New-Panel-Defaults are applied exactly as R:New applies them, so "reset" and "make a
-- new one" land on the same state — otherwise the two would drift the moment a user changed their
-- defaults.
-- Drop every key on `rec` that is neither identity nor a template field, answering how many went:
-- the half of the old wipe-and-refill that writing the declared fields does not reproduce.
local function stripUndeclared(rec)
  local n = 0
  for k in pairs(rec) do
    if k ~= "id" and k ~= "frameName" and C.PANEL_TEMPLATE[k] == nil then rec[k], n = nil, n + 1 end
  end
  return n
end

function R:Reset(key)
  local p = NS.db and NS.db.profile
  if not p then return refuse("reset", false, "database not ready") end
  local rec = R:Resolve(key)
  if not rec then return refuse("reset", false, ("no panel called '%s'"):format(tostring(key))) end

  local fresh = Util.DeepCopy(C.PANEL_TEMPLATE)
  applyNewPanelDefaults(fresh, p)
  local entries = {}
  for _, field in ipairs(C.PANEL_FIELD_ORDER) do
    if field ~= "name" then entries[#entries + 1] = { path = "panel." .. field, value = fresh[field] } end
  end

  -- A bulk reset: ONE [Set] line, N the fields it changed (debug-logging-§10). The bracket is opened
  -- here rather than by SetMany's own `act`, so the keys the old wipe also removed -- anything the
  -- template does not declare, left by an older build -- count into the same N. The announce is a
  -- field-level one, not a structural one: the SET of panels is unchanged, so the targeted repaint is
  -- the honest message, and the settings editor refreshes its stale widgets itself.
  seam().BulkRun("reset", actScope("'%s'", rec.name), function()
    seam().BulkAdd(stripUndeclared(rec))
    writeRecord(rec, entries)
  end)
  return true, rec.name
end

-- Fields a copy never carries across, because they are what make a panel *that* panel rather than
-- a description of how it looks.
--
-- `id`, `name` and `frameName` are identity: copying them would either clash or rename — and
-- copying the frame name in particular would hand the target another panel's global, which is the
-- one collision the registry spends two checks preventing. The four geometry fields
-- are position — the whole reason to copy settings from another panel is to make this one MATCH it
-- while staying where it is; a copy that also moved it would land the two exactly on top of each
-- other, which is never what was wanted. Size IS copied: two panels of matching appearance usually
-- want matching dimensions, and unlike position that does not make one of them disappear.
--
-- `attachTo` (#13) is position too, for the same reason: two panels attached to one frame land
-- exactly on top of each other. Its four paddings ARE copied, because they are how the panel looks
-- round a frame and they do nothing until this panel is attached to one of its own.
local COPY_EXCLUDED = {
  id = true, name = true, frameName = true,
  point = true, relPoint = true, x = true, y = true, attachTo = true,
}

-- Copy every appearance setting from one panel onto another.
--
-- Returns (true, sourceName) or (false, reason). Copies the declared panel fields only: a key an older
-- build left on the source is not a setting, and no row would accept it.
function R:CopyFrom(targetKey, sourceKey)
  local target = R:Resolve(targetKey)
  if not target then return refuse("copy", false, ("no panel called '%s'"):format(tostring(targetKey))) end
  local source = R:Resolve(sourceKey)
  if not source then return refuse("copy", false, ("no panel called '%s'"):format(tostring(sourceKey))) end
  if source.id == target.id then return refuse("copy", false, "a panel cannot copy from itself") end

  local entries = {}
  for _, field in ipairs(C.PANEL_FIELD_ORDER) do
    if not COPY_EXCLUDED[field] and source[field] ~= nil then
      entries[#entries + 1] = { path = "panel." .. field, value = source[field] }
    end
  end
  -- A bulk copy: ONE [Set] line, N the fields it changed (debug-logging-§10). The seam copies each
  -- value on the way in, so the two panels never share a color array.
  writeRecord(target, entries,
    { act = "copy", scope = actScope("from '%s' to '%s'", source.name, target.name) })
  return true, source.name
end

-- Everything the session holds that is keyed on a panel id, dropped in one act: a profile switch
-- makes every id name a different panel, `DeleteAll` makes every id name none. `NS.State.unlocked`
-- stays out, for the reason dropSessionIDs gives.
local function clearPanelSessionState()
  for id in pairs(NS.State.unlockedPanels) do NS.State.unlockedPanels[id] = nil end
  NS.State.previewPanels = nil   -- the skin picker preview's copy of them (core/SkinSetup.lua)
end

-- Re-read the registry after the active AceDB profile changed underneath it.
--
-- Lives here, rather than in core/Database.lua where the profile callbacks are registered, so that
-- `Ka0s_PanelMaster_PanelsChanged` keeps exactly ONE sender (architecture-§4). A profile switch IS a
-- wholesale change to the set of panels, so that message is precisely the right one.
--
-- Every record is re-sanitized on the way in: a profile created by an older build, or copied from
-- one, can be missing fields this build expects, and this is the first moment it is looked at.
-- EVERY SESSION TABLE KEYED BY PANEL ID IS DROPPED FIRST, and this is the load-bearing half.
--
-- Panel ids are allocated per PROFILE — `nextID` lives in `db.profile` and a fresh profile starts at
-- 1 — so the same id names a different panel in every profile, and any id held in session state is
-- not stale-but-harmless after a switch, it is a live reference to somebody else's panel. Two
-- tables hold one:
--
--   NS.State.unlockedPanels — a panel in the incoming profile came up individually unlocked, with a
--                           drag handle the user never asked for, because it happened to inherit an
--                           id someone unlocked in the profile they left.
--   NS.Unlock's pendingPanels — the same, for unlocks deferred by combat.
--
-- This is exactly the sweep R:DeleteAll does — `clearPanelSessionState` above is the one copy of
-- it — and for the same reason: an incoming profile shares no identity with the outgoing one, so
-- nothing keyed on the outgoing one survives. Done
-- BEFORE Sanitize and the broadcast, so no consumer can observe the half-swapped state.
--
-- The global unlock flag is deliberately NOT cleared. It is a mode the user put the SCREEN in, not a
-- claim about any particular panel, and a profile switch mid-edit that silently re-locked everything
-- would be its own surprise.
local function dropSessionIDs()
  clearPanelSessionState()
  if NS.Unlock and NS.Unlock.ForgetPending then NS.Unlock:ForgetPending() end
  -- The Panels page's open editor is the fourth holder of an id, for the same reason and with the
  -- same consequence: it would resolve to whichever panel the incoming profile has under that id.
  if NS.PanelEditor and NS.PanelEditor.ForgetSelection then NS.PanelEditor:ForgetSelection() end
end

-- Logs nothing: the profile handler (core/Database.lua) words the line by the event that got here.
function R:ReloadProfile()
  dropSessionIDs()
  for _, rec in ipairs(R:All()) do R.Sanitize(rec) end
  fire(MSG.PANELS)
end

-- Remove every panel. Returns how many went, so the caller can report it.
function R:DeleteAll()
  local p = NS.db and NS.db.profile
  if not p then return 0 end
  local n = #p.panels
  for i = n, 1, -1 do p.panels[i] = nil end

  -- Same sweep `destroy` does per panel, and for the same reason: an id that no longer exists would
  -- linger in the session state for the rest of the session and show up in a `/pm diagnostics`
  -- report as an unlocked panel that is not there. Nothing survives an empty registry, so the whole sweep runs
  -- wholesale rather than id by id.
  clearPanelSessionState()
  -- One trace for the whole purge (debug-logging-§8): `destroy` is never called on this path.
  if n == 0 then
    NS.Debug("Panel", "delete all: no panels")
    return 0
  end
  NS.Debug("Panel", "deleted all %s panel(s)", n)
  fire(MSG.PANELS)
  return n
end

function R:Rename(key, newName)
  local rec = R:Resolve(key)
  if not rec then return refuse("rename", false, ("no panel called '%s'"):format(tostring(key))) end
  newName = Util.CleanName(newName)
  if not newName then return refuse("rename", false, "a panel needs a name") end

  -- Renaming a panel to a different case of its own name is a legitimate edit ("chat bg" → "Chat
  -- BG"), so the collision check must ignore the panel being renamed rather than just testing for
  -- any match.
  local clash = R:FindByName(newName)
  if clash and clash.id ~= rec.id then
    return refuse("rename", false, ("a panel named '%s' already exists"):format(newName))
  end

  -- No frame-name check here, deliberately. The frame name is stamped at create and a rename does
  -- not touch it (see R.FrameName), so renaming cannot produce a collision — there is no second
  -- global being claimed. That also means a rename no longer has to be refused for slugging to a
  -- name already in use: "Chat-BG" is now a legal new name for a panel even while "Chat BG" exists,
  -- because the two keep the distinct frame names they were born with.
  local old = rec.name
  rec.name = newName
  NS.Debug("Panel", "renamed '%s' -> '%s' (frame name stays %s)", old, newName, R.FrameName(rec))
  fire(MSG.PANELS)   -- structural: the name is how every list and dropdown labels the panel
  return true, old
end

-- ── Fit to artwork ──────────────────────────────────────────────────────────────

-- Set a panel to the artwork's own pixel dimensions -- BOTH axes.
--
-- A 1024x1024 bundled piece gives a 1024x1024 panel; a three-section Sunn bar is 1536x256 and gives
-- exactly that. For a composed row the size is the VIRTUAL bar's, not one section's, because
-- Artwork.NativeSize already answers for the whole piece a panel draws.
--
-- This deliberately replaces an earlier design that derived only the HEIGHT, keeping the width the
-- user had chosen. That was the right call while fitting was an always-on flag: a mode that
-- reshaped panels on every width change had to disturb as little as possible, and adopting native
-- size would have thrown a 1024px wall across the screen for one piece and a letterbox for another.
-- As a BUTTON the trade inverts -- nothing happens unless it is pressed, so the honest answer to
-- "fit this panel to its artwork" is the artwork's actual size, and a panel that comes out too big
-- is resized by the same hand that asked.
--
-- A no-op unless the panel actually draws something: one naming art that is not installed keeps the
-- shape it had, so pressing the button with a missing Sunn pack reports nothing rather than
-- collapsing the panel.
--
-- ROTATION and SCALE are part of the answer, because they are part of how big the art actually is
-- on screen. A quarter turn transposes the axes, so a 1536x256 bar turned 90 degrees wants a
-- 256x1536 panel; and artScale is the multiplier the art is drawn at, so a piece at 0.5 wants half
-- the panel. Ignoring either produced a panel the art then sat inside letterboxed, which is exactly
-- what pressing this is meant to eliminate.
--
-- The target is the size STATIC draws the art at -- the piece's own presented size, which is what
-- "fit the panel to the artwork" means. At the resulting size STRETCH, FILL and TILE have nothing
-- left to distort, crop or repeat either.
--
-- FIT is the one fill that will still not fill the panel, and that is FIT's own definition rather
-- than a miss here: it contains the art in the panel and THEN applies artScale, so at scale 0.5 it
-- draws at half of whatever it was given. Fitting to FIT's output instead would be a fixed point
-- only at scale 1 and a shrinking spiral below it -- press twice at 0.5 and the panel is a quarter
-- the size, press again and it is a sixteenth.
--
-- Unpublished and side-effect-free beyond the record it is handed: it mutates and reports whether
-- anything moved, but does not sanitize, fire or log. R:FitToArtwork runs it on a COPY and writes
-- the answer through the seam.
function R.ApplyArtSize(rec)
  if type(rec) ~= "table" then return false end
  -- Guarded on its own line, NOT as `local w, h = NS.Artwork and ... and NativeSize(rec)`. An `and`
  -- chain is adjusted to ONE value in a multiple assignment, so that spelling silently drops `h` and
  -- the fit becomes a half-applied no-op that looks correct.
  if not (NS.Artwork and NS.Artwork.NativeSize) then return false end
  local w, h = NS.Artwork.NativeSize(rec)
  if not w or not h then return false end

  -- Read through the same enum/clamp seams the fill math uses, so a record holding junk fits to the
  -- size it will actually be DRAWN at rather than to the junk. A rotation of "banana" is 0 in both
  -- places, not 0 here and a fallback there.
  local rotation = C.PANEL_FIELD_ENUM.artRotation and tonumber(rec.artRotation) or nil
  if rotation ~= 90 and rotation ~= 180 and rotation ~= 270 then rotation = 0 end
  if rotation == 90 or rotation == 270 then w, h = h, w end

  local scale = Util.Clamp(rec.artScale, C.MIN_ART_SCALE, C.MAX_ART_SCALE,
    C.PANEL_TEMPLATE.artScale)
  w, h = w * scale, h * scale

  -- Rounded to whole pixels: a fractional frame size renders on a half-pixel boundary and blurs the
  -- border, and the stored value is what every later comparison reads. Both the overlap crop
  -- (256 x 0.70703 = 181.0) and any non-integer scale get here, so this is well traveled.
  local width = math.floor(w + 0.5)
  local height = math.floor(h + 0.5)
  if width == rec.width and height == rec.height then return false end
  rec.width, rec.height = width, height
  return true
end

-- Fit one panel to its artwork, once, and tell the caller what happened.
--
-- The published seam, and deliberately shaped like R:Set rather than like a widget callback: the
-- editor button and `/pm panel <name> fitart` are both callers, and an action that sanitized in one
-- path and not the other is the kind of divergence the single write seam exists to prevent.
--
-- The adopted size is written through the panel.width / panel.height rows, so it meets the same
-- MIN/MAX clamp every stored size does and a 4096px piece cannot push a panel outside
-- C.MIN_SIZE/C.MAX_SIZE. A clamp is why the success value is read back off the record rather than
-- returned from the arithmetic.
--
-- Returns false plus a reason the caller can print, rather than failing silently. "This panel draws
-- no artwork" and "the art it names is not installed" are the two ways a player reaches this button
-- and sees nothing happen, and both deserve a sentence.
function R:FitToArtwork(key)
  local rec = R:Resolve(key)
  if not rec then return refuse("fit", false, ("no panel called '%s'"):format(tostring(key))) end

  local probe = Util.DeepCopy(rec)
  if not R.ApplyArtSize(probe) then
    if not (NS.Artwork and NS.Artwork.NativeSize and NS.Artwork.NativeSize(rec)) then
      return refuse("fit", false, "this panel draws no artwork to fit to")
    end
    return refuse("fit", false, "already fitted to its artwork")
  end

  -- Two `[Set]` lines, one per axis, each naming the panel: the write is the trace.
  writeRecord(rec, { { path = "panel.width", value = probe.width },
                     { path = "panel.height", value = probe.height } })
  return true, rec.width, rec.height
end

-- ── Field edits ─────────────────────────────────────────────────────────────────

-- The write seam for one panel field. Every field control in the editor and the CLI `set` route
-- through here (a drag-stop takes R:SetPosition below), and here hands the write to the schema
-- seam with the panel id: the `panel.<field>` row parses and repairs the value, the seam stores it
-- and writes the one `[Set]` line, and R.AnnounceWrite repaints the panel. Name lookup, the `name`
-- route and the refusal trace stay here, because they are about the panel rather than the field.
function R:Set(key, field, value)
  local rec = R:Resolve(key)
  if not rec then return refuse("set", false, ("no panel called '%s'"):format(tostring(key))) end

  local kind = C.PANEL_FIELD_TYPE[field]
  if not kind then return refuse("set", false, ("unknown field '%s'"):format(tostring(field))) end

  -- `name` is routed to Rename rather than written directly: it is the only field with a uniqueness
  -- constraint, and it is identity rather than a setting, so it has no schema row at all.
  if field == "name" then return R:Rename(rec.id, value) end

  -- A panel cannot back itself, nor a panel that (through its own target, and so on) backs it: the
  -- two frames' anchors would depend on each other, which the client refuses. Asked here, where the
  -- panel is known, rather than in the row's normalize, which sees the value alone. The render
  -- re-asks (modules/PanelAttach.lua), for a loop a profile copy or a hand edit built.
  if field == "attachTo" and NS.PanelAttach then
    local why = NS.PanelAttach.CycleReason(rec, NS.PanelSchema and NS.PanelSchema.Coerce(field, value)
      or value)
    if why then return refuse("set", false, why) end
  end

  -- The row's refusal is `false, "invalid value", why`; the coercer's sentence is the `why`, and it
  -- is what the player is shown.
  local ok, err, why = seam().Set("panel." .. field, value, rec.id)
  if not ok then
    why = why or err
    NS.Debug("Panel", "set '%s'.%s refused: %s", rec.name, field, why)
    return false, why
  end
  return true
end

-- Move a panel to an absolute offset, and optionally re-anchor it. Its own seam rather than R:Set
-- calls because a drag changes up to four fields together (Unlock's drag-stop passes the point and
-- relPoint the frame ended up on), and one SetMany is one act with one repaint for one gesture.
function R:SetPosition(key, x, y, point, relPoint)
  local rec = R:Resolve(key)
  if not rec then return refuse("move", false, ("no panel called '%s'"):format(tostring(key))) end
  local entries = {}
  if point ~= nil then entries[#entries + 1] = { path = "panel.point", value = point } end
  if relPoint ~= nil then entries[#entries + 1] = { path = "panel.relPoint", value = relPoint } end
  -- A non-finite coordinate is dropped exactly as a non-number is (PanelMaster-R-03).
  x, y = tonumber(x), tonumber(y)
  if Util.IsFinite(x) then entries[#entries + 1] = { path = "panel.x", value = x } end
  if Util.IsFinite(y) then entries[#entries + 1] = { path = "panel.y", value = y } end
  if #entries == 0 then return true end
  return (writeRecord(rec, entries))
end

-- ── Formatting ──────────────────────────────────────────────────────────────────

-- One field's value → display string, shared by `/pm panel show`, the CLI set echo and the `[Set]`
-- line (settings/Schema.lua's format hook), so the three can never render the same value
-- differently.
function R.FormatField(rec, field)
  return R.FormatValue(field, rec and rec[field])
end

function R.FormatValue(field, v)
  if v == nil then return "nil" end
  local kind = C.PANEL_FIELD_TYPE[field]
  if kind == "color" then return Util.FormatColor(v) end
  if kind == "edges" then return Util.FormatEdges(v) end
  -- An unattached panel reads `none`, the word that detaches one at the CLI (#13).
  if kind == "frame" and v == "" then return "none" end
  if type(v) == "boolean" then return v and "true" or "false" end
  if type(v) == "number" then
    -- Alpha is fractional; everything else is a whole UI unit and reads better without ".00".
    if field == "alpha" then return ("%.2f"):format(v) end
    return tostring(Util.Round(v) == v and Util.Round(v) or v)
  end
  return tostring(v)
end

-- ── Off-screen recovery ─────────────────────────────────────────────────────────

-- Drag a panel back into view if its anchor has ended up outside the screen — after a resolution
-- change, a UI-scale change, or a copied profile from a different monitor. Returns the number of
-- panels moved, for the caller to report; one [Set] line counts the offsets. Nothing here runs
-- automatically: a panel deliberately parked mostly off-screen is a legitimate design, so recovery
-- is `/pm recover` and the settings button, never a login-time sweep.
-- The legal offset range depends on WHICH point the offset is measured from: a CENTER-anchored
-- panel runs -w/2..+w/2, a LEFT-anchored one 0..w, a RIGHT-anchored one -w..0. Using the CENTER
-- range for all nine points is what let `recover` drag a perfectly visible TOPLEFT panel inward.
local function offsetRange(point, extent)
  if point:find("LEFT")   then return 0, extent end
  if point:find("RIGHT")  then return -extent, 0 end
  return -extent / 2, extent / 2
end

-- The same rule on the vertical axis, where WoW's y grows UPWARD: a TOP-anchored panel is already at
-- the top edge, so it runs -h..0, and a BOTTOM-anchored one 0..h.
local function offsetRangeY(point, extent)
  if point:find("TOP")    then return -extent, 0 end
  if point:find("BOTTOM") then return 0, extent end
  return -extent / 2, extent / 2
end

-- The addon-wide settings the effective scale reads its master multiplier from. Kept out of
-- R:Recover so the sweep's own branching stays about anchors and bounds.
local function currentSettings()
  local db = NS.db
  return db and db.profile and db.profile.settings or {}
end

-- Where `/pm recover` would put one record's anchor offsets on a w x h screen: the stored offsets,
-- clamped to the range its relPoint allows. PURE, reads nothing but its arguments and writes
-- nothing, so the diagnostics report (modules/Diagnostics.lua) can ask the same question recover
-- asks without recovering anything.
--
-- A panel counts as lost when its anchor offset alone puts it beyond the screen edge. The bound is
-- taken from `relPoint` — the point on UIParent the offset is measured FROM, i.e. where on the
-- screen the panel's origin sits — not from `point`, which only says which corner of the panel
-- lands there.
--
-- The offsets are in the panel's OWN scaled units, not UIParent's: applySpec calls SetScale before
-- SetPoint (modules/Canvas.lua), so at an effective scale `s` the screen spans w / s by h / s of
-- them. Util.EffectiveScale is the same definition the renderer drew the panel with.
--
-- relPoint is guarded the way the renderer guards it (Canvas.BuildSpec): Sanitize runs per write and
-- on a profile switch, never as a login sweep, so a hand-edited or pre-anchor SavedVariables record
-- arrives with relPoint missing or non-string. Indexing it would throw out of recover's loop,
-- leaving the panels already visited rewritten in the DB with no broadcast and no repaint — a
-- half-applied recover is worse than none.
function R.RecoveredOffsets(rec, w, h, settings)
  local relPoint = Util.IsPoint(rec.relPoint) and rec.relPoint or C.PANEL_TEMPLATE.relPoint
  local s = Util.EffectiveScale(rec, settings)
  local minX, maxX = offsetRange(relPoint, w / s)
  local minY, maxY = offsetRangeY(relPoint, h / s)
  return Util.Clamp(rec.x, minX, maxX, 0), Util.Clamp(rec.y, minY, maxY, 0)
end

-- Would `/pm recover` move this record? The same test recover applies, answered without moving it.
-- A non-finite x or y comes back from RecoveredOffsets as the finite fallback (Util.Clamp), so it
-- counts as off screen once and, after recover writes that value, never again: NaN ~= NaN used to
-- report "moved 1 panel" on every run (PanelMaster-R-03).
function R.IsOffScreen(rec, w, h, settings)
  local x, y = R.RecoveredOffsets(rec, w, h, settings)
  return x ~= rec.x or y ~= rec.y
end

function R:Recover()
  local w, h = NS.Compat.GetScreenSize()
  -- Cannot measure the screen: do nothing rather than guess, and say so. Without the reason the
  -- caller could not tell this from "nothing was off screen".
  if not w then return refuse("recover", 0, "cannot measure the screen") end

  local settings = currentSettings()
  local moved = 0
  -- ONE [Set] line, N the offsets changed, and one PanelsChanged for every panel moved.
  sweepRecords("recover", "positions", function()
    for _, rec in ipairs(R:All()) do
      local x, y = R.RecoveredOffsets(rec, w, h, settings)
      local entries = {}
      if x ~= rec.x then entries[#entries + 1] = { path = "panel.x", value = x } end
      if y ~= rec.y then entries[#entries + 1] = { path = "panel.y", value = y } end
      if #entries > 0 then
        writeRecord(rec, entries)
        moved = moved + 1
      end
    end
  end)
  if moved > 0 then fire(MSG.PANELS) end
  return moved
end

-- ── Reset position ──────────────────────────────────────────────────────────────

-- Put every panel back where a new one starts: the Master controls tab's `Reset position`
-- (options-ui-§15), which is addon-wide because this addon's frames are per-panel and the master
-- rows are the addon-wide ones.
--
-- The ANCHOR only — point, relPoint and the two offsets. Not the size, not the colors, not the
-- artwork: a button labeled "Reset position" that also reset an evening's worth of sizing would be
-- doing something its own label did not warn about, which is the failure options-ui-§12 spends its
-- whole length preventing at the global scale. R:Reset is the per-panel verb that does take the
-- whole record, and the editor's Reset button asks before calling it (the KA0S_PANELMASTER_RESET
-- popup, settings/Slash.lua).
--
-- Distinct from R:Recover, which is the other thing on this page that moves panels: recover clamps
-- an anchor that has ended up beyond a screen edge and leaves everything already visible exactly
-- where it is, while this one moves every panel whatever it was doing.
--
-- Returns the panels moved, so the caller can say so; the log counts the fields it rewrote.
local POSITION_FIELDS = { "point", "relPoint", "x", "y" }
function R:ResetPositions()
  local t = C.PANEL_TEMPLATE
  local moved = 0
  -- ONE [Set] line, N the fields changed, and one PanelsChanged for every panel moved.
  sweepRecords("reset", "positions", function()
    for _, rec in ipairs(R:All()) do
      local entries = {}
      for _, f in ipairs(POSITION_FIELDS) do
        if rec[f] ~= t[f] then entries[#entries + 1] = { path = "panel." .. f, value = t[f] } end
      end
      if #entries > 0 then
        writeRecord(rec, entries)
        moved = moved + 1
      end
    end
  end)
  if moved > 0 then fire(MSG.PANELS) end
  return moved
end
