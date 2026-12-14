# 05 Summary

- The tag moved from v1.132.0 to v1.133.0 (local tag, commit `3607ab4c`). Base from the CLAUDE.md provenance line,
  agreeing with the last payload commit `bca22b9`. One file moved: `DebugLogWindow.lua` 5 to 6 (DebugLog key
  24.17.2.6). No major new, no floor rises; the kit stays at revision 75.
- Span bundle: none. Base correction: none.
- Delivered for free (class A): the debug console's stock minimize mark and fold (LK-139, ruling D9).
- Contract blockers: two, fixed in the re-vendor commit. (1) The console title-bar offsets in
  `tests/test_libka0s.lua` re-pinned (minimize -54, Clear -78, Copy -102). (2) The mark draws the catalog icons
  `minimise` and `expand`, which the library's table of library-drawn icons and `VendorSync.LIBRARY_MARKS` do not
  name; they join the `LibKa0s icons:` line and the suite's DRAWN list so the prune keeps them, with a `minimis`
  prose waiver for the library's spelling.
- The `LibKa0s icons:` line now names fourteen icons. The prune kept them and removed the rest of the catalog, and
  the 362 Callout sound files; the net change under `libs/LibKa0s/media/` is the two new icons. README credits: the
  Open Iconic line names the minimize and expand marks. Dead stub mirrors: none.
- Adopted: nothing beyond the blocker fixes. Declined: nothing. No issue filed. PanelMaster's own surfaces (panels,
  confirms) are carved out of the minimize rule.
- Smoke: DIAG-32, new, owed.
- Gate before the commit: `ka0s-bounded luacheck .` 0/0 in 95 files; `ka0s-bounded lua tests/run.lua` retail and
  `KA0S_KIT_CLIENT=forever`, identical: 1301 passed, 0 failed, 1 skipped (1302), the vendor gate included.
