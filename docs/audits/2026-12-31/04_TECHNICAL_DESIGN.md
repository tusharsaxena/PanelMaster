# 04 - Technical design (2026-12-31)

## PM-073 - the scalar refresh against its ceiling

**Now.** Each save box registers a refresher that calls `NS.Helpers.SaveBox(widget, opts)` again on every scalar
refresh. The library documents that call as the way to refresh, and it allocates about 1.1 KB for the General tab's one box.

**Then, recommended: record the new cost.** In `tests/perf.lua`, `panelsScalar` takes `bytes = 1390` (1360 plus about 2%),
with a comment beside it giving the measured figure, the date and the cause (SB-PM-02, the save box re-bind). The counts
that carry the in-game cost stay at 0 API calls, 0 widgets and 0 frames.

**Alternative: do less work.** `saveBox` keeps the stored text it last handed over and calls the library only when that
text moved. Measured in a throwaway copy: 192 bytes, no ceiling change. It adds a second memory of the stored text beside
the library's own, for a saving no player can see, so it is the second choice.

**Upstream.** Any addon that adopts `O.SaveBox` on a page with a scalar refresh pays the same. If the library skipped a
re-bind that changes nothing, neither change would be needed here. That is a LibKa0s matter, not this addon's.

## PM-069, PM-070, PM-071, PM-072, PM-044, PM-059

Unchanged from `docs/audits/2026-12-30/04_TECHNICAL_DESIGN.md`, which the owner's answers rest on. Three notes for whoever
carries them out:

- **PM-071.** The list already gained `docs/settings/` and `docs/debug-coverage/`. What is left is
  `docs/pre-release-checklist/` and the `docs/settings-rework/` sentence.
- **PM-070.** `settings/PanelEditorTabs.lua` is 1003 lines now; its *Disposition* cell should say so.
- **PM-044.** The timer sites moved: `settings/OptionsSetup.lua:309` and `settings/PanelEditorTabs.lua:223`.
