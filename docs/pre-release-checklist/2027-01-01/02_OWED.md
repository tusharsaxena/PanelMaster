# PanelMaster: owed before the release, 2027-01-01

## The owner, in game

- **INSTALL-10** (docs/smoke-tests.md:117, B7): log in and `/reload` with no Lua error, on Retail and on WoW Forever. The
  results there are from 2026-12-25, a day before the 2.2.0 tag, so each client needs a new dated one.

The 14 rows of B8. Each holds the release until it is run or ruled by the owner:

- **FRAME-40** (docs/smoke-tests.md:326): blank, new since 2.2.0. The repaint after a loading screen starts a frame later; nothing blank or late, nothing drawn while disabled.
- **LOOK-34** (docs/smoke-tests.md:446): blank, new since 2.2.0. On lock, each panel leaves at its own hover fade-out length.
- **FADE-14** (docs/smoke-tests.md:522): blank, new since 2.2.0. The Tool window scale tooltip names the console, copy and skin picker windows; open each.
- **PANEL-52** (docs/smoke-tests.md:1090): blank, new since 2.2.0. Moving panels and New panels state unit and default; Grid size grays with Snap to grid.
- **PANEL-53** (docs/smoke-tests.md:1099): blank, new since 2.2.0. The two anchor point dropdowns; no panel made before the update moves.
- **PANEL-54** (docs/smoke-tests.md:1105): blank, new since 2.2.0. Gray rows and default sentences on all six Panels tabs.
- **PANEL-55** (docs/smoke-tests.md:1116): blank, new since 2.2.0. Panel visibility: one panel only in combat, one only out of it.
- **PANEL-56** (docs/smoke-tests.md:1124): blank, new since 2.2.0. The two hover fade durations at the defaults, at 1 and at 0.
- **COMBAT-10** (docs/smoke-tests.md:1268): blank, new since 2.2.0. A held unlock comes back a frame after combat.
- **COMBAT-11** (docs/smoke-tests.md:1274): blank, new since 2.2.0. A pull while panels with their own visibility are unlocked.
- **DIAG-37** (docs/smoke-tests.md:1444): blank, new since 2.2.0. The log says why a panel is hidden, once and not per open and close.
- **DIAG-38** (docs/smoke-tests.md:1453): blank, new since 2.2.0. One log line each for what only chat used to say.
- **SKIN-50** (docs/smoke-tests.md:1975): blank, new since 2.2.0. A first-run skin picker held by combat shows once after it.
- **SKIN-51** (docs/smoke-tests.md:1979): blank, new since 2.2.0. The outline thickness tooltip names no color.

A capture of the mouseover fade (B11) also counts as in-game work, but it cannot be taken today; see the next section.

## The owner, a decision

- **B11, the in-game capture.** 736cac1 changes `stepFade` (modules/CanvasMouseover.lua:67), which runs in the mouseover
  `OnUpdate`. The addon has no `/pm perf` by the owner's own ruling, so the protocol's capture cannot be taken.
  Recommendation: waive it, as for 2.2.0. The work per visit is unchanged; only the length of the fade is the player's now, up
  to 1 second. A waiver is the owner's own words with a reason:
  `prerelease.py waive --id B11 --reason "..."`. The other way is to build the perf harness first.
- **The version**, 2.3.0, and its notes (03_VERSION.md).
- **Warnings to read.** None stops the release:
  - W1: 4 older smoke checks (INSTALL-8, SKIN-24, DIAG-1, LOOK-10).
  - W2: 2 enhancements (#10, #11).
  - W3: the settings pages changed after the last screenshots.
  - W6: PM-044, already fixed.
  - W7: DC-1 and DC-2, already left by the owner.
- **Two test files to split or track, not a blocker.** tests/test_libka0s.lua (1046 lines) and tests/test_panels_page.lua
  (1173) are in their third release run in the 1000 to 1500 line band (automated-tests-§4), and PM-070 does not cover them.
  Recommendation: leave it for after this release; no player would notice, and a split would mean a new battery.

## A command

- Once the results and the B11 decision are in: `/dev-copilot:wow-pre-release PanelMaster`, which runs this checklist again.
- W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs after one yes.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then
  `/dev-copilot:wow-release-checklist after-bump commit` (step 7).
