# 02 — Deviations (2026-12-08)

Measured against **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**: the index, all 32 linked section
files and `AUDIT.md`, read from the sibling checkout `../WowAddonStandards` at `969d90b` (= `origin/master`).
Tree audited: `b61dbcc`. Provenance is in `01_CURRENT_STATE.md`, evidence in `03_EVIDENCE.md`.

**ID scheme.** The prefix **`PM-`** is reused. `PM-033`, `PM-042` and `PM-044` recur and keep their
IDs (PM-044 with new instances). This run adds **`PM-056` … `PM-062`** and one dependent, `PM-056a`.

**This file and `05_EXECUTION_PLAN.md` are one document.** Every figure in both was reconciled after
both were written (`03_EVIDENCE.md` §14).

## Counts, with their basis

| | Count | Basis |
|---|---|---|
| **Headline tally (roots only)** | **10** | `PM-033`, `PM-042`, `PM-044`, `PM-056` … `PM-062`. Excludes the dependent `PM-056a`, the four ratified gaps in the *Recorded deviations* table, and the collated adoption declines (none of which is a deviation). |
| **Total including dependents** | **11** | The 10 roots plus `PM-056a`. |
| **MUST failures (roots only)** | **5** | `PM-044`, `PM-056`, `PM-057`, `PM-058`, `PM-061`. `PM-042`, `PM-059`, `PM-060` fail SHOULDs; `PM-033` and `PM-062` are observations. |
| **MUST failures including dependents** | **6** | `PM-056a` fails slash-commands-§7's conformance-test MUST (step 4) of its own. |

**Impact grades, roots:** High 0 · Medium 1 · Low 7 · Info 2.
**Impact grades, including dependents:** High 0 · Medium 1 · Low 8 · Info 2.

Four of the five root MUST failures are **Low**, because each is a document no player reaches. The
grade measures impact; every entry still names its MUST. The one **Medium** is a timer the stand-down
cannot cancel (`PM-056`), the instance v2.127.0 names in this addon by name. Nothing is High.

Since 2026-10-07 the addon closed **every** open finding of that run except the two standing records
(see *Closed since 2026-10-07*). What is new here is almost entirely what v2.77.0–v2.127.0 added to
the standard.

---

## Medium

### PM-056 — `slash-commands-§7` (*Every timer, ticker and `OnUpdate` is canceled*; v2.127.0's one-shot `C_Timer.After` clause) — Medium — **new**

**MUST.** The skin-notice retry is armed with a bare `C_Timer.After`
(`core/SkinSetup.lua:438-443`), which returns no handle, so `NS.StandDown` cannot cancel it.
`NS.HideSkinPicker` (called from `core/LifecycleSetup.lua:114`) drops the picker's AceTimer and its
combat deferral, and nothing else (`core/SkinSetup.lua:377-379`). The callback re-enters
`NS.MaybeShowSkinNotice`, which while stood down calls `O.SkinNotice(nil, noticeStore, true)`
(`:431-434`); the library's record-only arm then writes `db.global.skinNotice` when another addon has
claimed the notice this session (`libs/LibKa0s/OptionsSkinPicker.lua:1341-1342`). So one callback can
run, and can write SavedVariables, after the player turned the addon off. In combat the retry also
re-arms itself every 5 s (`:414-415`) for as long as the account has not seen the notice.

v2.127.0 names this exact code as the known instance: "the per-addon `core/SkinSetup.lua` skin-notice
retry (`C_Timer.After(NOTICE_RETRY, …)` in `NS.MaybeShowSkinNotice`) is the known instance, its fix a
cancelable `C_Timer.NewTimer` or AceTimer handle canceled at stand-down" (`AUDIT.md:850-854`), and
slash-commands-§7 says a timer that can fire after a stand-down "is the finding whatever its body
checks". The changelog lists PanelMaster among the fourteen carriers and calls them audit debt.

**Why Medium.** It is a real defect, reachable on a default profile, but only behind an uncommon
sequence: the account has not seen the notice, the notice is asked for in combat, and the player
disables within the next five seconds. The body is gated, so nothing shows; the worst outcome is one
account-wide version stamp written while disabled. Degraded, not broken.

**Fix direction.** Arm the retry on the addon's AceTimer embed (`NS.addon:ScheduleTimer`) or
`C_Timer.NewTimer`, keep the handle in a file local beside `pickerTimer`, cancel it in
`NS.HideSkinPicker` (so the existing stand-down call covers it) and clear `noticeWaiting` there. Land
test-first with `PM-056a`.

