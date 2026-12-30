# Panel Master: debug coverage, plan, 2026-12-30

Status: building

## The rulings

2026-12-31, by the owner: "yes, as recommended" to all ten, DC-1 to DC-10. The answers are in
`docs/pre-release-checklist/attempt.json`, under the `debug` step, with these ids.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:core/Database.lua:OnProfileReset` | yes | | | | |
| DC-2 | `DEBUG:unsafe:core/Database.lua:RunMigrations` | yes | | | | |
| DC-3 | `DEBUG:missing:modules/Canvas.lua:RenderAll` | yes | | | | |
| DC-4 | `DEBUG:missing:modules/PanelAttach.lua:Prepare` | yes | | | | |
| DC-5 | `DEBUG:missing:diagnostics:panels` | no | | | | |
| DC-6 | `DEBUG:missing:modules/Artwork.lua:resolve` | no | | | | |
| DC-7 | `DEBUG:missing:settings/Slash.lua:CliNew` | no | | | | |
| DC-8 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | no | | | | |
| DC-9 | `DEBUG:noise:modules/Unlock.lua:SetUnlocked` | no | | | | |
| DC-10 | `DEBUG:missing:modules/Canvas.lua:Preview` | no | | | | |

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 155 | |
| Lines in a steady state of 100 passes | 0 | |
| Lines in the diagnostics report, two panels | 61 | |
