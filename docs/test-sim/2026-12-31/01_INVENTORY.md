# Test and sim mode re-look, 2026-12-31: the inventory

- **Standard:** v2.153.1, from `../WowAddonStandards`, clean, HEAD `2a41941` equal to `git ls-remote origin master`.
  `preview-mode` last changed in v2.151.0, so it is the text the last bundle was checked against
- **Run by:** `/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.1.1), the `sim` step of
  `/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `0c464b5`
- **Clients:** `retail+forever` (`roster_clients.py`)
- **LibKa0s:** v1.151.0. The Sim document was not used: the addon has no simulator
- **Last re-look:** `docs/test-sim/2026-12-30/`, at `c9a5ea0`: nothing to fix, no row carried over

**What Panel Master's preview is.** The unlock view of the player's own panels, each drawn with its edit chrome
(outline, name, drag). *Lock frame* is the switch. An unlock on a profile with no panels prints one chat line
naming the verb that makes the first. There is no sample data and no simulator, and preview-mode rules out
inventing sample panels for a display the player authors.

**How this was read.** The change since `c9a5ea0` in `core/`, `modules/` and the TOC was read in full, and
`modules/Unlock.lua` whole. The settings files were read from their commits' descriptions and their suites, because they
draw rows on a page and not panels. Rows of the five earlier bundles whose code did not change keep their marks.

## What changed since the last re-look

| Change | Where | Reaches the unlock view? |
|---|---|---|
| **Panel visibility**, per panel (Always, Only in combat, Only out of combat) | `Canvas.BuildSpec`, `renderOwnForCombat` and `Canvas:RenderForCombat` in `modules/Canvas.lua` | **Yes.** The unlock shows a panel its own rule hides, and the pull and the lock hand it back to the rule |
| **Hover fade-in and fade-out duration**, per panel, 0 to 1 s | `stepFade` in `modules/CanvasMouseover.lua` | **On the way out.** An unlocked panel is held at full opacity; on lock it goes down over its own length |
| The mouseover fade moved to its own file | `modules/CanvasMouseover.lua` | No change in behavior |
| The loading screen's repaint and the held unlock start a frame after their event | `NS.NextFrame`, `core/LifecycleSetup.lua`; `core/PanelMaster.lua` | **Yes.** The unlock returns one frame after combat |
| Anchor point and Screen anchor point are two rows | `settings/PanelEditorTabs.lua` | No. A drag already wrote both points |
| Units, defaults and gray rows on the settings pages | `settings/` | No |
| Save boxes on the Panels page | `settings/`, LibKa0s v1.151.0 | No. A panel draws what is stored |
| Debug lines: why a panel is hidden, what became of its target | `modules/Canvas.lua`, `modules/PanelAttach.lua`, `core/SkinSetup.lua` | Log only. See the side finding in `03_FIX_LIST.md` |

In `libs/LibKa0s/` the save box files are new and `Options.lua`, `OptionsWidgets.lua` and `LibKa0s.xml` moved
with them. The stepper, the fader and the skin files did not change.

## 1.1 What the addon draws: the rows this re-look adds

| Row | State |
|---|---|
| X1 | A combat-only panel, unlocked out of combat |
| X2 | An out-of-combat panel, unlocked out of combat |
| X3 | Both across a pull while unlocked: outlines away, each rule in force, the unlock back after |
| X4 | Both on lock: the rule applies again |
| X5 | A faded panel with a long fade-out of its own, on lock |
| X6 | A faded panel with a fade-out of 0: held at full while unlocked, gone at once on lock |
| X7 | A held unlock replayed a frame after combat, and a second pull within that frame |
| X8 | The two anchor points, by row and by drag |
| X9 | Gray rows, units and defaults on the settings pages |
| X10 | Save boxes: unsaved text is not on the panel |

X3 and X7 are driven by a combat event. Neither can be a scenario step: there is no simulator, and the unlock
view refuses combat.

## 1.2 The inventory of test and sim data

Discovery was run again, by file name and by switch.

- **A. Test mode.** None apart from the unlock view (the preview-mode *Exception*). One handler, `U:SetUnlocked`,
  behind `/pm unlock`, `/pm lock`, the *Lock frame* row, the launcher's *Locked* entry and the picker's eye. Combat puts
  it away (`U:LockForCombat`); the stand-down strips it.
- **B. The unlock preview.** `U:Decorate` draws, `U:StripOverlay` clears. A panel's name also says when it is
  attached, hidden with its target or waiting.
- **C. The simulator.** None.
- **D. One-shot previews.** The skin picker enters the unlock view through `U:Quietly`; a geometry slider paints
  one panel live (`Canvas:Preview`).
- **E. Sample people.** None. `tests/test_sample_names.lua` asserts it.
- **F. Suites.** `test_unlock`, `test_skin_unlock`, `test_canvas`, `test_attach`, `test_fade`, `test_disabled`, `test_media`,
  `test_panels_page`. New since the last re-look and about the preview: the unlock half of `test_canvas`'s
  case on each panel's own rule at the combat edge, and `test_disabled`'s two *Next frame* cases.
- **G. Smoke rows.** New and still blank: PANEL-53, PANEL-55, PANEL-56, FRAME-40, COMBAT-10.
- **H. Docs.** `docs/scope.md`, `docs/rendering.md`, `docs/slash-dispatch.md`, the README's Usage.

## 1.4 The client split

One code path on both clients, and each case runs under both kit profiles. The preview names no game content,
so there are no ids to check. The TOC reads `## Interface: 120107, 16001`.

## 1.5 Secret values and combat

The unlock view never draws in combat. The new code reads no client value beyond the combat state: a panel's rule is
matched against the state the combat event carries, so no secret reaches it. The secret reads the view can meet (a
strata on Forever, an attach target's visibility and size) are guarded and pinned as before.

## 1.7 The baseline

`luacheck`: 0 warnings, 0 errors in 104 files. `lua tests/run.lua --jobs 4`: 1429 passed, 0 failed, 1 skipped on
Retail, and the same under `KA0S_KIT_CLIENT=forever`.
