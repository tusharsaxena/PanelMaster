# Test and sim mode re-look, 2026-12-31, third run: the fix list

Nothing to fix.

Nothing is left for later, and nothing was carried over.

## Side findings, reported and left alone

- **A few older smoke rows still call the unlock outline gold** (FRAME-2 among them). That is right on Ka0s Default and
  wrong on other skins. The audit left them out of PM-075 on purpose, and they carry the owner's results.
- **The repaint line in the debug log calls an unlocked panel hidden** when its own settings would hide it
  (`renderCounts`, `modules/Canvas.lua`). Carried from `docs/test-sim/2026-12-31/`.
- The diagnostics report reads `f:IsShown()` while a panel may be mid-fade. Carried from 2026-12-16, for
  `/dev-copilot:review`.

## Upstream items

None.
