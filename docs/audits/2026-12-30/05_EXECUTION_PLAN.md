# 05 - Execution plan (2026-12-30)

One commit per ID, its subject starting with the ID. Gate for each: `lua tests/run.lua` on both clients
and `ka0s-bounded luacheck .` at 0/0.

| Order | ID | Rule | Grade | Work | Proof |
|---|---|---|---|---|---|
| 1 | PM-072 | `slash-commands-§7` (MUST) | Low | Drive step 6 from the baseline set | the case goes red under a planted event |
| 2 | PM-069 | `performance-§13` (MUST) | Low | `NS.NextFrame`, three call sites, stand-down cancel, docs | new timing cases; `tests/perf.lua` 0 over; owner re-runs FRAME-39 and the held-unlock rows |
| 3 | PM-070 | `automated-tests-§4` (MUST) | Low | Two peels, three dispositions | suite count unchanged; no function above CCN 15 |
| 4 | PM-044 | `documentation-§5` (MUST) | Low | The timer row and six comments | the sweep commands in `docs/performance.md` match |
| 5 | PM-071 | `documentation-§3` (MUST) | Low | Two edits to the map's store list | `ls -d docs/*/` against the list |
| 6 | PM-059 | `documentation-§6` (SHOULD) | Low | One citation | the grep in `03_EVIDENCE.md` prints nothing |

PM-072 goes first, so the wider step 6 guards PM-069. PM-044 follows PM-070, whose peel moves code the same
page cites. Totals match `02_DEVIATIONS.md`: 6 roots, 0 dependents, 5 MUST failures, 0 blocking a release.
