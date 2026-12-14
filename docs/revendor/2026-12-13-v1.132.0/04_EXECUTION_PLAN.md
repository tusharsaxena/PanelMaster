# 04 Execution plan

One commit, the re-vendor itself (Step 4), because the one blocker must travel with the bytes:

- both payloads from the `v1.132.0` archive, copied whole, then pruned to the `LibKa0s icons:` declaration by the
  tag's `tools/prune-icons.lua`;
- `CLAUDE.md:61`'s provenance line rolled to v1.132.0 and `CLAUDE.md:46`'s payload sentence with it; the declaration
  at `CLAUDE.md:62` kept;
- the 3g blocker: `tests/test_settings_layout.lua`'s `LOCK_PREVIEW_TIP` re-pinned to the new sentence, and PANEL-38 in
  `docs/smoke-tests.md` quoting it, with its `Result:` reopened and a *Pending sign-off* line;
- the LK-138 guard case at the end of `tests/test_unlock.lua` (it needs kit revision 75, so it lands with it);
- this bundle and the span bundle `../2026-12-13-v1.131.1-v1.131.1/`;
- `docs/test-cases.md` regenerated if the case count moves.

Gate: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0, and `lua tests/run.lua` green under the retail and
`KA0S_KIT_CLIENT=forever` kit profiles, `tests/test_vendor_sync.lua` included; the 1500-line cap; line endings per
`.gitattributes` (written files re-checked-out after the commit, then the suite rerun).
