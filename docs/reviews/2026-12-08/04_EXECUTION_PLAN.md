# PanelMaster review: execution plan (2026-12-08)

Findings F-001 … F-008 map to changes C-001 … C-008 (`02_PROPOSED_CHANGES.md`). There are no upstream findings, so there is no cross-repo milestone.

## Milestones

### M1: Stand-down correctness (F-001)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T1.1 | lua-fixer | C-001 code | `core/SkinSetup.lua` |
| T1.2 | test-author | C-001 tests, inventory, badge | `tests/test_disabled.lua` (or new `tests/test_skin_notice.lua` plus runner list), `docs/test-cases.md`, `README.md` badge |

**Done when:** both profiles are green, lint is 0/0, the two new cases exist with `-- red under:` comments, and the inventory and badge equal the new Total.

**Checkpoint A:** the owner reviews the notice behavior, and decides T2 between option (a) and option (b) before M2 starts.

### M2: Combat and unlock (F-002), per the owner's option

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T2.1 (a) | lua-fixer | C-002 | `modules/Unlock.lua`, `core/PanelMaster.lua` |
| T2.2 (a) | test-author | C-002 test, inventory, badge | `tests/test_unlock.lua`, `docs/test-cases.md`, `README.md` |
| T2.1 (b) | docs | C-002 comment and README | `core/PanelMaster.lua`, `README.md` |

**Done when:** green on both profiles, and 03 ▸ C-002 passes in-client.

### M3: CLI and docs (F-003 … F-008)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T3.1 | ux-cleanup | C-003 | `settings/Slash.lua`, `tests/test_slash.lua`, `README.md`, `docs/scope.md` |
| T3.2 | docs | C-004 | `core/Namespace.lua` |
| T3.3 | docs | C-005 | `.luacheckrc` |
| T3.4 | docs | C-006 | `DEPENDENCIES.md` |
| T3.5 | docs | C-007 | `defaults/Global.lua`, `docs/schema.md`, `docs/smoke-tests.md` |
| T3.6 | docs | C-008 | `docs/module-map.md`, `CLAUDE.md` |

**Done when:** green on both profiles, lint 0/0, and the `test_docs`/`test_prose` gates are green.

**Checkpoint B:** the owner reviews the C-008 register's rows. Per the owner's 2026-12-08 direction, declines are collated there and none is filed as an issue.

## Critical path and concurrency map

- **Must serialize:**
  - T1.2 and T2.2 both touch `docs/test-cases.md` and the README badge, so T2.2 waits for T1.2.
  - T2.1(a/b) and T1.1 both run before their test tasks.
  - T2.1(b), T2.2(a) and T3.1 all touch `README.md`, so they serialize in that order.
  - T3.1 also touches `docs/test-cases.md` if it adds a case, so it goes after T2.2.
  - T3.5 touches `docs/smoke-tests.md`, which no other task touches.
- **Parallelizable:** T3.2, T3.3, T3.4 and T3.6 have disjoint file sets. They can also run alongside M1, except that T3.6 touches `CLAUDE.md`, which no other task touches.
- **Critical path:** T1.1 → T1.2 → Checkpoint A → T2.1 → T2.2 → T3.1.

## Commit strategy (on `feat/2026-12-08-collection-sweep`; the owner merges)

1. `fix(skin): gate the one-time notice on the latch and make its retry cancelable (F-001)`, covering T1.1 and T1.2 together, because the test count moves with the change.
2. `fix(unlock): hold an unlock through combat and replay it after (F-002)`, or `docs(unlock): …` for option (b).
3. `feat(slash): print panel ids in /pm panels (F-003)`
4. `docs: correct Namespace, .luacheckrc citations, DEPENDENCIES gate, skinNotice record (F-004..F-007)`
5. `docs: collate LibKa0s adoption declines in docs/module-map.md (F-008)`

Each commit ends with the session's attribution lines. Do not push, merge or tag without the owner.
