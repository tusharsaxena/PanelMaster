# 02 Candidates

Sources, in order: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` (01_DELTA.md 3a), the CHANGELOG block
v1.132.0 (`git -C ../LibKa0s show v1.132.0:CHANGELOG.md`), its *What a consumer owes* list, and the API documents of
the majors whose minor moved (`docs/api/Options/`, `Widgets/`, `Skin/`, `Sim/`, `Perf/` at the tag). The run's
consumer notes (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/plan-data/m1-adoption-notes.md`) pre-decide what
each addon owes.

## Class A: delivered on the re-vendor alone

| Item | Evidence | Reaches this addon |
|---|---|---|
| OptionsComposeMaster 3: the Lock frame preview sentence names "placeholder content, or your own content" (LK-135, PanelMaster S-2) | CHANGELOG v1.132.0, LK-135 | Delivered: `lockIsPreview = true` (`settings/Schema.lua:727`) now shows the sentence that fits this addon's unlock (the player's own panels). The byte pin was a 3g blocker, re-pinned in the re-vendor commit. |
| SkinEUI 5: `borderInset` on the EllesmereUI checkbox painter (LK-EUI) | CHANGELOG v1.132.0, LK-EUI | Inert: this addon passes no `borderInset`; the default paint is unchanged. |
| OptionsTabs 19: a `muted` tab (LK-TABS) | CHANGELOG v1.132.0, LK-TABS | Inert: no tab here is muted. |
| Perf 19: a capture records `client:` (LK-136) | CHANGELOG v1.132.0, LK-136 | Not reached: `Perf` is declined (ratified). |
| Kit revision 75: `T.assertNoRealName` (LK-138) | `tests/_kit/real_name.lua`, kit README *The player's real name in a test or sim fixture* | Delivered and used: one guard case over the unlock (this addon's test mode), `tests/test_unlock.lua`. |

## Class B: host change required

- **Sim 9 `SampleYou` / `SampleYouAs` (LK-138, LibKa0s#138).** The batch asks every addon to draw the sample "you"
  wherever test or sim would name the player. The grep `grep -rnE 'UnitName\(|UnitFullName|GetRealmName|
  GetNormalizedRealmName|CharacterKey|RealmKey|UnitGUID' --include='*.lua' .` outside `libs/` and `tests/_kit/` finds
  **nothing**: this addon never reads the player's name or realm. It has no sim, and its test mode (unlocking) draws
  the player's panels under the names the player typed. There is nothing to swap. **Not applicable**; the guard case
  above pins it.
- **WidgetsFramePick 1 (LK-FP).** The notes name Panel Master #13 (anchor a panel to another frame) as a consumer.
  That is M3 issue work (item PM-13 of the batch), not part of this re-vendor. Recorded here so the re-vendor bundle
  is complete; nothing is built in RV-PM.

## Class C: whole-module adoption

- **WidgetsHeader 5 (`W.Fold`, the stock minimize mark, LK-137):** `Widgets` is not consumed, and this addon has no
  standalone window with a title bar to fold. Settled: not applicable.
- The ratified `Perf` decline and the other vendored-but-unconsumed majors are unchanged; v1.132.0 moves no premise.

**Candidates to decide: none in this run** (PM-13's frame picker belongs to M3).
