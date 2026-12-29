# Summary: LibKa0s v1.148.0 -> v1.149.0

- **Base:** v1.148.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 83, unchanged.
- **For free:** nothing this addon uses.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept; the prune left no file more or fewer than before.
- **Adopted:** the scale tooltip names three windows and Master scale (LibKa0s#179).
- **Declined:** nothing.
- **Owed in game:** FADE-14, not run yet.
- **Gate:** `lua tests/run.lua --jobs 3` 1358 passed, 0 failed, 1 skipped on the Retail and the Forever profile. `luacheck` 0/0.
  Offline perf: 39 checks, 0 over on both; no ceiling moved.
