# Candidates: LibKa0s v1.150.0 -> v1.151.0

One, and it was decided before the re-vendor (standard v2.154.0, options-ui-§36; the owner's ruling of 2026-12-31).

- **`O.SaveBox`** (OptionsSaveBox 1; `docs/api/Options/version-44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1-docs.md`)
  for the five AceGUI edit boxes the Panels page makes itself: `settings/PanelEditor.lua` (New panel),
  `settings/PanelEditorTabs.lua` (Panel name, Custom texture path), `settings/PanelEditorAttach.lua` (Target frame) and
  `settings/PanelEditorLabel.lua` (Label text).

`W.SaveBox` has no use here: no window of this addon's own holds a text box.
