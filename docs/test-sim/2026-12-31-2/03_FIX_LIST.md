# Test and sim mode re-look, 2026-12-31, second run: the fix list

No P1 and no P2 row. One P3 row, taken. Nothing is left for later, and nothing was carried over.

| ID | Priority | The gap | Closes | Fix kind | Files | The case that pins it | Smoke | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | The unlock view draws a panel made or renamed while it is up, but nothing checks that the new panel gets its outline and drag, or that the name on it follows the rename | Y1, Y2 | suite-only case | `tests/test_unlock.lua` | "Unlock: a panel made or renamed while everything is unlocked is outlined under its new name" | none, see `04_PLAN.md` | R, F |

## Side findings, reported and left alone

- **The repaint line in the debug log calls an unlocked panel hidden** when its own settings would hide it
  (`renderCounts`, `modules/Canvas.lua`). Carried from `docs/test-sim/2026-12-31/`.
- The diagnostics report reads `f:IsShown()` while a panel may be mid-fade. Carried from 2026-12-16, for
  `/dev-copilot:review`.

## Upstream items

None.
