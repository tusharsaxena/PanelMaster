Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of the second pre-release remediation (branch `feat/2026-12-25-pre-release-remediation-2`):
a re-vendor before release. The release is the library's first settings coverage pass: opacity, sound
channel, tag-line size and fade-out settings on the call-out, waypoint arrow, toast and feed. None of
those four majors is consumed here, so nothing this addon draws or does changes. A non-interactive run:
the owner pre-approved taking the pre-release check's remediations; payload only, no adoption, no issue
filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`. Its re-vendor
commit `b2cc970` names v1.141.0, and its parent names v1.140.1
(`git show b2cc970^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: `ok`. No
base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).   (before the roll)

The last payload commit is `b2cc970`, whose line names v1.141.0. `diff -rq --strip-trailing-cr` of both
payloads against `git -C ../LibKa0s archive v1.141.0 LibKa0s testkit` showed only extract-side files the
declarations prune (undeclared icons, the sound pack, the Forever files); the kit matched. Base:
**v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 20 commits, c5579668 PIL-COV-LK .. 5c3c73b7 PIL-BLD-LK (release gate line)
    diff -rq <v1.141.0 extract>/LibKa0s <v1.142.0 extract>/LibKa0s
    -> Callout.lua, CalloutSettings.lua, Feed.lua, FeedInput.lua, FeedModel.lua, Toast.lua,
       WaypointArrow.lua, WaypointArrowSettings.lua differ; no file added or removed
    diff -rq <v1.141.0 extract>/testkit <v1.142.0 extract>/testkit
    -> (empty)

The tag is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.142.0` -> `fbbd6953`, peeled
`5c3c73b7`).

## 3b. Actual version

The vendored minors before the copy were v1.141.0's (Callout 8, CalloutSettings 7, Feed 5, FeedInput 3,
FeedModel 9, Toast 5, WaypointArrow 5, WaypointArrowSettings 3). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Callout.lua` | `MINOR = 8` | `MINOR = 9` |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 7` | `SETTINGS_MINOR = 8` |
| `Feed.lua` | `MINOR = 5` | `MINOR = 6` |
| `FeedInput.lua` | `INPUT_MINOR = 3` | `INPUT_MINOR = 4` |
| `FeedModel.lua` | `MODEL_MINOR = 9` | `MODEL_MINOR = 10` |
| `Toast.lua` | `MINOR = 5` | `MINOR = 6` |
| `WaypointArrow.lua` | `MINOR = 5` | `MINOR = 6` |
| `WaypointArrowSettings.lua` | `SETTINGS_MINOR = 3` | `SETTINGS_MINOR = 4` |

Every other file the tag's `LibKa0s.xml` loads keeps its minor. Both payloads are copied whole, so no
cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` of both payloads against the extract:
empty. After the prune, `git status` shows exactly the eight files above modified under `libs/`, nothing
under `tests/_kit/`.

## 3e. Consumption

    grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'

The same lookup sites as at v1.141.0 (Bus, Compat, Widgets, Core, DebugLog, Env, Launcher, Lifecycle,
Media, Skin, Stepper). No addon file names `Callout`, `WaypointArrow`, `Toast` or `Feed`.

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua`); the kit is byte-identical and the
payloads move together.

## 3g. Contract delta

The four moved majors (`docs/api/Callout/version-9.1.1.8-docs.md`, `WaypointArrow/version-6.4.1-docs.md`,
`Toast/version-6-docs.md`, `Feed/version-6.10.9.3.4.4-docs.md`) add settings whose defaults are the old
literals; the library's changelog says each "adds no payload file, no major and no `NEEDS_*` floor". None
is consumed here, and no `__Attach*` site in this addon touches them. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle (the newest, v1.141.0, is `2026-12-24-v1.141.0`).

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` kept unchanged (14 names). No suite outside `tests/_kit` assumes the whole icon folder.

## 3k. Forever

`forever: no` kept. The tag's `LibKa0sForever.xml` lists `ForeverDB.lua`, `ForeverDBCreatures.lua`,
`ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`; none
is also in `LibKa0s.xml`. No addon code reads a Forever-only member (the one hit is the comment at
`tests/run.lua:145`). `PanelMaster.toc` names `libs\LibKa0s\LibKa0s.xml` only, correct under `no`.
