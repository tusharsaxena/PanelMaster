# 04 Execution plan

No candidate was adopted (03_DECISIONS.md), so there is no candidate commit and no characterization test to write.

The run is one commit, the re-vendor itself (Step 4): both payloads from the `v1.131.0` archive, copied whole and then
pruned to the `LibKa0s icons:` declaration by the tag's `tools/prune-icons.lua`; `CLAUDE.md:61`'s provenance line
rolled to v1.131.0 and `CLAUDE.md:46`'s payload sentence with it; the declaration at `CLAUDE.md:62` kept; and this
bundle. Gate before the commit: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0, and
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` green under the retail and `KA0S_KIT_CLIENT=forever` kit
profiles, `tests/test_vendor_sync.lua` included; the 1500-line cap; `docs/test-cases.md` and the README badge only if
the count moves; line endings per `.gitattributes` (written files re-checked-out after the commit, then the suite
rerun).
