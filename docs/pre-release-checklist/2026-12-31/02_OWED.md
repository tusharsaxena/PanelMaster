# PanelMaster: owed before the release, 2026-12-31

## The owner, in game

Both rows are best run after the accepted fixes are in, on the build that will ship.

- **INSTALL-10** (docs/smoke-tests.md:109, B7): log in and `/reload` with no Lua error, on Retail and on WoW Forever. The
  results there are from 2026-12-25, a day before the 2.2.0 tag, so each client needs a new dated one.
- **FADE-14** (docs/smoke-tests.md:504, B8): blank, new since 2.2.0. The tooltip of Tool window scale names the debug
  console, copy and skin picker windows, on both clients.

## The owner, a decision

34 questions are open in docs/pre-release-checklist/attempt.json. The first 33 hold the release as they stand: each of the
33 changes files or blocks, so it needs an answer, and accepted work has to be done.

### Block the release until the work is done (B18, and B4 and B15 wait for them)

- **DEBUG:unsafe:core/Database.lua:OnProfileReset** (core/Database.lua:165). DC-1: should Reset all settings stop copying and comparing every setting when debug logging is off?
  Recommendation: Yes. The standard allows no work for a log line while logging is off, and this blocks the release until it is fixed. A player would not notice the cost.
- **DEBUG:unsafe:core/Database.lua:RunMigrations** (core/Database.lua:259). DC-2: should nine debug texts be built only while logging is on?
  Recommendation: Yes. Small edits with no visible change; the rule makes it blocking.
- **DEBUG:missing:modules/Canvas.lua:RenderAll** (modules/Canvas.lua:1060). DC-3: should the repaint line say why panels are hidden?
  Recommendation: Yes. 'My panel vanished' cannot be answered from the log today, and no line is added.
- **DEBUG:missing:modules/PanelAttach.lua:Prepare** (modules/PanelAttach.lua:182). DC-4: should the log say when a panel attaches to its target frame, waits for it, is refused by the game, or hides with it?
  Recommendation: Yes. A panel can disappear with its target and leave no trace at all.

### Doc and README findings (B13, B16): yes, no or leave settles each

- **PM-071** (docs/ARCHITECTURE.md:319). Fix PM-071 (documentation-§3, a MUST graded Low; row 5 of docs/audits/2026-12-30/05_EXECUTION_PLAN.md): should the documentation map name docs/pre-release-checklist/ and stop saying the settings-rework store is written per run?
  Recommendation: Yes, two edits.
- **PM-044** (docs/performance.md:177). Fix PM-044 (documentation-§5, a MUST graded Low; row 4 of docs/audits/2026-12-30/05_EXECUTION_PLAN.md): should docs/performance.md list the fourth timer and six comments stop saying three events where there are four?
  Recommendation: Yes, words only.
- **PM-059** (docs/ARCHITECTURE.md:23). Fix PM-059 (documentation-§6, a SHOULD graded Low; row 6 of docs/audits/2026-12-30/05_EXECUTION_PLAN.md): should docs/ARCHITECTURE.md cite the unlock code by function name instead of a line number?
  Recommendation: Yes, one citation.
- **DOCS:tests/test_lintconfig.lua:OptionsSetup-212-filter** (tests/test_lintconfig.lua:29). Should the comment in tests/test_lintconfig.lua name the settings function that carries the one lint exception instead of a line number that has moved?
  Recommendation: Yes. Line 231 is now unrelated code; the exception sits on rowsForPage at line 274. Comment only.
- **DOCS:tests/test_surface_parity.lua:DebugLogSetup-instance** (tests/test_surface_parity.lua:110). Should the comment in tests/test_surface_parity.lua name where the debug console is built instead of a line number that has moved?
  Recommendation: Yes. The instance is built at line 142 today. Comment only.
- **DOCS:tests/test_envsetup.lua:Namespace-version** (tests/test_envsetup.lua:13). Should two test comments stop saying the version written into the addon's code is 1.0.0, when it is 2.2.0 and changes at every release?
  Recommendation: Yes, both, naming the constant and no number. Comments only.
- **DOCS:core/DebugLogSetup.lua:DebugBuild-call-sites** (core/DebugLogSetup.lua:244). Should the comment above NS.DebugBuild stop saying it is used in 14 places, when it is used in 4?
  Recommendation: Yes, drop the count so it cannot go stale again. Comment only.
- **README:Tool window scale never named** (README.md:112). Should the README say that General > Window can resize the addon's own windows, with one sentence about Tool window scale?
  Recommendation: Yes. It is new in this release, and the sub-section stays well under its word limit.

### Other changes: yes, no or leave settles each

- **PM-069** (core/PanelMaster.lua:124). Fix PM-069 (performance-§13, a MUST graded Low; row 2 of docs/audits/2026-12-30/05_EXECUTION_PLAN.md): should the repaint after a loading screen, the unlock replayed after combat and the skin picker held by combat each start a frame later instead of in the loading-screen or combat-end frame?
  Recommendation: Yes, move all three. The delay is one frame and the panels still arrive in one repaint. No hitch is measured today, so it can also wait. Smoke row FRAME-39 needs a re-run.
- **PM-070** (docs/automated-tests/RESULTS.md:172). Fix PM-070 (automated-tests-§4, a MUST graded Low; row 3 of docs/audits/2026-12-30/05_EXECUTION_PLAN.md): should the five large files accepted for three or more releases in a row be split or tracked under this id?
  Recommendation: Yes. No behavior change; Canvas.lua is 3 lines from its own trigger. The three tracked rows alone would be the smaller first step.
