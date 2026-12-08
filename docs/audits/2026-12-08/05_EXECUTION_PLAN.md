# 05 — Execution plan (2026-12-08)

Ordered, checkable steps for the remediation engagement. Read with `02_DEVIATIONS.md` (one document);
figures reconciled in `03_EVIDENCE.md` §14. Headline **10 roots / 11 with dependents**; Medium 1,
Low 7 (8 with dependents), Info 2; MUST failures 5 (6 with dependents).

Gate after every sprint: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` and
`luacheck .`, all through `~/.claude/dev-copilot/bin/ka0s-bounded`, green (today: 1216 passed,
1 skipped, 1217 total; 0/0 over 87 files).

## Sprint 1 — the one code defect (PM-056, PM-056a)

- [ ] **PM-056a** Write the notice-retry stand-down case (`04_TECHNICAL_DESIGN.md`); run it and confirm it
      fails on `b61dbcc`'s `core/SkinSetup.lua:440` (`C_Timer.After`). Carry the `-- red under:` comment.
- [ ] **PM-056** Move the retry onto an AceTimer handle; cancel it in `NS.HideSkinPicker`; reset
      `noticeWaiting` there. Re-run: the new case is green, the other 1216 stay green.
- [ ] **PM-044 (part)** In the same commit, re-run `docs/performance.md`'s four sweep commands and rewrite
      its `C_Timer` / `ScheduleTimer` sections from the output.
- [ ] Regenerate `docs/test-cases.md` (`lua tests/run.lua --list > docs/test-cases.md`) and move the
      README `[tests]` badge to the new Total in the same change (documentation-§1 keep-in-sync).

## Sprint 2 — the register and the map (PM-058, PM-062, PM-044, PM-057)

- [ ] **PM-058** Add the three *Not applicable* rows (`known-limitations.md`, `taint.md`,
      `forever-probes.md`) to `### Conditional`, each with its dated measurement.
- [ ] **PM-044 (part)** Restate the `midnight-quirks.md` map row's trigger as the Clients rule.
- [ ] **PM-062** Widen the `events-frames-taint-§8` row's re-check trigger; leave Decided as 2026-08-05.
- [ ] **PM-057** Name `global.skinNotice` in `docs/schema.md`'s stored tree, with owner and writer.

## Sprint 3 — prose and headers (PM-059, PM-060, PM-061, PM-042)

- [ ] **PM-059** Re-run the scope-C count sweep (`03_EVIDENCE.md` §12); date or rule-form every count that
      names no members (starting with `docs/ARCHITECTURE.md:433`, `:439`, `:59`, `docs/schema.md:331`).
- [ ] **PM-060** Add the self-naming header under the bootstrap of `modules/Diagnostics.lua`,
      `settings/PanelEditorTabs.lua`, `modules/ArtworkGeometry.lua`, `settings/PanelSchema.lua`.
- [ ] **PM-061** Remove both `LibKa0s` mentions from `README.md` `## Credits` (`:301`, `:303`); de-AI pass.
- [ ] **PM-042** Spill `## Skins` into a Tier 3 `docs/skins.md`, register it, trim the retired-row list;
      confirm `wc -l docs/ARCHITECTURE.md` < 400.

## Sprint 4 — at the next release (PM-033)

- [ ] **PM-033** Full automated-test release run through the vendored runner; disposition
      `tests/test_slash.lua` if it has crossed its 1300 trigger (1259 today).

## Owner review, no remediation

- [ ] Review the collated adoption declines in `02_DEVIATIONS.md` → *Adoption declines — collated for
      owner review, not filed* (16 rows). None is a deviation; no issue is filed for any of them.
- [ ] Confirm the narrow reading of the `performance-§1` row's "repeating ticker" trigger against the
      combat-only notice retry (`02_DEVIATIONS.md`, *Recorded deviations*), ideally after Sprint 1.

## Traceability

| ID | Grade | Sprint |
|---|---|---|
| PM-056 | Medium | 1 |
| PM-056a (derived) | Low | 1 |
| PM-044 | Low | 1, 2 |
| PM-058 | Low | 2 |
| PM-057 | Low | 2 |
| PM-062 | Info | 2 |
| PM-059 | Low | 3 |
| PM-060 | Low | 3 |
| PM-061 | Low | 3 |
| PM-042 | Low | 3 |
| PM-033 | Info | 4 |
