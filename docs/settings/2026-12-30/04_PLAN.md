Status: building
Lenses: coverage, layout, words

# 04 - Plan (2026-12-30)

## Rulings

The owner answered all thirteen on 2026-12-31, each "yes, as recommended". The answers are in
`docs/pre-release-checklist/attempt.json` under the `settings` step.

- D-1 to D-3: **build**, in the form `03_PROPOSAL.md` recommends.
- D-4: **fixed**, all seventeen rows.
- D-5 to D-12: **fix**.
- D-13: **report** on LibKa0s. The pre-release run filed it with its other library findings; nothing changes here.

## Final layout

Every answer took the recommendation, so the target panel in `03_PROPOSAL.md` is the final one. On the two tabs with
new rows:

- **Panels > General > Visibility:** Panel visibility, Panel opacity / Fade unless hovered, Faded opacity / Hover
  fade-in duration (seconds), Hover fade-out duration (seconds). Six rows.
- **Panels > Size and position > Position:** Anchor point, Screen anchor point / X offset, Y offset. Four rows.

No other tab gains, loses or moves a row.

## Claude's calls

- No layout question: nothing is misplaced.
- The new record fields are `visibility`, `mouseoverFadeIn` and `mouseoverFadeOut`. The first stores the words
  *General visibility* stores (`always`, `inCombat`, `outOfCombat`), so `/pm` reads the same in both places.
- The seventeen fixed values are one question, because a yes changes one document and no code.
- The two hover fade times are one question, because one without the other makes no sense.
- D-1 and D-7 to D-12 landed in one commit. All seven rest on one new file, `settings/PanelEditorWords.lua`, which
  holds the default sentences and the graying rules for every tab.
- A row under *Artwork* closes on "Needs Artwork.", the same form as the rows under the two switches.
- *X offset* and *Y offset* under Position keep the glossary's bare names, with the unit in the tooltip. An offset that
  names its object gets "(px)" in the label.
- *Font flags* keeps this addon's shorter list. Monochrome was ruled out with #2.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | build | `settings/PanelEditorTabs.lua` | `tests/test_settings_layout.lua` | PANEL-53 | done | SETTINGS D-1, D-7 to D-12 |
| D-2 | SC-2 | build | `core/Constants.lua`, `modules/Registry.lua`, `modules/Canvas.lua`, `settings/PanelEditorTabs.lua` | `tests/test_canvas.lua`, `tests/test_settings_layout.lua` | PANEL-55 | done | SETTINGS D-2 |
| D-3 | SC-3 | build | `core/Constants.lua`, `modules/Registry.lua`, `modules/Canvas.lua`, `modules/CanvasMouseover.lua`, `settings/PanelEditorTabs.lua` | `tests/test_media.lua`, `tests/test_settings_layout.lua` | PANEL-56 | done | SETTINGS D-3 |
| D-4 | SC-4 | fixed | | | | open | |
| D-5 | SR-1 to SR-3 | fix | `settings/Schema.lua` | `tests/test_settings_layout.lua` | PANEL-52 | done | SETTINGS D-5, D-6 |
| D-6 | SR-4 to SR-6 | fix | `settings/Schema.lua` | `tests/test_settings_layout.lua` | PANEL-52 | done | SETTINGS D-5, D-6 |
| D-7 | SR-7 to SR-9 | fix | `settings/PanelEditorTabs.lua`, `settings/PanelEditorWords.lua` | `tests/test_settings_layout.lua`, `tests/test_panels_page.lua` | PANEL-54 | done | SETTINGS D-1, D-7 to D-12 |
| D-8 | SR-10 to SR-15 | fix | `settings/PanelEditorTabs.lua`, `settings/PanelEditorAttach.lua`, `modules/Unlock.lua` | `tests/test_settings_layout.lua`, `tests/test_attach.lua` | PANEL-54 | done | SETTINGS D-1, D-7 to D-12 |
| D-9 | SR-16, SR-17 | fix | `settings/PanelEditorTabs.lua`, `settings/PanelEditor.lua` | `tests/test_settings_layout.lua`, `tests/test_options_groups.lua` | PANEL-54 | done | SETTINGS D-1, D-7 to D-12 |
| D-10 | SR-18 to SR-21 | fix | `settings/PanelEditorTabs.lua`, `settings/PanelEditor.lua` | `tests/test_settings_layout.lua`, `tests/test_options_groups.lua` | PANEL-54 | done | SETTINGS D-1, D-7 to D-12 |
| D-11 | SR-22 to SR-27 | fix | `settings/PanelEditorTabs.lua` | `tests/test_settings_layout.lua` | PANEL-54 | done | SETTINGS D-1, D-7 to D-12 |
| D-12 | SR-28 to SR-33 | fix | `settings/PanelEditorLabel.lua` | `tests/test_settings_layout.lua`, `tests/test_save_boxes.lua` | PANEL-54 | done | SETTINGS D-1, D-7 to D-12 |
| D-13 | SR-34 | report | | | | open | |
