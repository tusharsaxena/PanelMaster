# Test and sim mode re-look, 2026-12-31, second run: coverage and the standards check

The preview column is `U`, the unlock view. One code path serves Retail and Forever, so one mark stands for both. The
marks are as found, before the fix of `04_PLAN.md`.

## The matrix: rows added since the last re-look

| Row | U | K | M |
|---|---|---|---|
| Y1 a panel made while unlocked | U | **—** (1) | — |
| Y2 a panel renamed while unlocked | U | **—** (1) | — (2) |

1. `test_unlock` reads the name on panels that were made and named before the unlock. The rename cases of `test_panel` and
   `test_registry` never unlock.
2. FRAME-21 renames a panel, but does not say to unlock it.

## Totals (the rows added)

| | Rows | U | K or M as well | U alone |
|---|---|---|---|---|
| As found | 2 | 2 | 0 | 2 |
| After the fix | 2 | 2 | 2 | 0 |

The same on both clients. No row is without a mark, and none is `K` only.

## Rows of the earlier bundles

Their code is unchanged and their fix rows are done. X10 no longer exists.

## Event-driven features with no scenario step

Unchanged: X3 and X7 of the last bundle. There is no simulator, and the preview is out of combat only.

## The standards check (v2.154.0)

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, the player-authored display, with the empty case said in one line | `U:Decorate`; `NS.Slash.NO_PANELS_LINE` | Compliant |
| preview-mode, the test-mode *Exception*: no second switch, no state word | Unchanged | Compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | Unchanged, pinned by `test_unlock` | Compliant |
| preview-mode, *A display fades in and out* | Unchanged | Compliant |
| preview-mode, the marker, the simulator, *Sample characters* | No sample data, simulator or person | n/a |
| options-ui-§36, new in v2.154.0: no save box on a settings page | Gone in `2d99d24`. Not a preview rule; noted because it is what changed | Compliant |
| *Kept current*: Coverage | TS-1 covers the two states | Refreshed |
| *Kept current*: Currency | The preview names no game content | Satisfied |
| *Kept current*: Fidelity | Same render path and switches; both profiles green | Current |

**The answer for the release's `## Preview and simulation data`: Refreshed.** This bundle covers the change since
`docs/test-sim/2026-12-31/`, which holds the release's main re-look. Files reviewed: `core/Database.lua`,
`settings/OptionsSetup.lua`, `settings/PanelEditor.lua`, `settings/PanelEditorAttach.lua`,
`settings/PanelEditorLabel.lua`, `settings/PanelEditorTabs.lua`, `modules/Unlock.lua`, `modules/Canvas.lua`,
`modules/Registry.lua`, `tests/test_unlock.lua`, `tests/test_panel.lua`, `tests/test_profiles.lua`.
