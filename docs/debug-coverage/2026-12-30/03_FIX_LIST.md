# Panel Master: debug coverage, fix list, 2026-12-30

Ten rows, four of them blocking. Every row is for both clients. No row is in the newest audit (`docs/audits/2026-12-30`),
and no earlier bundle exists. "On change" goes through the console's change gate, so a repeat of the same line is not
written.

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:core/Database.lua:OnProfileReset` | F8 | `core/Database.lua:165`, `settings/Slash.lua:50`, `settings/Schema.lua:950`, `:966` | debug-logging-§4 |
| DC-2 | `DEBUG:unsafe:core/Database.lua:RunMigrations` | F1, F5, F6, F8, F10, F12, F16, F18 | `core/Database.lua:259`, `:131`, `modules/Registry.lua:597`, `:643`, `:875`, `modules/Unlock.lua:535`, `core/Compat.lua:283`, `core/SkinSetup.lua:314`, `settings/Panel.lua:217` | debug-logging-§4 |
| DC-3 | `DEBUG:missing:modules/Canvas.lua:RenderAll` | F3 | `modules/Canvas.lua:1036`, `:1060`, `:1110` | debug-logging-§8 |
| DC-4 | `DEBUG:missing:modules/PanelAttach.lua:Prepare` | F4 | `modules/PanelAttach.lua:93`, `:131`, `:148`, `:182`, `:207` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | *Reset all settings* copies every setting and compares them all again, only to count the rows for one log line, with logging off too | Both happen only while logging is on. The line does not change: `[Set] reset profile 'Default' to defaults (3 rows)` | one reset | logging off: no copy is taken and nothing is compared, and the reset is still logged once when it raises with logging on |
| DC-2 | One migration summary and two act names are put together, and six values are turned to text, before the debug check | The values are passed as they are, since the console turns them to text itself and safely. The summary and the act names are built only while logging is on. The lines do not change | as today | logging off: no text is built on a debug call's own lines, nor for the act names |
| DC-3 | `[Canvas] rendered 4 panels, 1 shown` | `[Canvas] rendered 4 panels, 1 shown; hidden: 1 switched off, 1 by visibility 'inCombat', 1 with its target`, or `; hidden: 4, stood down`. The end is added only when something is hidden | the same line as today | each reason played alone and together; with every panel shown the line stays as it is |
| DC-4 | Nothing. The one line is the name being written | `[Attach] 'Chat' attached to ChatFrame1`, `[Attach] 'Chat' waits for DetailsBaseFrame1: no such frame yet`, `[Attach] 'Chat' waits for SomeFrame: the client refused the anchor`, `[Attach] 'Chat' hidden with ChatFrame1 (later hides not logged)` | on change per panel, read after the repaint has settled; the hide once per panel and target while logging is on, so a target that comes and goes cannot flood the console | each end played; 100 hides and shows, and 100 loads of other addons, write nothing more; logging off builds no key and no text |

Notes on the four:

- **DC-1.** `settings/Slash.lua:52` also uses the copy as its sign that the reset was logged. That sign has to survive when no
  copy is taken. The Profiles page's own reset already logs with no count.
- **DC-2.** All nine places were found by reading. Four of them (`core/Database.lua:131`, `:259`, `modules/Registry.lua:875`,
  `modules/Unlock.lua:535`) also show in the count of `02_COVERAGE.md`. The count cannot see the other five. A person would not notice the cost. The rule has no smaller size.
- **DC-3.** The show decision folds three switches into one answer in `Canvas.BuildSpec`. The reasons can be worked out again
  behind the debug check from the record and the settings, so the paint itself does not change.
- **DC-4.** The names of frames are logged, never their size or place, which can be secret on Retail.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-5 | `DEBUG:missing:diagnostics:panels` | F4 | `modules/Diagnostics.lua:227`, `:243` | debug-logging-§14 |
| DC-6 | `DEBUG:missing:modules/Artwork.lua:resolve` | F12 | `modules/Artwork.lua:624`, `modules/Canvas.lua:504` | debug-logging-§8 |
| DC-7 | `DEBUG:missing:settings/Slash.lua:CliNew` | F5, F9, F11, F15, F19 | `settings/Slash.lua:195`, `:204`, `:219`, `:333`, `modules/Unlock.lua:387`, `modules/PanelAttach.lua:241`, `:263`, `settings/Panel.lua:541`, `modules/Registry.lua:711` | debug-logging-§8 |
| DC-8 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | F16 | `core/SkinSetup.lua:405`, `:471` | debug-logging-§8 |
| DC-9 | `DEBUG:noise:modules/Unlock.lua:SetUnlocked` | F10 | `modules/Unlock.lua:484` | debug-logging-§10 |
| DC-10 | `DEBUG:missing:modules/Canvas.lua:Preview` | F3, F4, F14, F17 | `modules/Canvas.lua:722`, `:903`, `:995`, `modules/PanelAttach.lua:148` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-5 | `renderer: frame=yes shown=false want=true attached (size follows the target)`, and no word on why | The target line says it: `attach: ChatFrame1 found=yes target shown=NO attached=yes pad L0 R0 T0 B0`. A read the client refuses prints `unknown` | in the report; no line more | a hidden target, a shown one and a secret answer |
| DC-6 | Nothing | `[Canvas] artwork 'sunn-blackrock-bar' not found: drawn without it`, `[Canvas] custom artwork has no path: drawn without it` | once per name | ten repaints are one line; the report alone writes none |
| DC-7 | Chat only, or nothing | `[Cmd] refused rename: usage`, `[Unlock] drag of 'Chat' refused: attached to ChatFrame1`, `[Attach] frame pick not started: not available`, `[Attach] frame pick canceled`, `[Cfg] open refused: no settings page on this client`, `[Panel] delete all: no panels` | per event | each played; one line each |
| DC-8 | Nothing | `[Skin] picker held: in combat`, `[Skin] picker shown (first run)`, `[Skin] picker queued behind another addon's`, `[Skin] picker closed` | per event, a few each session at most | each played with the picker replaced by a recorder |
| DC-9 | `[Unlock] panels unlocked` and `[Set] state.locked = false` for one act | The `[Set]` line alone. The lines that say more stay: held, dropped, flushed, locked for combat, one panel | takes 20 of the 155 lines of the measured session | one act, one line; the flush and drop lines are still there |
| DC-10 | These flows have no line, and `docs/debug.md` does not list them as left out | The five flows below stand in `docs/debug.md` under `## Not traced on purpose`, with their reasons and the date | never | none; words only |

### Better left untraced (DC-10)

| Flow | Why |
|---|---|
| The mouseover fade, in and out | It moves with the cursor all day. The report gives the live and the wanted opacity of each panel. |
| A repaint of one panel | The `[Set]` line that caused it stands right before it. |
| The live preview while a slider in the panel editor is dragged | It stores nothing. The write on release has its line. |
| A target that changes size | The client moves the panel by itself. |
| A confirmation the player declines | Nothing happened, and the accepted one has its line. |

## What the fixes would add

DC-3 and DC-5 make lines longer and add none. In the measured session DC-4 and DC-6 to DC-8 would add about fifteen lines, by
count of the steps that end in nothing today, and DC-9 takes 20 away. The steady state stays at 0.

## For LibKa0s

Nothing.

## Side findings

- `docs/debug.md:264` says that dragging a slider on the General page writes one `[Set]` line per step. The library writes on
  release (`libs/LibKa0s/OptionsWidgets.lua:837`), and this addon does not ask for live writes
  (`settings/OptionsSetup.lua:352`). The sentence is out of date. It is one for the docs step.
- `core/DebugLogSetup.lua:244` counts call sites in a comment (14). It is one for the docs step: a comment without the number
  would not go stale.
