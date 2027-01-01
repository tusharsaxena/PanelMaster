# Panel Master: debug coverage, inventory, 2026-12-30

- **Standard:** v2.153.1
- **Evaluated:** dd54b76991a398cdca51092b35585c7c3c21660b
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`), one codebase with no client branching. Everything was
  measured under both kit profiles.
- **LibKa0s:** v1.150.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (2a41941c).

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data, migration, leftover sample panels, the art pack scan, the first paint | `core/PanelMaster.lua:29`, `:80`, `:120`, `core/Database.lua:248`, `:43`, `modules/SunnArt.lua:444` | main |
| F2 | Turned off and on, by the switch or by a profile | `core/LifecycleSetup.lua:106`, `:156` | main |
| F3 | A panel drawn: shown, or hidden and why (its own switch, General visibility, the master switch, the stand-down, its target) | `modules/Canvas.lua:189`, `:919`, `:1049`, `:1116` | main |
| F4 | A panel attached to another frame: found, not found, a loop, refused by the client, hidden with it | `modules/PanelAttach.lua:93`, `:131`, `:148`, `:182`, `:207` | main |
| F5 | Panels made, renamed, deleted, reset, copied, fitted, moved back on screen; each refusal | `modules/Registry.lua:480-1052` | main |
| F6 | One field of a panel written, or refused | `modules/Registry.lua:849` | main |
| F7 | Settings changes | `settings/Schema.lua:599` | main |
| F8 | The profile switched, copied, reset | `core/Database.lua:88` | main |
| F9 | Settings pages and tabs opened | `settings/Panel.lua:451`, `settings/PanelEditor.lua:546` | main |
| F10 | Unlock and lock: applied, held by combat, flushed, dropped | `modules/Unlock.lua:205`, `:457`, `:516`, `:532`, `:547`, `:570` | main |
| F11 | A drag: moved, or refused on an attached panel | `modules/Unlock.lua:373` | minor |
| F12 | What a panel is drawn with: a texture, a font or artwork that is not there | `core/Compat.lua:257`, `:276`, `modules/Artwork.lua:624` | minor |
| F13 | Combat and loading screens | `core/PanelMaster.lua:120`, `:149`, `:165`, `modules/Canvas.lua:1144` | main |
| F14 | The mouseover fade | `modules/Canvas.lua:722` | minor |
| F15 | The frame picker | `modules/PanelAttach.lua:241` | minor |
| F16 | The first-run skin picker: due, held by combat, shown, queued, closed | `core/SkinSetup.lua:405`, `:471` | minor |
| F17 | A popup under an unlocked panel | `modules/Unlock.lua:351`, `:361` | minor |
| F18 | Errors a `pcall` of the addon caught | `settings/Panel.lua:214`, `core/Compat.lua:326` | minor |
| F19 | Commands refused before they reach a panel | `settings/Slash.lua:193-430` | minor |

There is no simulator. Unlock mode is the addon's test mode, and `[Set] state.locked` says when it is on.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:259` | from and to version, records touched | once, when it ran |
| `[Preview]` | `core/Database.lua:56` | leftover sample panels removed | once, when there were some |
| `[Profile]` | `core/Database.lua:126` | switched, with the panel count | an event |
| `[Set]` | `core/Database.lua:131`, `:165`, `:167` | profile copied, reset | an event |
| `[Canvas]` | `core/PanelMaster.lua:123` | a loading screen, ahead of its repaint | an event |
| `[Canvas]` | `modules/Canvas.lua:1060`, `:1110` | a full repaint: panels, and how many are shown | one per repaint |
| `[Canvas]` | `modules/Canvas.lua:1149` | combat, only when the visibility setting depends on it | an edge |
| `[Canvas]` | `core/Compat.lua:267`, `:283`, `:332` | a texture or a font that is missing, a failed cursor test | once per name or error |
| `[Events]` | `core/LifecycleSetup.lua:163` | an event the client refused | an error |
| `[Panel]` | `modules/Registry.lua:42`, `:518`, `:543`, `:711`, `:736`, `:875` | made, deleted, renamed, and each refusal with its reason | an event |
| `[Panel]` | `settings/Panel.lua:217` | a page function that raised | once per error |
| `[Unlock]` | `modules/Unlock.lua:211`, `:219`, `:354`, `:365`, `:462`, `:482`, `:484`, `:523`, `:535`, `:564`, `:600`, `core/SkinSetup.lua:314` | applied, held, flushed, dropped, popups | an event |
| `[Artwork]` | `modules/SunnArt.lua:466` | art packs found | once, when logging starts |

Written by the library, through the sink the addon hands it: `[Set]` from the write seam (`settings/Schema.lua:601`),
`[Cmd]` (`settings/Slash.lua:815`), `[Cfg]` (`settings/OptionsSetup.lua:230`), `[Launcher]`
(`core/LauncherSetup.lua:225`, `:230`), `[Lifecycle]` (`core/LifecycleSetup.lua:266`), `[TIMING]`
(`core/StepperSetup.lua:36`, `settings/Panel.lua:455`, `settings/PanelEditor.lua:551`, `:615`, `:866`), and the `[Init]`
summary (`core/DebugLogSetup.lua:176`).

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `state` | schema, profile, enabled, stood down, the holds, test mode |
| `master` | the master switches, unlock options, panels unlocked on their own |
| `unlock queue` | what combat holds |
| `settings` | what differs from the defaults |
| `screen` | size and scale |
| `panels` | each panel: identity, what differs from a new one, the frame against the record, position, target, textures, artwork |
| `frames` | in use, pooled, orphaned |
| `mouseover` | panels tracked, the ticker |
| `artwork` | catalog rows, art packs |
| `events` | events the client refused |
| `timing` | the library's timed opens |
