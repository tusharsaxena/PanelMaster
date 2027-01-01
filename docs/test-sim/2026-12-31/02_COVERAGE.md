# Test and sim mode re-look, 2026-12-31: coverage and the standards check

The preview column is `U`, the unlock view. There is no test-mode data set and no simulator. One code path serves
Retail and Forever, so one mark stands for both. The marks are as found, before the fixes of `04_PLAN.md`.

## The matrix: rows added since 2026-12-30

| Row | U | K | M |
|---|---|---|---|
| X1 combat-only panel, unlocked | U | K:test_canvas (each panel's own rule at the combat edge; one panel unlocked) | M:PANEL-55 |
| X2 out-of-combat panel, unlocked | U | — (1) | M:PANEL-55 |
| X3 a pull while both are unlocked | n/a (2) | **—** | **—** |
| X4 the rule applies again on lock | U | **—** (3) | M:PANEL-55 |
| X5 a long fade-out of its own, on lock | U | **—** (4) | **—** |
| X6 a fade-out of 0, held while unlocked | U | **—** | **—** |
| X7 the held unlock a frame after combat | n/a (2) | K:test_disabled "Next frame: a held unlock is replayed a frame after combat ends, and waits out a second pull" | M:COMBAT-10 |
| X8 the two anchor points | U (the drag) | K:test_unlock (the drag writes the position back), K:test_settings_layout "the two anchor rows write one point each" | M:PANEL-53 |
| X9 gray rows, units, defaults | n/a (5) | K:test_settings_layout | M:PANEL-52, M:PANEL-54 |
| X10 save boxes | n/a (5) | K:test_save_boxes | M:PANEL-49 to PANEL-51, ATTACH-18, ART-31, LABEL-13 |

1. Shown before and after the unlock, so nothing can hide it here. It is walked with X3.
2. The unlock view is put away in combat by design.
3. The case locks the panel at its end and does not look at the result.
4. `test_media` locks a faded panel, but only one on the default length.
5. Settings page content, which the player sees with its real values.

## Totals (the rows added)

| | Rows | U | K or M only | Not covered (6) | n/a for the preview |
|---|---|---|---|---|---|
| As found | 10 | 6 | 3 | 1 (X3) | 4 |
| After the fixes | 10 | 6 | 4 | 0 | 4 |

The same on both clients. (6) counts a row with no mark at all. X4, X5 and X6 are drawn by the unlock view, but nothing
checked them headless, and nobody was asked to look at X5 and X6 in game.

## Rows of the earlier bundles

Their code is unchanged apart from the move to `modules/CanvasMouseover.lua`, which their cases still cover, and all of
their fix rows are done.

## Event-driven features with no scenario step

X3 and X7. Reason above: no simulator, and the preview is out of combat only.

## The standards check (v2.153.1)

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, the player-authored display, with the empty case said in one line | `U:Decorate`; `NS.Slash.NO_PANELS_LINE` on an applied unlock | Compliant |
| preview-mode, the test-mode *Exception*: no second switch, no state word | Unchanged | Compliant |
| preview-mode, *Placement outranks a visibility rule out of combat*, now with a rule of the display's own | The unlock shows the panel, the rule governs in combat and again on lock, and the stored value is not touched. Pinned by TS-1 | Compliant |
| preview-mode, *A display fades in and out* | Per-panel visibility goes through `applySpec`'s fader call like every other hide | Compliant |
| preview-mode, the marker, the simulator, *Sample characters* | No sample data, simulator or person | n/a |
| performance-§13, the frame after an event | The held unlock starts a frame later and asks the lockdown again | Compliant |
| *Kept current*: Coverage | Two settings were added that change what a panel draws; TS-1 and TS-2 cover them in the unlock view | Refreshed |
| *Kept current*: Currency | The preview names no game content | Satisfied |
| *Kept current*: Fidelity | Same render path and switches; both profiles green | Current |

**The answer for the release's `## Preview and simulation data`: Refreshed.** Files reviewed: `modules/Unlock.lua`,
`modules/Canvas.lua`, `modules/CanvasMouseover.lua`, `modules/PanelAttach.lua`, `modules/Registry.lua`,
`core/PanelMaster.lua`, `core/LifecycleSetup.lua`, `core/SkinSetup.lua`, `core/Constants.lua`, `tests/test_unlock.lua`,
`tests/test_canvas.lua`, `tests/test_media.lua`, `tests/test_disabled.lua`.
