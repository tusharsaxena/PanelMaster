# 03 — Plan (2026-12-09)

Phase 2b of `/dev-copilot:wow-settings-rework`, executing [`02_PROPOSAL.md`](02_PROPOSAL.md) as
[`APPROVAL.md`](APPROVAL.md) rules it (approve-amended). `01_INVENTORY.md`, `02_PROPOSAL.md` and
`APPROVAL.md` are frozen from approval on; only the ledger below moves.

**Branch.** The run's own `feat/2026-12-09-addon-polish` (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/00_PLAN.md`, *Fences*). The command's `feat/<date>-settings-rework`
branch is not created. Commit subjects start `SR: `.

## The approved layout

Panels page, six tabs become five: General · Size and position · Background and border · Accent bar ·
Artwork. *Opacity and fade* is folded into **General**:

| Line | Content |
|---|---|
| heading | **Panel** (`editorHeading`) |
| 1 | [Panel name][Copy settings from panel] |
| 2 | [Enable this panel][Unlock this panel] |
| heading | **Visibility** (`editorHeading`) |
| 3 | [Panel opacity][Faded opacity] |
| 4 | [Fade unless hovered] |
| spacer | at least the between-subsections gap (`EDITOR_HEADING_GAP`), amendment 1 |
| 5 | [Reset panel…][Delete panel…] (unheaded, last) |

Control counts per tab: 9, 8, 6, 11, 16. No schema path moves; no migration; no `NS.SCHEMA_VERSION`
bump. The General page, the landing page and every other Panels tab keep their layout.

Words (no locale key, per the `localization-§1` register row):

- *Panel scale* ends "Multiplied by Master scale on the General page > Master controls."
- *Panel opacity* ends "Multiplied by Master opacity on the General page > Master controls.", its
  "fades up to" sentence ahead of that ending.
- *Faded opacity*: "Only used when 'Fade unless hovered' is ticked." becomes "Needs Fade unless hovered."
- *Fit to artwork*: "(Size and position tab)" becomes "(Panels > Size and position)".

## The owner's answers

1. Fold *Opacity and fade* into Panels › General under *Visibility*, with a *Panel* heading: **yes**.
2. Fold side findings S1 to S3 into Phase 2b: **yes**, in their own commit after the layout commit.

## Amendments (APPROVAL.md)

1. A spacer at least as tall as the between-subsections gap before the unheaded acts line.
2. The slider-pairing rationale moves with the rows; its "Last, because it is the tab you set once"
   opener is rewritten; `TAB_FADE` and its `EDITOR_TABS` entry are removed.
3. S1: `notes.<leaf>` only where the canonical text leaves out or misstates what this addon does, one
   sentence each, nothing carried over for its own sake. *Lock frame*'s `lockIsPreview` tooltip is
   pinned in the layout test.
4. S1 in the editor: the tune tables carry only `values`, `min`, `max` and `isPercent`; every tooltip
   goes through `tooltips = { … }`; a test asserts no `tooltip` key is left in a tune table.
5. The two new headings use the existing `editorHeading`; no second heading helper. The `O.Section`
   parent gap stays filed upstream.

## Claude's calls

- The acts spacer is `EDITOR_HEADING_GAP` itself (the between-subsections gap), so the two sizes the
  editor's rhythm comment names stay the only two.
- S1 notes, checked leaf by leaf against the composer's canonical text (LibKa0s v1.129.0,
  `libs/LibKa0s/OptionsComposeMaster.lua`): a note goes on `enabled` (the stand-down), `scale` and
  `alpha` (each multiplies every panel's own) and `locked` (session-only). `visibility` gets none (its
  values say what each one does, and the old combat sentence restated the value's own label), and
  `debugConsole` gets none (the canonical "Show this session's developer log window." already says it
  is this session's). `resetPositionTooltip` names the panels.
- S1 in the editor: the color leaf's tooltip is passed without the class-color sentence, because the
  composer appends `CLASS_COLOR_NOTE` to a swatch's override itself; the rendered words are unchanged.

## Side findings left alone

None. S1 to S3 are folded in under ruling 2.

## Upstream

The `O.Section` parent gap (02_PROPOSAL §6) is filed in Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/plan-data/gaps/PanelMaster.md`.

## Ledger

| # | Step | Status | Commit |
|---|---|---|---|
| 1 | Branch and plan (this file) | done | 27cd9d4 |
| 2 | Rows: fold *Opacity and fade* into General under *Visibility*, *Panel* heading, acts spacer, remove `TAB_FADE` | done | 27cd9d4 |
| 3 | Hooks: none engaged (bespoke editor, no `afterGroup` move) | n/a | |
| 4 | Duplicates: none | n/a | |
| 5 | Words: the four tooltip changes | done | 27cd9d4 |
| 6 | Tests: layout table, tab strip, render cases, strip-order pin | done | 27cd9d4 |
| 7 | Docs: settings-panel, module-map, smoke rows, README, header comments | done | 27cd9d4 |
| 8 | Gate: luacheck 0/0, harness green under both kit profiles, line cap, case inventory and badge | done | 27cd9d4 |
| 9 | S1 to S3 (own commit): notes, `lockIsPreview`, `resetPositionTooltip`, editor `tooltips`, `O.ResetAllTooltip()`, no `logoSize`; PANEL-9 re-worded and PANEL-38 added, both owing a sign-off | done | 5d60383 |
| 10 | Finish: report; smoke owed: PANEL-9, PANEL-37, PANEL-38; upstream: the `O.Section` parent gap (already filed) | done | (ledger commit) |