#### PM-056a — `slash-commands-§7` (*The conformance test every addon ships*, step 4) / `testing-§12` — *derived from PM-056* — Low

**MUST.** Step 4 asserts `#mocks.__timers() == 0` after the stand-down (`tests/test_disabled.lua:208`),
but its baseline never arms the notice retry, so the assertion cannot go red under PM-056: the suite is
green against the survivor. **Does not graduate:** one change fixes both, no player reaches the test,
and its grade is below the root's.

**Fix direction.** A case that puts the notice in its `combat` answer (mock `InCombatLockdown` true, no
recorded version), arms the retry, disables through `S:Set(ENABLED, false)`, then asserts no armed
timer and, after advancing the mock clock past `NOTICE_RETRY` with another owner's claim set, an
unchanged SavedVariables fingerprint. Carry `-- red under: arm the retry with C_Timer.After again`.

---

## Low

### PM-057 — `architecture-§5` (named non-setting state: *unnamed, it is a doc-only MUST failure*) — Low — **new**

**MUST, doc-only.** `db.global.skinNotice` (written by `noticeStore.set`, `core/SkinSetup.lua:423-426`,
the account-wide record of the one-time skin notice) is recorded data the addon builds itself, class (e).
It is named in neither `docs/ARCHITECTURE.md` → `## Settings Schema` nor the `docs/schema.md` it
spills to: the stored tree there lists `global.schemaVersion` and `global.minimap` only
(`docs/schema.md:20-27`). The rule: the naming gives "its storage key, its one owner module and every
function that writes it"; unnamed is a doc-only MUST failure, and the remedy is the sentence, never a
register row.

