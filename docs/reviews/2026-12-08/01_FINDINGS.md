# PanelMaster review: findings (2026-12-08)

**Verdict: minor issues.** Nothing blocks a ship. One Medium correctness defect (a skin-notice path that ignores the stand-down) and seven Low items.

**Resolved scope:** `all`, the whole repository at `b61dbcc` on `feat/2026-12-08-collection-sweep`, with a clean tree. Authored source is `core/`, `defaults/`, `locales/`, `modules/`, `settings/`, `tests/` (minus `tests/_kit/`), the TOC, the root docs and `docs/` (minus the frozen `audits/`, `reviews/`, `revendor/`, `automated-tests/<run>/` and `superpowers/` stores). `libs/` and `tests/_kit/` are vendored. They were checked for drift only, and only seam descriptors and stubs were reviewed.

Repo profile: `profile=wow kind=addon` (dev-copilot-profile). Clients: `retail+forever` (`scripts/roster_clients.py PanelMaster`).

## Measurement run

All suites were run fresh today through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output written to a scratch path outside the repo.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 87 files | `ka0s-bounded luacheck .` |
| Headless suite, Retail profile | **pass**: 1216 passed, 0 failed, 1 skipped, 1217 total | `ka0s-bounded lua tests/run.lua` |
| Headless suite, Forever profile | **pass**: 1216 passed, 0 failed, 1 skipped, 1217 total | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` |
| Test-case inventory (`--list`, both profiles) | **matches**: Total 1216, Skipped 1. Byte-identical to committed `docs/test-cases.md`, and Retail and Forever inventories are identical | `ka0s-bounded lua tests/run.lua --list` (and the same with `KA0S_KIT_CLIENT=forever`) |
| The one skip | declared: `diagnostics contract: an addon that opts out lands the report and leaves logging off` (this addon keeps the default) | same run |
| Offline perf runner | **not applicable**: there is no `tests/perf.lua` (the `Perf` decline is ratified, `docs/ARCHITECTURE.md` ▸ Documented deviations) | n/a |
| Complexity (sighted, kit revision 68) | **pass**: 0 warnings, max CCN 15, 2688 functions, 21108 NLOC. No blind or crashed files reported | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | **not applicable**: there is no root `Makefile` | n/a |
| Vendor sync | **clean**. `diff -rq libs/LibKa0s <v1.124.1 extract>/LibKa0s` shows only the pruned `media/icons/*` (undeclared) and `media/sounds/callout` (no `LibKa0s sounds:` line). `diff -rq tests/_kit <extract>/testkit` is empty | `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit` to scratch, then `diff -rq` |
| Cross-addon class 1 (slash tokens) | **clean**: 40 roots across the 21 roster addons, no duplicates. PanelMaster holds `pm` and `panelmaster`. No raw `SLASH_*` assignment in any TOC-loaded file | the two loops in the review brief, scoped to each addon's TOC load list |
| Cross-addon class 2 (vendored minors) | **split, latent**. Three tags are in use mid-sweep: v1.124.1 (19 addons, PanelMaster included), v1.127.0 (TradeCraft) and v1.128.0 (LootHistory). Every differing file inspected carries a strictly higher per-file minor, so LibStub's higher-minor-wins picks the newest payload whatever the load order. Not a PanelMaster finding | the class-2 loop (per-addon minor lines hashed) |
| Cross-addon class 3 (payload bytes) | **clean among the v1.124.1 cohort**. Reference: PanelMaster, 200 files. 0 differing files against the 18 other v1.124.1 consumers. LootHistory and TradeCraft differ by 12 files each, all with bumped minors (class 2 above) | `diff -rq PanelMaster/libs/LibKa0s <addon>/libs/LibKa0s` (icons and sounds excluded) |
| Cross-addon class 4 (`## Interface:`) | **clean per slot**: Retail `120105`, Forever `16001`. PanelMaster carries `120105, 16001`, which is right for `retail+forever` | the class-4 loop with `tr -d '\r'` |
| Line endings (observation) | **clean**: every tracked authored `*.lua`/`*.md`/`*.toc` has CR count equal to LF count | `git ls-files '*.lua' '*.md' '*.toc'` minus vendored, then `tr -dc` per file |

Committed artifacts that disagree with today's run:

- `docs/automated-tests/RESULTS.md`: the newest row `20261104-042117` measured `43855eb` (1194/1/1195 tests, 86 lint files, 20733 NLOC / 2635 funcs). The runner reports it as **66 commits behind HEAD**. Today: 1216/1/1217, 87 files, 21108 / 2688. This is stale, not non-compliant: regeneration is a release step (`automated-tests-§4`), not this review's job.
- `docs/test-cases.md` and the README `Tests-1216/1216` badge both agree with today's run.

Standards cross-check: done against the sibling checkout `../WowAddonStandards` at `969d90b` (clean, equal to `origin/master`), standard **v2.127.0**.

---

## Medium

### F-001: The one-time skin notice ignores the stand-down. A disabled addon can raise the skin picker and flip the lock state `[correctness]` `[tests]`

- **Where:** `core/SkinSetup.lua:431` reads `if NS.IsStoodDown and NS.IsStoodDown() then`. **`NS.IsStoodDown` is defined nowhere in this repo**: `git grep -n 'IsStoodDown' -- ':!libs' ':!docs/reviews' ':!docs/audits'` finds only that line. The guard is therefore always false, and the `recordOnly` branch at `:433` (`O.SkinNotice(nil, noticeStore, true)`) is dead code.
- **Two routes reach the window while stood down:**
  - The wrapper at `core/SkinSetup.lua:448-453` (`local pickerFirstRun = NS.MaybeShowSkinPicker` … `local frame, why = NS.MaybeShowSkinNotice()`) runs the notice *before* the first-run path. The first-run path's own `pickerDue` honors the latch (`:369`, `if NS.Lifecycle and NS.Lifecycle:IsDown() then return false end`), but the notice is not gated by it. So `core/Database.lua:113` (`if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end`), which runs after `NS.RefreshEnabled()` on every profile switch, copy or reset, breaks the promise its own comment makes at `:111-112`: "After the latch, so a profile with the addon switched off shows nothing."
  - The combat retry at `:438-443` (`_G.C_Timer.After(NOTICE_RETRY, function() … NS.MaybeShowSkinNotice() end)`) is an uncancelable 5-second timer. `NS.StandDown` → `NS.HideSkinPicker` (`core/LifecycleSetup.lua:114`, `core/SkinSetup.lua:377-379`) cancels the picker's AceTimer and its regen deferral but cannot reach this timer. A stand-down during combat leaves it armed. It fires after the stand-down and shows the picker. The library's own contract says the opposite: "No timer: a stand-down must leave nothing armed" (`libs/LibKa0s/OptionsSkinPicker.lua:1329`, above `function O.SkinNotice(spec, store, recordOnly)` at `:1331`).
- **Impact:** The skin picker is raised on a stood-down addon (`slash-commands-§7`: no owned frame shown, no timer left armed). Its `preview` (`mode = "unlock"`) writes `state.locked = false`, and because `U:SetUnlocked` applies at once while down, the session's unlock state flips on an addon the player switched off. It also never records "claimed" for a stood-down host, which is the reason the `recordOnly` path exists.
- **Reachability:** A player whose PanelMaster is disabled on a profile and who switches, copies or resets into a profile (`/pm profile <name>`, or the Profiles page) where it is also disabled. Two more conditions must hold: the account's `db.global.skinNotice` is below the library's `SKIN_NOTICE_VERSION`, and no other Ka0s addon has claimed the notice this session. A second route: a player who disables the addon within 5 seconds of a combat-deferred notice ask. Both are rare, real configurations, reached through documented surfaces.
- **Coverage:** No suite touches this path: `grep -rn 'SkinNotice' tests/*.lua` returns nothing, so the 1216-case inventory claims no coverage here. `tests/test_disabled.lua` (23 cases) asserts the stand-down's registration set, timers and frames, but never drives a profile switch with the notice due.
- **Collection note (not reviewed, not a finding against those repos):** a read-only `git grep` shows the same use-without-definition of `NS.IsStoodDown()` in KickCD and PrettyChat. 16 of the other 19 roster addons define it. The snippet looks like a shared template pasted in `a18c418` (2026-11-02, "SG-RV: Refresh the re-cut LibKa0s v1.85.0"). Its 4-space indent in a 2-space file and its dead `NS.addon.db` fallback (`:419`, where `NS.addon` *is* `NS`) point the same way.
- **Fix direction:** Gate the notice on this addon's own latch (`NS.Lifecycle:IsDown()`), taking the `recordOnly` route when down, and replace the bare `C_Timer.After` loop with a handle `NS.HideSkinPicker` cancels. Do not add a second stand-down predicate beside the latch (anti-pattern #85).

## Low

### F-002: An unlock made before a pull stays live through combat, contrary to the stated reason for queuing one `[ux]`

- **Where:** `core/PanelMaster.lua:127-131` says handing the player draggable frames mid-pull is "a UX hazard rather than a taint one", which is why `modules/Unlock.lua:204` and `:409` (`if on and not addonDown() and InCombatLockdown and InCombatLockdown() then`) queue an unlock requested in combat. `addon:OnRegenDisabled` (`core/PanelMaster.lua:148-150`) only repaints, so an unlock made one second before the pull keeps every panel `EnableMouse(true)` and draggable for the whole fight.
- **Impact:** Panels that are mouse-enabled at their strata swallow world clicks (click-targeting, click-to-move, camera drag) in their area during combat. That is exactly the hazard the queue exists to avoid. Either the rationale or the behavior is wrong.
- **Reachability:** Any player who unlocks panels (`/pm unlock`, the *Lock frame* checkbox, the launcher menu or the skin picker's preview) and enters combat before locking again.
- **Fix direction:** Either lock (or make the overlay mouse-transparent) on `PLAYER_REGEN_DISABLED` and replay on `PLAYER_REGEN_ENABLED`, or amend the comment and the README troubleshooting row to say that an existing unlock deliberately survives combat. That choice is the owner's.

### F-003: `/pm rename` reads the first word as the name, so with a one-word panel sharing that word it renames the wrong panel, and `/pm panels` hides the id that would disambiguate `[ux]`

- **Where:** `settings/Slash.lua:181` (`local old, new = tostring(arg or ""):match("^(%S+)%s+(.+)$")`) and `:285` (`local key, tail = rest:match("^(%S+)%s*(.-)$")`). The listing at `:200-203` (`lines[#lines + 1] = ("  %s |cffffffff%dx%d @ %s %d,%d|r"):format(name, rec.width, …)`) prints no id.
- **Impact:** With panels `Chat` and `Chat BG`, typing `/pm rename Chat BG Backdrop` renames **`Chat`** to `BG Backdrop`. It does echo the result, so the player sees it, but the wrong panel has changed. The first-word limit itself is documented (`README.md:265`, `docs/scope.md:47`). The documented workaround is "use the Panels page … or give the panel a one-word name". Every verb also accepts an id (`R:Resolve`), but `/pm panels` never shows one, so a chat-only user cannot find it (only `/pm new` prints it once).
- **Reachability:** A player who types `/pm rename` or `/pm panel` against a multi-word panel whose first word is also another panel's full name. Narrow.
- **Fix direction:** Print `(id N)` in `Sl:BuildPanelLines` and mention ids in the README row. Optionally, try the longest matching name prefix before splitting. Either change moves no test count unless a case is added, and if one is, `docs/test-cases.md` and the badge move with it.

### F-004: `core/Namespace.lua` claims `SCHEMA_VERSION` is the single source of the shipped default, which `defaults/Global.lua` deliberately is not `[naming]`

- **Where:** `core/Namespace.lua:9-11`: "ONE source for both the shipped default (defaults/Global.lua) and the migration runner's target (NS:RunMigrations), so the two cannot drift". But `defaults/Global.lua:8-9` says "`schemaVersion = 0` IS THE RUNNER'S FLOOR, NOT THE CURRENT VERSION", and it ships `0`. That is correct, and its comment explains why a current-version default was the bug.
- **Impact:** A maintainer who believes the Namespace comment is invited to "fix" the default to `NS.SCHEMA_VERSION`, which reintroduces the bug the Global comment records (the gate never opens and migrations become unreachable).
- **Reachability:** A comment. No runtime effect.

### F-005: `.luacheckrc` cites seven call sites by line number, and six have moved. One is also wrong in substance `[naming]`

- **Where:** `.luacheckrc:143-144` cites "core/PanelMaster.lua (:116 RenderAll, :129 and :141 RenderForCombat)" and "core/LifecycleSetup.lua … (:153 Enable, …)". Today these are `:120`, `:137`, `:149` and `:157`. `:162` cites "modules/Registry.lua:635 (ForgetPending)", now `:636`. `:169` cites "core/DebugLogSetup.lua:164", now `:181`. `:175` cites "settings/Panel.lua (:438 WireBus, …)", now `:424`, with `BuildPage`/`Rebuild` at `:449`/`:451`. `:118` cites "`D:DebugVerb` (:86)", now `:103`. `:177` cites "probed from modules/Registry.lua:638 **so a delete can clear the editor's selection**". The probe is at `:639`, and it sits in `dropSessionIDs` (the profile-reload path, `modules/Registry.lua:634-640`). A delete clears the selection in `E.AcceptDelete` itself (`settings/PanelEditor.lua:183`, `if selectedID == rec.id then selectedID = nil end`).
- **Impact:** These comments justify each `212/self` stanza, and a reviewer checking a stanza is sent to the wrong line. The ForgetSelection sentence misdescribes the delete flow. The 2026-10-07 review's F-008 was the same class of defect, so this rot recurs.
- **Reachability:** A comment. No runtime effect.
- **Fix direction:** Cite symbols (`addon:OnEnterWorld`, `dropSessionIDs`) instead of line numbers, and correct the ForgetSelection sentence.

### F-006: `DEPENDENCIES.md` lists a two-command commit gate and omits the Forever-profile run `[docs]`

- **Where:** `DEPENDENCIES.md:88-93` shows `lua tests/run.lua` and `ka0s-bounded luacheck .`, then says "The first two are the commit gate." `CLAUDE.md:37` ("Green gate before every commit: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` …") and `docs/testing.md:13` both require the Forever-profile run as well (`clients-§6`).
- **Impact:** A contributor who follows DEPENDENCIES.md alone commits without the Forever run, which the kit's Forever profile exists to catch.
- **Reachability:** Contributors reading the doc. No runtime effect.

### F-007: The persisted `db.global.skinNotice` key is undeclared and undocumented `[docs]`

- **Where:** `core/SkinSetup.lua:423-426` (`noticeStore` reads and writes `g.skinNotice` on `db.global`). `defaults/Global.lua` declares only `schemaVersion` and `minimap`, and its header describes this scope as holding exactly those. `grep -rn 'skinNotice\|SkinNotice\|skin notice' docs/*.md README.md` returns nothing, so `docs/schema.md`, `docs/data-flow.md`, `docs/debug.md` and `docs/smoke-tests.md` never mention the key or the notice.
- **Impact:** A SavedVariables key nobody documents is one a future migration or reset rule will not account for. The notice feature has no smoke step either, which matters given F-001.
- **Reachability:** Maintainers. No runtime effect.

### F-008: Adoption declines are scattered across closed issues and dozens of re-vendor bundles, with no single register to review `[docs]`

- **Where:** `CLAUDE.md:56-59` points readers to "this repo's GitHub issues and the `docs/revendor/` bundles for every adoption decision". In practice the declines live in closed issues #24/#31/#44 (`Perf`), #43 (`Widgets`), #45 (`Item`), #46 (`Pool`), #52 (`Bus` beyond `Catalog`) and #53 (`Compat` beyond `IsSecret`), plus each bundle's `03_DECISIONS.md` across 43 `docs/revendor/` folders. The latest is `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md` (`W.SnapNearest` declined, `Core.PixelSize` skipped). The bundle itself says "**No issue is filed**, under the owner rulings of 2026-11-06 and 2026-12-01", so the CLAUDE.md pointer to issues is already out of step.
- **Impact:** No one can review the declines as a set without reopening every bundle. The owner's direction relayed with this run (2026-12-08) is that adoption declines are never filed as issues but collated in the documentation for later review.
- **Reachability:** The owner and maintainers. No runtime effect.
- **Fix direction:** Add one collated *Declined adoptions* table to an existing doc, preferably `docs/module-map.md`, which already carries the adoption summary. Give each row the major/member, decision, date, reason and source (issue or bundle). Repoint `CLAUDE.md:56-59` to it. **No issue is filed for any decline.** See 02, C-008.

## Upstream (does not land in this repo as an edit)

None raised. The 2026-10-07 upstream item (the kit inventory header contradicting `testing-§5` about skips) is resolved at kit revision 68: `docs/test-cases.md:6-7` now reads "A declared skip is listed by name in its group and counted on the `Skipped` row, never in Total."

## Prior-review carry-over (2026-10-07), checked against HEAD

F-001 (non-Latin names) is fixed: `Util.Slugify` hex-encodes, `core/Util.lua`. F-002 (delete-all blast radius) is fixed: the popup names the profile, `settings/Slash.lua`. F-005 (one-click Delete/Reset) is fixed: `KA0S_PANELMASTER_DELETE`/`_RESET` popups. F-006 (combat-held unlock survives stand-down) is fixed: `NS.Unlock:DropPending("stood down")`, `core/LifecycleSetup.lua:110`. F-007 (`enabled == nil`) is fixed: the picker reads `rec.enabled ~= false`. F-008 (moved line cite) has recurred in another form; see F-005.

## Considered and not raised

- **Frame-level ceiling:** `C.MAX_PANEL_LEVEL` 100 × `PANEL_STRIDE` 10 + rung 9 = 1009, well under the client's frame-level cap.
- **Secret geometry:** panels anchor to `UIParent` only. The single live strata read is guarded (`U.PanelStrata`, `NS.Compat.IsSecret`). The drag-stop `GetPoint` reads the addon's own unsecreted frame.
- **`R:Get` is a linear scan, so `RenderAll` is O(n²):** n is a handful of panels. There is no number to cite (no perf runner, Perf declined), and it is not worth a finding by eye.
- **Float noise in `/pm panel` output** for 0.05-step fields: Lua 5.1 `tostring` uses `%.14g`, so `0.35000000000000003` prints `0.35`.
- **`StartMoving` without `SetUserPlaced(false)`:** the client may cache positions for the named panel frames, but `applySpec` re-anchors on every render after creation. No observed or reported effect, so it is unverified and not raised.
- **Composed-row validate fallback `values[v] ~= nil`:** correct for the composer's keyed `visibility` map (`libs/LibKa0s/OptionsCompose.lua:179`).
- **Degradation stubs:** `tests/test_surface_parity.lua` compares stub and live member sets as sets. A grep of call sites found no member called outside those sets.
