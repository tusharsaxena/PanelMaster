# 02 - Deviations (2026-12-30)

Measured against **Ka0s WoW Addon Standard v2.153.1**, tree `a80d23b`. Provenance is in
`01_CURRENT_STATE.md`, evidence in `03_EVIDENCE.md`.

**Verdict: minor deviations.** Nothing a player can hit today, and nothing that blocks a release
(`releasing-§2.B17` blocks on a MUST graded Medium or higher; there is none).

IDs keep the `PM-` prefix. `PM-044` and `PM-059` recur with new instances. `PM-063` to `PM-068` were
used by a review, so new IDs start at `PM-069`.

| | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| Headline: roots only | 0 | 0 | 6 | 0 | **6** | **5** |
| Including `derived from` dependents | 0 | 0 | 6 | 0 | **6** | **5** |

No finding depends on another, so the two rows agree. The four ratified gaps below are not counted.
`PM-059` fails a SHOULD; the other five fail a MUST, and are Low because no player reaches them.

## Low

### PM-069 - `performance-§13` (*Never stacked on the login, world-entry or regen frame*, anti-pattern #137) - Low - new

**MUST NOT.** Three pieces of work run in frames the rule keeps clear:

1. `core/PanelMaster.lua:124` repaints every panel in the frame of every loading screen's
   `PLAYER_ENTERING_WORLD`. The rule names that case: "an apply-all run in the frame of every loading
   screen's `PLAYER_ENTERING_WORLD`".
2. `core/PanelMaster.lua:150` replays a held unlock in the `PLAYER_REGEN_ENABLED` frame. Above 15 panels
   it is stepped; at 15 or fewer it is one `RenderAll` in that frame.
3. `core/SkinSetup.lua:416-419` opens a first-run skin picker held by combat inside its
   `PLAYER_REGEN_ENABLED` handler.

`docs/performance.md:242-247` argues for the first on purpose, but `docs/ARCHITECTURE.md` has no
`## Documented deviations` row, so it is not ratified. That page also says nothing but the replayed unlock
runs in the regen frame, which leaves out the picker.

**Why Low.** No hitch is measured: `RenderAll` at 40 panels takes 4.6 ms offline against 16, and it runs
under the loading screen. The combat-visibility repaint at both combat edges is not part of this finding:
it is the visibility the player set, applied at the edge that defines it.

**Fix direction.** Start each one a frame later on a timer the stand-down cancels, or have the owner
ratify the loading-screen repaint as a register row and move only the other two.

### PM-070 - `automated-tests-§4` (*MUST NOT carry an entry as accepted indefinitely*, anti-pattern #53) - Low - new

**MUST NOT.** Five of the seven watch-list files have been *Accepted* for three or more release runs in a
row, with neither a fix nor a tracked ID:

| File | LOC now | Accepted at release runs |
|---|---|---|
| `tests/test_slash.lua` | 1263 | 1.3.0, 2.0.0, 2.1.0, 2.1.1, 2.2.0 |
| `modules/Canvas.lua` | 1197 (its own re-check trigger is 1200) | 2.1.0, 2.1.1, 2.2.0 |
| `modules/Registry.lua` | 1052 | 2.1.0, 2.1.1, 2.2.0 |
| `settings/Schema.lua` | 1029 | 2.1.0, 2.1.1, 2.2.0 |
| `settings/PanelEditorTabs.lua` | 1015 | 2.1.0, 2.1.1, 2.2.0 |

The last release run says so itself (`docs/automated-tests/20261226-134101/ANALYSIS.md`, *Actions* 1 and 2).

**Fix direction.** Peel the two nearest their triggers along the seams their rows already name, and point
the other three dispositions at this ID.

### PM-071 - `documentation-§3` (*Documentation map*, frozen stores named once each) - Low - new

**MUST.** The map's list of frozen stores (`docs/ARCHITECTURE.md:318-324`) leaves out
`docs/pre-release-checklist/`, which has existed since 2026-12-26 and which the rule names. The same
sentence says `/dev-copilot:wow-settings-rework` "writes per run"; from v2.151.0 that store gets no new
bundles and is history.

