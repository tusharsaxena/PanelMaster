# Panel Master: debug coverage, coverage and counts, 2026-12-31, second run

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`, `[Migrate]`, `[Artwork]`, `[Launcher]` | `state`, `artwork` | |
| F2 off and on | `[Set]`, `[Lifecycle]` | `state` | |
| F3 drawn | how many are shown, and why the others are hidden | shown against wanted, per panel | a repaint of one panel, left out on purpose |
| F4 attached | attached, waiting and why, hidden with the target | found, showing and attached, per panel | which panel a refused target was typed for (DC-2); a target that changes size, left out on purpose |
| F5 made, renamed, deleted | `[Panel]`, `[Set]` | `panels`, `frames` | which panel some refusals are about (DC-2) |
| F6 a field | `[Set]`, `[Panel]` | `panels` | |
| F7 settings | `[Set]` on the save, the library's | `settings` | the live preview of a slider, left out on purpose |
| F8 profile | `[Profile]`, `[Set]` | `state` | |
| F9 pages | `[Cfg]`, `[TIMING]` | `timing` | |
| F10 unlock | `[Set]`, `[Unlock]` | `master`, `unlock queue` | |
| F11 drag | `[Set]`, four rows; `[Unlock]` when refused | `panels` | |
| F12 textures | a missing texture, font or artwork | `media`, `art` | a label font the client will not load (DC-1) |
| F13 combat, loading | `[Canvas]`, `[Unlock]` | the library's combat line | |
| F14 fade | the failed cursor test | `alpha`, `mouseover` | the fade itself, left out on purpose |
| F15 frame picker | `[Attach]`, and `[Set]` when it lands | none | |
| F16 skin picker | `[Skin]`, `[Set]` when closed | `settings` | see the first side finding of `03_FIX_LIST.md` |
| F17 popups | `[Unlock]` | none | |
| F18 errors | once per error | none | |
| F19 commands | `[Cmd]` | none | |

"Left out on purpose" is the owner's ruling of 2026-12-31, with the reasons in `docs/debug.md`, *Not traced on purpose*.

## Bug reports tried

The same five as in the two bundles before this one, and one more. The addon's CurseForge journal holds no comments file, and its
closed issues brought no other debug question.

| Report | From the log and the report today |
|---|---|
| "Renaming my panel broke the addon anchored to it" (#7) | Yes. The rename line gives the frame name that stays, and the report lists it. |
| "Frames pile up" (#6) | Yes. `frames:` counts used, pooled and orphaned. |
| "My panel ignores the frame I attached it to" | Yes. `[Attach] 'Chat' waits for X:` gives the reason: no such frame yet, or the client refused the anchor. A loop is refused when it is typed, with its `[Panel]` line. |
| "My panel vanished" | Yes. `rendered 2 panels, 0 shown; hidden: 1 switched off, 1 with its target`, a line when a panel first hides with its target, and `target shown=NO` in the report. |
| "The artwork on my panel is gone" | Yes. `artwork '<id>' not found: drawn without it`, and `catalog=NO` in the report. |
| "My label ignores the font I picked" | Not always, new. A font that is not installed is named. A font file the client will not load leaves `[Set] panel.labelFont = BadFont on 'Chat'` and nothing more (DC-1). |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. Retail and WoW Forever gave
the same output, line for line.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 157 | 157 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 |
| Lines in the report, two panels, running | 62, of 1200 allowed (19 are the library's) | 62 |
| Lines in the report, two panels, stood down | 61 | 61 |
| Lines written with logging off | 0 | 0 |
| Calls made on the way to a debug call with logging off | 8 | 8 |

Every figure is the one of the bundle before this one, step by step. The script is the same too.

A loading screen writes two lines, the edge and its repaint. A hundred of them are two hundred lines, and they are counted
apart: each one is something that happened, not a steady state.

The 8 calls with logging off read a name or a count (`current`, `Count`, `FrameName`) on an act of the player. None builds
text, copies or compares. The count sees only a call on a debug call's own lines, so the paths that repeat were also read:
the attach trace, the artwork trace and the hidden reasons each ask the debug flag first.

```text
cap: 1200
Lines per step, logging on:
   4  1 login, first loading screen, then debug on
   4  2 panel: created twice
   1  2 panel: create refused, the name is taken
   1  2 panel: /pm new with no name
   2  2 panel: renamed
   1  2 panel: rename with one word
   1  2 panel: a field written
   1  2 panel: a field refused
   3  2 panel: copy, reset, fit refused
   2  2 panel: switched off and on
   1  2 panel: a texture that is not installed
   1  2 panel: artwork that is not installed
   3  2 panel: recover with nothing lost, then one lost
   2  2 panel: reset positions
   3  2 panel: one of two deleted, one unknown
   2  2 attach: the target does not exist yet
   1  2 attach: the target's addon loads
   1  2 attach: the target hides, and shows again
   3  2 attach: a loop refused
   2  2 attach: the client refuses the anchor
   0  2 attach: the frame picker cannot start
   7  2 attach: a drag refused, then detached
   8  2 unlock: unlocked, dragged, locked
   8  2 unlock: up when combat starts, and back
   6  2 unlock: asked for in combat, then flushed
  11  2 unlock: held when the addon is switched off
   8  2 hidden: only in combat, in and out
   4  (added) one panel shown only in combat, in and out
   7  2 every panel deleted, then again with none
  21  2 profile: switched, copied, back
   9  2 profile: reset from the Profiles page
  10  2 profile: reset all
   4  2 skin picker: due in combat, then shown
   1  3 settings: opened
   1  3 settings: refused in combat
   6  3 Panels page: built, each tab once
   1  3 a setting
   1  3 a setting refused
   0  3 combat with visibility Always
   2  3 a loading screen
   7  3 off, a verb refused, on
   0  (first) the mouseover tick
   0  4 the mouseover tick x100
   0  (first) ADDON_LOADED with nothing to attach
   0  4 ADDON_LOADED with nothing to attach x100
   0  (first) combat in and out, visibility Always
   0  4 combat in and out, visibility Always x100
   0  (first) an attached panel's target resized
   0  4 an attached panel's target resized x100
   0  (first) an attached panel's target hides and shows
   0  4 an attached panel's target hides and shows x100
   0  (first) a target that never comes
   0  4 a target that never comes x100
   0  (first) a texture that is not installed
   0  4 a texture that is not installed x100
   0  (first) a panel slider's live preview
   0  4 a panel slider's live preview x100
 200  (edges) 100 loading screens
