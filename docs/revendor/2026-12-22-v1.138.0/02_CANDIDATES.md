# 02 Candidates

From `CHANGELOG.md` v1.138.0 and the `docs/api/` documents for the moved majors.

## A. Delivered on the copy

- #140 header title bounding (SkinPaintTitle 1, WidgetsHeader 8): every `S.Header`/`S.TitleBar` title
  this addon's windows draw is bounded against the far-side controls.
- #154 stepped diagnostics report (DebugLog 27, DebugLogDiagnostics 19): this addon already opts in with
  `stepReports = true` (`core/DebugLogSetup.lua:203`).
- #160 kept tab bodies survive rail, section, profile, skin and unit switches; first visit drawn above
  the fold (Options 43, OptionsTabbed 5, OptionsScroll 15).
- `S.IconBorder` default zoom reads `ICON_CROP` 0.08 (SkinPaintControls 22).

## B. Host change

| Candidate | Evidence | Files | Recommendation |
|---|---|---|---|
| Icon crop API `Core.CropIcon`/`Core.SetIcon`, 0.08 floor (R10, R11) | CHANGELOG v1.138.0 CoreIcon minor 1 | any hand crop of game icon art; `modules/Canvas.lua:446,548` crop panel art, not icon art | adopt: this run (IR-R-PanelMaster checks the sites) |
| #160 kept bodies: check this addon's suites and PanelEditor's view switch | Options 43 docs | `settings/PanelEditor.lua` | adopt: this run (IR-R-PanelMaster) |
| #154 check: stepReports already on | DebugLog 27 | none | adopt: this run (IR-R-PanelMaster check) |
| #159 stepped export job | Export 2 | `core/DebugLogSetup.lua` (Serialize only) | deferred, out of scope |
| #161 ReorderPool / `IsDragging()` | WidgetsReorderPool 1 | no `ReorderList` site here | deferred, out of scope (nothing to move) |
| #162 `W.VirtualBand` | WidgetsVirtualBand 1 | none | deferred, out of scope |
| #142 TooltipBlock roles | TooltipBlockRoles 1 | TooltipBlock not consumed | deferred, out of scope |

## C. Whole-module

Unconsumed majors (Perf declined and ratified; Pool, Item, Glow, Sim, Toast, Charts, IconBrowser, Role,
Callout, WaypointArrow, Tooltip, TooltipBlock, Feed, Verdict, Export): unchanged premises; deferred, out
of scope. ForeverDB and Recipes are no longer shipped (`LibKa0s forever: no.`).
