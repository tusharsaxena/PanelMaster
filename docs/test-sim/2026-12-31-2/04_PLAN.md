# Test and sim mode re-look, 2026-12-31, second run: plan and ledger

Files 01 to 03 are frozen. Only the ledger moves.

## The approval

`release`: the owner's ruling of 2026-12-28 takes every row this command can close, with nothing asked.

## Claude's calls

1. **The case passed when written.** The behavior was already right, so the case was run against two broken copies of the
   code in a scratch folder. It failed with `U:Decorate` dropped from the panel's render, and with the name written only
   the first time an outline is used.
2. **No smoke row.** The code that draws did not change, the outline and the name are already checked in game, and the
   case reads the same frame, mouse and label a player would see.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | Done | the commit whose subject starts `TS-1:` and that adds this bundle |

Gate after the fix: 1396 passed, 0 failed, 1 skipped on Retail and on Forever, with `--jobs 4` and serially;
`luacheck` 0 warnings, 0 errors in 102 files.
