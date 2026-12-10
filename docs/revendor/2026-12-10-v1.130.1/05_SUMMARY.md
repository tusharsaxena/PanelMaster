# 05 Summary

- The tag moved from v1.130.0 to v1.130.1. The base comes from the CLAUDE.md provenance line and agrees with the last
  payload commit, `e742508`. The kit moves from revision 73 to 74. **No file moved a LibStub minor**; no file or major
  is new, so the payload still carries thirty-one majors. Only `tests/_kit/README.md`, `tests/_kit/framework.lua`
  and `tests/_kit/run-automated-tests.sh` changed.
- Span bundle: none. Base correction: none (Step 0 ok).
- Delivered for free (class A): kit revision 74's runner reads perf rows wider than five columns. It is inert here:
  this addon has no `tests/perf.lua` (the `Perf` decline is ratified), so the runner skips perf at either revision.
- Contract blockers: none. No consumed major moved, no suite pins `KIT_VERSION`, and no `__Attach*` call site exists
  outside `libs/` and `_kit/`.
- The `LibKa0s icons:` line is kept as written (12 names). The prune removed 5828 icon files the whole copy restored
  (213 Open Iconic, 1435 Phosphor, 4180 Game-icons), keeping 14 (the 12 icons, plus Open Iconic's license), and the
  362 Callout sound files. No provenance split was needed. `git status` shows no net change under `libs/`.
- README credits: unchanged (Open Iconic only). Dead stub mirrors: none (`__releaseChrome` appears only in a history
  comment, `tests/test_panels_page.lua:527`).
- `CLAUDE.md:46` now names the v1.130.1 payload, and the provenance line `CLAUDE.md:61` names v1.130.1.
- Adopted: nothing, because there were no candidates (02_CANDIDATES.md). Declined: nothing; no issue filed and no
  *Declined adoptions* row added. Skipped or unreached: none.
- Gate, at the re-vendor commit (`ka0s-bounded luacheck .`; `ka0s-bounded lua tests/run.lua`, retail and
  `KA0S_KIT_CLIENT=forever`, identical figures): 0/0 in 89 files; 1241 passed, 0 failed, 1 skipped (1242), the vendor
  gate's two cases ("libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles", "tests/_kit is the test
  kit that shipped with that release") among the passes. Before the prune, both payload diffs were empty in content
  and in bytes. The count did not move, so `docs/test-cases.md` and the README badge are unchanged. The largest addon
  Lua file is `tests/test_slash.lua` at 1263 lines, under the 1500 cap.
