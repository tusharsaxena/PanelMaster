# Panel Master: debug coverage, fix list, 2026-12-31

Nothing to fix.

The ten rows of 2026-12-30 are built, and the walk over the code that changed since then found no main flow without a trace,
no unsafe line and no noise. The audit of 2026-12-31 lists no debug row.

## For LibKa0s

Nothing.

## Side findings

- **The one-time skin notice can be lost to a fight.** `NS.MaybeShowSkinPicker` (`core/SkinSetup.lua:505`) asks the notice
  first. In combat the notice arms a timer that asks again later. On a profile that has already seen the picker, the call then
  goes on to the first-run start, which closes any picker with `NS.HideSkinPicker`, and that cancels the timer just armed.
  Played headless: one timer armed, one canceled, and nothing shown or recorded when the fight ended. So the notice waits for
  the next login or profile switch outside combat. No line says so either. Once the timer survives, the notice deserves
  its own `picker held: in combat`.
- `core/DebugLogSetup.lua:246` still counts call sites in a comment (14). A comment without the number would not go stale.
