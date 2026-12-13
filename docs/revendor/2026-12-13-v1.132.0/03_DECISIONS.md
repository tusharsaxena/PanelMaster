# 03 Decisions

No owner interview: the 2026-12-13 issue batch pre-decides the adoptions (Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/00_OVERVIEW.md` and `plan-data/m1-adoption-notes.md`), and the run's executor decides
the rest. Declines are recorded here and in `docs/module-map.md` only when a candidate is declined; no GitHub issue is
filed.

| Candidate | Decision | Why |
|---|---|---|
| LK-135 Lock frame sentence | Delivered (3g blocker re-pinned) | The batch's LibKa0s#135 row for PanelMaster S-2: "update PanelMaster's PANEL-38 on re-vendor". Done in the re-vendor commit: `tests/test_settings_layout.lua` and PANEL-38 quote the new sentence; PANEL-38's `Result:` is reopened. |
| LK-138 sample "you" | Not applicable; guard added | Nothing draws the player in test mode (02_CANDIDATES.md). One `T.assertNoRealName` case over the unlock keeps it that way. |
| LK-FP frame picker | Deferred to M3 (PM-13) | It is issue work with its own spec, not a re-vendor item. |
| LK-137 Fold / minimize mark | Not applicable | No standalone titled window; `Widgets` is not consumed. |

Nothing declined, so no *Declined adoptions* row is added.
