# PanelMaster: version proposal, 2026-12-26

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Helper's proposal: minor, 2.2.0 (set by 8ead19a7)
- **Proposed: minor, 2.2.0.** The owner ruled 2.2.0 for every addon (Ka0sAddonsCommonTasks
  docs/2026-12-26-RELEASE/00_PLAN.md, *Every addon 2.2.0*, 2026-12-26: "for all of the addons, make them a minor
  version increase - so they should all be on 2.2.0 now"), and the bump wrote it (a76a499, TOC 2.1.1 -> 2.2.0).
- `proposal.flags`: none

## The owner's ruling and releasing-§3's own reading

Read from the diffs alone, releasing-§3 gives patch (2.1.1, which this record proposed earlier today and the bump
first wrote in 35b852e): the one commit the helper ranked minor adds nothing a player can use.

- 8ead19a7 "README: Usage in feature sub-sections": the diff moves and tightens README text only. Patch (wording).

The owner then ruled a minor increase for every addon, so the version is 2.2.0. No `X.Y.Z-release` tag had been
cut for 2.1.1, so nothing was deleted; 2.1.0-release stays the base.

## Commits since the tag, by level

- 47838914 `/pm diagnostics` fills a step a frame (#154); 152684f8 review fixes.
- 7112d7a9, 0e42a48e, d2da6a9e, afad1522, 6d95b22f, f766d84f, d843548f: perf and loads.
- 4ff25634 compat shim count and a dead export removed; 59c1344a slash refusal fields named.
- 0b84ca34 README and doc fixes (config line, How it works, `/pm panel deleteall`); cca49476 TS3-1 suite pins.
- 35b852e5 and a76a4996 the release commits.
- Re-vendors: LibKa0s v1.137.0 to v1.142.0.
- README and docs commits; `.pkgmeta`-ignored commits set no level.

No settings row, slash verb or `NS.API.v1` member was added or removed, so nothing reaches major.
