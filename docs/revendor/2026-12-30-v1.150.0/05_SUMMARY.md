# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. Test kit 83 to 84. The one library file that moved, `ForeverDBCreatures.lua`
  (5 to 6), is pruned here, so `libs/LibKa0s/` holds the same bytes as before.
- **For free:** nothing this addon uses.
- **Blockers:** none. No span bundle and no base correction.
- **Declarations:** icons and forever lines kept. After the whole copy matched the tag, `tools/prune-icons.lua` removed the
  undeclared icons, the voice packs and these Forever files: `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`, `Recipes.lua`,
  `RecipesForever.lua` and `LibKa0sForever.xml`. No TOC line and no README credit changed.
- **Adopted, declined, unreached:** nothing, so there is no `04_EXECUTION_PLAN.md`.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua` 1358 passed, 0 failed, 1 skipped on the Retail and the Forever profile, and the same with
  `--jobs auto`. `luacheck` 0/0 in 98 files.
