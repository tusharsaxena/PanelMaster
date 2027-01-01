# Test and sim mode re-look, 2026-12-31, third run: the inventory

- **Standard:** v2.154.0, from `../WowAddonStandards`, clean, HEAD `e0d5927` equal to `git ls-remote origin master`.
  `preview-mode` last changed in v2.151.0, so it is the text the last bundle was checked against
- **Run by:** `/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.2.0), the `sim` step of
  `/dev-copilot:wow-pre-release`, at `0585c8f`
- **Clients:** `retail+forever` (`roster_clients.py`)
- **LibKa0s:** v1.152.0. The Sim document was not used: the addon has no simulator
- **Last re-look:** `docs/test-sim/2026-12-31-2/`, at `b54424b`. Its one row is done and no row was carried over

**What Panel Master's preview is.** Unchanged: the unlock view of the player's own panels, each with its edit chrome
(outline, name, drag), switched by *Lock frame*, with one chat line when there is no panel to show.

**How this was read.** The change since `b54424b` was read in full, and `modules/Unlock.lua` was looked at beside it.
Rows of the earlier bundles keep their marks, because no code that draws moved.

## What changed since the last re-look

| Change | Where | Reaches the unlock view? |
|---|---|---|
| PM-075 (`5fdf5fa`): the tooltip of *Unlock outline thickness (px)* no longer calls the outline gold | `settings/Schema.lua`, one string | No. The row's path, default, limits and handler are the same |
| PM-074 (`067e908`): two byte ceilings lowered | `tests/perf.lua` | No |

`core/`, `modules/`, `defaults/`, `locales/`, `libs/` and the TOC did not change.

## 1.1 What the addon draws: the rows this re-look adds

None.

## 1.2 The inventory of test and sim data

Discovery was run again, by file name and by switch: no new file, switch or data set.

- **A. Test mode.** None apart from the unlock view (the preview-mode *Exception*), behind `U:SetUnlocked`.
- **B. The unlock preview.** `U:Decorate` draws, `U:StripOverlay` clears.
- **C. The simulator.** None.
- **D. One-shot previews.** The skin picker's unlock through `U:Quietly`; a geometry slider's live paint
  (`Canvas:Preview`).
- **E. Sample people.** None. `tests/test_sample_names.lua` asserts it.
- **F. Suites.** `tests/test_unlock.lua` and the others as before. `tests/test_settings_layout.lua` now also fails when
  the thickness tooltip says gold.
- **G. Smoke rows.** COMBAT-11 and LOOK-34 are still blank. SKIN-51 (the tooltip) is new from PM-075, and blank.
- **H. Docs.** PM-075 took the word gold out of the README's Usage, `docs/rendering.md`, `docs/data-flow.md` and
  `docs/settings-panel.md`. What they say about the unlock view is otherwise the same and still true.

## 1.4 The client split

One code path on both clients, and each case runs under both kit profiles. The preview names no game content, so there
are no ids to check. The outline's color comes from the skin, so the two clients' default skins draw it differently;
the docs no longer name one color for both.

## 1.5 Secret values and combat

Nothing new. The unlock view never draws in combat.

## 1.7 The baseline

`luacheck`: 0 warnings, 0 errors in 102 files. `lua tests/run.lua`: 1396 passed, 0 failed, 1 skipped on Retail, and the
same under `KA0S_KIT_CLIENT=forever`, each with `--jobs 4` and with `--jobs 1`.
