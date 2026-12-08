# PanelMaster review: proposed changes (2026-12-08)

The standard resolved is **Ka0s WoW Addon Standard v2.127.0**, read from the sibling checkout `../WowAddonStandards` at `969d90b`. That checkout is clean and equal to `origin/master`.

Review scope: whole repository at `b61dbcc`. Findings: `01_FINDINGS.md` (F-001 … F-008).

## HLD: themes

### T1. One stand-down truth for the skin notice (F-001)

The notice path invented a predicate (`NS.IsStoodDown`) that this addon never defined, and it armed a timer that nothing cancels. The fix routes the notice through the latch that already governs everything else, `NS.Lifecycle:IsDown()`, and makes its retry a handle that `NS.HideSkinPicker` (already called by `NS.StandDown` and by the profile `reload()`) cancels.

- **Alternative rejected: define `NS.IsStoodDown` as a new function.** As a thin alias for `NS.Lifecycle:IsDown()` it would be acceptable, and it matches 16 sibling addons. As anything with state of its own it would be a second stand-down truth beside the latch (anti-pattern #85). The LLD uses the alias form, because it keeps the snippet byte-compatible with the collection template the other addons carry, and because it can never disagree with the latch.
- **Alternative rejected: remove the notice.** The library makes the notice a host obligation (the `a18c418` commit message says "Hosts owe … the one-time O.SkinNotice at login and after combat"). Removing it would be a new deviation.
- **Trade-off:** none for players. A stood-down host still records "claimed", which is the library's intent for `recordOnly`.

### T2. Say what combat does to an existing unlock (F-002)

This is an owner decision with two compliant shapes. Neither needs a new mechanism:

- **(a) Behavior:** on `PLAYER_REGEN_DISABLED`, if anything is unlocked, hold it as pending (the existing `pendingUnlock` / `pendingPanels` queue) and lock. `OnRegenEnabled` already replays the queue through `U:ResumePending`. This reuses the deferred-write shape (`events-frames-taint-§2`) the module already implements, and it adds no second path.
- **(b) Documentation only:** keep the behavior, and rewrite the `core/PanelMaster.lua:127-131` rationale and the README troubleshooting table to say that an unlock made before combat survives it.

Recommendation: (a). It makes the code match the reason it gives. The risk is one more automatic lock the player did not ask for. The gray queue line already explains the reverse case and would explain this one too.

### T3. CLI addressability (F-003)

Expose the id that every panel verb already accepts. This adds nothing new to parse, and the first-word grammar stays as documented.

### T4. Comment and doc truth (F-004, F-005, F-006, F-007)

Correct prose that has drifted from the code. Cite symbols, not line numbers, in `.luacheckrc` justifications so they stop rotting. This is the second review in a row to find this class of defect.

### T5. Collate adoption declines in one reviewable place (F-008)

Following the owner's direction relayed with this run (2026-12-08), adoption declines are **not filed as GitHub issues**. They are collated in the documentation so the owner can review them as a set. Use one table in an existing doc rather than a new file. A new `docs/` file would need its own `## Documentation map` row (`documentation-§3`) and would add a doc for what is a single table. `docs/module-map.md` already carries the adoption summary paragraph, so the table belongs beside it.

- **Alternative considered:** a collection-level register in Ka0sAddonsCommonTasks covering all 21 addons. That is out of this repo's scope, and the owner may prefer it. This change does not preclude it: the per-repo table becomes that register's input.

## Upstream change-set

None. No defect was found under `libs/` or `tests/_kit/`. No entry below targets either path.

## LLD: change-set

### C-001 → F-001: gate the skin notice on the latch and make its retry cancelable

**File:** `core/SkinSetup.lua`, the skin-notice block (`NS.MaybeShowSkinNotice`, the `noticeStore` helpers) and `NS.HideSkinPicker`.

Before (`:428-446`, abridged):

```lua
function NS.MaybeShowSkinNotice()
    ...
    if NS.IsStoodDown and NS.IsStoodDown() then        -- never defined here: always false
        O.SkinNotice(nil, noticeStore, true)
        return nil, "standdown"
    end
    ...
    if why == "combat" and not noticeWaiting and ... then
        noticeWaiting = true
        _G.C_Timer.After(NOTICE_RETRY, function() ... end)   -- nothing can cancel this
    end
```

After (sketch):

```lua
-- The latch's answer under the collection's predicate name, never a second state.
function NS.IsStoodDown() return NS.Lifecycle ~= nil and NS.Lifecycle:IsDown() == true end

local noticeTimer   -- AceTimer handle while a combat-deferred ask waits

local function dropNoticeTimer()
  if noticeTimer and NS.addon and NS.addon.CancelTimer then NS.addon:CancelTimer(noticeTimer) end
  noticeTimer = nil
end

function NS.MaybeShowSkinNotice()
  local O = NS.Helpers
  if not (O and type(O.SkinNotice) == "function" and noticeGlobal()) then return nil, "unavailable" end
  if NS.IsStoodDown() then
    dropNoticeTimer()
    O.SkinNotice(nil, noticeStore, true)
    return nil, "standdown"
  end
  local frame, why = O.SkinNotice(NS.SkinPickerSpec(), noticeStore)
  if why == "combat" and not noticeTimer and NS.addon and NS.addon.ScheduleTimer then
    noticeTimer = NS.addon:ScheduleTimer(function() noticeTimer = nil; NS.MaybeShowSkinNotice() end,
      NOTICE_RETRY)
  end
  return frame, why
end
```

Also, `NS.HideSkinPicker` calls `dropNoticeTimer()` beside `dropPickerTimer()`. The block moves to 2-space indentation, and the dead `NS.addon.db` fallback (`:419`) goes.

- **Why AceTimer and not `C_Timer.After`:** it is the handle style `dropPickerTimer` already cancels (`core/SkinSetup.lua:358-363`), so the stand-down tears both down the same way (`slash-commands-§7`: every timer canceled).
- **Tests (new cases, which move the count):**
  - A profile switch into a disabled profile with the notice due, against a fake `O.SkinNotice`, shows nothing and records "claimed" when another owner claimed it. *red under:* restore the undefined `NS.IsStoodDown` guard.
  - A combat-deferred ask followed by `NS.StandDown()` leaves no timer armed in the kit's timer mock, and a later combat exit shows nothing. *red under:* restore `C_Timer.After`.
  - Both go in `tests/test_disabled.lua` or a new `tests/test_skin_notice.lua`. If a new suite file is added, it must be in the runner's list, which `Kit.assertSuiteInventory` checks.
  - **`docs/test-cases.md` and the README `Tests` badge move in the same commit** (from 1216 to 1218 or more).
- **Risk:** low. The live path is unchanged for a stood-up addon.
- **Standards:** `slash-commands-§7` (no shown frame, no armed timer while stood down). Anti-pattern #85: the alias reads the one latch and adds no hold.

### C-002 → F-002: lock on combat entry, replay on exit (option (a))

**File:** `modules/Unlock.lua` (new `U:HoldForCombat()`) and `core/PanelMaster.lua` (`addon:OnRegenDisabled`).

```lua
-- modules/Unlock.lua
function U:HoldForCombat()
  if addonDown() then return 0 end
  local n = 0
  if NS.State.unlocked then pendingUnlock, n = true, n + 1 end
  for id in pairs(NS.State.unlockedPanels) do pendingPanels[id], n = true, n + 1 end
  if n == 0 then return 0 end
  NS.State.unlocked = false
  for id in pairs(NS.State.unlockedPanels) do NS.State.unlockedPanels[id] = nil end
  if NS.Canvas then NS.Canvas:RenderAll(true) end
  NS.Debug("Unlock", "combat: %d unlock(s) held until it ends", n)
  if NS.PanelEditor and NS.PanelEditor.RefreshUnlock then NS.PanelEditor:RefreshUnlock() end
  return n
end

-- core/PanelMaster.lua
function addon:OnRegenDisabled()
  if NS.Unlock and NS.Unlock.HoldForCombat then NS.Unlock:HoldForCombat() end
  if NS.Canvas and NS.Canvas.RenderForCombat then NS.Canvas:RenderForCombat(true) end
end
```

- `U:ResumePending` already replays both queues at `PLAYER_REGEN_ENABLED`, and `U:DropPending` already drops them on a stand-down. No second path is added.
- **Interaction:** the skin picker's preview reads `state.locked` (`previewUnlocked`). A preview open at pull time becomes locked and replays afterwards. Check the R6-PV smoke steps (`docs/smoke-tests.md:1412-1416`) against this.
- **Tests:** "unlocked before the pull is locked during it and restored after it". *red under:* drop the `HoldForCombat` call. The count and badge move.
- **Docs:** the `core/PanelMaster.lua:127-131` rationale gains the hold, and the README troubleshooting table gets a row for it.
- **Standards:** `events-frames-taint-§2` (transitions ride the REGEN events). `slash-commands-§8` (the verbs and the checkbox still write the same path: `state.locked`'s `get` reads `NS.State.unlocked`).
- **If the owner picks (b) instead:** comment and README only, with no code and no test movement.

### C-003 → F-003: show the id in `/pm panels`

**File:** `settings/Slash.lua`, `Sl:BuildPanelLines`.

```lua
lines[#lines + 1] = ("  %s |cff808080(id %d)|r |cffffffff%dx%d @ %s %d,%d|r"):format(
  name, rec.id, rec.width, rec.height, rec.point, rec.x, rec.y)
```

Add a sentence to `README.md:265` and `docs/scope.md:47`: "or address it by the id `/pm panels` prints." Update the `tests/test_slash.lua` assertion that pins the listing line format (search the `BuildPanelLines` cases). The count does not move unless a case is added.

**Standards:** the color escapes keep the existing gray, `|cff808080`, which `BuildPanelLines` already uses for disabled names. No new literal palette is introduced. The listing is chat text, outside the skin's surfaces (`tests/skin_surfaces.lua`).

### C-004 → F-004: correct the Namespace comment

**File:** `core/Namespace.lua:9-11`. Replace the claim with: "The version this build migrates TO. `defaults/Global.lua` deliberately ships 0, the runner's floor (see its header); never set the default to this value." There is no code change.

### C-005 → F-005: symbol citations in `.luacheckrc`

**File:** `.luacheckrc:118, 143-144, 162, 169, 175, 177`. Replace each `:NNN` with the enclosing function or handler name (`addon:OnEnterWorld`, `addon:OnRegenEnabled`/`OnRegenDisabled`, `NS.StandUp`, `dropSessionIDs`, `P:Register`'s Panels page builder, the `debugAtEnable`/`onVisibilityChanged` descriptor closure). Rewrite `:177`: ForgetSelection is probed from `dropSessionIDs` so that a **profile change** drops an id the new profile would misread, while a delete clears the selection in `E.AcceptDelete`. Comment only. `tests/test_lintconfig.lua` reads the stanzas' codes, not the prose, so it should stay green. Confirm with the run.

### C-006 → F-006: list the full commit gate in DEPENDENCIES.md

**File:** `DEPENDENCIES.md:88-93`. Add `KA0S_KIT_CLIENT=forever lua tests/run.lua   # the same under the Forever kit profile (clients-§6)` and change "The first two are the commit gate" to "The first three". The `test_prose`/`test_docs` gates read this file, so run the suite.

### C-007 → F-007: declare and document `skinNotice`

- **`defaults/Global.lua`:** do **not** declare a default (a declared `nil` is meaningless). Extend the header so it names `skinNotice` as the library-owned notice record: written by `O.SkinNotice` through `core/SkinSetup.lua`'s `noticeStore`, untouched by both resets because it is global.
- **`docs/schema.md`:** add a row for `global.skinNotice` (number, library-owned, no schema row, by design).
- **`docs/smoke-tests.md`:** add a notice step (see 03). **`docs/debug.md`:** only if C-001 adds a debug line.

### C-008 → F-008: one collated *Declined adoptions* register

- **File:** `docs/module-map.md`, directly under the "Twelve of the twenty-nine `LibKa0s` majors are adopted" paragraph.
- **Shape:** one table, `| Major / member | Decision | Date | Reason | Source |`, with one row per decline:
  - `Perf` (ratified deviation, `performance-§1` row in `docs/ARCHITECTURE.md`; #24/#31/#44)
  - `Widgets` (#43)
  - `Item` (#45)
  - `Pool` (#46)
  - `Bus` beyond `Catalog` (#52)
  - `Compat` beyond `IsSecret` (#53)
  - `W.SnapNearest`/`W.SnapRect`, declined, owner ruling (`docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md`)
  - `Core.PixelSize`, skipped (same bundle)
  - the earlier bundles' `03_DECISIONS.md` declines, harvested by reading each of the 43 folders once.
- **`CLAUDE.md:56-59`:** repoint "this repo's GitHub issues and the `docs/revendor/` bundles for every adoption decision" to the register, and state the rule plainly: *a decline is recorded in the register, never filed as an issue.*
- **Future re-vendors:** append rows here instead of filing.
- **Standards:** an existing Tier 1 doc gains a section, so no `## Documentation map` row is needed (`documentation-§3`). The frozen `docs/revendor/` bundles are not edited, because the register cites them. **No GitHub issue is filed** for any decline (owner direction, 2026-12-08).

## Standards conformance (per change)

| Change | New deviation? | Rule that shaped it |
|---|---|---|
| C-001 | No | `slash-commands-§7` (nothing shown or armed while down). Anti-pattern #85 (no second stand-down truth; the alias reads the latch) |
| C-002 | No | `events-frames-taint-§2` (REGEN transitions), `slash-commands-§8` (one write seam for lock); reuses the existing queue rather than a parallel one |
| C-003 | No | `slash-commands` grammar unchanged; existing gray escape reused |
| C-004 … C-007 | No | `documentation` (docs agree with code); `savedvariables-§1` read for C-007 |
| C-008 | No | `documentation-§3` (section in an existing doc, so no new map row). Frozen bundles untouched |

Rejected because the standard rules it out: patching the notice inside `libs/LibKa0s/OptionsSkinPicker.lua`. The library's contract is already right; the defect is the host's.

## Watch-list note for the next release run

None of these changes is expected to move a complexity entry above CCN 15. `NS.MaybeShowSkinNotice` stays below threshold. The next release's regeneration of `docs/automated-tests/RESULTS.md` (66 commits stale today) will confirm.
