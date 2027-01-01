# Panel Master: debug coverage, inventory, 2026-12-31, second run

- **Standard:** v2.154.0
- **Evaluated:** 86f5627cabab764a56fb80085445a9e7c19235ce
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`), one codebase with no client branching. Everything was
  measured under both kit profiles.
- **LibKa0s:** v1.152.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (e0d5927b).

This run follows the change to LibKa0s v1.152.0 and its text boxes (2d99d24). What changed in Lua since the bundle before
this one: the settings boxes are AceGUI's own again (`settings/PanelEditor.lua`, `settings/PanelEditorAttach.lua`,
`settings/PanelEditorLabel.lua`, `settings/PanelEditorTabs.lua`), a profile change has no unsaved text left to drop
(`core/Database.lua`), and two library files went back to their older text. No debug line came or went. The standard's
`debug-logging` section reads as it did at v2.153.1.

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data, migration, leftover sample panels, the art pack scan, the first paint | `core/PanelMaster.lua:29`, `:80`, `:127`, `core/Database.lua:264`, `:56`, `modules/SunnArt.lua:466` | main |
| F2 | Turned off and on, by the switch or by a profile | `core/LifecycleSetup.lua:136`, `:188` | main |
| F3 | A panel drawn: shown, or hidden and why (its own switch, its own visibility, General visibility, the master switch, the stand-down, its target) | `modules/Canvas.lua:190`, `:763`, `:962`, `:1031` | main |
| F4 | A panel attached to another frame: found, not found, a loop, refused by the client, hidden with it | `modules/PanelAttach.lua:93`, `:136`, `:153`, `:187`, `:212`, `:247` | main |
| F5 | Panels made, renamed, deleted, reset, copied, fitted, moved back on screen; each refusal | `modules/Registry.lua:42`, `:525`, `:550`, `:719`, `:748` | main |
| F6 | One field of a panel written, or refused | `modules/Registry.lua:887` | main |
| F7 | Settings changes, the text boxes among them | `settings/Schema.lua:610` | main |
| F8 | The profile switched, copied, reset | `core/Database.lua:126`, `:131`, `:170` | main |
| F9 | Settings pages and tabs opened | `settings/Panel.lua:529`, `settings/PanelEditor.lua` | main |
| F10 | Unlock and lock: applied, held by combat, flushed, dropped | `modules/Unlock.lua:205`, `:458`, `:517`, `:533`, `:548`, `:571` | main |
| F11 | A drag: moved, or refused on an attached panel | `modules/Unlock.lua:373` | minor |
| F12 | What a panel is drawn with: a texture, a font or artwork that is not there; a font the client will not load | `core/Compat.lua:267`, `:283`, `modules/Artwork.lua:662`, `modules/PanelLabel.lua:127` | minor |
| F13 | Combat and loading screens, with the work moved to the next frame | `core/PanelMaster.lua:127`, `:163`, `:179`, `modules/Canvas.lua:1077` | main |
| F14 | The mouseover fade | `modules/CanvasMouseover.lua` | minor |
| F15 | The frame picker | `modules/PanelAttach.lua:278` | minor |
| F16 | The skin picker: due, held by combat, shown, queued, closed | `core/SkinSetup.lua:432`, `:492`, `:505`, `:517` | minor |
| F17 | A popup under an unlocked panel | `modules/Unlock.lua:351`, `:361` | minor |
| F18 | Errors a `pcall` of the addon caught | `settings/Panel.lua:217`, `core/Compat.lua:332` | minor |
| F19 | Commands refused before they reach a panel | `settings/Slash.lua:199` | minor |

There is no simulator. Unlock mode is the addon's test mode, and `[Set] state.locked` says when it is on.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:264` | from and to version, records touched | once, when it ran |
| `[Preview]` | `core/Database.lua:56` | leftover sample panels removed | once, when there were some |
| `[Profile]` | `core/Database.lua:126` | switched, with the panel count | an event |
| `[Set]` | `core/Database.lua:131`, `:170`, `:172` | profile copied, reset | an event |
| `[Canvas]` | `core/PanelMaster.lua:130` | a loading screen, ahead of its repaint | an event |
| `[Canvas]` | `modules/Canvas.lua:973`, `:1024` | a full repaint: panels, how many are shown, and why the others are hidden | one per repaint |
| `[Canvas]` | `modules/Canvas.lua:1083`, `:1090` | combat, only when a visibility rule depends on it: all panels, or those with their own rule | an edge |
| `[Canvas]` | `core/Compat.lua:267`, `:283`, `:332`, `modules/Artwork.lua:662`, `:664` | a texture, a font or artwork that is missing, a failed cursor test | once per name or error |
| `[Attach]` | `modules/PanelAttach.lua:253`, `:256`, `:259` | attached, waiting and why, hidden with the target | on change; the hide once per panel and target |
| `[Attach]` | `modules/PanelAttach.lua:294`, `:298` | a frame pick canceled or not started | an event |
| `[Events]` | `core/LifecycleSetup.lua:195` | an event the client refused | an error |
| `[Panel]` | `modules/Registry.lua:42`, `:525`, `:550`, `:719`, `:722`, `:748`, `:887` | made, deleted, renamed, and each refusal with its reason | an event |
| `[Panel]` | `settings/Panel.lua:217` | a page function that raised | once per error |
| `[Unlock]` | `modules/Unlock.lua:211`, `:219`, `:354`, `:365`, `:392`, `:463`, `:485`, `:524`, `:536`, `:565`, `:601`, `core/SkinSetup.lua:340` | held, flushed, dropped, one panel, popups, a drag refused | an event |
| `[Skin]` | `core/SkinSetup.lua:296`, `:304`, `:317`, `:449` | the skin picker shown and why, queued, closed, held | an event |
| `[Cmd]` | `settings/Slash.lua:199` | one of the addon's own commands typed without what it needs | an event |
| `[Cfg]` | `settings/Panel.lua:542` | no settings page on this client | an event |
| `[Artwork]` | `modules/SunnArt.lua:466` | art packs found | once, when logging starts |

Written by the library, through the sink the addon hands it: `[Set]` from the write seam (`settings/Schema.lua:610`),
`[Cmd]` (`settings/Slash.lua:823`), `[Cfg]` (`settings/OptionsSetup.lua:230`), `[Launcher]`
(`core/LauncherSetup.lua:225`, `:230`), `[Lifecycle]` (`core/LifecycleSetup.lua:298`), `[TIMING]`
(`core/StepperSetup.lua:37`), and the `[Init]` summary (`core/DebugLogSetup.lua`).

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `state` | schema, profile, enabled, stood down, the holds, test mode |
| `master` | the master switches, unlock options, panels unlocked on their own |
| `unlock queue` | what combat holds |
| `settings` | what differs from the defaults |
| `screen` | size and scale |
| `panels` | each panel: identity, what differs from a new one, the frame against the record, position, target and whether it is showing, textures, artwork |
| `frames` | in use, pooled, orphaned |
| `mouseover` | panels tracked, the ticker |
| `artwork` | catalog rows, art packs |
| `events` | events the client refused |
| `timing` | the library's timed opens |
