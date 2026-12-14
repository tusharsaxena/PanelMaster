# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0`, the CHANGELOG v1.133.0 block and
`docs/api/DebugLog/version-24.17.2.6-docs.md` at the tag.

## Class A: delivered on the re-vendor alone

| Item | Evidence | Reaches this addon |
|---|---|---|
| DebugLogWindow 6: the debug console carries the stock minimize mark and folds to its title bar (LK-139, LibKa0s#139, ruling D9) | CHANGELOG v1.133.0, *The debug console folds to its title bar* | Delivered: `/pm debug`'s console folds. The two blockers in 01_DELTA.md 3g (the offset pin and the two icon names) were fixed in the re-vendor commit so the mark draws. |

## Class B: host change required

None. The CHANGELOG's *What a consumer owes* reads "nothing to adopt".

## Class C: whole-module adoption

None new. The rollout's own question (`M6_MINIMIZE_ROLLOUT.md`): this addon's surfaces are the player's panels,
HUD art with no title band, and its confirms; both are carved out of the standalone-windows mark (D7, and the
rule's "HUDs without one are carved out"). Its one standalone titled window is the library's debug console, which
takes the mark through this re-vendor (D9).

**Candidates to decide: none.**
