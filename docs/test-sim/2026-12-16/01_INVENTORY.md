# Test and sim mode re-look — 01 Inventory (2026-12-16)

`/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), Phase 1. Read-only on addon code. Branch
`feat/2026-12-16-pre-release`, HEAD `42db6fe` (the merge of `feat/2026-12-16-owner-feedback-r9`).

**Why now.** The owner asked to *"update test/sim mode data (we'll be releasing changes soon) for all
addons that support it"*. The release carries everything on `master` since the `2.0.0-release` tag.
`git log 2.0.0-release..HEAD` lists these player-visible changes:

| Change | Commits | Re-looked by |
|---|---|---|
| #8 the mouseover fade is animated | `7c079e8` PM-8 | `docs/test-sim/2026-12-14/` (TS-6, TS-10, TS-11 executed) |
| #5 the editor's geometry sliders preview live | `596a279` PM-5 | 2026-12-14 (TS-4, TS-5) |
| #2 an optional text label inside a panel | `624e765` PM-2, `f76eb6c` PM-REV | 2026-12-14 (TS-8, TS-11) |
| #13 attach a panel to a target frame | `8bd367b` PM-13 | 2026-12-14 (TS-1 to TS-3, TS-7, TS-9) |
| The unlock overlay name says attached, hidden or waiting | `dac6c90` TS-1 of 2026-12-14 | 2026-12-14 (it is that bundle's own fix) |
| **The show and hide fade (LibKa0s#98): every panel fades in and out, the General > Window tab** | `76def3c` FF-2, `c15b314` FF-REV (`2654e8d` FF-1 re-vendor v1.134.0) | **this bundle, first re-look** |
| Re-vendor LibKa0s v1.135.0 (Core 22, Widgets 33, WidgetsHeader 7, OptionsComposeMaster 4; the grip lock) | `b294d82` R8B-RV1 | nothing player-visible here: no resizable window of PanelMaster's own (R8B-GRIP skipped) |
| FF-3 (the folded mode word) | `6262e97` | does not apply: no folded window, no hand-built mode word |
| Smoke sign-offs | `38e6481` R9-SMOKE | every row added or changed since the tag is owner-marked passed (2026-12-16) |

So the only feature this release adds that no re-look has covered is **the show and hide fade**. The
matrix in `02_COVERAGE.md` holds its rows (F5). The four 2026-12-14 features are re-checked only for
how the fade changed them. The inventory and standards check still cover the whole addon.

| Input | Value |
|---|---|
| Standard | **v2.134.0** (2026-12-16), fetched raw from `tusharsaxena/WowAddonStandards` `master`: `STANDARDS.md`, then by following its Sections list `preview-mode`, `options-ui`, `launcher`, `slash-commands`, `skinning`, `standalone-windows`, `frame-layering`, `compat`, `clients`, `client-quirks`, `forever-quirks`, `events-frames-taint`, `localization`, `savedvariables`, `library-stack`, `testing`, `automated-tests`, `documentation`, `anti-patterns` |
| LibKa0s | **v1.135.0** (`CLAUDE.md` provenance line). `LibKa0s-Sim-1.0` is vendored at minors 9 / SimPanel 13 / Render 8 / Timeline 3 and **not consumed**; its document at the tag is `docs/api/Sim/version-9.3.13.8-docs.md`, and nothing in it binds an addon that has not adopted the major. `LibKa0s-Widgets-1.0` is consumed through `core/Compat.lua` only: the frame picker (#13) and, new since 2026-12-14, the fader (`WidgetsFade.lua`, `Compat.RegisterFade`, `Fader`, `FadeSetShown`, `FadeIsFading`, `FadeFinish`, `core/Compat.lua:71-114`). No `TestStrip` or `DragHandle` |
| Clients | `retail+forever` (`scripts/roster_clients.py PanelMaster`) |
| Previous deep re-look | `docs/test-sim/2026-12-14/`: all eleven rows (TS-1 to TS-11) executed, its smoke rows owner-marked passed 2026-12-16. `docs/test-sim/2026-12-09/`: five rows, all executed |
| Previous release answer | `docs/automated-tests/20261210-233338/ANALYSIS.md` → `## Preview and simulation data`: **Refreshed** (2.0.0). Everything in the table above came after it |
| Fresh audit | `docs/audits/2026-12-08/`, no preview-mode finding. It predates every change above |
| Ratified deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`: four rows (`performance-§1`, `events-frames-taint-§8`, `frame-layering-§1`, `localization-§1`), none on the preview, the simulator or the fade |

## What this addon is, for this command

Unchanged since 2026-12-09. Panel Master draws plain backdrop panels the player creates and places:
a **player-authored display** (preview-mode, v2.129.0 paragraph). Its preview is the **unlock view**
under the test-mode bullet's *Exception*: *Lock frame* is the switch, with no separate test mode, row
or `test` verb (`settings/Schema.lua`, `lockIsPreview = true`), and the empty profile prints
`NS.Slash.NO_PANELS_LINE` on unlock (`modules/Unlock.lua:477`). No simulator is shipped. So
"test-mode data" here means **what the unlock view draws** of each feature's states, plus the cases
and smoke rows that pin it. Sample panels stay ruled out (they leaked into SavedVariables once;
only their load-time sweep is left in `core/Database.lua`).

## 1.1 What the release's new feature draws: the show and hide fade

| Item | Evidence |
|---|---|
| What it draws | Every panel shows by fading in and hides by fading out over the Window tab's durations (defaults on, 0.2 s, 0.2 s; `defaults/Profile.lua:73-75`). The fader is the library's, attached once per frame in `newFrame` with the resting alpha as a function (`modules/Canvas.lua:337`), and the frame is built hidden so the first show fades too (`:338`) |
| The Window tab | General page: Master controls, Moving panels, New panels, **Window**, Skin. The library's three `O.FadeRows` rows at `settings.fade`, `settings.fadeIn`, `settings.fadeOut`, spliced in before the first Appearance row by `S:InstallWindow` (`settings/Schema.lua:884`), with range validation for the CLI. Live arm only: the degraded stub's `FadeRows` answers none |
| Config | `NS.Compat.RegisterFade` hands the library the active profile's `settings` table as a function, read at every show and hide (`core/PanelMaster.lua:37`). The debug console follows it |
| Every show and hide | `applySpec` → `NS.Compat.FadeSetShown(f, spec.shown)` (`modules/Canvas.lua:651`): enable and disable, General visibility (combat edges), the stand-down, attach's hide with the target. `U:Decorate` → `FadeSetShown(f, true)` (`modules/Unlock.lua:282`): the unlock view |
| The resting alpha | `Canvas.RestingAlpha` (`modules/Canvas.lua:658`): the panel's own opacity while the panel is unlocked (globally or on its own), else the mouseover fade's reached alpha for a *Fade unless hovered* panel, else the spec's |
| Interplay | `applySpec` writes no alpha while the fader runs (`:640`); the mouseover driver skips a fading panel (`:732`); `U:Decorate` writes no alpha while it fades (`modules/Unlock.lua:281`); a released (deleted, pooled) frame finishes its fade and hides at once (`:865`) |
| Not routed | The label, the overlay edges, the accent bars and the art: parts of a display, which fade with it as one unit through the inherited alpha. Blizzard StaticPopups, the Settings canvas, and the library's frame picker overlay |
| States | fade in (first show, re-show), fade out, reversal mid-fade (Enabled toggled twice, `/pm disable` + `/pm enable`), 0 s, the switch off, unlock of a hidden panel (fades in), lock of it (fades out), **unlock during a fade-out** (reverses into the unlock view), **the fade-in under unlock of a *Fade unless hovered* panel** (ends at full, not the faded rest), a re-render mid-fade (no flash), a delete mid-fade (at once), a combat edge through General visibility, **an attached panel's target closing and opening** (the panel lags its target by the fade), the debug console, profile switch (config follows), the library-absent arm (plain `SetShown`) |
| Client | One code path on both clients. `FOREVER-17` runs FADE-1 to FADE-8 on Forever |

### How the fade touches the four 2026-12-14 features

| Feature | Change |
|---|---|
| #8 mouseover fade | The driver yields to the fader while a panel fades; a fade-in ends on the mouseover rest (`tests/test_fade.lua:203`). TS-6's fade-down on lock is unchanged (LOOK-33, FADE-7) |
| #5 live slider preview | A preview repaints through `applySpec`; `FadeSetShown` is a no-op when the panel is already shown, so nothing new |
| #2 label | Fades with the panel (a child, inherited alpha). FADE-7 checks the outline and name fading in |
| #13 attach | The hide with the target now fades: the target vanishes at once (the client's frame), the panel follows over `fadeOut`. Unlock over a hidden target fades the panel in, lock fades it out (same `U:Decorate` path as a disabled panel) |

### Event-driven features the release adds

| Feature, in the player's words | Code |
|---|---|
| A panel fades out when a visibility rule hides it at a combat edge, and back in after | `modules/Canvas.lua:651` through the show ladder |
| An attached panel fades out after its target closes, and in when it opens | `modules/PanelAttach.lua` hooks → `Canvas:Render` → `:651` |

## 1.2 Inventory of test and sim data

The command's two discovery greps were run over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. The name grep lists the artwork `demon*.tga` (a name match only), the CurseForge showcase
media, `tests/mock_menu.lua`, `tests/test_database.lua`, `tests/test_sample_names.lua` and
`tests/wow_mock.lua`, as on 2026-12-14. The switch grep finds the legacy sweep marker
`C.PREVIEW_FIELD`, the comments that say there is no test mode, `E.PREVIEW_FIELDS` (the live slider
preview) and the `LibKa0s-Sim-1.0` presence check in `tests/test_sample_names.lua:127`. **Nothing new
since 2026-12-14.**

### A. Test mode

None, by the preview-mode exception. No *Test mode* row, no `test` or `preview` verb, no launcher
*Test mode* entry, no data set. The release added none.

### B. The unlock preview

As inventoried on 2026-12-09 and 2026-12-14, with one change from FF-2:

| Change | Evidence |
|---|---|
| The unlock show goes through the fader, and writes no alpha while it fades | `modules/Unlock.lua:281-282` |
| A fade-in under unlock ends at the panel's own opacity, a *Fade unless hovered* panel included | `Canvas.RestingAlpha`'s unlocked branch, `modules/Canvas.lua:658` |
| Re-locking hides a panel the unlock view showed (disabled, visibility-hidden, attached over a hidden target) by fading it out | `applySpec`, `modules/Canvas.lua:651` |

### C. The simulator

None. `LibKa0s-Sim-1.0` is vendored and not consumed.

### D. One-shot previews and showcases

Unchanged: the live slider preview (#5), the skin picker's eye (the unlock view), the label's
**Font** picker face preview, and the CurseForge showcase deck (`media/screenshots/showcase/`), which
shows neither a label nor an attached panel nor a fade (a showcase concern, not test data). The
Window tab adds no preview: its rows are the library's and draw no panel.

### E. Sample people

None. The release added no person. `tests/test_sample_names.lua` still asserts no `Sample…`/`Mock…`
person literal outside `tests/`. `tests/test_fade.lua` names panels (`Unlocked`, `Hovered`,
`Rerendered`, `Deleted`), not people.

### F. Suites (the fade's cases)

`tests/test_fade.lua`, 13 cases, each with a `-- red under:` line, the panel cases under the kit's
`W.FadeMode("live")` with `W.FadeStep`:

| Case | Line | Pins |
|---|---|---|
| Window tab: rows between New panels and Skin | `:56` | the tab's place and paths |
| Window tab: the fader reads the active profile | `:78` | `RegisterFade`, the range |
| Window tab: the General page's Defaults puts the three rows back | `:98` | FF-REV |
| Panels fade: a hide fades out, then hides, resting alpha back | `:115` | applySpec through the fader |
| Panels fade: a show fades in from 0 to the panel's own opacity | `:130` | |
| Panels fade: a first show fades in too | `:146` | built hidden |
| Panels fade: showing again mid-fade-out reverses it | `:156` | the Enabled toggle pressed twice (standalone-windows, *Fading in and out*, Testing bullet) |
| Panels fade: 0 s and the switch off are instant | `:171` | |
| Panels fade: unlocking shows a hidden panel through the fader, locking fades it out | `:186` | `U:Decorate`'s show; a disabled, non-mouseover panel, global unlock, from rest |
| Panels fade: the mouseover driver leaves a fading panel's alpha to the fader | `:203` | locked only |
| Panels fade: a re-render mid-fade-out keeps the fade's alpha | `:216` | |
| Panels fade: a panel deleted mid-fade is retired at once | `:227` | |
| Library windows: the debug console follows the Window tab | `:239` | |

Pinned elsewhere for FF-2: the tab partition, the Skin tab fifth of five, the degraded schema, the
settings guard's three paths (`tests/test_settings_layout.lua`, `test_libka0s_degraded.lua`,
`test_settings_guard.lua`). The attach cases (`tests/test_attach.lua`) run under the kit's default
instant fade, so they assert end states only.

**Not pinned:** the unlock **during a fade-out** (the reason `U:Decorate` must not use a plain
`Show`, its comment at `modules/Unlock.lua:278-280`; the `:186` case starts from a finished fade);
`Canvas.RestingAlpha`'s **unlocked branch** (no case unlocks a *Fade unless hovered* panel that is
hidden while its reached alpha is low, so removing the branch leaves every case green); the per-panel
unlock through the fader.

### G. Smoke rows (the fade's)

FADE-1 to FADE-9 (Retail) and FOREVER-17 (FADE-1 to FADE-8 on Forever), all owner-marked passed
2026-12-16. ATTACH-5 and ATTACH-14 (hide with the target, unlock over a hidden target) were also
signed 2026-12-16, after FF-2 merged, but their wording predates the fade and does not ask the
tester to watch it.

None of them:
- unlocks a panel while it is still fading out;
- unlocks a *Fade unless hovered* panel that is disabled or hidden and checks it fades in to full
  (FADE-7's second half is the lock direction);
- watches an attached panel fade out after its target closes, or with the fade off goes with it;
- runs FADE-9 (a delete at once, the combat-edge fade) on Forever: FOREVER-17 stops at FADE-8.

### H. Docs

`docs/settings-panel.md` (the Window tab), `docs/schema.md` (the three paths), `docs/module-map.md`
(the Compat fader seam), `docs/ARCHITECTURE.md`, `docs/testing.md`, the README usage line,
`docs/smoke-tests.md` (FADE section and index row). **`docs/rendering.md`**, the drawing decisions of
a panel, describes only the mouseover fade (`:3-33`): it does not say that every show and hide fades,
how the resting alpha is chosen (`Canvas.RestingAlpha`), that the mouseover driver and the fader take
turns, or what the unlock view does through the fader.

## 1.4 The client split

`retail+forever`. The fade is one code path on both clients, ungated.

| Item | Retail | Forever |
|---|---|---|
| Window tab, panels fading, reversal, 0 s, switch off, unlock/lock, console | FADE-1 to FADE-8 | FOREVER-17 |
| A delete at once, the combat-edge fade | FADE-9 | **no row** |
| An attached panel fading with its target | **no row** | **no row** |
| Identity shapes | n/a: no person is drawn | n/a |

**Currency.** The fade names no game content. Nothing to check per patch.

## 1.5 Secret values and combat

- **Combat-only states.** The unlock view is put away in combat, as before. The fade runs in combat:
  a General visibility rule hides or shows panels at the combat edge, and attach hooks fire on a
  target opening or closing mid-fight. Panels are not secure or protected, so the fader's secure
  rule (standalone-windows, *Fading in and out*, C4) does not apply and a fade-out in combat runs to
  its end.
- **Values that may arrive secret.** The fader reads and writes alpha on the addon's own frames and
  reads the addon's own settings. No client value enters it. `Canvas.RestingAlpha` reads only the
  spec, the unlock state and `f.__fadeAlpha`. Nothing new arrives secret; the attach reads stay as
  2026-12-14 pinned them (TS-7).
- **The combat transition.** FADE-9 checks the combat-edge fade in game on Retail. The headless combat
  cases (`tests/test_canvas.lua`) run under the instant fade and assert end states.
- **Restriction model.** None. The addon sends nothing.

## 1.7 The baseline

Through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

| Run | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 96 files |
| `lua tests/run.lua` (Retail) | 1321 passed, 0 failed, 1 skipped, 1322 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 1321 passed, 0 failed, 1 skipped, 1322 total |

Green on both clients. Phase 2 may start from it.
