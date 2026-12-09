# 06 Notes: the 2026-12-09 gap triage, per item

Written 2026-12-09, after 05_SUMMARY.md, as the close-out of every Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/GAPS.md` cluster whose consumer list or member rows name PanelMaster,
now that standard v2.129.0 and LibKa0s v1.130.0 exist. Recorded here because both of this run's own
bundles are closed: `docs/test-sim/2026-12-09/04_PLAN.md` and `docs/settings-rework/2026-12-09/03_PLAN.md`
each end on a finished ledger.

| Cluster | What it asked of PanelMaster | Outcome |
|---|---|---|
| G-11 | Pick up OptionsComposeMaster minor 2 (`default = false` on the Test mode row); check the test-mode set is value-based and add a "Reset all settings ends test mode" case | **Nothing owed.** Delivered by the re-vendor (`e742508`). This addon passes no `testModePath` (`settings/Schema.lua:723`): unlocking is its test mode (`lockIsPreview`), and *Reset all settings* already locks every panel (`docs/settings-panel.md:43`), so there is no Test mode row to reset. Row in `docs/module-map.md` *Declined adoptions*. |
| G-22 | Replace the hand-written `clientType` shadow in `tests/test_layers.lua` with `Kit.installSecretType` and drop the `Kit` pass-through in `tests/run.lua` | **Done** in `ab8584d` (02_CANDIDATES.md B2). `grep -rn clientType tests` finds nothing outside the kit; `tests/run.lua:85-89` says `Kit` no longer rides along. |
| G-23 | Name `docs/test-sim/` and `docs/settings-rework/` in the Documentation map's frozen-store sentence | **Done** in `2bf2cec` (B3); `docs/ARCHITECTURE.md` *Documentation map* names both, with documentation-§3 v2.129.0 and kit revision 73. |
| G-36 | Adopt `O.PageHeader{ layout }` for the Panels band, or decline if the deferred release does not cover the create box's mid-callback rebuild | **Done** in `81ef203` (B5). The band is built once a session, so the deferred release never fires on this page. Smoke PANEL-40, its Result left empty. |
| G-38 | Replace `editorHeading` with `O.Section(ctx, text, { parent })` and drop the paired gap spacers | **Done** in `0aee7f7` (B4). `grep -rn 'editorHeading'` outside `libs/` finds nothing, and the paired gap spacers above each heading are gone: the library section's `gapAbove` now draws that gap (settings/PanelEditorTabs.lua:161-164). `EDITOR_HEADING_GAP` survives on purpose, only as the single unpaired gap above General's unheaded acts line (settings/PanelEditorTabs.lua:129, :492). Smoke PANEL-39, its Result left empty. |
| G-45 | Already compliant (the empty-unlock line); re-vendor the standards reference, and at the next release give the Current or Refreshed answer under `## Preview and simulation data` | **Done for now; the release half is deferred to the release.** The standards reference was refreshed against v2.129.0 (`7a400ad`: the TOC, badge and CLAUDE.md section already matched; the two quirks blocks were restamped). `docs/ARCHITECTURE.md`'s *It draws no sample data* paragraph now cites preview-mode's player-authored ruling and the empty-state line it codifies, so an auditor reading the doc does not grade the unlock view on the old placeholder wording. The release answer goes in the next release run's `ANALYSIS.md` (preview-mode, *Kept current at every release*, automated-tests-§5): never *Not applicable*, Coverage and Fidelity applied to the edit chrome and `NO_PANELS_LINE`, and Currency satisfied because the preview names no game content. No addon version bump here. |
| G-37 (sweep line, not named) | Every settings-page StaticPopup refuses in combat through `O.RefuseInCombat` | **Done** in `e80c21a` (B1), listed for completeness. |
| G-48 (late row) | The simulator-refusal wording under the unlock-is-preview exception | **Nothing owed.** PanelMaster hosts no simulator, so no refusal applies. |

No deviation row is made moot by v2.129.0: `docs/ARCHITECTURE.md` *Documented deviations* holds no row on
the unlock preview, the test mode or the editor headings.

One side finding is recorded in the run's `plan-data/side-findings/PanelMaster.md`, as S-2: the library's
`lockIsPreview` tooltip still says "placeholder content", which is the wording G-45 widened in the standard.
