# 05 Summary

- The tag moved from v1.113.0 to v1.124.0. The base comes from the CLAUDE.md provenance line, and it agrees with the
  last payload commit, `aede368`. The kit moved from revision 60 to 68. Thirty-three files moved a minor or are new,
  including the new majors ForeverDB, Verdict, Feed and TooltipBlock and the new files WidgetsDragPlace and
  OptionsIconChooser. The per-file table is in 01_DELTA.md.
- Span bundle: `docs/revendor/2026-12-01-v1.109.0-v1.113.0/` covers three tags (v1.109.0, v1.112.0 and v1.113.0), all
  carried by sweeps. Base correction: none.
- Delivered for free (class A): the diagnostics report names the four new majors. The settings pages pick up
  OptionsTabs 18 and OptionsSwitch 2, which change nothing this addon declares. Media adds `dash`, and Core adds
  `Core.PixelSize`.
- Contract blockers, all fixed in this commit:
  - Options 39 attaches five `IconChooser*` members to every instance. The degraded `NS.Helpers` stub in
    `settings/OptionsSetup.lua` now carries them as inert members, which keeps the surface-parity case green.
  - Kit 68's `test_toc_paths` is declared in `tests/run.lua`.
  - The `PanelMaster.toc:77` comment no longer names the retired `modules/DebugLog.lua`.
- The `LibKa0s icons:` line is kept as written (12 names). The prune left the declared icons, Open Iconic's licence and
  the tag's `CREDITS.txt`, and removed the 362 Callout sound files, because no `LibKa0s sounds:` line is present. No
  provenance split was needed.
- README credits: unchanged, because Open Iconic is still the only set that ships. Dead stub mirrors: none.
- Adopted: **none.** M2 (`RV124-PM: Record the v1.124.0 candidates and decisions`) added `02_CANDIDATES.md`,
  `03_DECISIONS.md` and `04_EXECUTION_PLAN.md`. `W.SnapNearest` (`panelsnap`) is declined by the owner ruling of
  2026-12-01 (not chosen), and `Core.PixelSize` (`pixelsize`) is skipped because there is nothing bespoke to retire.
  No issue is filed. M2 made no code change and owes no smoke check.
- Gate:
  - `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 87 files.
  - `ka0s-bounded lua tests/run.lua`: 1216 passed, 0 failed, 1 skipped (1217) under the retail and
    `KA0S_KIT_CLIENT=forever` profiles. The skip is the kit's diagnostics opt-out case.
  - The largest addon Lua file is `tests/test_slash.lua` at 1259 lines, under the 1500 cap.
- The README test badge and `docs/test-cases.md` still state the pre-re-vendor count. They are left for the run's
  sync-docs pass (M3).
- Smoke: the re-vendor adds no check of its own.
