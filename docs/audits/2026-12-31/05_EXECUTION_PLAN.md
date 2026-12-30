# 05 - Execution plan (2026-12-31)

One commit per ID, its subject starting with the ID. Gate for each: `lua tests/run.lua` on both clients and
`ka0s-bounded luacheck .` at 0/0. **Run `lua tests/perf.lua` too:** the commit gate does not, which is how PM-073 got in.

| Order | ID | Rule | Grade | Owner's answer | Work | Proof |
|---|---|---|---|---|---|---|
| 1 | PM-073 | `performance-§13` (MUST) | Low | not asked yet | Re-pin `panelsScalar`, with cause and date | `tests/perf.lua` 0 over |
| 2 | PM-072 | `slash-commands-§7` (MUST) | Low | yes | Drive step 6 from the baseline set | the case goes red under a planted event |
| 3 | PM-069 | `performance-§13` (MUST) | Low | yes | `NS.NextFrame`, three call sites, stand-down cancel, docs | new timing cases; `tests/perf.lua` 0 over; owner re-runs FRAME-39 and the held-unlock rows |
| 4 | PM-070 | `automated-tests-§4` (MUST) | Low | yes | Two peels, three dispositions | suite count unchanged; no function above CCN 15 |
| 5 | PM-044 | `documentation-§5` (MUST) | Low | yes | The timer row and six comments | the sweep commands in `docs/performance.md` match |
| 6 | PM-071 | `documentation-§3` (MUST) | Low | yes | Two edits to the map's store list | `ls -d docs/*/` against the list |
| 7 | PM-059 | `documentation-§6` (SHOULD) | Low | yes | One citation | the grep in `03_EVIDENCE.md` prints nothing |

PM-073 goes first, so `tests/perf.lua` starts clean for PM-069 and PM-070. It was not put to the owner by this run: the
chain told the audit to ask nothing about the save box, and the save box is its cause.

Totals match `02_DEVIATIONS.md`: 7 roots, 0 dependents, 6 MUST failures, 0 blocking under `releasing-§2.B17`, 1 blocking
under `releasing-§2.B4`.
