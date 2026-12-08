# 03 Decisions

No interview: in this cross-repo run the lead decides (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/00_PLAN.md`,
*Re-vendor adoptions* and *Declines*). B1 is pre-decided as mandated by `01_SPEC.md` §6. A decline files **no GitHub
issue** (owner ruling, 2026-12-08); each is a row in the run's `plan-data/declines/PanelMaster.md` (collated into
`DECLINES.md`) and in this repo's `docs/module-map.md` *Declined adoptions*.

| # | Candidate | Decision | Reason |
|---|---|---|---|
| B1 | `O.SkinNoticeArm` | **adopt** (mandated) | Retires the `NOTICE_RETRY` block; the retry keeps this addon's AceTimer and the stand-down's cancel |
| B2 | `lib.CreateMediaPicker` | **adopt** | Retires the private `lib.__MediaWidgetType` read; the same `Ka0sMedia_*` widget is built, headlessly testable |
| B3 | `gapBelow` / `gapAbove` | declined (not applicable) | No `TextRow` call, no hand-written gap (`tests/test_surface_parity.lua:223`) |
| B4 | function tooltips | declined | Every tooltip is fixed text (`settings/PanelEditor.lua:313`) |
| B5 | `isPerfHeld` | declined | No perf hold (`docs/ARCHITECTURE.md:356`, the ratified `Perf` row) |
| B6 | `unchangedSuffix` | declined | No `DebugChanged` caller (`core/DebugLogSetup.lua:120`, the stub only) |
| B7 | `Skin.Escape` | declined | Different shape (`core/SkinSetup.lua:133`, `:141`) |
| B8 | `PixelStop` / `pixelStopAt` | declined | Own frames (`modules/Canvas.lua:240`), Widgets declined |
| B9 | `place.width` | declined | No `spec.place` host |
| B10 | kit `__hooks` / `__fireHooks` | declined | One `HookScript` (`settings/Panel.lua:186`), driven through the mock |
| C1 | Export | declined | No table view |
| C2 | Recipes | declined | No recipe domain |
| C3 | IconBrowser, Sim members | declined (settled) | Neither major consumed |
