# PanelMaster: pre-release check, 2026-12-26

- Standard: v2.142.0
- HEAD: a76a499 on master ("Release 2.2.0", pushed; 0 ahead, 0 behind origin/master)
- Last tag: 2.1.0-release (2026-12-17), 54 commits since (42 without merges)
- Run as: `/dev-copilot:wow-pre-release-check PanelMaster interface=120107 commit` (releasing-§4 step 7, the re-run
  after the 2.2.0 re-version, its push and the CurseForge apply), `interface=120107` (owner-confirmed)

Verdict: ready

Proposed version: 2.2.0 (minor; the owner ruled 2.2.0 for every addon, and the bump wrote it, TOC 2.1.1 -> 2.2.0
in a76a499; see 03_VERSION.md). The owner confirms it.

Next: the tag `2.2.0-release` on the default branch's head, on the owner's ask (releasing-§4 step 8), then
pushing it (step 9).

Blockers: 14 passed / 0 blocking / 0 owed / 2 n/a (B10, B11 owner-waived) / 0 not evaluated. Warnings raised: 3
(W1, W2, W3).

This run rewrites the day's record for the current HEAD. The earlier version of this folder (committed in
35b852e, "Release 2.1.1") was the bump's Step 0b record at 1ae634c; since then 35b852e bumped to 2.1.1, the owner
ruled every addon to 2.2.0, a76a499 re-versioned it with the release bundle docs/automated-tests/20261226-134101/,
it was pushed, and the lead synced the CurseForge page (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/CF_SYNC.md,
both passes). facts.json is the helper's output at a76a499.
