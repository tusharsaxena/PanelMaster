# PanelMaster: owed before the release, 2027-01-01

Nothing is owed in game for this release: every row of B7 and B8 is cleared, and the owner waived the capture (B11).

## The owner, a decision

- **The version**, 2.3.0, and its notes (03_VERSION.md).
- **Warnings to read.** None stops the release:
  - W1: 4 older smoke checks. INSTALL-8 (docs/smoke-tests.md:102), DIAG-1 (:1284) and SKIN-24 (:1778) still read "not run";
    LOOK-10 (:366) is retired and only lacks a `Result: retired` line.
  - W2: 2 enhancements (#10, #11).
  - W3: the settings pages changed after the last screenshots.
  - W6: PM-044, already fixed.
  - W7: DC-1 and DC-2, already left by the owner.
- **Two test files to split or track, not a blocker.** tests/test_libka0s.lua (1046 lines) and tests/test_panels_page.lua
  (1173) are in their third release run in the 1000 to 1500 line band (automated-tests-§4), and PM-070 does not cover them.
  Recommendation: leave it for after this release; no player would notice, and a split would mean a new battery.

## A command

- **B4, the commit gate at HEAD.** This run was told to run no suite, so the gate is unmeasured since docs/smoke-tests.md
  changed. `/dev-copilot:wow-pre-release PanelMaster` runs it and this checklist again. The battery for 2.3.0 still holds and
  is not owed.
- W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs after one yes.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then
  `/dev-copilot:wow-release-checklist after-bump commit` (step 7).