- **PM-072** (tests/test_disabled.lua:347). Fix PM-072 (slash-commands-§7, a MUST graded Low; row 1 of docs/audits/2026-12-30/05_EXECUTION_PLAN.md): should the disabled-state test fire all four game events the addon registers, not three?
  Recommendation: Yes. The addon already behaves; this closes the gap in the proof.
- **SETTINGS:gap:settings/PanelEditorTabs.lua:relPoint** (settings/PanelEditorTabs.lua:615). Should Panels > Size and position offer both anchor points, the panel's own and the screen's, instead of one dropdown whose name describes the other one?
  Recommendation: Yes. The label is wrong today, and the setting it promises cannot be reached from the page.
- **SETTINGS:gap:modules/Canvas.lua:panel-visibility** (modules/Canvas.lua:202). Should each panel get its own visibility choice: Always, Only in combat or Only out of combat?
  Recommendation: Yes. It is the per-panel form the standard describes, and nothing changes until someone picks it.
- **SETTINGS:gap:modules/Canvas.lua:hover-fade-durations** (core/Constants.lua:163). Should each panel get two sliders for how fast it fades in under the cursor and out again?
  Recommendation: Yes. It is a small addition beside the switch it belongs to. It is the least needed of the three new settings.
- **SETTINGS:gap:docs/settings-panel.md:fixed-by-design** (docs/settings-panel.md:1). Should the seventeen values that stay fixed be written down, each with its reason, in a Fixed by design section of docs/settings-panel.md?
  Recommendation: Yes, all seventeen. Any row you would rather have as a setting can be named in the answer.
- **SETTINGS:words:General/Moving panels** (settings/Schema.lua:91). Should the labels, tooltips and graying on General > Moving panels be corrected?
  Recommendation: Yes.
- **SETTINGS:words:General/New panels** (settings/Schema.lua:130). Should the labels, tooltips and graying on General > New panels be corrected?
  Recommendation: Yes.
- **SETTINGS:words:Panels/General** (settings/PanelEditorTabs.lua:537). Should the labels, tooltips and graying on Panels > General be corrected?
  Recommendation: Yes.
- **SETTINGS:words:Panels/Size and position** (settings/PanelEditorTabs.lua:588). Should the labels, tooltips and graying on Panels > Size and position be corrected?
  Recommendation: Yes. Four main sliders have no tooltip at all.
- **SETTINGS:words:Panels/Background and border** (settings/PanelEditorTabs.lua:686). Should the labels, tooltips and graying on Panels > Background and border be corrected?
  Recommendation: Yes.
- **SETTINGS:words:Panels/Accent bar** (settings/PanelEditorTabs.lua:710). Should the labels, tooltips and graying on Panels > Accent bar be corrected?
  Recommendation: Yes.
- **SETTINGS:words:Panels/Artwork** (settings/PanelEditorTabs.lua:811). Should the labels, tooltips and graying on Panels > Artwork be corrected?
  Recommendation: Yes.
- **SETTINGS:words:Panels/Label** (settings/PanelEditorLabel.lua:81). Should the labels, tooltips and graying on Panels > Label be corrected?
  Recommendation: Yes.
- **DEBUG:missing:diagnostics:panels** (modules/Diagnostics.lua:227). DC-5: should the diagnostics report say whether an attached panel's target is showing?
  Recommendation: Yes. Today the report looks like a drawing bug when the target is only hidden.
- **DEBUG:missing:modules/Artwork.lua:resolve** (modules/Artwork.lua:624). DC-6: should the log name artwork that is not installed any more?
  Recommendation: Yes. It matches the texture line. The report already says it, so it can also wait.
- **DEBUG:missing:settings/Slash.lua:CliNew** (settings/Slash.lua:195). DC-7: should refusals that only reach chat also reach the log?
  Recommendation: Yes. A pasted log does not carry the chat window.
- **DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker** (core/SkinSetup.lua:405). DC-8: should the log say when the first-run skin picker is held by combat, shown, queued or closed?
  Recommendation: Yes. It explains the unlock and lock lines that follow a profile change.
- **DEBUG:noise:modules/Unlock.lua:SetUnlocked** (modules/Unlock.lua:484). DC-9: should an unlock or lock be one log line instead of two?
  Recommendation: Yes. It takes 20 of the 155 lines of the measured session and loses nothing.
- **DEBUG:missing:modules/Canvas.lua:Preview** (modules/Canvas.lua:995). DC-10: should five flows be written down in docs/debug.md as left untraced on purpose?
  Recommendation: Yes. A line for any of them would be noise, and the list keeps them from being raised again.

### Holds nothing

- **SETTINGS:words:General/Master controls** (libs/LibKa0s/OptionsComposeMaster.lua:149). Should the Minimap button tooltip be reported on LibKa0s, because it does not say the setting is shared by every profile?
  Recommendation: Yes. The library writes these words, so one fix there reaches every addon.

### Also

- The version, 2.3.0, and its notes (03_VERSION.md).
- Warnings to read: W1 (4 older smoke checks: INSTALL-8, SKIN-24, DIAG-1, LOOK-10), W2 (2 enhancements), W3 (screenshots),
  W6 (PM-044, PM-069, PM-070, PM-071, PM-072), W7 (DC-5 to DC-10). None stops the release by itself.

## A command

- The answers above, the four debug rows and everything accepted, then the 2.3.0 battery and this checklist:
  `/dev-copilot:wow-pre-release PanelMaster`. It runs `/dev-copilot:wow-debug-coverage fix`, `/dev-copilot:wow-apply-fixes`,
  `/dev-copilot:sync-docs`, `/dev-copilot:wow-readme apply` (README.md:112) and
  `/dev-copilot:wow-automated-tests release=2.3.0 commit` in its own order.
- W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs after one yes.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then
  `/dev-copilot:wow-release-checklist after-bump commit` (step 7).
