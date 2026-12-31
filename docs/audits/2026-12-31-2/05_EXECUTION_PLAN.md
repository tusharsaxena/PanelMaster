# 05 - Execution plan (2026-12-31, second run)

One commit per ID, its subject starting with the ID. Gate for each: `lua tests/run.lua` on both clients and
`ka0s-bounded luacheck .` at 0/0. For PM-074 also run `lua tests/perf.lua`, which the commit gate leaves out.

| Order | ID | Rule | Grade | Work | Proof |
|---|---|---|---|---|---|
| 1 | PM-075 | `options-ui-§32` (MUST) | Low | One word in the tooltip, two README sentences, four docs lines | `git grep -n 'gold outline' -- README.md settings docs/settings-panel.md` finds nothing |
| 2 | PM-044 | `documentation-§5` (MUST) | Low | The Interface line, the file count, the suite count | the three commands in `03_EVIDENCE.md` section 4 agree with the docs |
| 3 | PM-074 | `performance-§13` (MUST) | Low | Two ceilings and one dated comment | `lua tests/perf.lua` 0 over, both rows within about 2% |

PM-074 goes last, so its figures are measured on the finished tree.

Totals match `02_DEVIATIONS.md`: 3 roots, 0 dependents, 3 MUST failures, 0 that block a release.
