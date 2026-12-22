# 02 Candidates

From `CHANGELOG.md` v1.139.0 and the `docs/api/` documents for the moved majors.

## A. Delivered on the copy

- Nothing this addon draws: TooltipBlock 5 (EllesmereUI re-font), WidgetsVirtualBand 2 (no redraw inside
  its own pass) and ExportWindow 4 fix surfaces this addon does not consume.

## B. Host change

| Candidate | Evidence | Files | Recommendation |
|---|---|---|---|
| `O.KeepOwn` / `O.KeepDefer` on kept tab bodies | CHANGELOG v1.139.0 OptionsTabbed minor 6 | `settings/Panel.lua:408` (General's `RenderTabbedSchema`) draws no host-owned objects or later fill | deferred, out of scope |
| `W.ReorderPool` kinds, heights, headings, stepped build | CHANGELOG v1.139.0 WidgetsReorderPool minor 2 | no reorder list here | deferred, out of scope |
| Export chat print, host rows, memory | CHANGELOG v1.139.0 ExportChat 1, ExportWindow 4 | Export not consumed | deferred, out of scope |

`03_SPEC.md` section 2 names no adoption for PanelMaster.

## C. Whole-module

Unconsumed majors (Perf declined and ratified; Pool, Item, Glow, Sim, Toast, Charts, IconBrowser, Role,
Callout, WaypointArrow, Tooltip, TooltipBlock, Feed, Verdict, Export): unchanged premises; deferred, out
of scope.
