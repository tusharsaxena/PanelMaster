# PanelMaster: version proposal, 2026-12-31

- Base: 2.2.0 (2.2.0-release)
- Proposed: **2.3.0**, minor. The owner confirms it; the attempt file holds no number of theirs.
- Set by 3e65bbc alone. `proposal.flags` is empty: no default key was removed. The schema stays at 3, so nothing reaches
  major.

| Commit | Subject | Level | Reason |
|---|---|---|---|
| a3a96c4 | R2-PM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| 3e65bbc | RV-PM: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds the `settings.toolScale` key and its row, a new setting (defaults/Profile.lua:76) |
| 37c1c79 | Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 9d8400f | Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| 742ca7e | README: the artwork image follows the new showcase upload | patch | lowered from the helper's minor: the diff only swaps a README image link |
| 0a27511 | Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| f15e5af | Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

The other commits touch only paths `.pkgmeta` ignores and set no level.

## Release notes

This command's words, drafted by the chain's version step and passed through the de-AI pass there. Both highlights come
from 3e65bbc.

- Added **Tool window scale** on General > **Window**. It makes the debug console, its copy window and the skin picker larger or smaller, from 0.5 to 2, and leaves your panels alone<br>- Hovering a setting such as **Fade-in duration (s)**, **Border style** or **Bar texture** now tells you its default

Two highlights and not three: the range holds only two changes a player can see. The notes have to be drafted again if
the owner accepts changes players would see, such as the second anchor point, visibility per panel or the hover fade
durations. The level would still be minor.

Perf sentence: none now. The addon ships tests/perf.lua, so the battery runs all four suites; the recorded run decides.
