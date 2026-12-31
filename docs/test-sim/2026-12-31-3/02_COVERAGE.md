# Test and sim mode re-look, 2026-12-31, third run: coverage and the standards check

The preview column is `U`, the unlock view. One code path serves Retail and Forever, so one mark stands for both.

## The matrix

No row was added. The one row the change sits beside, from `docs/test-sim/2026-12-09/`, checked again:

| Row | U | K | M |
|---|---|---|---|
| Outline thickness at its default, a set value and out-of-range values | U | `K:test_unlock` (the thickness and clamp cases) | FRAME-7, FRAME-8 |

## Totals (the rows added)

0 rows on either client. Nothing is without a mark, and nothing new is `K` only.

## Event-driven features with no scenario step

Unchanged from `docs/test-sim/2026-12-31/`. There is no simulator, and the preview is out of combat only.

## The standards check (v2.154.0)

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, the player-authored display, with the empty case said in one line | Unchanged | Compliant |
| preview-mode, the test-mode *Exception*: no second switch, no state word | Unchanged | Compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | Unchanged, pinned by `test_unlock` | Compliant |
| preview-mode, *A display fades in and out* | Unchanged | Compliant |
| preview-mode, the marker, the simulator, *Sample characters* | No sample data, simulator or person | n/a |
| *Kept current*: Coverage | No new feature or state to cover | Current |
| *Kept current*: Currency | The preview names no game content | Satisfied |
| *Kept current*: Fidelity | Same render path and switches; both profiles green | Current |

**The answer for the release's `## Preview and simulation data`: Refreshed.** This run changed nothing. The refresh is
`41fb4db` (`docs/test-sim/2026-12-31/`) and `b54424b` (`docs/test-sim/2026-12-31-2/`), both since 2.2.0; those bundles
list the files they reviewed. Files reviewed here: `settings/Schema.lua`, `modules/Unlock.lua`,
`tests/test_settings_layout.lua`, `tests/test_unlock.lua`, `tests/perf.lua`.
