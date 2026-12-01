# 02 Candidates

Source: the run's discovery record (Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry `PanelMaster`). One scan and one skeptic
pass each read the addon. Both candidates below were re-verified against the tree after the M1 re-vendor (`RV124-PM`).

| # | Candidate | Surface | Effort | Discovery call |
|---|---|---|---|---|
| 1 | `panelsnap`: flush snap of a dragged panel against its neighbours | `W.SnapNearest` / `W.SnapRect` (WidgetsDragPlace minor 1, Widgets minor 31, LibKa0s#120) | M | owner |
| 2 | `pixelsize`: unlock outline drawn in physical pixels | `Core.PixelSize` (CorePixel minor 2, LibKa0s#117) | S | skip |

## 1. `panelsnap`

- **Addon today:** `modules/Unlock.lua:345-369` (`U:ArmDrag`). `OnDragStop` reads `frame:GetPoint(1)`, runs only the
  grid rounding in `U.SnapPosition`, then writes through `NS.Registry:SetPosition(rec.id, x, y, point, relPoint)`.
  Grid snap is the only snap there is.
- **Library:** `libs/LibKa0s/WidgetsDragPlace.lua:200` (`lib.SnapNearest(rect, targets, radius, exclude)`) and `:221`
  (`lib.SnapRect(rect, hit)`). Both are pure, lib-level members of `LibKa0s-Widgets-1.0`, taking rects as
  `{left, top, right, bottom}` in UIParent units. The v1.123.0 CHANGELOG says hand-built unlocks stay as they are
  unless the owner opts in.
- **Change it would take:** build the dragged panel's rect and its neighbours' rects at drag stop, call
  `W.SnapNearest` excluding the dragged id, offset the frame by `SnapRect`'s delta, then save. Feature-detected, and
  probably behind a new toggle next to `snapToGrid`.
- **Risk:** this is the first lookup of `LibKa0s-Widgets-1.0` in the addon, which reopens the Widgets decline
  ([#43](https://github.com/tusharsaxena/PanelMaster/issues/43)). It would need a seam, a degraded answer and parity
  coverage. Grid snap run after the flush move can undo the flush. `StartMoving` re-anchors to the nearest corner, and
  panels at different scales have to be compared in UIParent units.
- **Value:** panels could butt flush against each other without pixel-nudging. No issue asks for it.

## 2. `pixelsize`

- **Addon today:** `modules/Unlock.lua:149-186` (`U.OutlineSize`, the outline layout's `SetHeight` / `SetWidth`)
  and `settings/Schema.lua:88-97`. The `settings.unlockOutlineSize` slider is documented "in UI units".
  `git grep PixelSize -- core modules settings` is empty, so there is no private `__PixelSize` read to retire.
- **Library:** `libs/LibKa0s/CorePixel.lua` (minor 2 publishes `PixelSize`, with `__PixelSize` kept as an alias).
  REL-01 names only Item Search and Loot History as candidates.
- **Change it would take:** draw the outline as `PixelSize(o.frame, px)` physical pixels instead of `px` UI units.
- **Risk:** existing outlines would thin or thicken under any scale other than 1.

## Not applicable

Every other surface in the v1.113.0 to v1.124.0 span was checked and has no site here: TooltipBlock and Tooltip
minor 2 (PanelMaster draws no tooltip of its own), `O.IconChooser` and `IB.Lease` (there is no icon setting), the
DragHandle place spec and `dock = "anchor"` (no DragHandle or TestStrip; panels drag themselves and Widgets is
declined), `shownWhen {all=}` (the schema uses no `shownWhen`), the WidgetsHeader badge, crop and shown state (no
HeaderButtons), Feed 2/3 and FeedModel (no Feed), the fourth banner act (no PageBanner acts), ForeverDB and Verdict
(outside the domain), Sim 6 Cover (no Sim seam), the Media `dash` icon (unused) and the kit's `keybindThroughTab` mock
(no test swaps the mock). No addon test pins an exact library minor.
