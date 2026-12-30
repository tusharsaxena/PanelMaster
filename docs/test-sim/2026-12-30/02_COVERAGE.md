# Test and sim mode re-look, 2026-12-30: coverage and the standards check

The preview column is `U`, the unlock view. There is no test-mode data set and no simulator. One code path
serves Retail and Forever, so one mark stands for both.

## The matrix: rows added since 2026-12-26

| Row | U | K | M |
|---|---|---|---|
| W1 tool windows at scale 1 | n/a (1) | K:test_fade "Tool window scale is the fourth row, 0.5 to 2, default 1" | M:FADE-12 |
| W2 another scale, live | n/a (1) | K:test_fade "a new Tool window scale reaches the open debug console at once" | M:FADE-12 |
| W3 the picker scaled, the panels not | n/a (1) | — (2) | M:FADE-12 ("No panel changes size") |
| W4 defaults in tooltips | n/a (1) | K:test_fade "a composed row's tooltip says its default once" | M:FADE-13 |

1. The unlock view previews the player's panels. These are the library's own windows and tooltips, which the
   player opens on demand and sees with their real content.
2. No headless case, and none is owed: no code here gives a panel this scale, and the check is signed in game.

## Rows of the earlier bundles

`modules/` did not change, so every mark stands as the 2026-12-09, 2026-12-14, 2026-12-16 and 2026-12-26
matrices and their executed plans left it. All their fix rows are done. The three edges the last bundle found
uncovered (a lock, combat or a stand-down during a stepped unlock) are now pinned by two cases in
`tests/test_unlock.lua`.

## Totals (the rows added)

| Rows | U | K or M | Not covered | n/a for the preview |
|---|---|---|---|---|
| 4 | 0 | 4 | 0 | 4 |

The same on both clients.

## Event-driven features with no scenario step

None added.

## The standards check (v2.153.1)

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, the player-authored display, with the empty case said in one line | `U:Decorate`; `NS.Slash.NO_PANELS_LINE` on an applied unlock (`modules/Unlock.lua`, `U:SetUnlocked`) | Compliant |
| preview-mode, the test-mode *Exception*: no second switch, no state word | Unchanged | Compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | Pinned in `tests/test_unlock.lua` and `tests/test_attach.lua` | Compliant |
| preview-mode, *A window that shows samples says so* (new in v2.152.0) | It binds an addon that can export sample rows. This one has no samples and no export | n/a |
| preview-mode, the marker, the simulator, *Sample characters* | No sample data, simulator or person | n/a |
| options-ui-§24, *Tool window scale* | The row is the library's; no host code scales a tool window | Compliant |
| *Kept current*: Coverage | The release adds nothing the unlock view should draw | Current |
| *Kept current*: Currency | The preview names no game content | Satisfied |
| *Kept current*: Fidelity | Render path and switches unchanged; both profiles green | Current |

**The answer for the release's `## Preview and simulation data`: Current.** Files reviewed:
`modules/Unlock.lua`, `modules/Canvas.lua`, `settings/Schema.lua`, `settings/PanelEditorTabs.lua`,
`defaults/Profile.lua`, `tests/test_unlock.lua`, `tests/test_fade.lua`, `tests/test_sample_names.lua`.
