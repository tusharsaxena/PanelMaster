# 04 Execution plan

This run's re-vendor commit carries the copy, the prune, the provenance roll, the new
`LibKa0s forever: no.` line and the one blocker fix (the Options stub's `KeepProbe`).

The adoptions decided in `03_DECISIONS.md` are carried by the cross-repo bundle's `IR-R-PanelMaster`
item, one commit per sub-step (icon crop sites, the #154/#160 checks, docs and smoke rows), each test
first and gated on both kit profiles, `--jobs auto`, `luacheck` 0/0 and `tests/perf.lua`.
