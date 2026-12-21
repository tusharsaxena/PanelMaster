# 02 Candidates

Class A (delivered on the copy, nothing to offer):
- OptionsScroll 14 / OptionsMedia 6: a settings panel's show steps the LSM font preload instead of
  loading every face in its frame (the audit's PanelMaster rank 1, X-7, partly).
- OptionsSkinPicker 15: the picker's rows made on first open; faces loaded through the stepper.
- Options 42: hidden pages flagged dirty by the sweeps (documented, no code change).
- Skin 20: a skin change paints what is shown.

Class B (host change):
- `fontPreload = "idle"` and `skinPickerWarm = "idle"` in the Options descriptor (X-7, X-8):
  adopt: PL-R-PanelMaster.
- `O.RenderTabbedSchema` `opts.keep`, `O.ViewSwitch`, `O.ForgetTabs` for the editor tabs (X-1, audit
  rows 2-3): adopt: PL-R-PanelMaster.
- `D:OpenTimer` / `D:WatchLongFrames` / `D.TimingSection` (LibKa0s#149) on the settings page's first
  show and tab switches: adopt: PL-R-PanelMaster.
- `Stepper` for `RenderAll` and overlay creation above ~15 panels (audit row 5): adopt: PL-R-PanelMaster.
- `stepReports = true` + `D:CancelReport()`: deferred, out of scope for this run (no report of this
  addon's runs past 100 lines in the audit).
- `kit perf_budget.lua` scenarios in a new `tests/perf.lua` (audit row 1, S-1): adopt: PL-R-PanelMaster.

Class C (whole module not consumed):
- `W.SearchBox` / `W.VirtualList` / `W.LoadingState`: no search box and no per-row list in this addon;
  deferred, out of scope for this run.
- `ForeverDB` scheduler: the addon reads no ForeverDB; not applicable.
- `Perf`: settled decline (`docs/module-map.md` *Declined adoptions*).
