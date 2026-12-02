# 03 Decisions

No interview in this bundle. The owner ruled on the run's themes upfront (Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`, *Owner rulings*, 2026-12-01), and the lead settled the
candidates both discovery passes rated `adopt`. Neither PanelMaster candidate was rated `adopt`. Declines are recorded
in the run's `plan-data/declined.tsv` and here. **No issue is filed**, under the owner rulings of 2026-11-06 and
2026-12-01.

| Candidate | Decision | Reason |
|---|---|---|
| `panelsnap` (`W.SnapNearest` / `W.SnapRect`) | **Declined** (owner ruling, not chosen) | The owner did not choose it ("PFE `W.DropRecord`, PanelMaster `W.SnapNearest`: not chosen"). It is a new drag behaviour that no issue asks for. Adopting it would be the addon's first `LibKa0s-Widgets-1.0` lookup, reopening the Widgets decline (#43), and it would need a ruling on the order against grid snap. |
| `pixelsize` (`Core.PixelSize`) | **Skipped** | Not a real win on verification. There is no private `__PixelSize` read to retire, and the outline is a player-set thickness deliberately documented in UI units. Switching would change existing outlines under a non-1 scale, and nobody has reported a problem. |

Adopted: none. No code changes in M2 for this addon.

Earlier declines stand: Perf (ratified), Widgets (#43), Item (#45), Pool (#46), Bus beyond `Catalog` (#52), Compat
beyond `IsSecret` (#53).
