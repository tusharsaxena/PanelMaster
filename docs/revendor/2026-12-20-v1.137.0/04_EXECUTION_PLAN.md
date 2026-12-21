# 04 Execution plan

`PL-RV-PanelMaster: re-vendor LibKa0s v1.137.0`, one commit:

- `libs/LibKa0s/` and `tests/_kit/` from the `v1.137.0` archive, copied whole, then pruned by the tag's
  `tools/prune-icons.lua`;
- `CLAUDE.md:62` rolled to v1.137.0, the icons line under it kept; the majors sentence (`CLAUDE.md:47`)
  moved to thirty-two with `Stepper` vendored but not consumed;
- the three blockers in `01_DELTA.md` (suite declaration, two stub-parity fixes);
- this bundle.

Adoptions run in `PL-R-PanelMaster` (steps 2-3 of the run), each with its own test first.
