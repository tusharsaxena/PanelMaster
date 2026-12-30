# 02 - Findings (2026-12-30)

Against Ka0s WoW Addon Standard v2.153.1. Nothing was changed. `D-n` is the decision in `03_PROPOSAL.md`.

## Coverage now

The totals are the same on both clients. Only the default of *Skin* differs, and the library chooses that.

| | Covered | Slash only | Not covered |
|---|---|---|---|
| Elements | 12, and 1 that cannot apply | 1 | 12 |
| Knobs | 3, and 1 that cannot apply | 0 | 8 |

An element with one uncovered part counts as not covered. Several of the uncovered ones are fixed for a good reason
that is not written down, because `docs/settings-panel.md` has no `## Fixed by design` section yet. No open issue
(#10, #11) and no comment asks for a setting, so there is no P1.

## Missing (SC)

| ID | Priority | What is missing | Evidence | Rule | Decision |
|---|---|---|---|---|---|
| SC-1 | P2 | A panel hangs from two points: its own, and one on the screen. The page offers one dropdown. It is called *Screen anchor point* and says it is the corner "the offsets are measured from", but it writes `point`, the panel's own point. The screen point, `relPoint`, stays CENTER and can be set only with `/pm panel <name> relPoint`. Picking TOPLEFT on a new panel puts the panel's top left corner in the middle of the screen. Checked headless: the frame is anchored TOPLEFT to CENTER at 0, 0. | `settings/PanelEditorTabs.lua:615`, `modules/Canvas.lua:592` | `options-ui-§25`, §33 | D-1 |
| SC-2 | P2 | One panel cannot be shown only in combat, or only out of it. *General visibility* does it for all panels at once. | `modules/Canvas.lua:202` | `options-ui-§25`, §21 | D-2 |
| SC-3 | P3 | How fast a panel fades in under the cursor and out again is typed in: 0.15 and 0.3 seconds. | `core/Constants.lua:163` | `options-ui-§25` | D-3 |
| SC-4 | P3 | Seventeen other fixed values have no row and no recorded reason. They are listed in the register draft in `03_PROPOSAL.md`. | `docs/settings-panel.md` (no section) | `options-ui-§27` | D-4 |

## Misplaced (SL)

None. Every tab holds rows for the surface it names, no control appears twice, dependent rows sit on their parent's
tab, and the fixed places are in order. The *Visibility* move of 2026-12-09 holds.

## Badly worded (SR)

### General > Moving panels (D-5)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-1 | *Unlock outline thickness*, *Grid size* | no unit in the label | §21 | wording |
| SR-2 | all four | no *Default:* sentence | §32 | wording |
| SR-3 | *Grid size* | stays live while *Snap to grid* is off, and says "Ignored when snapping is off" | §21, §32 | definition |

### General > New panels (D-6)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-4 | *Default width*, *Default height* | no unit in the label | §21, §33 | wording |
| SR-5 | all four | no *Default:* sentence | §32 | wording |
| SR-6 | *Default opacity* | reads 0 to 1, not a percent | §33 | definition |

### Panels > General (D-7)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-7 | *Panel opacity*, *Faded opacity* | read 0 to 1, not a percent | §33 | definition |
| SR-8 | *Faded opacity* | stays live while *Fade unless hovered* is off | §32 | definition |
| SR-9 | *Enable this panel*, *Unlock this panel*, the three Visibility rows | no *Default:* sentence | §32 | wording |

### Panels > Size and position (D-8)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-10 | *Width*, *Height*, *X offset*, *Y offset* | no tooltip at all | §32 | wording |
| SR-11 | *Width*, *Height*, the four paddings | no unit in the label | §21, §33 | wording |
| SR-12 | the four paddings | stay live while the panel is not attached | §32 | definition |
| SR-13 | *Width*, *Height*, *Screen anchor point*, *X offset*, *Y offset* | grayed while attached, and nothing on the row says why | §32 | wording |
| SR-14 | every setting on the tab | no *Default:* sentence | §32 | wording |
| SR-15 | the chat line a drag of an attached panel prints (`modules/Unlock.lua:389`) | names "Size and position > Attach to a frame" without its page | §21 | wording |

### Panels > Background and border (D-9)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-16 | *Border offset* | no unit in the label | §21 | wording |
| SR-17 | *Background texture*, the background's *Use class color*, *Border offset* | no *Default:* sentence | §32 | wording |

### Panels > Accent bar (D-10)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-18 | the fifteen rows under *Enable accent bar* | stay live while it is off, with no "Needs Enable accent bar." | §21, §32 | definition |
| SR-19 | *Bar thickness*, *Bar offset*, *Border offset* | no unit in the label | §21 | wording |
| SR-20 | *Enable accent bar*, the four edges, *Bar thickness*, *Bar offset*, *Border offset* | no *Default:* sentence | §32 | wording |
| SR-21 | *Bar opacity* | reads 0 to 1; the library's row reads a percent and the addon turns that off | §33 | definition |

### Panels > Artwork (D-11)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-22 | the rows from *Fit to artwork* down | stay live while *Artwork* is None; scale, position and offsets also stay live under a fill that ignores them | §32 | definition |
| SR-23 | *Fill* | its tooltip says "Stretch ignores Scale"; the row is called *Artwork scale* | §21 | wording |
| SR-24 | *Artwork position* | the glossary's name for this choice is *Anchor point* | §33 | wording |
| SR-25 | *Artwork X offset*, *Artwork Y offset* | no unit in the label | §21 | wording |
| SR-26 | every setting on the tab | no *Default:* sentence | §32 | wording |
| SR-27 | *Artwork opacity* | reads 0 to 1, not a percent | §33 | definition |

### Panels > Label (D-12)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-28 | the ten rows under *Enable label* | stay live while it is off, with no "Needs Enable label." | §21, §32 | definition |
| SR-29 | *Font outline* | the addon renames the library's *Font flags* | §16, §33 | wording |
| SR-30 | *Label position* | the glossary's name for this choice is *Anchor point* | §33 | wording |
| SR-31 | *Label X offset*, *Label Y offset* | no unit in the label | §21 | wording |
| SR-32 | *Enable label*, *Label text*, *Label position*, the two offsets | no *Default:* sentence | §32 | wording |
| SR-33 | *Font size* | replaces the library's tooltip, which was already right | §16 | wording |

## Upstream items

| ID | What | Rule | Decision |
|---|---|---|---|
| SR-34 | *Minimap button* is stored for the whole account, and the library's tooltip does not open with "Account-wide: shared by every profile." (`libs/LibKa0s/OptionsComposeMaster.lua:149`). The addon can only append a note, so the opening has to come from the library. | `options-ui-§30`, §32 | D-13 |

## Side findings

- The class-color tooltip on the *Font color* row's companion says "label color" where the swatch is *Font color*.
  Fixed with D-12 if that is ruled *fix*.
- *Copy settings from panel* leaves the anchor behind on purpose. A second anchor row (D-1) must stay on that list;
  `relPoint` already is.

## Taste notes

Not proposed. Changed only if the owner says so.

- Anchor points and strata are listed as the stored words (TOPLEFT, LOW). That was a choice, so the page teaches the
  slash command.
- A new panel's border has thickness 0, so its style and color do nothing until the thickness goes up. The thickness
  tooltip says 0 removes the border.
- *Attach to a frame* comes before *Size*. It decides whether the size and position below it are read at all.

## For another part

None. The gate is green and no row does nothing at all.

## Carried forward

- **From `docs/settings-rework/2026-12-09/` (APPROVAL.md, amendment 4):** the border and bar groups pass their own
  tooltips through the composer. Settled, so not raised again.
- **Panel looks stay the player's own**, never the skin's (owner, U-23, 2026-11-20). The groups with no *Use the
  skin's ...* row are therefore not findings.
- **The label ruled on 2026-12-13 (#2):** one line, no wrap, no Monochrome, no label opacity row. Not raised again; the
  one-line rule gets its register row under D-4.
- **The newest audit** (`docs/audits/2026-12-30/`) lists no settings finding. PM-069, which covers the timing of the
  skin picker held by combat, does not change its 2 second delay in the register draft.
