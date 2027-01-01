# 01 - Current state (2026-12-31)

| | |
|---|---|
| Addon | Ka0s Panel Master (`PanelMaster`), `## Version: 2.2.0`, `## Interface: 120107, 16001` |
| Tree audited | `dfaf584f28eb1782c8e3035c19104d6d5d348e6e`, clean, branch `feat/2026-12-30-pre-release` |
| Kind | Addon (`dev-copilot-profile`: `kind=addon`), roster row Clients `Retail · Forever` |
| Standard | **v2.153.1** (2026-12-30) |
| Standard source | Network fetch of `AUDIT.md`, `STANDARDS.md`, `ADDONS.md` and the 33 section files from `master`. `diff -rq` against the sibling checkout at `2a41941` (equal to `git ls-remote origin refs/heads/master`) is empty |
| Read this run | `AUDIT.md` whole, `performance-§13`, and the release-gate text of `releasing` and `automated-tests`. The section files are those the audit of 2026-12-30 used, same version |
| Previous audit | `docs/audits/2026-12-30/`, same standard, tree `a80d23b` |

## What changed since the last audit

Eleven commits. Two carry code: `38a6c55` (SB-PM-01, LibKa0s v1.151.0) and `dfaf584` (SB-PM-02, the Panels page's
five text boxes become the library's save box). `0aad1b7` changed docs only.

The owner answered yes to all six findings of 2026-12-30. The answers are saved in
`docs/pre-release-checklist/attempt.json` for the chain's `fixes` step, and none is carried out yet.

**A rule not published yet.** `dfaf584` cites `options-ui-§36` and anti-pattern #151. Standard v2.153.1 ends at
`options-ui-§35` and #150. Both rules are on the unpublished branch `feat/2026-12-31-save-boxes` (v2.154.0). The save
boxes are not graded against them here, and the citations are not filed: they resolve when that version is published.
The LibKa0s tag v1.151.0 is local to `../LibKa0s` for the same reason.

## Snapshot by section

| Section | State |
|---|---|
| `layout`, `toc-file` | One `libs\LibKa0s\LibKa0s.xml` line, 39 authored Lua files loaded, one SavedVariables global. Largest authored file 1263 lines; seven in the 1000-1500 band, none over the cap |
| `library-stack` | LibKa0s **v1.151.0**. Ship folder and test kit match the tag, less the icons, sounds and Forever files the declarations prune |
| Shared subsystems | Fourteen `LibStub("LibKa0s-...", true)` lookups, each with a stub. The Options stub answers the three new members (`SaveBox`, `SaveBoxState`, `DropSaveDrafts`). Nothing hand-rolled beside them. `LibKa0s-Perf-1.0` is declined by a ratified row |
| `slash-commands-§7` | One latch, holds `disabled` and `perf`. Counted again this run: `03_EVIDENCE.md` section 6 |
| `options-ui` | Four pages, all tab strips. Coverage and words ran on 2026-12-30; the owner's answers wait for the `settings` step |
| `performance` | Harness declined (register row). `tests/perf.lua`: 39 checks, **1 over its ceiling** (PM-073) |
| `documentation` | Every page under `docs/` is in the map; both quirks catalogs stamped v2.153.1. Hub 429 lines, no content section over its spill size |
| `line-endings` | Canonical CRLF body plus one §5 appendix entry; 0 stragglers |
| `testing` | 1394 passed, 0 failed, 1 skipped of 1395, on both client profiles; luacheck 0/0 in 100 files |