**Fix direction.** Add the store and correct the sentence.

### PM-072 - `slash-commands-§7` (conformance suite, step 6) / `testing-§12` - Low - new

**MUST.** Step 6 is "Fire every event in `R_on` at the mock anyway". `R_on` holds four events
(`tests/test_disabled.lua:164`); the two loops at `:326` and `:347` fire three. `ADDON_LOADED`, added with
the attach feature (`8bd367b`), is never fired while the addon is down.

The addon itself is correct: the event is unregistered (`core/LifecycleSetup.lua:123`), and a paint while
down hides the panel. Only the proof is missing.

**Fix direction.** Drive both loops from the baseline set, so a fifth event cannot be missed.

### PM-044 - `documentation-§5` (keep docs in sync) - Low - recurring, new instances

**MUST.** Earlier instances are fixed. New drift:

| Where | Says | Tree says |
|---|---|---|
| `docs/performance.md:177` (the sweep behind the ratified `performance-§1` row) | `ScheduleTimer`: "3 hits, 0 repeating" | four sites: `settings/PanelEditorTabs.lua:222`, the editor sliders' commit debounce (`596a279`), is missing. The row's trigger has not fired: it is a one-shot |
| `core/LifecycleSetup.lua:35`, `:72-73`, `:138` | three game events | four, listed at `:74-81` |
| `core/PanelMaster.lua:92-93`, `.luacheckrc:138`, `tests/test_disabled.lua:180` | three registrations, handlers and `UnregisterEvent` calls | four of each |

**Fix direction.** Add the fourth timer row, and name the list (`STAND_UP_EVENTS`) in the comments instead
of a count.

### PM-059 - `documentation-§6` (own code cited by symbol, never a bare line) - Low - recurring, one new instance

**SHOULD.** `docs/ARCHITECTURE.md:23` cites `modules/Unlock.lua:439`. It still lands today; the form is
what goes stale.

**Fix direction.** Cite `modules/Unlock.lua`, `owesEmptyLine`.

## Recorded deviations - accepted, not counted

Rows of `docs/ARCHITECTURE.md` `## Documented deviations`, triggers read against `a80d23b`.

| Rule | Line | Decided | Trigger |
|---|---|---|---|
| `performance-§1` | `:388` | 2026-08-25, re-argued 2026-12-13 | Not fired: one `OnUpdate`, no repeating ticker, no bounded-cost clause in `performance-§12` |
| `events-frames-taint-§8` (SHOULD) | `:389` | 2026-08-05 | Not fired: no combat-protected API read, no second locale |
| `frame-layering-§1` | `:390` | 2026-10-24 | Not fired: the player-layered variant stands |
| `localization-§1` | `:391` | 2026-08-05 | Not fired: `enUS.lua` is the only locale |

The closed `state:will-not-do` issues are the same set the last audit read, and none owes a row.

## Closed since 2026-12-08

`PM-042`, `PM-056`, `PM-056a`, `PM-057`, `PM-058`, `PM-060`, `PM-061`, `PM-062`, and the earlier instances
of `PM-044` and `PM-059`. `PM-033` (the test record trails HEAD between releases) is not carried: the
record is refreshed at release by rule, and nothing crossed a threshold since.

## Looked at and not filed

- **Settings coverage and the panel review** have not run (`docs/settings/` is absent). Until they do,
  `options-ui-§25`'s *Commencement* makes an uncovered element, and the `## Fixed by design` register that
  run fills, an item for `/dev-copilot:wow-settings` and not a finding.
- **The editor sliders' debounce** (`settings/PanelEditorTabs.lua:222`) can outlive a disable. It only
  completes the player's own drag through the write seam, which `slash-commands-§7` lets survive.
- **Panels fade out on disable** instead of vanishing. `standalone-windows` asks for that by name.
- **No debug console, options toolkit, dispatcher or test framework of its own** is the compliant state.
- **Art.** `media/` holds this addon's artwork, logos and poster files, and no copy of anything
  `libs/LibKa0s/media/` ships. No control outside the settings panel draws a word or glyph for a mark.