**Fix direction.** Add `global.skinNotice` to the tree in `docs/schema.md` and one sentence: storage
key `db.global.skinNotice` (a number, the library's `SKIN_NOTICE_VERSION` last recorded), owner
`core/SkinSetup.lua`, written only through `noticeStore.set` by `O.SkinNotice` (claim, record-only arm).

### PM-058 — `documentation-§3` (*Not applicable is a valid state, and it MUST be stated*) — Low — **new**

**MUST.** `## Documentation map` → `### Conditional` (`docs/ARCHITECTURE.md:429-440`) carries no row,
present or *Not applicable*, for three Tier 2 docs whose trigger has not fired:

| Doc | Trigger (documentation-§3) | Measured |
|---|---|---|
| `known-limitations.md` | hub *Known Limitations* past ~60 lines | 7 lines (`docs/ARCHITECTURE.md:405-411`) |
| `taint.md` | hub *Taint Notes* past ~60 lines | 7 lines (`:398-404`) |
| `forever-probes.md` | Clients includes Forever **and** an unanswered owner probe (v2.127.0) | Forever yes; no probe verb, no probe sheet |

The rule exists so an audit can tell *not applicable* from *not written*. The `forever-probes.md` row
is owed "at its next map sync" (v2.127.0 changelog); the other two are owed now.

**Fix direction.** Three *Not applicable* rows in `### Conditional`, each carrying its trigger and the
measurement.

### PM-059 — `documentation-§6` (*count of the repo's own tree … dated, a rule, or names its members*) — Low — **new**

**SHOULD** (v2.102.0). A heuristic sweep of the 22 live docs (scope in `03_EVIDENCE.md` §12) returns
**42** candidate lines carrying an undated number-plus-noun count; most name their members (compliant).
Those that do not include the map rows' trigger counts — "22 verbs in `NS.COMMANDS`"
(`docs/ARCHITECTURE.md:433`), "9 shims in `core/Compat.lua`" (`:439`) — and "the **50 per-panel
`panel.<field>` rows**" (`:59`, `docs/schema.md:331`). Every one checked is accurate today; the rule is
about the form that goes stale. The present-tense `path:line` half of the same rule is clean: **0** hits.

**Fix direction.** At the next doc sync, date each surviving count ("22 verbs, as measured on
<date>") or restate it as a rule ("every `NS.COMMANDS` row"). Per-site enumeration is deliberately
left to that sweep.

### PM-060 — `documentation-§9` (the self-naming file header, *those repos adopt it going forward*) — Low — **new**

**SHOULD.** PanelMaster is one of the four repos v2.7x's measurement named as not having adopted the
header, owing it "going forward". Three source files carry it (`core/BusSetup.lua`,
`core/EnvSetup.lua`, `core/SkinSetup.lua`); **four files authored after the 2026-09-23 ratification do
not**: `modules/Diagnostics.lua` (2026-09-26), `settings/PanelEditorTabs.lua` (2026-09-26),
`modules/ArtworkGeometry.lua` (2026-09-27), `settings/PanelSchema.lua` (2026-10-01). Older files are
outside the rule (no retroactive sweep).

**Fix direction.** Add `-- <path> — <one line>` directly under the bootstrap in those four.

### PM-061 — `documentation-§1` (item 12: icon credit "names the set, never `LibKa0s`"; the inventory ban, anti-pattern #58) — Low — **new**

**MUST NOT.** `## Credits` credits Open Iconic correctly (author, license, link), but names the library
twice: "the small marks **LibKa0s** draws beside skinned controls" (`README.md:301`) and "bundled inside
the **LibKa0s** payload" (`README.md:303`). Item 12: credit goes by set and "is never credit to `LibKa0s`
as a library"; the ban paragraph: icon-set credit survives "it names the set, never `LibKa0s`". A
player reads a library name with no decision to make.

**Fix direction.** Reword to "…and the small marks beside skinned controls are from Open Iconic by
Waybury, MIT-licensed. Only the icons the addon draws are shipped, with their license text beside
them." Run the de-AI pass the section MUSTs on README edits.

### PM-042 — `documentation-§3` (hub shape: *the whole file SHOULD stay under roughly 400 lines*) — Low — **recurring**

**SHOULD.** `docs/ARCHITECTURE.md` is **525** lines (422 at the last audit). No mandated section
breaches the ~60-line spill threshold except the two registers, which never spill (`## Documented
deviations` with its census is 64 lines, `:462-525`). The growth is the addon-specific `## Skins`
section, **80** lines (`:297-376`), plus `## The disabled state is total` (51) and `## The launcher`
(41).

**Fix direction.** Move the Skins narrative into a Tier 3 `docs/skins.md` (register it in the map),
leaving a summary and one link; trim the retired-row list to date + evidence id. Target under 400.

### PM-044 — `documentation-§5` (keep docs in sync) — Low — **recurring, new instances**

**MUST.** Every item from 2026-10-07 is fixed (`03_EVIDENCE.md` §11). New drift, re-derived from the tree:

| Where | Says | Tree says |
|---|---|---|
| `docs/performance.md:147-151` (the committed sweep behind the ratified `performance-§1` row) | "`C_Timer` — 0 hits. None." | two hits, `core/SkinSetup.lua:438`, `:440` — the self-re-arming notice retry (PM-056) |
| `docs/performance.md:149-151` | the one scheduling seam is the options descriptor's `scheduleTimer` | a second AceTimer use: `NS.ArmSkinPicker`, `core/SkinSetup.lua:480-485` |
| `docs/ARCHITECTURE.md:437` (map row for `midnight-quirks.md`) | "Required in every addon from v2.102.0" | since v2.117.0 the file is required because Clients includes Retail (documentation-§3) |

**Fix direction.** Re-run the four commands in `docs/performance.md`'s sweep and rewrite the two
sections from their output (the retry stays a one-shot once PM-056 lands, so the `performance-§1` row's
argument survives); restate the map row's trigger as the Clients rule.

---

## Info

### PM-062 — `audit-review-history` (*a register row whose cited rule the standard has since changed is reported*) — Info — **new**

**Observation.** The `events-frames-taint-§8` row (`docs/ARCHITECTURE.md:475`) cites the
pre-formatting SHOULD. v2.127.0 added *A localized line is formatted once, at the call site, through
`L[...]`*: `NS.Print(L["…"]:format(x))` with addon-owned arguments is compliant, and "the SHOULD NOT
above covers only non-localized text". The row still holds: its ~25 sites are non-localized
(English-only, the `localization-§1` row's terminal state), so they remain inside the SHOULD. But the
rule moved under it, and the row's trigger names only the trigger-set case.

**Fix direction.** Add a second trigger: the first non-English locale (which also retires the
`localization-§1` row) converts these sites to `L[...]:format` and retires this row. No re-dating.

### PM-033 — `automated-tests-§4` (anti-pattern #51) — Info — **carried**

**Observation.** The record is stale between releases, as expected. Newest bundle `20261104-042117`
(`43855eb`, clean, kit-41+ manifest: `blindFiles` 0, `crashedFiles` 0) is **66** commits behind HEAD.
Re-measured with the verbatim runner:

| Figure | Recorded `20261104-042117` | HEAD `b61dbcc` |
|---|---|---|
| tests passed/skipped/total | 1194/1/1195 | 1216/1/1217 |
| lint files | 86 | 87 |
| NLOC / functions | 20733 / 2635 | 21108 / 2688 |
| avg CCN / max / warnings | 2.0 / 15 / 0 | 2.0 / 15 / 0 |

Nothing crossed CCN 15. No file entered the 1000–1500 band; `tests/test_slash.lua` grew 1167 → 1259,
under its recorded re-check trigger 1300. The one *Accepted* disposition has one release run behind it
(the band row first appeared after the 1.3.0 release run), so no anti-pattern #53 breach. The newest
release bundle (1.3.0, 2026-10-09) predates v2.87.0, so it owes no `## Preview and simulation data`.

**Fix direction.** At the next release, a full release run; disposition `tests/test_slash.lua` if it
crosses 1300.

---

## Recorded deviations — accepted, not counted

Matched to ratified rows in `docs/ARCHITECTURE.md` → `## Documented deviations` (`:474-477`). Triggers
evaluated at `b61dbcc`; evidence ids resolved (`03_EVIDENCE.md` §9).

| Rule | Row | Decided | Trigger evaluated | Evidence ids |
|---|---|---|---|---|
| `performance-§1` | `:474` | 2026-08-25 | **Not fired, with a note.** One `OnUpdate` (`modules/Canvas.lua:670`); no `ScheduleRepeatingTimer`; `performance-§12` gained no bounded-cost clause in v2.127.0 (P-04 added an out-of-combat bursty-work answer). The notice retry re-arms every 5 s **in combat** while the account has not seen the notice — a self-re-arming one-shot, not a ticker, and finite (it stops forever once any addon records the notice). Read narrowly the trigger has not fired; the owner should confirm that reading when fixing PM-056. | #31, #44 resolve (closed, will-not-do / done) |
| `events-frames-taint-§8` (SHOULD) | `:475` | 2026-08-05 | **Not fired.** No trigger-set API in `core/ modules/ settings/ defaults/ locales/`. Cited rule changed in v2.127.0 — reported as `PM-062`. | — |
| `frame-layering-§1` | `:476` | 2026-10-24 | **Not fired.** The player-layered backdrop variant stands (`frame-layering.md:45`); `C.STRATA` unchanged. | `Ka0sAddonsCommonTasks/docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/` exists |
| `localization-§1` | `:477` | 2026-08-05 | **Not fired.** `locales/` holds `enUS.lua` and `PostLoad.lua` only. | — |

**Declines with no row, checked by inverse.** The closed `state:will-not-do` issues — #4, #16, #17,
#18, #24, #25, #27–#31, #43, #45, #46, #51, #53, #55 — were cross-read. #31 has its row. #51 (drag
writes) was closed as superseded by #54, whose fix made every per-panel field a `panel.<field>` schema
row; nothing remains to ratify. #43, #45, #46, #53, #55 and #27–#30 decline optional adoptions or a
MAY (collated below). The rest are product decisions no rule governs. No missing row.

---

## Adoption declines — collated for owner review, not filed

None of these is a deviation and none owes an issue or a register row: adopting a LibKa0s major or a
new library member is optional unless a section makes it a requirement (library-stack-§7). They are
collected here in one place so the owner can review them together.

| Decline | Where recorded | Status |
|---|---|---|
| `LibKa0s-Perf-1.0` (the harness) | `## Documented deviations` row, #31, #44 | **Ratified** (this is the one that is a deviation, and it is accepted above) |
| `LibKa0s-Widgets-1.0` | #43 | declined, "no control in this addon wants it" |
| `LibKa0s-Item-1.0` | #45 | declined, no item domain |
| `LibKa0s-Pool-1.0` | #46 | declined, the pool is keyed by frame name |
| `LibKa0s-Compat-1.0` beyond `IsSecret` | #53 | declined, no member this `core/Compat.lua` could hand over |
| `LibKa0s-Bus-1.0` beyond `Catalog` | #52 (done for `Catalog`) | rest not adopted |
| Settings nav rail (one page per instance) | #55 | declined |
| DebugLog `ConsoleCheckbox()` | #28 | declined |
| Core window chrome re-export (`SKIN`, `ApplySkin`, `MakeCloseButton`) | #27 | declined (the wrapper exists, `core/CoreSetup.lua:143`) |
| Options `RestoreAllDefaults`, `InlineButtonPair`, `LSMValues`, color codecs | #30 | declined |
| Slash `LIST_GROUP_ORDER` port | #29 | declined |
| `W.SnapNearest` / `W.SnapRect` | `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md:11` | declined (owner did not choose it) |
| `Core.PixelSize` | same file, `:12` | skipped, no private read to retire |
| `LibKa0s-Tooltip-1.0` (LibKa0s#92) | — | owed at adoption only; the addon sets no tooltip anchor of its own, so nothing is graded |
| Glow, Sim, Toast, Charts, IconBrowser, Role, Callout, WaypointArrow, TooltipBlock, Feed, ForeverDB, Verdict | `CLAUDE.md:46-49` | vendored, not consumed (no domain) |
| Re-vendor to LibKa0s v1.125.0 – v1.128.0 | — | scheduling, not compliance; the sibling is at `v1.128.0` |

---

## Not filed, on purpose

- The Panels page's two refresh subscriptions surviving the stand-down: open-evolutions records the
  question; neither reading is a finding (slash-commands-§7).
- AceDB's three profile callbacks surviving: on slash-commands-§7's *What MUST survive* list.
- `lock`/`unlock` verbs: a MAY, present and compliant (slash-commands-§8).
- The hub's missing self-row in the map: a MAY, filed in neither state.
- Panels (`modules/Unlock.lua:348`, `SetMovable(true)`) not calling `SetToplevel`: they are the
  player-layered backdrops frame-layering-§1 carves out, whose level is the player's; a toplevel raise
  would override it. Not a "window".
- `settings/Panel.lua:185-186` `HookScript` and the `MoveScroll` wrap: on the library's per-ctx
  `ScrollFrame`, which is held for the ctx's life and never released to AceGUI's pool, and the target is
  `scroll.scrollbar`, not `.frame`/`.content` (options-ui-§19 has no instance).
- Tooltip-placement smoke line: the addon draws no window or HUD display with a tooltip of its own;
  the minimap tooltip is LibDBIcon's `getAnchors`, compliant below LibKa0s v1.105.0's placer adoption.
- 108 bare `§N` elisions following a full `filename-§N` (the standard's own prose elides the same way);
  0 retired global `§N.M` and 0 out-of-range `filename-§N` across 862 citations.
- Display characters: every non-ASCII glyph in a painted string (`—`, `…`) is in localization-§7's safe set.

---

## Closed since 2026-10-07

| ID | Rule | Status | Evidence |
|---|---|---|---|
| PM-049 / 049a | `options-ui-§12` | **Closed** (`3060ec4`) | session rows swept by the profile-reset handler, `core/Database.lua:149-154`; case `tests/test_slash.lua:411` (red-under at `:452`) |
| PM-050 | `slash-commands-§1` | **Closed** | degraded `Sl.FormatKV` is plain, `settings/Slash.lua:580-590` |
| PM-051 | `compat` | **Closed** | no global rung: `core/EnvSetup.lua:52-54`, `core/Compat.lua:53-54` |
| PM-052 | `architecture-§5` | **Closed** | `minimapPos` named with owner and writer, `docs/schema.md:62-67` |
| PM-053 | `documentation-§2` | **Closed** | green gate `CLAUDE.md:37` precedes provenance `:61` |
| PM-054 | `automated-tests-§3` | **Closed** | runner quoted, `docs/automated-tests/README.md:29` |
| PM-046 | `documentation-§1` | **Closed** | no angle-bracket placeholder; every highlight prefixed `- ` (`README.md:288-292`) |
| PM-048 | `audit-review-history` | **Closed** | 78 tags vendored, 78 recorded, 0 unrecorded (`03_EVIDENCE.md` §10) |
| PM-055 | `audit-review-history` | **Closed** | #47 now `state:done` |
| PM-044 (2026-10-07 instances) | `documentation-§5` | **Closed** | every row re-read, `03_EVIDENCE.md` §11; new instances above |
| PM-042, PM-033 | — | **Recurring / carried** | above |