normal session (steps 1 to 3): 157 lines
steady state (step 4, 100 passes): 0 lines
report, two panels, running: 62 lines, capped=false
      state          5 lines
      master         3 lines
      unlock queue   2 lines
      settings       5 lines
      screen         1 lines
      panels         16 lines
      frames         1 lines
      mouseover      1 lines
      artwork        2 lines
      events         1 lines
      timing         6 lines
      (library)      19 lines
report, two panels, stood down: 61 lines, capped=false
      state          5 lines
      master         3 lines
      unlock queue   2 lines
      settings       5 lines
      screen         1 lines
      panels         15 lines
      frames         1 lines
      mouseover      1 lines
      artwork        2 lines
      events         1 lines
      timing         6 lines
      (library)      19 lines
logging off: 0 lines in the buffer, 8 calls made on the way to a debug call
     1  core/Database.lua:131 current
     1  modules/Registry.lua:748 FrameName
     2  core/Database.lua:126 Count
     2  core/Database.lua:126 current
     2  core/Database.lua:172 current
```

Two steps need a word. "The frame picker cannot start" starts it in this harness and leaves it running, so its 0 is right;
the canceled and the refused pick are played in `tests/test_debug_trace.lua`. "Skin picker: due in combat, then shown"
begins with the picker still up from the reset before it, so it has no second `shown` line.

Not measured: a repaint in steps (over 15 panels, needs the client's timers), a real AceDB profile copy (its event is fired
by hand), art packs, and a target whose state is secret on Retail (played in the suite with a stand-in for the secret value).

DC-1 and DC-2 were played apart from the session, by a small script over the same fakes, under both clients: a label's
`SetFont` made to answer false for one file, and five refusals typed one after another. What they wrote is quoted in
`03_FIX_LIST.md`.

The commit gate before the bundle, with four jobs: 1395 passed, 0 failed, 1 skipped, under Retail and WoW Forever; luacheck 0
warnings, 0 errors in 102 files; no function above CCN 15. The serial runs and the offline budgets were not repeated in this step.

## The measuring script

```lua
-- measure.lua: one normal session of Panel Master, headless, with its console lines counted.
-- From the addon's root: [KA0S_KIT_CLIENT=forever] ka0s-bounded lua <this file> [lines]
local VERBOSE = arg and arg[1] == "lines"
local Loader = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
Loader.addonName = "PanelMaster"
local LIB, FILES = Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), Loader.tocFiles("PanelMaster.toc")

