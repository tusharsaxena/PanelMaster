# 04 — Technical design (2026-12-08)

How to close every root in `02_DEVIATIONS.md`. One code change (PM-056 with its test, PM-056a); the
rest are documents. Nothing here touches `libs/` or `tests/_kit/`.

## PM-056 / PM-056a — a cancelable notice retry

**Files:** `core/SkinSetup.lua`, `tests/test_disabled.lua` (or a new case in `tests/test_skin_unlock.lua`
if that suite already owns notice fixtures).

**Shape.** Replace the bare `C_Timer.After` in `NS.MaybeShowSkinNotice` with a handle the stand-down can
reach:

```lua
local noticeTimer            -- AceTimer handle, nil when nothing is armed

local function dropNoticeTimer()
  if noticeTimer and NS.addon and NS.addon.CancelTimer then NS.addon:CancelTimer(noticeTimer) end
  noticeTimer = nil
  noticeWaiting = false
end
```

and in the combat branch, `noticeTimer = NS.addon:ScheduleTimer(function() noticeTimer = nil;
noticeWaiting = false; NS.MaybeShowSkinNotice() end, NOTICE_RETRY)`, guarded on `NS.addon.ScheduleTimer`
the way `NS.ArmSkinPicker` already is. Call `dropNoticeTimer()` from `NS.HideSkinPicker` beside
`dropPickerTimer()`, so the existing stand-down line (`core/LifecycleSetup.lua:114`) covers it and no
second teardown path appears (anti-pattern #85). AceTimer is preferred to `C_Timer.NewTimer` because it is the shape `NS.ArmSkinPicker` already uses
and step 4's `#mocks.__timers()` reads it; confirm the new case goes red before the fix either way.

**Ordering constraint.** `noticeWaiting`/`NOTICE_RETRY` are declared after `NS.HideSkinPicker`; move
the notice block's locals above `NS.HideSkinPicker` (or forward-declare `dropNoticeTimer`) so the
upvalue resolves.

**Test (write first, watch it fail on today's code).** Seed the notice as unseen, make
`InCombatLockdown` answer true, call `NS.MaybeShowSkinNotice()` (answers `nil, "combat"`), assert one
armed timer, then `S:Set(ENABLED, false)` and assert `#mocks.__timers() == 0`. Then set the library's
claim (`lib.__noticeClaimed = lib.SKIN_NOTICE_VERSION`) and advance the clock past 5 s: the
SavedVariables fingerprint is unchanged. Comment `-- red under: arm the retry with C_Timer.After again`.

**Risk.** Low. The retry's behaviour while up is unchanged; only its cancelability changes. The perf
row's sweep (`docs/performance.md`) must be updated in the same change (PM-044).

## PM-057 — name `global.skinNotice`

**File:** `docs/schema.md`. Add `global.skinNotice -- the account-wide skin-notice record (a number)` to
the stored tree at `:20-27`, and one sentence under it: key, owner `core/SkinSetup.lua`, sole writer
`noticeStore.set`, reached only from `O.SkinNotice` (claim or record-only). No register row
(architecture-§5's remedy is the naming).

## PM-058 — three *Not applicable* rows

**File:** `docs/ARCHITECTURE.md` → `### Conditional`. Append:

| Doc | Status | Trigger |
|---|---|---|
| `known-limitations.md` | Not applicable | Known Limitations is 7 lines; spills past ~60 |
| `taint.md` | Not applicable | Taint Notes is 7 lines; spills past ~60 |
| `forever-probes.md` | Not applicable | Clients includes Forever, but no owner-run probe is unanswered (no probe verb, no probe sheet) |

Write the measured line counts dated, which also satisfies PM-059's form for these rows.

## PM-059 — dated or rule-form counts

**Files:** `docs/ARCHITECTURE.md`, `docs/schema.md`, any doc the 42-line sweep (`03_EVIDENCE.md` §12,
scope C) flags without members. For each surviving count: add "as measured on <date>", or restate as a
rule ("one row per `NS.COMMANDS` entry"). Keep counts that already name their members. Do it inside the
same doc sync as PM-044 so the sweep is run once.

## PM-060 — headers on the four post-ratification files

**Files:** `modules/Diagnostics.lua`, `settings/PanelEditorTabs.lua`, `modules/ArtworkGeometry.lua`,
`settings/PanelSchema.lua`. Insert one comment directly under the bootstrap line:
`-- <path> — <what it is for, and why it is its own file>`. No behaviour change; luacheck unaffected.

## PM-061 — README credit without the library name

**File:** `README.md` → `## Credits` (`:299-303`). Drop both `LibKa0s` mentions; keep the set, author, license and link and
"Only the icons the addon draws are shipped, with their license text beside them." De-AI pass on the
edited paragraph (documentation-§1).

## PM-042 — hub under ~400 lines

**Files:** `docs/ARCHITECTURE.md`, new Tier 3 `docs/skins.md`. Move the body of `## Skins` (80 lines)
into `docs/skins.md`, leave a five-line summary and one link, register `skins.md` in the map's
Addon-specific table. Optionally fold `## The disabled state is total` detail into `docs/data-flow.md`
(its events already live there). Expect about 440 → under 400 with the retired-row list trimmed to one
line each. Do after PM-058 so the map edit happens once.

## PM-044 — the two stale passages

**Files:** `docs/performance.md`, `docs/ARCHITECTURE.md:437`. Re-run the four committed sweep commands
after PM-056 lands and paste their output into the `C_Timer` and `ScheduleTimer` sections (expected:
`C_Timer` 0 again, `ScheduleTimer` two one-shot sites, `settings/OptionsSetup.lua` and
`core/SkinSetup.lua`'s two). Restate the `midnight-quirks.md` row's trigger as "Clients includes Retail
(`Retail · Forever`; documentation-§3, v2.117.0)".

## PM-062 — widen the §8 row's trigger

**File:** `docs/ARCHITECTURE.md:475`. Append to the Re-check trigger: "or the first non-English locale,
at which point these sites become `NS.Print(L[...]:format(...))` (compliant since v2.127.0) and this
row retires with the `localization-§1` row." Decided date unchanged.

## PM-033 — record refresh

No change now. At the next release, the full battery through the vendored runner as a release run.

## Not designed here

The adoption declines collated in `02_DEVIATIONS.md` are owner decisions, not remediation items. The
re-vendor to LibKa0s v1.125.0–v1.128.0 is scheduling; when it happens it gets its own
`docs/revendor/<date>-v<A>-v<B>/` bundle.
