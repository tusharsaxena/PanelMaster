# Summary: LibKa0s v1.139.1 -> v1.140.0

- **Tag:** v1.139.1 -> v1.140.0 (local tag, commit `2aebed8f`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. Stepper 1 -> 2 shipped; ForeverDBCreatures 4, ForeverDBLoad 3 and Recipes 4
  moved upstream (the prune kept the 14 declared icons (16 files) and removed 5826 undeclared icon files, 362 sound files (no `LibKa0s sounds:` line, so none) and the 7 Forever paths, all of them paths the whole copy had just brought back). No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` and `LibKa0s forever: no.` kept. No README credit change, no dead stub mirror, no provenance split.
- **Delivered free (class A):** nothing visible; the announcer is silent without a host.
- **Blockers:** none (3g). No suite needed re-pinning.
- **Adopted / declined:** none; `Stepper.Announce` deferred: none needed. No issue filed.
- **Gate:** `ka0s-bounded lua tests/run.lua` 1351 passed, 0 failed, 1 skipped (1352) on the default client and the same on `KA0S_KIT_CLIENT=forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 98 files; `tests/perf.lua` exit 0 on both clients (39 checks, 0 over); the 1500-line cap holds (no authored Lua changed).
