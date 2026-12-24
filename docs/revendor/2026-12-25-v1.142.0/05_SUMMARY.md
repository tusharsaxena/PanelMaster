# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0 (pushed tag, commit `5c3c73b7`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. Callout 8 -> 9, CalloutSettings 7 -> 8, Feed 5 -> 6, FeedInput 3 -> 4,
  FeedModel 9 -> 10, Toast 5 -> 6, WaypointArrow 5 -> 6, WaypointArrowSettings 3 -> 4. No file added or
  removed, no cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed what the copy
  brought back (5826 undeclared icon files, 362 sound files and the 8 Forever files). TOC unchanged. No
  README credit change.
- **Delivered free (class A):** nothing a player sees; the moved majors are not consumed.
- **Blockers:** none (3g).
- **Adopted:** none. **Deferred:** the call-out, waypoint arrow, toast and feed settings, to the next
  settings coverage pass; no issue filed.
- **Gate:** see the `PRR2-LK` commit's run: `ka0s-bounded lua tests/run.lua` on both kit clients,
  `ka0s-bounded luacheck .` 0/0, `tests/perf.lua` exit 0.
