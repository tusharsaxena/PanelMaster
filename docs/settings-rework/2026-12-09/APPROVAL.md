# Approval — settings rework 2026-12-09

**Decision: approve-amended.** The run lead's delegate made this call for the owner, under the owner
ruling in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/00_PLAN.md`. It covers
[`02_PROPOSAL.md`](02_PROPOSAL.md) and its evidence, [`01_INVENTORY.md`](01_INVENTORY.md).

## What was checked

- The proposal, read against `settings/PanelEditorTabs.lua` (the General tab at `:320-435` and the
  *Opacity and fade* builder at `:819-851`), `settings/Schema.lua` (`wire()` at `:640-652` and the
  composed block at `:715-800`) and `settings/Panel.lua` (`:263`, `:363`).
- The standard v2.128.0, `options-ui`. §7 (a tab with two subjects needs a heading over each. Only a
  single leading master switch may sit unheaded. No heading goes over an act.) §15 (the composed rows'
  words, `lockIsPreview`, `resetPositionTooltip`). §21 (*Shared family names*: "Per-instance
  visibility and fade sit under a *Visibility* subsection on the instance's General tab". Also *Rows
  a Master row multiplies*, *Dependent rows* and *Location strings*.)

## The owner's four questions

| Question | Answer |
|---|---|
| Easier to find? | **Yes.** "Make this panel fade until I hover it" stops being the sixth tab of six and sits on the tab the page opens on, beside *Enable this panel*, the other "is this panel shown?" control. Players hunting for opacity look on General first. |
| Every schema path kept? | **Yes.** The Panels page draws no schema rows. `alpha`, `mouseoverAlpha` and `mouseover` stay the same record fields, and only the builder that draws them moves. No migration, and no `NS.SCHEMA_VERSION` bump. |
| Breaks the standard or muscle memory for no gain? | **No.** It closes a §21 SHOULD and three wording gaps, and every other page stays as it is. The muscle-memory cost is one two-line tab. A session left on it heals to *General*, which is now where its rows are. |
| Churn for its own sake? | **No.** The proposal is small on purpose. PM-LY is left settled, and no tab other than *General* changes content. The heading pair is what §7 requires once the tab holds two subjects. It is not decoration. |

## Rulings on the open decisions

1. **Fold *Opacity and fade* into Panels › General under *Visibility*, with a *Panel* heading over the
   identity block: yes.** Do it as proposed, line order and pairing included.
2. **Fold side findings S1 to S3 into Phase 2b: yes, in their own commit after the layout commit.**
   S1 and S2 are MUST failures (anti-pattern #106, `options-ui-§12`) on the surface this rework
   touches. LibKa0s v1.129.0 already expresses the fixes.

## Amendments

1. **Keep the acts clear of the *Visibility* block.** The acts line has no heading, so *Reset panel…*
   and *Delete panel…* will otherwise read as members of *Visibility*. Put a spacer at least as tall
   as the one used between subsections before the acts line, rather than `EDITOR_ROW_GAP` alone.
   §7 places the act last and unheaded. Spacing is the one separator it still allows.
2. **Carry the pairing rationale with the rows.** The comment block above the *Opacity and fade*
   builder (`settings/PanelEditorTabs.lua:822-835`) explains why the two sliders pair and why the
   checkbox goes on its own line. It moves with the rows into the *Visibility* block. Rewrite its
   opening line ("Last, because it is the tab you set once") so that it no longer describes a tab.
   Remove the `TAB_FADE` constant and its strip entry completely, so that nothing references a
   tab that is gone.
3. **S1: notes say only what is true and not canonical.** When `wire()` loses its six `tooltip`
   keys, check each current host tooltip against the composer's canonical text. Pass a `notes.<leaf>`
   sentence only where the canonical text leaves out or misstates something this addon does (for
   example the stand-down on `enabled` and the session-only lock on `locked`). Each note is one
   sentence. Do not carry a host sentence over just because it was there before. Check that *Lock
   frame* renders the library's `lockIsPreview` tooltip exactly as §15 quotes it, and pin that in
   the layout test.
4. **S1 in the editor: keep `retune` structural.** After the change, `borderTune` and the bar tune
   carry only `values`, `min`, `max` and `isPercent`. All their tooltip text goes through
   `tooltips = { … }` to `O.BorderGroup` and `O.BarGroup`. A test asserts that no `tooltip` key is
   left in a tune table.
5. **The upstream gap stays filed, not worked around further.** The two new headings use the
   existing `editorHeading`. Do not add a second copy of a heading helper.

Everything else in the proposal is approved as written, including the four word changes, the tab
counts (9, 8, 6, 11, 16), the test and doc scope, and the smoke handling. PANEL-37 is rewritten and
owes a new sign-off. The other rows keep theirs, and no `Result:` is filled.