-- The lines of the addon's own files that belong to a debug call: [file][line] = true.
local SINKS = "NS%.Debug[A-Z]?%a*%s*%b()"
local spans = {}
for _, file in ipairs(FILES) do
  if not file:find("^libs/") then
    local fh = assert(io.open(file, "rb"))
    local src, at = fh:read("*a"), 1
    fh:close()
    while true do
      local s, e = src:find(SINKS, at)
      if not s then break end
      local _, first = src:sub(1, s):gsub("\n", "")
      local _, more = src:sub(s, e):gsub("\n", "")
      spans[file] = spans[file] or {}
      for l = first + 1, first + 1 + more do spans[file][l] = true end
      at = e + 1
    end
  end
end

local function session(logging)
  local NS, m = {}, buildMocks()
  _G.PanelMasterDB = nil
  Loader.loadAll(LIB, NS, m)
  Loader.loadAll(FILES, NS, m)
  NS.addon:OnInitialize()
  NS.addon:OnEnable()
  local R, U, S, D, C = NS.Registry, NS.Unlock, NS.Schema, NS.DebugLog, NS.Canvas
  local buffer, rows = D.buffer, {}
  local function slash(s) NS.Slash:OnSlash(s) end
  local function step(name, fn, quiet)
    local before = #buffer
    local ok, err = pcall(fn)
    if not ok then io.stderr:write("STEP FAILED ", name, ": ", tostring(err), "\n") end
    rows[#rows + 1] = { name = name, n = #buffer - before, quiet = quiet }
    if VERBOSE and logging then
      print(("-- %s: %d"):format(name, #buffer - before))
      for i = before + 1, #buffer do print("   " .. (buffer[i]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))) end
    end
  end
  local function frame(name)
    local f = m.CreateFrame("Frame", name)
    f:SetSize(300, 120) f:Show()
    _G[name] = f
    return f
  end
  local function hooks(f, script) for _, fn in ipairs((f.__hooks or {})[script] or {}) do fn(f) end end
  local function combat(on)
    m.__inCombat = on
    if on then NS.addon:OnRegenDisabled() else NS.addon:OnRegenEnabled() end
  end
  local function id(name) return R:FindByName(name).id end
  local function drag(name)
    local f = C:FrameFor(id(name))
    f:GetScript("OnDragStart")(f) f:GetScript("OnDragStop")(f)
  end

  -- a LibSharedMedia that knows every name but "Gone"
  m.__libs["LibSharedMedia-3.0"] = {
    Fetch = function(_, _, name) if name ~= "Gone" then return "Interface\\" .. tostring(name) end end,
    Register = function() end, List = function() return { "Solid" } end,
  }

  step("1 login, first loading screen, then debug on", function()
    NS.addon:OnEnterWorld()
    if logging then D:SetEnabled(true) end
  end)

  -- the panels themselves
  step("2 panel: created twice", function() slash("new Chat") slash("new Bars") end)
  step("2 panel: create refused, the name is taken", function() slash("new Chat") end)
  step("2 panel: /pm new with no name", function() slash("new") end)
  step("2 panel: renamed", function() slash("rename Bars Minimap") end)
  step("2 panel: rename with one word", function() slash("rename Minimap") end)
  step("2 panel: a field written", function() slash("panel Chat width 300") end)
  step("2 panel: a field refused", function() slash("panel Chat width banana") end)
  step("2 panel: copy, reset, fit refused", function()
    R:CopyFrom("Minimap", "Chat") R:Reset("Minimap") slash("panel Chat fitart")
  end)
  step("2 panel: switched off and on", function()
    slash("panel Minimap enabled false") slash("panel Minimap enabled true")
  end)
  step("2 panel: a texture that is not installed", function()
    R:Get(id("Chat")).bgTexture = "Gone" C:Render(id("Chat")) R:Get(id("Chat")).bgTexture = "Solid"
  end)
  step("2 panel: artwork that is not installed", function()
    R:Get(id("Chat")).artTexture = "sunn-gone" C:Render(id("Chat")) R:Get(id("Chat")).artTexture = "None"
  end)
  step("2 panel: recover with nothing lost, then one lost", function()
    slash("recover") R:Get(id("Chat")).x = 9000 slash("recover")
  end)
  step("2 panel: reset positions", function() R:ResetPositions() end)
  step("2 panel: one of two deleted, one unknown", function() slash("delete Minimap") slash("delete Minimap") end)
  slash("new Minimap")

  -- attached to a frame
  local tgt
  step("2 attach: the target does not exist yet", function() slash("panel Chat attachTo PMTestTarget") end)
  step("2 attach: the target's addon loads", function() tgt = frame("PMTestTarget") NS.addon:OnAddonLoaded() end)
  step("2 attach: the target hides, and shows again", function()
    tgt:Hide() hooks(tgt, "OnHide") tgt:Show() hooks(tgt, "OnShow")
  end)
  step("2 attach: a loop refused", function()
    slash("panel Minimap attachTo " .. R.FrameName(R:Get(id("Chat"))))
    slash("panel Chat attachTo " .. R.FrameName(R:Get(id("Minimap"))))
  end)
  step("2 attach: the client refuses the anchor", function()
    local bad = frame("PMTestBad")
    local f = C:FrameFor(id("Chat"))
    local real = f.SetPoint
    f.SetPoint = function(self, p, to, ...) if to == bad then error("no") end return real(self, p, to, ...) end
    slash("panel Chat attachTo PMTestBad")
    f.SetPoint = nil
  end)
  step("2 attach: the frame picker cannot start", function() slash("panel Chat pickframe") end)
  step("2 attach: a drag refused, then detached", function()
    slash("panel Chat attachTo PMTestTarget") U:SetUnlocked(true) drag("Chat") U:SetUnlocked(false)
    slash("panel Chat attachTo none") slash("panel Minimap attachTo none")
  end)

  -- unlock, drag, hide
  step("2 unlock: unlocked, dragged, locked", function() slash("unlock") drag("Chat") slash("lock") end)
  step("2 unlock: up when combat starts, and back", function() slash("unlock") combat(true) combat(false) slash("lock") end)
  step("2 unlock: asked for in combat, then flushed", function()
    m.__inCombat = true slash("unlock") combat(false) slash("lock")
  end)
  step("2 unlock: held when the addon is switched off", function()
    m.__inCombat = true slash("unlock") slash("disable") m.__inCombat = false slash("enable") slash("lock")
  end)
  step("2 hidden: only in combat, in and out", function()
    slash("set settings.visibility inCombat") combat(true) combat(false) slash("set settings.visibility always")
  end)
  step("(added) one panel shown only in combat, in and out", function()
    slash("panel Chat visibility inCombat") combat(true) combat(false) slash("panel Chat visibility always")
  end)
  step("2 every panel deleted, then again with none", function()
    R:DeleteAll() R:DeleteAll()
    slash("new Chat") slash("new Minimap")
  end)

  -- the profile
  step("2 profile: switched, copied, back", function()
    m.__switchProfile("Alt") m.__db.__fire("OnProfileCopied", NS.db, "Default") m.__switchProfile("Default")
  end)
  step("2 profile: reset from the Profiles page", function()
    m.__db.__fire("OnProfileReset", NS.db)
  end)
  step("2 profile: reset all", function() NS.Slash:DoResetAll() slash("new Chat") slash("new Minimap") end)
  step("2 skin picker: due in combat, then shown", function()
    S:Set("skin.pickerSeen", false)
    m.__inCombat = true NS.MaybeShowSkinPicker()
    m.__inCombat = false
    if m.__fireEvent then m.__fireEvent("PLAYER_REGEN_ENABLED") end
    NS.HideSkinPicker()
    S:Set("skin.pickerSeen", true)
  end)

  -- the settings pages, a setting, combat, the stand-down
  local E = NS.PanelEditor
  local ctx
  step("3 settings: opened", function() slash("config") end)
  step("3 settings: refused in combat", function() m.__inCombat = true slash("config") m.__inCombat = false end)
  step("3 Panels page: built, each tab once", function()
    ctx = NS.Helpers.CreatePanel(nil, "Panels", { pageKey = "panels" })
    ctx.dropdowns, ctx.rebuilders, ctx.refreshers = {}, {}, ctx.refreshers or {}
    E.__setSelectedID(id("Chat"))
    E:BuildPage(ctx) E:Rebuild(ctx)
    for _, tab in ipairs({ "Size and position", "Background and border", "Accent bar", "Artwork", "Label", "General" }) do
      E:SelectTab(ctx, tab)
    end
  end)
  step("3 a setting", function() slash("set settings.gridSize 8") end)
  step("3 a setting refused", function() slash("set settings.gridSize banana") end)
  step("3 combat with visibility Always", function() combat(true) combat(false) end)
  step("3 a loading screen", function() NS.addon:OnEnterWorld() end)
  step("3 off, a verb refused, on", function() slash("disable") slash("unlock") slash("enable") end)

  -- the steady state
  local function warm(name, fn)
    step("(first) " .. name, fn)
    step("4 " .. name .. " x100", function() for _ = 1, 100 do fn() end end, true)
  end
  slash("panel Chat mouseover true")
  warm("the mouseover tick", function()
    local d = C.__mouseoverDriver
    d:GetScript("OnUpdate")(d, 0.11)
  end)
  warm("ADDON_LOADED with nothing to attach", function() NS.addon:OnAddonLoaded() end)
  warm("combat in and out, visibility Always", function() combat(true) combat(false) end)
  slash("panel Chat attachTo PMTestTarget")
  warm("an attached panel's target resized", function() hooks(tgt, "OnSizeChanged") end)
  warm("an attached panel's target hides and shows", function()
    tgt:Hide() hooks(tgt, "OnHide") tgt:Show() hooks(tgt, "OnShow")
  end)
  slash("panel Minimap attachTo PMTestNever")
  warm("a target that never comes", function() NS.addon:OnAddonLoaded() C:Render(id("Minimap")) end)
  slash("panel Minimap bgTexture Solid")
  R:Get(id("Minimap")).bgTexture = "Gone"
  warm("a texture that is not installed", function() C:Render(id("Minimap")) end)
  warm("a panel slider's live preview", function() C:Preview(id("Chat"), "width", 310) end)

  -- edges, not a steady state: each one is something that happened, counted apart
  step("(edges) 100 loading screens", function() for _ = 1, 100 do NS.addon:OnEnterWorld() end end)

  local reports = {}
  if logging then
    local function report(label)
      local r, per, order = D:BuildDiagnostics(), {}, {}
      if VERBOSE then for _, l in ipairs(r.lines) do
        print("   | " .. tostring(type(l) == "table" and (l.text or l.msg or l[2]) or l)) end end
      local real = NS.Diagnostics.Sections
      NS.Diagnostics.Sections = function() return {} end
      local bare = #D:BuildDiagnostics().lines
      for _, sec in ipairs(real()) do
        NS.Diagnostics.Sections = function() return { sec } end
        per[sec[1]], order[#order + 1] = #D:BuildDiagnostics().lines - bare, sec[1]
      end
      NS.Diagnostics.Sections = real
      per["(library)"], order[#order + 1] = bare, "(library)"
      reports[#reports + 1] = { label = label, n = #r.lines, capped = r.capped, per = per, order = order }
    end
    tgt:Hide() hooks(tgt, "OnHide")
    report("two panels, running")
    slash("disable") report("two panels, stood down") slash("enable")
    print("cap: " .. tostring(m.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))
  end
  _G.PMTestTarget, _G.PMTestBad = nil, nil
  return rows, reports, #buffer
end

local rows, reports = session(true)
local normal, steady = 0, 0
print("Lines per step, logging on:")
for _, r in ipairs(rows) do
  print(("%4d  %s"):format(r.n, r.name))
  if r.quiet then steady = steady + r.n elseif not r.name:find("^%(") then normal = normal + r.n end
end
print(("normal session (steps 1 to 3): %d lines"):format(normal))
print(("steady state (step 4, 100 passes): %d lines"):format(steady))
for _, r in ipairs(reports) do
  print(("report, %s: %d lines, capped=%s"):format(r.label, r.n, tostring(r.capped)))
  for _, s in ipairs(r.order) do print(("      %-14s %d lines"):format(s, r.per[s])) end
end

-- Logging off: the buffer stays empty, and what is called on a debug call's own lines is counted.
local calls, total = {}, 0
local names = { [tostring] = "tostring", [string.format] = "string.format", [table.concat] = "table.concat" }
local function hook()
  local caller = debug.getinfo(3, "Sl")
  if not caller then return end
  local file = caller.source:gsub("^@", ""):gsub("^%./", "")
  if not (spans[file] and spans[file][caller.currentline]) then return end
  local callee = debug.getinfo(2, "fSn")
  if (callee.source or ""):find("DebugLog", 1, true) then return end
  local id = file .. ":" .. caller.currentline .. " " .. (names[callee.func] or callee.name or "?")
  calls[id], total = (calls[id] or 0) + 1, total + 1
end
debug.sethook(hook, "c")
local _, _, off = session(false)
debug.sethook()
print(("logging off: %d lines in the buffer, %d calls made on the way to a debug call"):format(off, total))
local list = {}
for id, n in pairs(calls) do list[#list + 1] = ("%6d  %s"):format(n, id) end
table.sort(list)
for _, l in ipairs(list) do print(l) end
```
