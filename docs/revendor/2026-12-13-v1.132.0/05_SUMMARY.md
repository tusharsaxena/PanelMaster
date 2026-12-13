# 05 Summary

- The tag moved from v1.131.1 to v1.132.0 (local tag, commit `0c70eaf4`). The base comes from the CLAUDE.md
  provenance line and agrees with the last payload commit, `516469c`. Seven files moved or arrived: `SkinEUI.lua`
  4 to 5, `WidgetsHeader.lua` 4 to 5, `WidgetsFramePick.lua` new at 1, `OptionsTabs.lua` 18 to 19,
  `OptionsComposeMaster.lua` 2 to 3, `Perf.lua` 18 to 19 and `Sim.lua` 8 to 9. No major is new (thirty-one); no
  `NEEDS_*` floor rises. The kit moves from revision 74 to 75 (`real_name.lua`).
- Span bundle: `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`, one tag (v1.131.1, vendored by `516469c` with no
  bundle). Base correction: none (Step 0 ok).
- Delivered for free (class A): the Lock frame tooltip now says "placeholder content, or your own content", which is
  what this addon's unlock shows (LibKa0s#135, PanelMaster S-2). SkinEUI 5 and OptionsTabs 19 are inert here; Perf 19
  reaches nothing (declined).
- Contract blocker: one. OptionsComposeMaster 3's new `LOCK_PREVIEW_TIP` broke the byte pin in
  `tests/test_settings_layout.lua` (the old sentence). Re-pinned in the re-vendor commit, and smoke PANEL-38 now
  quotes the new sentence with its `Result:` reopened.
- LibKa0s#138: nothing in this addon reads the player's name or realm, and its test mode (unlock) draws the panels by
  the names the player typed, so there is no `SampleYou` swap. One `T.assertNoRealName` case over the unlock
  (`tests/test_unlock.lua`) holds it.
- The `LibKa0s icons:` line is kept as written (12 names). The prune kept 14 icon files and removed the rest of the
  restored catalog, and removed the 362 Callout sound files; `git status` shows no net change under
  `libs/LibKa0s/media/`. No provenance split was needed. README credits unchanged (Open Iconic only). Dead stub
  mirrors: none.
- `CLAUDE.md:46` names the v1.132.0 payload; the provenance line `CLAUDE.md:61` names v1.132.0.
- Adopted: nothing beyond the blocker fix and the guard case. Declined: nothing. Deferred to M3: the frame picker
  (PM-13). No issue filed.
- Gate before the commit: `ka0s-bounded luacheck .` 0/0 in 89 files; `ka0s-bounded lua tests/run.lua`, retail and
  `KA0S_KIT_CLIENT=forever`, identical: 1242 passed, 0 failed, 1 skipped (1243), the vendor gate included. The count
  moved by one, so `docs/test-cases.md` is regenerated and the README badge reads 1242/1242.
