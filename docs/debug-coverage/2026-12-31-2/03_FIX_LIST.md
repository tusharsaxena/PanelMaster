# Panel Master: debug coverage, fix list, 2026-12-31, second run

Two rows, and neither blocks a release. Both are older than the change that caused this run, and the two bundles before
this one missed them. Both are for both clients. The newest audit (`docs/audits/2026-12-31-2/`) lists no debug row.

| Row | Stable id | Kind | Flow | Where | Rule | Blocks |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/PanelLabel.lua:Apply` | missing | F12, minor | `modules/PanelLabel.lua:127` | debug-logging-§8 | No |
| DC-2 | `DEBUG:missing:modules/Registry.lua:refuse` | missing | F4, F5 | `modules/Registry.lua:731`, `:738`, `:843`, `:845`, `:879` | debug-logging-§8 | No |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | A label font that is installed by name, but whose file the client will not load, is replaced by the client's own face with no line. Played: `[Set] panel.labelFont = BadFont on 'Chat'`, then nothing | `[Canvas] font 'BadFont' refused by the client: drawn in the default face` | once per name, through `NS.DebugOnce`; no line in the measured session | `SetFont` answers false: one line after ten repaints, none when it answers true or nothing, none with logging off |
| DC-2 | Five refusals of a named panel do not name it: `[Panel] rename refused: a panel named 'Chat' already exists`, `[Panel] fit refused: this panel draws no artwork to fit to`, `[Panel] set refused: a panel cannot be attached to itself` | The line names the panel, as a refused field already does: `[Panel] rename 'Bars' refused: a panel named 'Chat' already exists`, `[Panel] set 'Bars'.attachTo refused: a panel cannot be attached to itself`. The chat text stays as it is | the same lines as today, no line more | each of the five played: one line, with the panel's name; no text built with logging off |

Why neither blocks: DC-1 is a rare branch of a side flow. In DC-2 the main flows do have a line, and it gives the reason;
only the panel's name is missing, and with one or two panels it can be guessed.

The recommendation for both is to leave them for the next debug change. They are small, and a player would not notice either.

## For LibKa0s

Nothing.

## Side findings

- **The one-time skin notice can be lost to a fight.** Carried over from the bundle before this one and still there:
  `NS.MaybeShowSkinPicker` (`core/SkinSetup.lua:505`) lets the notice arm its retry in combat, then the first-run start calls
  `NS.HideSkinPicker` (`core/SkinSetup.lua:417`), which cancels that retry on a profile that has already seen the picker. Played
  again under both clients: one timer armed, then canceled, no line written and nothing recorded. The notice waits for the
  next login or profile switch outside combat. This is a bug and not debug work; its own `picker held: in combat` line belongs
  with the fix.
- The other side finding of that bundle, a count of call sites in a comment of `core/DebugLogSetup.lua`, is fixed.
