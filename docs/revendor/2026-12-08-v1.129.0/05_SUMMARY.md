# 05 Summary

- The tag moved from v1.124.1 to v1.129.0. The base comes from the CLAUDE.md provenance line and agrees with the last
  payload commit, `726f66d`. The kit moves from revision 68 to 72. Forty-six files moved a minor or are new, among
  them two new majors (`LibKa0s-Recipes-1.0`, `LibKa0s-Export-1.0`), so the payload carries thirty-one majors. The
  table is in 01_DELTA.md.
- Span bundle: none. Base correction: none.
- Delivered for free (class A): the LKA-7 lint hygiene in every consumed major, the library's own 8px gap under the
  Skin tab's skin note, and the changes under majors this addon does not look up.
- Contract blockers: one. Options minor 40's new `O.SkinNoticeArm` made the Options parity case red; the degradation
  stub in `settings/OptionsSetup.lua` gained an inert `SkinNoticeArm` in the re-vendor commit `796f205`.
- The `LibKa0s icons:` line is kept as written (12 names). The prune removed 5828 icon files the whole copy restored
  (213 Open Iconic, 1435 Phosphor, 4180 Game-icons) and the 362 Callout sound files, because no `LibKa0s sounds:`
  line is present. No provenance split was needed.
- README credits: unchanged (Open Iconic only). Dead stub mirrors: none.
- Re-pins: no suite pins a moved minor, a module key or `KIT_VERSION`, and the harness loads the library from
  `LibKa0s.xml`, so no hand-typed file list needed `IconBrowserLease.lua`, `Export.lua` or `ExportWindow.lua`.
  `CLAUDE.md:46` and `docs/module-map.md:46` count thirty-one majors.
- Adopted:
  - `O.SkinNoticeArm` (LIB-PCS-25, mandated): `d3966a9`. Smoke SKIN-48 added, its Result left blank.
  - `lib.CreateMediaPicker`: `8c80562`. No player-visible change.
- Declined (no GitHub issue, by owner ruling): B3 to B10 and C1 to C3 in 03_DECISIONS.md, twelve rows in the run's
  `plan-data/declines/PanelMaster.md` and nine rows (some grouped) in `docs/module-map.md` *Declined adoptions*.
- Skipped or unreached: none.
- Gate, at each commit:
  - re-vendor `796f205`: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 88 files; `ka0s-bounded lua tests/run.lua`
    1221 passed, 0 failed, 1 skipped (1222), retail and `KA0S_KIT_CLIENT=forever`;
  - `d3966a9`: 0/0 in 88 files; 1223 passed, 1 skipped (1224), both profiles;
  - `8c80562`: 0/0 in 88 files; 1224 passed, 1 skipped (1225), both profiles.
  - `docs/test-cases.md` and the README badge follow the count (1224). The largest addon Lua file is
    `tests/test_slash.lua` at 1263 lines, under the 1500 cap.
