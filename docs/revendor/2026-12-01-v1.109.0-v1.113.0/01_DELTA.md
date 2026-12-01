Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.112.0 v1.113.0)

# 01 Delta: the consolidated span v1.109.0 to v1.113.0

Written 2026-12-01 by RV124-PM (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`), beside
`docs/revendor/2026-12-01-v1.124.0/`. Three tags this addon vendored have no bundle that names them. This is a
back-fill record in the consolidated span shape, and nothing in it was copied.

The tag vendored just before them is **v1.108.0** (`3b88826`), recorded by `docs/revendor/2026-11-20-v1.108.0/`.

## The two listings

`/dev-copilot:wow-revendor-libka0s` Step 3h, run before this bundle existed (horizon 2026-08-25):

- Vendored: 76 tags. Recorded: 73.
- Vendored minus recorded: `v1.109.0`, `v1.112.0` and `v1.113.0`, the tags on line 1.

## The vendoring commits

| Tag | Vendoring commit(s) | Date | Run |
|---|---|---|---|
| v1.109.0 | `89474e4`, then `00fe6e5` (the re-cut Compat 5 and Sim 4) | 2026-11-21 | FU-RV-PM, sync follow-ups |
| v1.112.0 | `cd94281` | 2026-11-24 | FB-PM-01, feedback batch round 1 |
| v1.113.0 | `87c447b`, then `aede368` (the re-cut at `557d7da`) | 2026-11-24 | FB2-PM-01 and FB2-PM-02, feedback batch round 2 |

`git -C ../LibKa0s diff --shortstat` over `LibKa0s testkit` reports:

- v1.108.0 to v1.109.0: 12 files, 1089 insertions and 876 deletions.
- v1.109.0 to v1.112.0: 11 files, 477 insertions and 138 deletions.
- v1.112.0 to v1.113.0: 2 files, 301 insertions and 14 deletions.

Each commit's own message records what that re-vendor moved.
