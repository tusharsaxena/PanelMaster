# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** the `LibKa0s icons:` line and `LibKa0s forever: no.` kept. The prune removed the seven
  Forever files the copy brought back and no icon. No README credit change, no dead stub mirror, no
  provenance split.
- **Delivered free (class A):** the search box's re-fire loop fix (FU-LK-SBLOOP). This addon draws no
  library search box, so nothing changes on screen.
- **Blockers:** none (3g: no host `SetText` on a library search box).
- **Adopted / declined:** none; no issue filed.
- **Gate:** `lua tests/run.lua` 1351 passed, 0 failed, 1 skipped (1352), on the default client and
  `KA0S_KIT_CLIENT=forever`; `luacheck .` 0 warnings / 0 errors in 98 files; `tests/perf.lua` exit 0
  (39 checks, 0 over); the 1500-line cap holds (largest `tests/test_slash.lua`, 1263).
