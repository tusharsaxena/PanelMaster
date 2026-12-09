# 05 Summary

- The tag moved from v1.129.0 to v1.130.0. The base comes from the CLAUDE.md provenance line and agrees with the last
  payload commit, `796f205`. The kit moves from revision 72 to 73. Eleven files moved a minor (Options 41,
  OptionsWidgets 48, OptionsFlow 4, OptionsHeader 2, OptionsCompose 22, OptionsComposeMaster 2, Sim 8, SimPanel 13,
  SimPanelRender 6, Callout 8, WaypointArrow 4); no file or major is new, so the payload still carries thirty-one
  majors. The table is in 01_DELTA.md.
- Span bundle: none. Base correction: none (Step 0 ok).
- Delivered for free (class A): the prose gate skipping `docs/test-sim/` and `docs/settings-rework/` (kit 73), and the
  OptionsComposeMaster, OptionsCompose wording and OptionsFlow report changes, none of which this addon's pages
  reach (no `testModePath`, no group composer, no `subgroup`), plus everything under Sim, Callout and WaypointArrow.
- Contract blockers: one. Options minor 41's new `O.RefuseInCombat` made the Options parity case red; the
  degradation stub in `settings/OptionsSetup.lua` gained an inert `RefuseInCombat` (answers false) in the re-vendor
  commit `e742508`. OptionsFlow minor 4's `geterrorhandler` report was probed with a recording handler over the whole
  suite: no report, and no schema row carries a `subgroup`.
- The `LibKa0s icons:` line is kept as written (12 names). The prune removed 5828 icon files the whole copy restored
  (213 Open Iconic, 1435 Phosphor, 4180 Game-icons) and the 362 Callout sound files. No provenance split was needed.
- README credits: unchanged (Open Iconic only). Dead stub mirrors: none.
- Re-pins: no suite pins a moved minor, a module key or `KIT_VERSION`; `CLAUDE.md:46` names the v1.130.0 payload.
- Adopted, one commit each:
  - B1 `O.RefuseInCombat` on the four settings confirmations (G-37, options-ui-§2, anti-pattern #132): `e80c21a`.
    New suite `tests/test_confirm_combat.lua` (six cases); smoke COMBAT-9, its Result left empty.
  - B2 kit 73's `installSecretType` / `installSecretValue(env)` through `Kit.expose` (G-22): `ab8584d`.
  - B3 `docs/settings-rework/` named in the Documentation map (G-23): `2bf2cec`.
  - B4 `O.Section{ parent }` for the editor's fourteen headings, `editorHeading` deleted (G-38): `0aee7f7`. Smoke
    PANEL-39, its Result left empty.
  - B5 `O.PageHeader{ layout = "List" }` for the Panels band, the hand-built bridge deleted (G-36): `81ef203`. Smoke
    PANEL-40, its Result left empty.
- Declined (no GitHub issue; this run makes no GitHub writes): B6 `spec.needs` (not applicable), OptionsComposeMaster
  minor 2 (not applicable, no Test mode row) and the Sim, Callout and WaypointArrow members (settled), three rows in
  `docs/module-map.md` *Declined adoptions*.
- Side finding: S-1 in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/PanelMaster.md`,
  the kit's missing `geterrorhandler`, which leaves LG-09's report (and a Skin seam report this probe caught in
  `tests/test_skinsetup.lua`) silent in every headless gate.
- Skipped or unreached: none.
- Gate, at each commit (`ka0s-bounded luacheck .`; `ka0s-bounded lua tests/run.lua`, retail and
  `KA0S_KIT_CLIENT=forever`, identical figures):
  - re-vendor `e742508`: 0/0 in 88 files; 1234 passed, 1 skipped (1235);
  - `e80c21a`: 0/0 in 89 files; 1240 passed, 1 skipped (1241);
  - `ab8584d`, `2bf2cec`: 0/0 in 89 files; 1240 passed, 1 skipped (1241);
  - `0aee7f7`, `81ef203`: 0/0 in 89 files; 1241 passed, 1 skipped (1242).
  - `docs/test-cases.md` and the README badge follow the count (1241). The largest addon Lua file is
    `tests/test_slash.lua` at 1263 lines, under the 1500 cap.
