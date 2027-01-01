# 02 - Findings (2026-12-31, third run)

Against Ka0s WoW Addon Standard v2.154.0. Nothing new to rule on.

## Coverage now

The totals are the same on both clients, and the same as in the last review.

| | Covered | Fixed by design | Slash only | Not covered |
|---|---|---|---|---|
| Elements | 14, and 2 that cannot apply | 11 | 0 | 0 |
| Knobs | 5, and 1 that cannot apply | 6 | 0 | 0 |

The rows of `## Fixed by design` in `docs/settings-panel.md` stand. No trigger there has fired: the open issues are still
#10 and #11, and neither asks for one of them.

## Missing (SC)

None.

## Misplaced (SL)

None. No row moved.

## Badly worded (SR)

None. PM-075, the one wording finding open at the last review, is fixed: the tooltip of *Unlock outline thickness (px)*
names no color, on every skin. Its other sentences, its default sentence (2 px, the row's own default) and its label
(29 characters) did not change.

## Upstream items

None.

## Side findings

- **Defect, for `/dev-copilot:review`, not fixed here.** Still there, unchanged since the last review: a refused
  *Target frame* name typed with Enter stays in the box while the box has the keys, so it looks stored
  (`settings/PanelEditorAttach.lua:77`, through the guard at `:68`). The refusal is said in chat, and nothing is stored.

## Taste notes

Nothing new. The taste notes of the last three reviews stand, and are changed only if the owner says so.

## For another part

None.

## Carried forward

- Everything under the same heading in `docs/settings/2026-12-31-2/02_FINDINGS.md`.
