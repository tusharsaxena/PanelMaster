# 02 - Findings (2026-12-31, second run)

Against Ka0s WoW Addon Standard v2.154.0. Nothing new to rule on.

## Coverage now

The totals are the same on both clients. Only the default of *Skin* differs, and the library chooses that.

| | Covered | Fixed by design | Slash only | Not covered |
|---|---|---|---|---|
| Elements | 14, and 2 that cannot apply | 11 | 0 | 0 |
| Knobs | 5, and 1 that cannot apply | 6 | 0 | 0 |

One element moved from covered to cannot apply: the text boxes, which are the client library's own again. The rows of
`## Fixed by design` in `docs/settings-panel.md` stand. No trigger there has fired: no open issue (#10, #11) and no CurseForge
comment asks for one of them.

## Missing (SC)

None.

## Misplaced (SL)

None. No row moved.

## Badly worded (SR)

None new. One wording finding is already in the newest audit and is not asked twice: PM-075
(`docs/audits/2026-12-31-2/02_DEVIATIONS.md`), the word "gold" in the tooltip of *Unlock outline thickness (px)*.

## Upstream items

None new.

## Side findings

- **Defect, for `/dev-copilot:review`, not fixed here.** A refused *Target frame* name typed with Enter stays in the box
  while the box has the keys, and its Okay button is gone, so it looks stored. The refusal is said in chat, and nothing is
  stored. The line that puts the stored name back (`settings/PanelEditorAttach.lua:77`) goes through the guard for a
  half-typed name (`:68`), which skips it. *Panel name* has no guard and does put the stored name back. As old as the row
  (#13), so it is not from the save box coming off. A click on Okay is not affected.
- The save box is gone from the settings pages, as `options-ui-§36` asks: nothing under `settings/` calls it.

## Taste notes

Not proposed. Changed only if the owner says so.

- The five text boxes store the same way, but their tooltips do not say it the same way. *Target frame* and *Label text*
  say "Press Enter to apply", *New panel* adds "or click Okay", and *Panel name* and *Custom texture path* say neither. The
  Okay button appears as soon as something is typed.
- The taste notes of the last two reviews stand.

## For another part

None.

## Carried forward

- Everything under the same heading in `docs/settings/2026-12-31/02_FINDINGS.md`.
- **No save box on a settings page** (owner, 2026-12-31). Not raised again.
