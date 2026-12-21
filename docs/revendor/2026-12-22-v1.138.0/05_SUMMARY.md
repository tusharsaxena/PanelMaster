# 05 Summary

- LibKa0s v1.137.0 -> v1.138.0 (base from the provenance line, agrees with `de123b8`); kit 78 -> 81.
  29 files moved a minor (01_DELTA.md); no skew; no span bundle; no base correction.
- Delivered on the copy: #140 title bounding, #154 stepped diagnostics (already opted in), #160 kept
  bodies, `S.IconBorder` at 0.08.
- Blocker fixed in the re-vendor commit: the Options degraded stub gains `KeepProbe`
  (`settings/OptionsSetup.lua`), which the kit's surface-parity case demanded.
- Icons line kept (14 Open Iconic names); new `LibKa0s forever: no.` line; prune removed 5826 undeclared
  icon files, 362 sound files and the 7 Forever files. README credits unchanged (Open Iconic only, still
  shipped). No dead stub mirror.
- Adopted: none in this commit; icon crop, #154 and #160 checks recorded "adopt: this run"
  (IR-R-PanelMaster). Declined: none. Deferred, out of scope: #142, #159, #161, #162.
- Gate: `lua tests/run.lua` 1349 passed, 0 failed, 1 skipped (default and `KA0S_KIT_CLIENT=forever`,
  serial and `--jobs auto`); `luacheck .` 0 warnings / 0 errors in 98 files; `tests/perf.lua` exit 0
  (38 checks, 0 over).
