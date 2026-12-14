# 04 Execution plan

One commit, `RV133-PM: re-vendor LibKa0s v1.133.0`:

- both payloads from the `v1.133.0` archive, copied whole, then pruned by the tag's `tools/prune-icons.lua`;
- `CLAUDE.md:61` rolled to v1.133.0 and `CLAUDE.md:46`'s payload sentence with it; `CLAUDE.md:62` gains `expand` and
  `minimise`, and the paragraph under it counts fourteen names;
- `tests/test_libka0s.lua`: the console title-bar case re-pinned (minimize -54, Clear -78, Copy -102, words at -126);
- `tests/test_mediasetup.lua`: DRAWN gains `minimise` and `expand`; `tests/prose_waivers.lua` waives `minimis` in
  `CLAUDE.md` and `tests/test_mediasetup.lua`;
- README `## Credits`: the console's minimize and expand marks join the Open Iconic line;
- `docs/smoke-tests.md`: DIAG-32, new, and its *Pending sign-off* paragraph; the index row reads DIAG-1 to 32;
- `docs/test-cases.md` regenerated (one case renamed);
- this bundle.

Gate: `ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua` green under retail and `KA0S_KIT_CLIENT=forever`;
the 1500-line cap; CRLF per `.gitattributes` (written files re-checked-out after the commit, then the suite rerun).
