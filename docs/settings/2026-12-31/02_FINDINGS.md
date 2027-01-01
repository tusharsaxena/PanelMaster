# 02 - Findings (2026-12-31)

Against Ka0s WoW Addon Standard v2.153.1. Nothing new to rule on.

## Coverage now

The totals are the same on both clients. Only the default of *Skin* differs, and the library chooses that.

| | Covered | Fixed by design | Slash only | Not covered |
|---|---|---|---|---|
| Elements | 15, and 1 that cannot apply | 11 | 0 | 0 |
| Knobs | 5, and 1 that cannot apply | 6 | 0 | 0 |

The seventeen fixed ones are the seventeen rows of `## Fixed by design` in `docs/settings-panel.md`, each with its
reason. No trigger in that table has fired: no open issue (#10, #11) and no comment asks for one of them.

## Missing (SC)

None. The save boxes that arrived since the last review are drawn by the library, in the skin's colors.

## Misplaced (SL)

None. The four new rows sit in the section whose subject they share, and the switch leads the rows that need it.

## Badly worded (SR)

None. Every number says its unit in its label or its tooltip, every setting but a color says its default, and every row
that needs another closes on it and is gray without it. The *Minimap button* tooltip is the library's (below).

## Upstream items

None new. SR-34 of the last review (*Minimap button* does not say it is shared by every profile) was approved and went
to LibKa0s with the other library findings.

## Side findings

None.

## Taste notes

Not proposed. Changed only if the owner says so.

- The two hover durations end in "(seconds)" and the library's two fade durations end in "(s)". The first is the wording
  the owner approved, the second is the library's.
- *Fit to artwork* and *Detach* are gray when there is nothing to fit or detach. They are buttons, so their tooltips say
  what they do and not what they need.
- The three taste notes of the last review stand.

## For another part

`lua tests/perf.lua` has one figure over its ceiling, `panelsScalar`. It came with the save boxes and is PM-073 in
`docs/audits/2026-12-31/`, so it is not raised here.

## Carried forward

- Everything under the same heading in `docs/settings/2026-12-30/02_FINDINGS.md`.
- **Fixed by design**, ruled 2026-12-31: the seventeen rows. Not raised again until a trigger fires.
