# PanelMaster: version proposal, 2026-12-26

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Helper's proposal: minor, 2.2.0
- **Proposed: patch, 2.1.1** (lowered from the commit words; the owner confirms it)
- `proposal.flags`: none

## Level lowered from the commit words

- 8ead19a7 "README: Usage in feature sub-sections": helper read minor; the diff moves and tightens README text
  only. Patch (wording).

## Commits that set the level (patch)

- 47838914 `/pm diagnostics` fills a step a frame (#154); 152684f8 review fixes.
- 7112d7a9, 0e42a48e, d2da6a9e, afad1522, 6d95b22f, f766d84f, d843548f: perf and loads.
- 4ff25634 compat shim count and a dead export removed; 59c1344a slash refusal fields named.
- 0b84ca34 README and doc fixes (config line, How it works, `/pm panel deleteall`); cca49476 TS3-1 suite pins.
- Re-vendors: LibKa0s v1.137.0 to v1.142.0.
- README and docs commits; `.pkgmeta`-ignored commits set no level.

No settings row, slash verb or `NS.API.v1` member was added or removed, so nothing reaches minor or major.
