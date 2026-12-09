# 02 Candidates

Sources, in order: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`, the CHANGELOG block v1.130.0
(`git -C ../LibKa0s show v1.130.0:CHANGELOG.md`, lines 1 to 112; each entry's *What a consumer owes*), and the
`Since` rows of the documents for every major whose minor moved:
`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (written `Options 41` below),
`docs/api/testkit/version-73-docs.md`, and the Sim, Callout and WaypointArrow documents for the record. The 2026-12-09
polish's `GAPS.md` names this addon in the consumer lists of G-11, G-22, G-23, G-36 and G-38; G-45 is a standard
ruling with no library half.

The one contract change that moved under an unchanged signature, Options minor 41's `O.RefuseInCombat` against the
degradation stub, is a blocker settled in the re-vendor commit (01_DELTA.md, 3g) and is in none of the classes below.

## A. Delivered on the re-vendor alone

- **The prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`** (kit 73, LG-13,
  CHANGELOG:93). This repo keeps both of the last two; the gate now skips them with no waiver
  (`tests/prose_waivers.lua` names neither).
- **`OptionsComposeMaster` minor 2, the Test mode row's `default = false`** (LG-03, G-11; Options 41:85). This addon
  passes no `testModePath` (`settings/Schema.lua:723`), so no row moves and no reset case has a row to test.
- **`OptionsCompose` minor 22's Skin-tab location wording** (LG-05; Options 41:73). No group composer is called, so
  nothing drawn changes.
- **`OptionsFlow` minor 4's report** (LG-09; Options 41:20). No schema row carries a `subgroup`, so nothing is
  reported (01_DELTA.md, *Post-copy checks*).
- **The release's CCN splits** (LG-REL) and every change under Callout, WaypointArrow and Sim, majors this addon
  does not consume.

## B. Host change required

| # | Candidate | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.RefuseInCombat(kind, subject)` on the press and in `OnAccept` of every settings-page confirmation (LG-07, G-37) | Options 41:40-48, :2752; CHANGELOG:56-60; options-ui-§2 *A host confirmation is refused in combat too*, anti-pattern #132 (WowAddonStandards v2.129.0) | `settings/PanelEditor.lua` (`confirmThen`), `settings/Slash.lua` (the four dialogs, `ConfirmResetAll`), `settings/Panel.lua` (`defaultsOnClick`, `RestoreDefaults`), `settings/Schema.lua` (`onResetAll`) | Additive: a guard in front of four acts; nothing deleted | **Adopt. Fixes a live defect**: the Panels editor's Delete panel... and Reset panel... popups, the Panels page Defaults (delete all) and Reset all settings sit at `DIALOG` above the combat cover and can be accepted mid-pull today with no refusal at all. The standard makes the call a MUST from this re-vendor. |
| B2 | Kit 73's `installSecretType(env)` and `installSecretValue(env)` through `Kit.expose` (LG-12, G-22) | testkit 73:21-48; CHANGELOG:87-91 | `tests/test_layers.lua:202-221`, `tests/run.lua:86-89` | Test-only: replaces a hand-written `type` shadow and the `Kit` pass-through | **Adopt. Closes a recorded gap** this addon raised (TS-5, `docs/test-sim/2026-12-09/04_PLAN.md`). |
| B3 | Name `docs/settings-rework/` beside `docs/test-sim/` in the Documentation map's frozen-directory sentence (LG-13's consumer line, G-23) | CHANGELOG:93-97 *What a consumer owes*; documentation-§3 (v2.129.0) | `docs/ARCHITECTURE.md:291-294` | Docs only | **Adopt. Closes a recorded gap**: `docs/settings-rework/2026-12-09/` exists and the map does not name it. |
| B4 | `O.Section(ctx, label, { parent, gapAbove })` replaces the hand-built `editorHeading` (LG-08, G-38) | Options 41:30-38, :2756; CHANGELOG:62-66 | `settings/PanelEditor.lua:259-277` (deleted), `settings/PanelEditorTabs.lua` (fourteen heading sites), `settings/Panel.lua:241` (`SECTION_HEADING_H` no longer needed by the editor) | Replaces host code: the heading widget, height and font were a copy of the library's; the library adds its 6 px bottom spacer under each heading, which the copy left out | **Adopt. Closes a recorded gap** this addon raised; options-ui-§7 U-05e can now be met as written. |
| B5 | `O.PageHeader{ layout = "List" }` hands the band's AceGUI group, replacing the hand-parented `SimpleGroup` (LG-06, G-36) | Options 41:50-59, :2783; CHANGELOG:49-54 | `settings/PanelEditor.lua:552-625` (the band builder), `tests/test_panels_page.lua:84-217` | Replaces host code: parenting, the explicit `Show`, the width and the size hook become the library's | **Adopt.** G-36 conditions this addon's adoption on the deferred release covering the create box's mid-callback rebuild. It does, trivially: the band is built once a session (`settings/Panel.lua:447-452`, the `built` flag), so `O.PageHeader` runs once on this page and its one-render-late release never fires; a create rebuilds only the editor's `listGroup`. |
| B6 | `spec.needs` on the group composers (LG-04) | Options 41:61-71, :4342 | none | n/a | **Decline, not applicable**: no group composer is called here (01_DELTA.md, 3g). |

## C. Whole-module adoption

| # | Major | Recommendation |
|---|---|---|
| C1 | `LibKa0s-Sim-1.0` (`panel.close = "session"`), `LibKa0s-Callout-1.0` (`tag`), `LibKa0s-WaypointArrow-1.0` (`sampleStrip`) | **Settled, not offered.** None is consumed, and this range changes no premise: the addon has no test mode, no simulator, no call-out and no waypoint (`docs/module-map.md` *Declined adoptions*, the 2026-12-08 rows). |
