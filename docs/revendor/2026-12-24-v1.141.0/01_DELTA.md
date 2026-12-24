Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of Ka0sAddonsCommonTasks branch `feat/2026-12-24-pre-release-remediation`: a re-vendor
before release. The release adds `ForeverDB.IsToy` and peels `WorldToMap`/`Spots` into a new
`ForeverDBSpots.lua`. Every changed file is Forever-only, and this addon declares
`LibKa0s forever: no.`, so after the prune the shipped payload is byte-identical to v1.140.1's. A
non-interactive run: the owner pre-approved taking the command's own recommendations; no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`. The re-vendor
commit `901b644` names v1.140.1 and its parent names v1.140.0. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).

    c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)   # 901b644, line names v1.140.1

`diff -rq` of both payloads against `git -C ../LibKa0s archive v1.140.1 LibKa0s testkit` showed only
extract-side files the declarations prune (undeclared icons, the sound pack, the 7 Forever files and
`LibKa0sForever.xml`); the kit matched. Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC, e26471e9 LK-TOY-REL: v1.141.0, efb3c099 LK-TOY-1, df4c0da9 (merge)
    diff -rq <v1.140.1 extract>/LibKa0s <v1.141.0 extract>/LibKa0s
    -> ForeverDB.lua differ; LibKa0sForever.xml differ; Only in new: ForeverDBSpots.lua
    diff -rq <v1.140.1 extract>/testkit <v1.141.0 extract>/testkit
    -> (empty)

The tag is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.141.0` -> `10822a12`).

## 3b. Actual version

The vendored minors before the copy were v1.140.1's. Line and bytes agreed.

## 3c. Per-file minor delta

Every file the tag's `LibKa0s.xml` loads has the same `MINOR` constant at both tags (the loop over
`LibKa0s.xml` printed no difference). The moved files are all in `LibKa0sForever.xml`:

| File | old | new |
|---|---|---|
| `ForeverDB.lua` | `MINOR = 10` | `MINOR = 11` |
| `ForeverDBSpots.lua` | (new) | `SPOTS_MINOR = 1` |

None of them ships here. No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` of both payloads against the
extract: empty. After the prune, only `Only in <extract>/...` lines for the files the declarations
do not ship. `git status` after the prune shows no change under `libs/` or `tests/_kit/`.

## 3e. Consumption

No addon file looks up `LibKa0s-ForeverDB-1.0`
(`grep -rnE 'ForeverDB|Recipes|GatherNodes' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`
-> only the comment at `tests/run.lua:145`).

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua`); the kit is byte-identical and the
payloads move together.

## 3g. Contract delta

`docs/api/ForeverDB/version-11.4.3.1-docs.md` supersedes `version-10.4.3-docs.md`: `IsToy` added,
`WorldToMap`/`Spots` moved files with no member change. ForeverDB is not consumed and is pruned
here, and no suite outside `tests/_kit` pins ForeverDB or loads library files by name.
**Blockers: none.**

## 3h. Unrecorded tags

None (horizon 2026-08-25): every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` kept unchanged. No suite outside `tests/_kit` assumes the whole icon folder.

## 3k. Forever

`forever: no` kept. `LibKa0sForever.xml` lists `ForeverDB.lua`, `ForeverDBCreatures.lua`,
`ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`; none
is also in `LibKa0s.xml`. No addon code reads a Forever-only member. `PanelMaster.toc` names
`libs\LibKa0s\LibKa0s.xml` only, with no `LibKa0sForever.xml` line, which is correct under `no`.
