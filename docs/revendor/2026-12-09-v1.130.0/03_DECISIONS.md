# 03 Decisions

No interview: in this cross-repo run the run lead decides (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`,
the P4 re-vendor rulings): adopt every candidate `GAPS.md` names for PanelMaster in a consumer list, plus any other
whose value clearly beats its cost, and decline the rest with a reason here. A decline files **no GitHub issue**
(this run makes no GitHub writes); each is a row in `docs/module-map.md` *Declined adoptions*, and in the run's
`plan-data/side-findings/PanelMaster.md` only if it is worth tracking. Decisions written as they landed.

| # | Candidate | Decision | Reason |
|---|---|---|---|
| B1 | `O.RefuseInCombat` on every settings-page confirmation | **adopt** | G-37's sweep line covers every host with a settings-page StaticPopup, and options-ui-§2 makes it a MUST from this re-vendor (anti-pattern #132). Four popups had no combat refusal at all: `KA0S_PANELMASTER_DELETE`, `_RESET`, `_DELETEALL` and `_RESETALL` (`settings/Slash.lua:93-132`). |
| B2 | Kit 73 `installSecretType` / `Kit.expose` | **adopt** | Named for PanelMaster in G-22's consumer list. |
| B3 | `docs/settings-rework/` in the Documentation map | **adopt** | Named for PanelMaster in G-23's consumer list. |
| B4 | `O.Section{ parent }` | **adopt** | Named for PanelMaster in G-38's consumer list. |
| B5 | `O.PageHeader{ layout }` | **adopt** | Named for PanelMaster in G-36's consumer list, conditional on the deferred release covering the create box's mid-callback rebuild; it does, because the band is built once a session (02_CANDIDATES.md, B5). |
| B6 | `spec.needs` | declined (not applicable) | No group composer call (`settings/OptionsSetup.lua:75-76` is the stub). |
| A | OptionsComposeMaster minor 2 | not applicable (delivered) | Named in G-11's consumer list for a re-check; no `testModePath` here (`settings/Schema.lua:723`), so there is no Test mode row for a reset case to test. |
| C1 | Sim, Callout, WaypointArrow members | declined (settled) | None of the three majors is consumed. |

B6, A and C1 are recorded in `docs/module-map.md` *Declined adoptions*. None is worth a side-findings row: each is
structural (no composer, no test mode, no consumer of the major) and the next re-vendor re-reads it from that table.
