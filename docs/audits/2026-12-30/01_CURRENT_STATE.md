# 01 - Current state (2026-12-30)

| | |
|---|---|
| Addon | Ka0s Panel Master (`PanelMaster`), `## Version: 2.2.0`, `## Interface: 120107, 16001` |
| Tree audited | `a80d23b5aea17386d35c1b4faea8d37cc0f9c9e9`, clean, branch `master` |
| Kind | Addon (`dev-copilot-profile`: `kind=addon`), roster row Clients `Retail · Forever` |
| Standard | **v2.153.1** |
| Standard source | sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`: clean, and equal to `git ls-remote origin refs/heads/master`. No fetched copy was used |
| Read this run | `AUDIT.md` whole, and every section file changed since the last audit (v2.127.0, `969d90b`). Sections that did not change were measured against the last audit's reading of them |
| Previous audit | `docs/audits/2026-12-08/`, standard v2.127.0, tree `b61dbcc` |

## Snapshot by section

| Section | State |
|---|---|
| `layout`, `toc-file` | One `libs\LibKa0s\LibKa0s.xml` line, 39 authored Lua files loaded, one SavedVariables global, CurseForge id 1642836. Largest authored file 1263 lines; seven in the 1000-1500 band, none over the cap |
| `library-stack` | LibKa0s **v1.150.0**. Ship folder and test kit match the tag; the only differences are the files `LibKa0s forever: no` and the 14-icon declaration prune |
| `architecture` | `NS` namespace, registry as the one structural writer, schema runtime as the one write seam, three messages on own AceEvent targets |
| Shared subsystems | Fourteen `LibStub("LibKa0s-...", true)` lookups, each with a stub: Core, Env, Bus, DebugLog, Lifecycle, Launcher, Skin, Stepper, Media, Compat, Widgets (`core/`), Options, Slash, Schema (`settings/`). Nothing hand-rolled beside them. `LibKa0s-Perf-1.0` is declined by a ratified row |
| `slash-commands` | 22 verbs. `liveVerbs` is the library's list plus `profile`; feature verbs refuse with the one line while disabled |
| `slash-commands-§7` | One latch, holds `disabled` and `perf`. Four events and three messages are unregistered, the mouseover `OnUpdate` is cleared, held unlocks and the picker, notice and frame-pick work are dropped. The attach hooks (`HookScript`, no unhook) gate on the latch |
| `options-ui` | Four pages, all tab strips. General: Master controls, Moving panels, New panels, Window (four composed rows), Skin. No `docs/settings/` coverage or words run yet |
| `standalone-windows` | No window of its own. Panels show and hide through the library's fader, with the resting alpha supplied |
| `preview-mode` | Unlocking is the preview, of the player's own panels; no simulator, no sample person |
| `launcher` | Entries Enabled and Locked, left click opens settings, matching the roster row |
| `skinning` | Owner `PanelMaster`. The panels stay the player's own colors. No game icon art, no figure box, no window tab strip |
| `performance` | Harness declined (register row). 39 frame-budget checks in `tests/perf.lua`, 0 over |
| `savedvariables` | Profile panels and settings, `global.schemaVersion`, `minimap`, `skinNotice`. No recorded history, so no retention default is owed. No seed list, no ForeverDB |
| `documentation` | Tier 1 complete; both quirks catalogs stamped v2.153.1; four-table map. Hub is 427 lines with no section over its spill size, so its length is noted, not filed |
| `documentation-§1` | H1 `# Panel Master (Retail and Forever)`, two-line badge row with the three linked badges, Usage 960 words in five sub-sections of at most 269, `/pm skin` named, credits by set |
| `line-endings` | Canonical CRLF body plus one §5 appendix entry; 0 stragglers |
| `testing` | 1358 passed, 0 failed, 1 skipped of 1359, on both client profiles; luacheck 0/0 in 98 files |
