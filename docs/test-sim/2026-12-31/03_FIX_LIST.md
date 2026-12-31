# Test and sim mode re-look, 2026-12-31: the fix list

No P1 and no P2 row. Two P3 rows, both taken. Nothing is left for later, and nothing was carried over.

| ID | Priority | The gap | Closes | Fix kind | Files | The case that pins it | Smoke | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | A panel shown only in combat, or only out of it, is unlocked and then a pull starts. Nothing checks that the unlock beats the rule, that the rule governs the fight, and that both the unlock and then the rule come back | X2, X3, X4 | suite-only case, smoke, doc line | `tests/test_unlock.lua`, `docs/smoke-tests.md`, `docs/rendering.md` | "Unlock: a panel's own visibility gives way to the unlock, governs the fight, and applies again on lock" | COMBAT-11 | R, F |
| TS-2 | P3 | Locking a faded panel is checked only at the default fade-out length, not at a panel's own, nor at 0 | X5, X6 | suite-only case, smoke, doc line | `tests/test_media.lua`, `docs/smoke-tests.md`, `docs/rendering.md` | "Canvas: on lock each faded panel goes down over its own fade-out length" | LOOK-34 | R, F |

## Looked at, and not a gap

- **The name on an unlocked panel does not say that its own visibility hides it.** It says nothing for a panel that is
  switched off or hidden by General visibility either. The attach words are different: they tell the player about
  another frame, which can be missing or hidden without the player choosing it.

## Side findings, reported and left alone

- **The repaint line in the debug log calls an unlocked panel hidden.** `renderCounts` (`modules/Canvas.lua`) counts
  `spec.shown`, which the unlock does not change. With four panels, one switched off and all unlocked, it wrote
  `rendered 4 panels, 3 shown; hidden: 1 switched off` while all four were on screen. The new `[Attach]` lines
  already leave an unlocked panel out. The count is older than this release; the reasons after it are new.
- The diagnostics report reads `f:IsShown()` while a panel may be mid-fade (carried from 2026-12-16; for
  `/dev-copilot:review`).

## Upstream items

None.
