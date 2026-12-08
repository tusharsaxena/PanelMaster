# 04 Execution plan

Each adoption: characterization test first, then the change, then `ka0s-bounded luacheck .` (0/0) and
`ka0s-bounded lua tests/run.lua` green under the retail and `KA0S_KIT_CLIENT=forever` profiles, then its own commit.

## B1: `O.SkinNoticeArm`

- Files: `core/SkinSetup.lua` (`NS.MaybeShowSkinNotice`, the stand-down's cancel as `NS.CancelSkinNoticeRetry`),
  `tests/test_skin_notice.lua`, `docs/performance.md`, `docs/module-map.md`, `docs/smoke-tests.md` (SKIN-48).
- Characterization (green before and after): in combat one retry is armed, a second ask arms no second one, and the
  retry after combat claims the notice and raises the picker once. The two PM-056 cases (stand-down cancel,
  record-only arm) stay green.
- Proof: a case red under the old block (`NOTICE_RETRY` present, `O.SkinNoticeArm` never armed), and the retry on
  `NS.addon:ScheduleTimer`.
- Commit: `d3966a9`.

## B2: `lib.CreateMediaPicker`

- Files: `settings/OptionsSetup.lua` (`NS.MediaWidgetType` becomes `NS.CreateMediaPicker`, both arms),
  `settings/Panel.lua` (the `__ui` binding), `settings/PanelEditor.lua` (`makeMediaDropdown` paints the library's
  widget with `NS.SkinPaintAce` and falls back to the stock Dropdown on nil), `tests/test_options_groups.lua`,
  `docs/settings-panel.md`, `docs/module-map.md`.
- Characterization: the per-tab control pins of `tests/test_options_groups.lua` (widget type, list and order, value,
  tooltip, writes through `NS.Registry:Set`) and "every panel media field has a preview picker", rebound to the new
  seam.
- Proof: a case red under the private read (the `Background texture` row asks `lib.CreateMediaPicker("background")`
  and gets `Ka0sMedia_Background`; `NS.MediaWidgetType` is gone).
- Commit: `8c80562`.
