# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0 (pushed tag, commit `93ce128f`), base from the CLAUDE.md provenance
  line; kit revision 81 unchanged. ForeverDB 10 -> 11 and the new ForeverDBSpots 1, both Forever-only.
  No file in `LibKa0s.xml` moved a minor. No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed what the copy
  brought back: 362 undeclared icon and sound files, and 8 Forever files (`ForeverDB.lua`,
  `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`,
  `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). The shipped payload is byte-identical to
  v1.140.1's. TOC unchanged (no `LibKa0sForever.xml` line). No README credit change, no dead stub
  mirror.
- **Delivered free (class A):** nothing; every change is Forever-only.
- **Blockers:** none (3g).
- **Adopted:** none. **Declined:** `ForeverDB.IsToy`, settled by the existing `ForeverDB` row in
  `docs/module-map.md` -> `## Declined adoptions`; no issue filed.
- **Gate:** `ka0s-bounded lua tests/run.lua` 1351 passed, 0 failed, 1 skipped (1352) on the default
  client and on `KA0S_KIT_CLIENT=forever`, and the same with `--jobs auto` (16 shards) on both;
  `ka0s-bounded luacheck .` 0 warnings / 0 errors in 98 files; `tests/perf.lua` exit 0 on both
  clients (39 checks, 0 over). No authored Lua changed, so the 1500-line cap, `docs/test-cases.md`
  and the README test badge are unaffected.
