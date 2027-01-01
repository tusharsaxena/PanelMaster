# PanelMaster: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

- Base: 2.2.0 (2.2.0-release)
- Proposed: **2.3.0**, minor. The owner confirms it; the attempt file holds no number of theirs.
- Set by 3e65bbc, dea827b, 736cac1 and d9186c9, each of which adds a setting.
- Not major: `proposal.flags` is empty, so no default key was removed. No panel field or slash verb was removed, and the
  schema stays at 3.

| Commit | Subject | Level | Reason |
|---|---|---|---|
| 5fdf5fa | PM-075: stop calling the unlock outline gold, which only Ka0s Default draws | patch | player files changed, nothing new named |
| b54424b | TS-1: check that a panel made or renamed while unlocked is outlined under its new name | patch | lowered from the helper's minor: tests and docs for the unlock view, no addon code |
| 2d99d24 | SB-SET: LibKa0s v1.152.0, and the Panels page's text boxes are plain again | patch | player files changed, nothing new named |
| 884b9a1 | README: name Tool window scale, and say unlocking overrides either visibility setting | patch | player files changed, nothing new named |
| fe92ade | Docs sync 2026-12-31: bring the docs up to the code and fix four stale comment citations | patch | reads as a fix, re-vendor or wording change |
| 41fb4db | TS-1 + TS-2: check the unlock view with a panel's own visibility and its own fade-out | patch | player files changed, nothing new named |
| f7b491b | DC-9: an unlock or lock of every panel is one log line | patch | player files changed, nothing new named |
| 972eee2 | DC-8: say when the skin picker is held, queued, shown or closed | patch | player files changed, nothing new named |
| e3a1305 | DC-7: log the refusals that only reached chat | patch | player files changed, nothing new named |
| 5fc412a | DC-6: name artwork that is not installed any more | patch | player files changed, nothing new named |
| 6c11270 | DC-4 + DC-5: say what became of an attached panel's target frame | patch | player files changed, nothing new named |
| 57a8c45 | DC-3: say in the repaint line why panels are hidden | patch | player files changed, nothing new named |
| 6cfa473 | DC-1 + DC-2: build nothing for a debug line while logging is off | patch | player files changed, nothing new named |
| 037a909 | SETTINGS D-8, D-11: the two text boxes left over state their default too | patch | player files changed, nothing new named |
| 736cac1 | SETTINGS D-3: the hover fade's two durations are the player's to set, per panel | minor | raised from the helper's patch: two new settings, the hover fade durations (settings/PanelEditorTabs.lua) |
| dea827b | SETTINGS D-2: a panel can be shown only in combat, or only out of it | minor | raised from the helper's patch: a new setting, Panel visibility (settings/PanelEditorTabs.lua) |
| d9186c9 | SETTINGS D-1, D-7 to D-12: the Panels page says its units, defaults and needs, and grays what does nothing | minor | raised from the helper's patch: a new row, Screen anchor point (settings/PanelEditorTabs.lua) |
| 96108a3 | SETTINGS D-5, D-6: Moving panels and New panels state their unit and default | patch | lowered from the helper's minor: labels, tooltips and graying only |
| 2f46ff6 | PM-044: list the fourth timer, and name the event list instead of a count | patch | player files changed, nothing new named |
| f699e92 | PM-070: peel the mouseover fade and the /pm profile suite, track the other large files | patch | player files changed, nothing new named |
| fda3c1a | PM-069: start the world-entry and combat-exit work a frame later | patch | player files changed, nothing new named |
| dfaf584 | SB-PM-02: the Panels page's text boxes store on Enter or Save and show whether they did | patch | player files changed, nothing new named |
| 38a6c55 | SB-PM-01: re-vendor LibKa0s v1.151.0 | patch | reads as a fix, re-vendor or wording change |
| a3a96c4 | R2-PM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| 3e65bbc | RV-PM: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds the `settings.toolScale` key and its row (defaults/Profile.lua) |
| 37c1c79 | Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 9d8400f | Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| 742ca7e | README: the artwork image follows the new showcase upload | patch | lowered from the helper's minor: the diff only swaps a README image link |
| 0a27511 | Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| f15e5af | Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

The other commits touch only paths `.pkgmeta` ignores and set no level.

## Release notes

Drafted by the chain's version step and passed through the de-AI pass there. They come from dea827b, 736cac1, d9186c9,
96108a3 with 037a909, and 3e65bbc.

- Added **Panel visibility** on Panels > General: show a panel always, only in combat or only out of combat<br>- With **Fade unless hovered** on, you can now set how long each panel takes to fade in and to fade out, up to 1 second each way<br>- Added a second anchor dropdown on Panels > Size and position, so you pick both the point of the panel and the point of the screen it is pinned to. The old **Screen anchor point** dropdown really changed the panel's own point<br>- Tooltips on the General and Panels pages now tell you each setting's default, and settings that would do nothing are grayed out<br>- Added **Tool window scale** on General > **Window**. It makes the debug console, its copy window and the skin picker larger or smaller, and leaves your panels alone

Perf sentence: none. All four suites ran in docs/automated-tests/20270101-023125/, perf included.
