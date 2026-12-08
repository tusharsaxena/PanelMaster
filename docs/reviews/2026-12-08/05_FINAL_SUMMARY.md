# PanelMaster review: final summary (2026-12-08)

*This summary is written on the assumption that every change in `02_PROPOSED_CHANGES.md` has landed and every check in `03_SMOKE_TESTS.md` has passed. Until then it is a plan, not a record.*

## Headline

This cycle closes a stand-down leak and tidies the surfaces around it. Previously, the one-time "skins exist" notice could raise the skin picker on an addon the player had switched off, because it checked a function this addon never defined and armed a retry timer nothing could cancel. Now the notice obeys the same stand-down latch as everything else, and leaves nothing armed. An unlock no longer stays live through a fight; it is held and restored afterwards. `/pm panels` now shows each panel's id, so panels with multi-word names can be addressed from chat. Several comments and docs that had drifted from the code are corrected. The addon's LibKa0s adoption declines are now collated in one table for the owner to review, instead of being filed as issues.

## Counts

Critical fixed: 0. High fixed: 0. Medium fixed: 1. Low fixed: 7.

No finding was deferred. F-002 lands as option (a) or (b), per the owner's choice at Checkpoint A.

## Changes by theme

### T1. One stand-down truth for the skin notice

- **What changed:** The notice checks the latch, records instead of showing while stood down, and retries on a cancelable AceTimer that the stand-down drops.
- **Why it mattered:** A disabled addon could show a window and flip the session's lock state (`slash-commands-§7`).
- **Covers:** F-001, through C-001.
- **Files:** `core/SkinSetup.lua`, `tests/test_disabled.lua` (or `tests/test_skin_notice.lua`), `docs/test-cases.md`, `README.md`.

### T2. Combat and unlock

- **What changed:** An unlock made before a pull is held for the fight and restored after it (option (a)).
- **Why it mattered:** Draggable, mouse-enabled panels in combat are the hazard the existing queue was written to avoid.
- **Covers:** F-002, through C-002.
- **Files:** `modules/Unlock.lua`, `core/PanelMaster.lua`, `tests/test_unlock.lua`, `docs/test-cases.md`, `README.md`.

### T3. CLI addressability

- **What changed:** `/pm panels` prints `(id N)` on every row.
- **Why it mattered:** The documented first-word limit could rename the wrong panel, and the id workaround could not be discovered.
- **Covers:** F-003, through C-003.
- **Files:** `settings/Slash.lua`, `tests/test_slash.lua`, `README.md`, `docs/scope.md`.

### T4. Comment and doc truth

- **What changed:** The Namespace schema-version comment is corrected. The `.luacheckrc` justifications cite symbols instead of line numbers. `DEPENDENCIES.md` lists the full three-command gate. The `skinNotice` record is documented.
- **Covers:** F-004 … F-007, through C-004 … C-007.
- **Files:** `core/Namespace.lua`, `.luacheckrc`, `DEPENDENCIES.md`, `defaults/Global.lua`, `docs/schema.md`, `docs/smoke-tests.md`.

### T5. Adoption declines collated

- **What changed:** There is one *Declined adoptions* table in `docs/module-map.md`, and `CLAUDE.md` points to it. Declines are recorded there and never filed as issues (owner direction, 2026-12-08).
- **Covers:** F-008, through C-008.
- **Files:** `docs/module-map.md`, `CLAUDE.md`.

## API / behavior changes

- `/pm panels` rows gain `(id N)`.
- With option (a), entering combat locks any unlocked panels, and leaving combat restores them with the existing `panels unlocked` line.
- A stood-down addon no longer shows the skin notice. It records the notice as claimed when another addon already showed it.
- No slash verb, setting path or default is added, renamed or removed.

## Saved-variable / migration notes

There is no schema bump. `global.skinNotice` (an existing library-owned number) is documented, not changed. `NS.SCHEMA_VERSION` stays at 3.

## Deprecated-API migrations

None.

## Test and complexity movement

The pass count moves from 1216 (Retail and Forever, plus 1 declared skip) to 1216 + the new cases (at least 3). `docs/test-cases.md` and the README `Tests` badge move in the same commits. No watch-list entry is expected to cross CCN 15. `docs/automated-tests/RESULTS.md` is 66 commits stale today, and the next release regeneration confirms the figures.

## Known follow-ups

- **KickCD and PrettyChat** show the same `NS.IsStoodDown()` use without a definition, found by a read-only grep. They were not reviewed here. Route the fix through each repo's own review or the collection sweep, not from this repo.
- **A collection-level decline register** (Ka0sAddonsCommonTasks) could consolidate the 21 per-repo tables. That is the owner's call.

## Verification evidence

- The completed `03_SMOKE_TESTS.md` sign-off table.
- The commit range on `feat/2026-12-08-collection-sweep` implementing C-001 … C-008.

## Suggested PR description

```
PanelMaster: skin notice obeys the stand-down; combat holds unlocks; /pm panels shows ids

- F-001 (Medium): the one-time skin notice checked an undefined NS.IsStoodDown and armed an
  uncancelable C_Timer retry, so a disabled addon could raise the skin picker and flip the lock
  state. Now gated on NS.Lifecycle:IsDown(), recordOnly while down, AceTimer retry dropped by
  NS.HideSkinPicker. New tests; docs/test-cases.md and badge updated.
- F-002: an unlock made before a pull is held through combat and restored on exit.
- F-003: /pm panels prints (id N) so multi-word panels are addressable from chat.
- F-004..F-007: comment and doc corrections (Namespace schema note, .luacheckrc symbol cites,
  DEPENDENCIES gate lists the Forever run, global.skinNotice documented).
- F-008: LibKa0s adoption declines collated in docs/module-map.md; declines are never filed as issues.

Review bundle: docs/reviews/2026-12-08/
```
