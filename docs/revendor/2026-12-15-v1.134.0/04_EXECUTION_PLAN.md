# 04 Execution plan

`FF-1: re-vendor LibKa0s v1.134.0`:

- both payloads from the `v1.134.0` archive, copied whole, then pruned by the tag's `tools/prune-icons.lua`;
- `CLAUDE.md:61` rolled to v1.134.0, and `CLAUDE.md:46`'s payload sentence with it;
- `settings/OptionsSetup.lua`: the degraded stub answers `FadeRows` (the 3g blocker);
- `docs/midnight-quirks.md` and `docs/forever-quirks.md`: the vendored blocks restamped v2.133.0 (content identical
  to the standard's catalogs at that tag);
- this bundle.

Then `FF-2` (the Window tab and the panels through the fader) in its own commit.

Gate: `ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua` green under retail and `KA0S_KIT_CLIENT=forever`;
the 1500-line cap; CRLF per `.gitattributes`.
