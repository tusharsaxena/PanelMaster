# Candidates: LibKa0s v1.141.0 -> v1.142.0

**Class A (delivered on the copy):** nothing a player sees. The four moved majors are not consumed.

**Class B (new surface on a major this addon does not consume):**

- `Callout` minor 9: `alpha`, `tagScale`, `fade` settings and their CalloutSettings 8 rows.
- `WaypointArrow` minor 6: `alpha` and the WaypointArrowSettings 4 Arrow opacity row.
- `Toast` minor 6: `d.alpha`, `SetAlpha`, `d.channel`.
- `Feed` minor 6 (FeedModel 10, FeedInput 4): `layout.alpha`.

None is a live candidate today: Panel Master draws no call-out, waypoint arrow, toast or feed, and those
majors sit in the `docs/module-map.md` -> `## Declined adoptions` row of 2026-12-08 ("No domain here").
Per this run's instruction no surface is adopted; all four are **deferred to the addon's next settings
coverage pass** (`/dev-copilot:wow-settings-coverage`), which is where an opacity or sound-channel knob
would be weighed against this addon's own surfaces.

**Class C:** none. No new major.
