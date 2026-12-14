Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

Written 2026-12-13 by RV-PM of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, beside
`../2026-12-13-v1.132.0/`. A records-only back-fill: the one tag this addon vendored without a bundle. No code,
library or kit file moved because of it.

## Listing

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.131.1
```

v1.131.1 was vendored by `516469c` ("RV-1311: re-vendor LibKa0s v1.131.1", SimPanelRender minor 7: the sim step
panel's close mark gets its header slot back after a stop), base v1.131.0, as a one-file copy of
`libs/LibKa0s/SimPanelRender.lua` with the provenance roll; the kit stayed at revision 74.
