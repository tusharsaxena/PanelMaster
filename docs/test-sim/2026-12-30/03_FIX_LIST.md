# Test and sim mode re-look, 2026-12-30: the fix list

Nothing to fix.

No P1, P2 or P3 row, so there is no `04_PLAN.md` and no new smoke row. Nothing is left for later, and nothing
was carried over from an earlier bundle.

## Side findings, reported and left alone

- The diagnostics report reads `f:IsShown()` while a panel may be mid-fade (carried from 2026-12-16; for
  `/dev-copilot:review`).

## Upstream items

None.

## If the settings review's answers add a setting

Two open questions of `docs/settings/2026-12-30/` would change what a panel draws. If either is accepted, its
own change owes the preview's part, and this re-look runs again because the code moved:

- **A visibility choice per panel (D-2).** The unlock view must show a panel its own rule hides, and lock must
  hide it again, as `tests/test_unlock.lua` pins for General visibility.
- **Hover fade durations per panel (D-3).** An unlocked panel is held at full opacity, so only the fade down on
  lock would follow the new value.
