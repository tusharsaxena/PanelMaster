# Test and sim mode re-look, 2026-12-30: the inventory

- **Standard:** v2.153.1
- **Run by:** `/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.1.0), the `sim` step of
  `/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `4247170`
- **Clients:** `retail+forever` (`roster_clients.py`)
- **LibKa0s:** v1.150.0. The Sim document was not used: the addon has no simulator
- **Last re-look:** `docs/test-sim/2026-12-26/`, executed at `cca4947`; no row carried over

**What Panel Master's preview is.** The unlock view of the player's own panels, each drawn with its edit
chrome (outline, name, drag). *Lock frame* is the switch. An unlock on a profile with no panels prints one
chat line naming the verb that makes the first. There is no sample data and no simulator, and preview-mode
rules out inventing sample panels for a display the player authors.

**How this was read.** The delta since `cca4947` was read in full, with the unlock and render code
(`modules/Unlock.lua`, `modules/Canvas.lua`). Rows of the four earlier bundles whose code did not change
keep the marks those bundles gave them; they were not walked again one by one.

## What changed since the last re-look

`git diff cca4947..HEAD` over `core/ modules/ settings/ defaults/ locales/` and the TOC:

| Change | Where | Reaches the unlock view? |
|---|---|---|
| **Tool window scale**, a new setting (`settings.toolScale`, 0.5 to 2, default 1): the size of the debug console, copy window and skin picker | `defaults/Profile.lua:76`, `settings/Schema.lua`'s `S:InstallWindow` | No. It scales the library's windows. The picker turns the unlock view on, but no panel is scaled |
| Tooltips say what a new panel opens on (`borderDefaults`, the accent bar's defaults) | `settings/PanelEditorTabs.lua` | No, words only |
| The version number, 2.1.0 to 2.2.0 | TOC, `core/Namespace.lua` | No |
| `modules/` | nothing changed | |

In `libs/LibKa0s/`, `Stepper.lua`, `WidgetsFade.lua` and every `Skin*.lua` are byte-identical, so the stepped
unlock, the fade and the outline's color run on the same library code. `OptionsSkinPicker.lua` moved only to
place the picker at the Tool window scale.

## 1.1 What the addon draws: the rows this re-look adds

| Row | State |
|---|---|
| W1 | The console, copy window and skin picker at Tool window scale 1 |
| W2 | The same at another scale, up to 0.5 and 2, changed while one is open |
| W3 | The picker at another scale with the unlock view on behind it: the panels keep their size |
| W4 | Composed rows' tooltips with their default |

None is event-driven.

## 1.2 The inventory of test and sim data

Discovery was run again, by file name and by switch.

- **A. Test mode.** None apart from the unlock view (the preview-mode *Exception*). One handler,
  `U:SetUnlocked`, behind `/pm unlock`, `/pm lock`, the *Lock frame* row, the launcher's *Locked* entry and
  the picker's eye. Combat puts it away (`U:LockForCombat`); the stand-down strips it.
- **B. The unlock preview.** `U:Decorate` draws, `U:StripOverlay` clears. Each panel's name also says when it
  is attached, hidden with its target or waiting.
- **C. The simulator.** None.
- **D. One-shot previews.** The skin picker enters the unlock view through `U:Quietly`; a geometry slider
  paints one panel live (`Canvas:Preview`).
- **E. Sample people.** None. `tests/test_sample_names.lua` asserts it.
- **F. Suites.** `test_unlock`, `test_skin_unlock`, `test_canvas`, `test_attach`, `test_fade`, `test_disabled`,
  `test_media`, `test_panels_page`. New since the last re-look: four cases in `test_fade.lua` on Tool window
  scale and the tooltips' defaults.
- **G. Smoke rows.** New since the last re-look: FADE-12 and FADE-13 (passed by the owner 2026-12-29), and
  FADE-14, still blank. FADE-14 reads a tooltip; it is not a preview check.
- **H. Docs.** `docs/scope.md`, `docs/rendering.md`, `docs/slash-dispatch.md`, the README's Usage.

## 1.4 The client split

One code path on both clients, and each case runs under both kit profiles. The preview names no game
content, so there are no ids to check. The TOC reads `## Interface: 120107, 16001`.

## 1.5 Secret values and combat

Unchanged. The unlock view never draws in combat. The secret reads it can meet (a strata on Forever, an
attach target's visibility and size) are guarded and pinned with the kit's simulator (`test_layers`,
`test_attach`).

## 1.7 The baseline

`luacheck`: 0 warnings, 0 errors in 98 files. `lua tests/run.lua --jobs auto`: 1358 passed, 0 failed,
1 skipped on Retail, and the same under `KA0S_KIT_CLIENT=forever`.
