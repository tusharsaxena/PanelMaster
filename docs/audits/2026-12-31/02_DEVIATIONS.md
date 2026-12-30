# 02 - Deviations (2026-12-31)

Measured against **Ka0s WoW Addon Standard v2.153.1**, tree `dfaf584`.

**Verdict: minor deviations.** Nothing a player can hit today. `releasing-§2.B17` blocks on an open MUST graded Medium
or higher, and there is none. **PM-073 still blocks a release another way:** the `perf` suite does not pass, and
`releasing-§2.B4` asks for all four suites at `pass`.

| | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| Headline: roots only | 0 | 0 | 7 | 0 | **7** | **6** |
| Including `derived from` dependents | 0 | 0 | 7 | 0 | **7** | **6** |

No finding depends on another. The four ratified gaps are not counted. `PM-059` fails a SHOULD, the rest a MUST.
One is new; six are carried from 2026-12-30, all answered yes by the owner and not yet carried out.

## New

### PM-073 - `performance-§13` (*Measured offline*, *A release check*) - Low - new

**MUST.** The Panels page's scalar refresh is over its recorded ceiling: `panelsScalar` allocates 1360 bytes a refresh
against a ceiling of 200. `lua tests/perf.lua` exits 1, on every run.

It arrived with `dfaf584`. The three trees before it measure 192. The new refresher
(`settings/PanelEditor.lua:297-299`) hands the box back to the library on every refresh, whether or not the stored
text moved. With that one call left out, the figure is under the ceiling again.

**Why Low.** No player can feel it: the refresh took 0.08 to 0.45 ms against 16, creates no frame or widget, and runs only
while the Panels page is open and a panel is written. What it costs is the release gate.

**Why no suite said so.** `tests/perf.lua` is outside the commit gate by rule (`performance-§9`), so `dfaf584` was
committed on a green gate.

**Fix direction.** Raise the ceiling to the measured figure plus 2%, with the cause and date beside it, or have the
refresher skip a box whose stored text did not move.

## Carried from 2026-12-30, unchanged

Each was read again at `dfaf584`. The full text is in `docs/audits/2026-12-30/02_DEVIATIONS.md`.

| ID | Rule | Grade | State at `dfaf584` |
|---|---|---|---|
| PM-069 | `performance-§13` (*Never stacked on the login, world-entry or regen frame*, #137), MUST NOT | Low | The three sites stand: `core/PanelMaster.lua:124`, `:150`, `core/SkinSetup.lua:416-419` |
| PM-070 | `automated-tests-§4` (#53), MUST NOT | Low | Five watch-list files accepted for three or more release runs. `settings/PanelEditorTabs.lua` fell from 1015 to 1003 lines and is still in the band; the other four are unchanged |
| PM-071 | `documentation-§3` (*Documentation map*), MUST | Low | `docs/pre-release-checklist/` is still missing from the store list, and `docs/settings-rework/` still "writes per run" (`docs/ARCHITECTURE.md:324`). `docs/settings/` and `docs/debug-coverage/` were added since |
| PM-072 | `slash-commands-§7` step 6 / `testing-§12`, MUST | Low | Both loops still fire three of four events (`tests/test_disabled.lua:326`, `:347`). The addon behaves: with `ADDON_LOADED` added in a throwaway copy, the case passes |
| PM-044 | `documentation-§5`, MUST | Low | `docs/performance.md:178` still says 3 timer hits where four sites arm one; the six comments still count three events |
| PM-059 | `documentation-§6`, SHOULD | Low | `docs/ARCHITECTURE.md:23` still cites `modules/Unlock.lua:439` |

## Recorded deviations - accepted, not counted

Rows of `docs/ARCHITECTURE.md` `## Documented deviations`: `performance-§1`, `events-frames-taint-§8` (SHOULD),
`frame-layering-§1`, `localization-§1`. No trigger has fired since 2026-12-30. The `performance-§1` row says in its own
text that it does not cover the `performance-§13` budgets, so it does not excuse PM-073.

## Looked at and not filed

- **Settings coverage and words.** The bundle of 2026-12-30 holds the findings, `## Fixed by design` among them. The
  answers wait for the `settings` step of this chain; filing them here would count them twice.
- **Debug coverage.** The same, for the `debug` step.
- **The save box's two green seconds** run on the library's own timer. It is a settings-page timer that repaints the box
  and writes nothing outside it, which `slash-commands-§7` lets survive a disable.
- **No debug console, options toolkit, dispatcher or test framework of its own** is the compliant state.
- **Art.** Four of the artwork files share a name with a library icon (`goblin`, `ogre`, `rogue`, `troll`). None has
  the same bytes: they are panel art. No control outside the settings panel draws a word or glyph for a mark.
