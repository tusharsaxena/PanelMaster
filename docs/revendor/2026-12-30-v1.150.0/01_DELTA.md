Delta: LibKa0s v1.149.0 -> v1.150.0

Step `libka0s` of the pre-release chain of 2026-12-30. The payload comes from `git archive v1.150.0` (`a3048753`).

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.149.0. `git log -1 --format=%H -- libs/LibKa0s tests/_kit` answers `a3a96c4`, and
`CLAUDE.md` at that commit names v1.149.0 too. The newest bundle (`2026-12-29-v1.149.0`) states base v1.148.0, which is
what the line named at `a3a96c4^`, so it needs no correction. The two listings of vendored and recorded tags match, so no
span bundle is owed.

## Payload before the copy

`diff -r --strip-trailing-cr` of the v1.149.0 tag against `libs/LibKa0s/`: only the undeclared icons, `media/sounds/callout`
and the Forever files are missing here. `diff -r` of its `testkit/` against `tests/_kit/`: empty. Nothing had forked.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.149.0 v1.150.0 -- LibKa0s testkit` names three files. Every file `LibKa0s.xml` loads is
at the same minor, and the same bytes, in both tags.

| File | Old | New | Here |
|---|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |
| `testkit/framework.lua` (`Kit.VERSION`) | 83 | 84 | Taken |
| `testkit/degradation.lua` | | one more ForeverDB member | Taken |

## Test kit

Revision 83 to 84. `assertDegradation` holds a ForeverDB stub's `RecipeTaught` to nil. This addon has no such stub. Both
payloads move in one commit.

## Contract changes under the majors this addon looks up

None. The only major that moved is `LibKa0s-ForeverDB-1.0`, and `grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'`
finds no lookup of it.

## Blockers

None. No suite pins `KIT_VERSION` or a minor that moved, and none walks the whole icon catalog on disk.

## Declarations

- **Icons:** the line is kept. No file that draws an icon moved, and no code here passes a catalog name of its own.
- **Forever:** `no.` kept. `grep -rnE 'ForeverDB|Recipes|GatherNodes'` over the addon's Lua finds one comment, in
  `tests/run.lua:145`, and no TOC line names `LibKa0sForever.xml`.
