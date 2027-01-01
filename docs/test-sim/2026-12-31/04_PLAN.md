# Test and sim mode re-look, 2026-12-31: plan and ledger

Files 01 to 03 are frozen. Only the ledger moves.

## The approval

`release`: the owner's ruling of 2026-12-28 takes every row this command can close, with nothing asked.

## Claude's calls

1. **Cases, not new preview states.** The unlock view already draws both settings from the player's own panels. A made-up
   panel to show them is ruled out by preview-mode, so the gap was in what is checked.
2. **Both cases passed when written.** They pin behavior that was already right, so each was run against broken copies of
   the code in a scratch folder. TS-1 failed under each of its four: the show dropped from `U:Decorate`, no
   `U:LockForCombat` at the pull, `Canvas:RenderForCombat` skipping the panels' own rules, and a combat exit without
   `U:ResumePending`. TS-2 failed with every panel on the default fade-out length.
3. **New smoke rows, not longer old ones.** PANEL-55 and PANEL-56 stay as the settings review wrote them.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | Done | the commit whose subject starts `TS-1 + TS-2:` |
| TS-2 | Done | the same |

Gate after the fixes: 1431 passed, 0 failed, 1 skipped on Retail and on Forever, with `--jobs 4` and serially;
`luacheck` 0 warnings, 0 errors in 104 files.

## Smoke rows this run owes

COMBAT-11 and LOOK-34, new, with a blank Result. No signed row was changed or cleared.
