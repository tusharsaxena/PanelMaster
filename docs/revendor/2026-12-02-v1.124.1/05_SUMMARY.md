# 05 Summary

- The tag moved from v1.124.0 to v1.124.1. The base comes from the CLAUDE.md provenance line, and it agrees with the
  last payload commit, `ec346fd`. The kit stays at revision 68. Eight files moved a minor: WidgetsDragPlace 1 to 2,
  Feed 3 to 4, FeedModel 5 to 6, FeedRow 4 to 5, FeedRowFit 1 to 2, FeedInput 2 to 3, FeedPreview 1 to 2 and
  Callout 6 to 7. No file was added or removed. The table is in 01_DELTA.md.
- Span bundle: none. Base correction: none.
- Delivered for free (class A): every `finite` number reader in WidgetsDragPlace, the six Feed files and Callout now
  asks `issecretvalue` before it compares, so a secret number no longer raises. This addon looks up none of those
  three majors; Widgets reaches it only through the library's own pages and console.
- Contract blockers: none. No member, argument or return shape moved.
- The `LibKa0s icons:` line is kept as written (12 names). The prune removed the 362 Callout sound files the whole
  copy restored, because no `LibKa0s sounds:` line is present. No provenance split was needed.
- README credits: unchanged. Dead stub mirrors: none.
- Adopted: **none.** The release adds no surface, so there are no candidates and no 02, 03 or 04 file. Declined:
  none. No issue is filed.
- Re-pins: no test pins a Widgets, Feed or Callout minor or key. `CLAUDE.md:46` and the provenance line
  `CLAUDE.md:61` roll to v1.124.1.
- Gate:
  - `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 87 files.
  - `ka0s-bounded lua tests/run.lua`: 1216 passed, 0 failed, 1 skipped (1217) under the retail and
    `KA0S_KIT_CLIENT=forever` profiles. The totals did not change, so `docs/test-cases.md` and the README badge stand.
  - The largest addon Lua file is `tests/test_slash.lua` at 1259 lines, under the 1500 cap.
- Smoke: the re-vendor adds no check of its own.
