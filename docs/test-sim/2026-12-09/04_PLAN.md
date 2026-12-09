# Test and sim mode re-look — 04 Plan (2026-12-09)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. Files 01 to 03 are frozen from this approval on;
only the ledger below moves.

## Approval

**Decision: approve.** Given by the run lead on the owner's behalf, under the owner ruling in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md` that this run executes the audit's
fix list (the owner's word, relayed: "Relook into all test mode and sim mode data and scenario
coverage"). The run lead's brief allows dropping an item only when it is wrong or not worth its cost,
with the reason recorded here.

Baseline before any change (01, 1.7, re-run at approval): `luacheck .` 0 warnings / 0 errors in 88
files; `lua tests/run.lua` 1230 passed, 0 failed, 1 skipped; `KA0S_KIT_CLIENT=forever lua
tests/run.lua` the same.

## The owner's answers (03, *Open decisions*)

1. **Rows taken: all five**, TS-1 to TS-5, as recommended.
2. **TS-1's wording: the existing line's text**, `No panels yet — make one with /pm new <name>`
   (`settings/Slash.lua:195`), so the two empty states read alike. One string, shared, not a copy.
3. **TS-3's home: a new case in `tests/test_unlock.lua`.** `tests/test_canvas.lua:276` stays as it
   is; it pins the repaint, which is its own fact.
4. **Smoke IDs: FRAME-34 to FRAME-37**, continuing the FRAME series; the index row moves to
   "FRAME-1 to 37".

## Claude's calls

- **TS-1 prints from `U:SetUnlocked`, on an applied global unlock only.** Not on a lock, not on a
  combat-deferred unlock (the queued line already speaks), not while stood down (nothing is drawn),
  and not on a per-panel unlock (that needs a panel to exist). The replay of a held unlock at the
  combat exit goes through the same function, so an empty profile gets the line then too, which is
  the moment the unlock actually applies.
- **TS-1 stays quiet when the skin picker opens by itself.** The picker's preview is the unlock
  (`core/SkinSetup.lua`, `previewEnter`), and it opens on its own at first login and after a profile
  event, where the addon already keeps the verb's echo out of chat. A line there broke two profile
  verb cases (`tests/test_slash.lua`, "the switch is one line"), and it would greet every new
  profile with a line the player did not ask for. So `previewEnter("picker")` unlocks inside a new
  `NS.Unlock:Quietly(fn)`, and the eye (`previewEnter("eye")`), the player's own ask, prints. The
  TS-1 case pins both halves. The 03 row named the picker's eye, which this keeps.
- **The shared string lives in `settings/Slash.lua`** as `Sl.NO_PANELS_LINE`, not in
  `core/Constants.lua`: the kit's typed-value gate (`tests/_kit/skin_values.lua`, chat line L13)
  takes a color escape in a slash file as a chat line and reports the same escape anywhere else.
- **TS-2 and TS-3 characterize today's behavior** and pass before any code change: no code moves for
  them. Their `-- red under:` comments name the mutation each one catches, and each was checked red
  by applying that mutation locally and reverting it.
- **TS-4 is a smoke row only.** The harness has no font metrics.
- **TS-5 rewrites three cases in place** on `Kit.secret` / `Kit.installSecretValue`; the case count
  does not move for it. `tests/run.lua` passes `Kit` on `PM_TEST` so a suite can reach the simulator.
- **TS-5 found that the old cases could not fail, and the kit's simulator alone cannot either.**
  Removing the `NS.Compat.IsSecret` guard from `U.PanelStrata` left all three green, under the old
  stand-in and under a bare `Kit.secret`: both are tables, so the `type(live) == "string"` test after
  the guard stopped them before the rank table was ever indexed. In the client `type` of a secret
  string answers `"string"` (the kit header lists `type(s)` among what Lua 5.1 cannot trap). The
  rewrite has the addon's environment answer `type` as the client does for the body
  (`clientType`, installed on the mock table the loader resolves first), so the guard's removal now
  turns "a secret live read never reaches the rank table" red on both kit profiles. The other two
  read the stored strata and never reach the guard; they pin that path. A kit helper for this is
  recorded as a library gap in the run's gaps file.
- **The case count moves by three** (TS-1, TS-2, TS-3), so `docs/test-cases.md` and the README badge
  are regenerated.
- **The standard gap stays open.** What an addon with no placeholder data owes for its empty state
  and its release answer is already a row in the run's gaps file (written in Phase 1). TS-1 does what
  can be done without that ruling.

## Left for later

None. All five rows are taken; nothing was dropped.

## Ledger

| Fix | Status | Commit |
|---|---|---|
| TS-1 | done | `TS: TS-1, an unlock with no panels says how to make one` |
| TS-2 | done | `TS: TS-2 to TS-4, the unlock over hidden panels, names and long names` |
| TS-3 | done | `TS: TS-2 to TS-4, the unlock over hidden panels, names and long names` |
| TS-4 | done | `TS: TS-2 to TS-4, the unlock over hidden panels, names and long names` |
| TS-5 | done | `TS: TS-5, the Forever secret strata cases on the kit simulator` |
