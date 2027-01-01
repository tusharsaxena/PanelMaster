# Test and sim mode re-look, 2026-12-31, second run: the inventory

- **Standard:** v2.154.0, from `../WowAddonStandards`, clean, HEAD `e0d5927` equal to `git ls-remote origin master`.
  `preview-mode` last changed in v2.151.0, so it is the text the last bundle was checked against
- **Run by:** `/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.2.0), the `sim` step of
  `/dev-copilot:wow-pre-release`, at `08f4f3d`
- **Clients:** `retail+forever` (`roster_clients.py`)
- **LibKa0s:** v1.152.0. The Sim document was not used: the addon has no simulator
- **Last re-look:** `docs/test-sim/2026-12-31/`, at `41fb4db`. Both its rows are done and no row was carried over

**What Panel Master's preview is.** Unchanged: the unlock view of the player's own panels, each with its edit chrome
(outline, name, drag), switched by *Lock frame*, with one chat line when there is no panel to show.

**How this was read.** The change since `41fb4db` in `core/`, `settings/` and the tests was read in full. `modules/`,
`locales/` and the TOC did not change. Rows of the six earlier bundles keep their marks.

## What changed since the last re-look

One commit, `2d99d24`, touches code the addon runs.

| Change | Where | Reaches the unlock view? |
|---|---|---|
| The five text boxes of the Panels page (New panel, Panel name, Target frame, Custom texture path, Label text) are AceGUI's own again and store on Enter or Okay | `settings/PanelEditor.lua`, `PanelEditorAttach.lua`, `PanelEditorLabel.lua`, `PanelEditorTabs.lua` | **Two do.** New panel adds a panel to the view and Panel name changes the name on it. Both still go through `R:New` and `R:Rename` |
| A profile change has no unsaved text to drop | `core/Database.lua` | No |
| The save box left the Options library | `libs/LibKa0s/` | No. The stepper, the fader and the skin files did not change |

## 1.1 What the addon draws: the rows this re-look adds

| Row | State |
|---|---|
| Y1 | A panel made while every panel is unlocked |
| Y2 | A panel renamed while unlocked |

X10 of the last bundle (unsaved text is not on the panel) is gone with the save boxes.

## 1.2 The inventory of test and sim data

Discovery was run again, by file name and by switch: no new file, switch or data set.

- **A. Test mode.** None apart from the unlock view (the preview-mode *Exception*), behind `U:SetUnlocked`.
- **B. The unlock preview.** `U:Decorate` draws, `U:StripOverlay` clears.
- **C. The simulator.** None.
- **D. One-shot previews.** The skin picker's unlock through `U:Quietly`; a geometry slider's live paint
  (`Canvas:Preview`).
- **E. Sample people.** None. `tests/test_sample_names.lua` asserts it.
- **F. Suites.** As before, less `tests/test_save_boxes.lua`, which never touched the preview.
- **G. Smoke rows.** COMBAT-11 and LOOK-34 from the last re-look are still blank. PANEL-49 to PANEL-51, ATTACH-18, ART-31
  and LABEL-13 are gone with the save boxes.
- **H. Docs.** `docs/scope.md`, `docs/rendering.md`, `docs/slash-dispatch.md`, the README's Usage. None went stale.

## 1.4 The client split

One code path on both clients, and each case runs under both kit profiles. The preview names no game content, so there
are no ids to check. The TOC reads `## Interface: 120107, 16001`.

## 1.5 Secret values and combat

Nothing new. The unlock view never draws in combat, and the changed code reads only what the player typed.

## 1.7 The baseline

`luacheck`: 0 warnings, 0 errors in 102 files. `lua tests/run.lua --jobs 4`: 1395 passed, 0 failed, 1 skipped on
Retail, and the same under `KA0S_KIT_CLIENT=forever`.
