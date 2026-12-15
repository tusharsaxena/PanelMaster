# 04 Execution plan

`R8B-RV1: re-vendor LibKa0s v1.135.0, standard v2.134.0 reference`:

- `libs/LibKa0s/` from the `v1.135.0` archive, copied whole, then pruned by the tag's `tools/prune-icons.lua`
  (the kit is unchanged at revision 76);
- `CLAUDE.md:46` and `:61` rolled to v1.135.0;
- `docs/midnight-quirks.md` and `docs/forever-quirks.md`: vendored blocks restamped v2.134.0 (content identical
  to the standard's catalogs at that tag);
- this bundle.

No R8B-GRIP commit: the addon has no grip of its own.

Gate: `ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua` green under retail and
`KA0S_KIT_CLIENT=forever`; the 1500-line cap; CRLF per `.gitattributes`.
