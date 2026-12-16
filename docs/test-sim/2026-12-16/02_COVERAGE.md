# Test and sim mode re-look — 02 Coverage (2026-12-16)

Rows from `01_INVENTORY.md` 1.1. The four features of the 2026-12-13 batch keep the matrices of
`docs/test-sim/2026-12-14/02_COVERAGE.md` (F1 to F4), whose gaps were all closed by that bundle's
TS-1 to TS-11. This file adds **F5, the show and hide fade** (LibKa0s#98, FF-2), the one feature the
release adds that no re-look has covered, and re-checks F1 and F4 only where the fade touched them.

Columns: **T** test mode (none, by the preview-mode exception), **U** the unlock view, **S** a
scenario (no simulator), **K** a headless case, **M** a smoke row. A client column pair is given
only where the sources differ; every `K` runs under both kit profiles.

## F5 — the show and hide fade

| # | Row | T | U | S | K | M Retail | M Forever |
|---|---|---|---|---|---|---|---|
| F5-1 | The Window tab: its place, its three rows, the sliders grayed with the fade off, the CLI range, the page's Defaults | n/a (settings canvas) | n/a | n/a | `K:test_fade:56`, `:78`, `:98` | M:FADE-1 | M:FOREVER-17 |
| F5-2 | A panel fades in on a show, first show included, ending at its own opacity | — | U (a disabled panel shown by unlock) | n/a | `K:test_fade:130`, `:146` | M:FADE-2 | M:FOREVER-17 |
| F5-3 | A panel fades out on a hide, its resting alpha put back | — | U (re-lock hides it) | n/a | `K:test_fade:115` | M:FADE-3 | M:FOREVER-17 |
| F5-4 | A second press mid fade-out reverses it (Enabled, `/pm disable` + `/pm enable`) | — | n/a | n/a | `K:test_fade:156` | M:FADE-4 | M:FOREVER-17 |
| F5-5 | 0 s and the switch off are instant | — | n/a | n/a | `K:test_fade:171` | M:FADE-5, FADE-6 | M:FOREVER-17 |
| F5-6 | Unlock fades a hidden panel in with its outline and name; lock fades it out | — | U | n/a | `K:test_fade:186` | M:FADE-7 | M:FOREVER-17 |
| F5-7 | **Unlock during a fade-out reverses it into the unlock view** (the panel stays, with its outline) | — | U | n/a | **—** | **—** | **—** |
| F5-8 | **A fade-in under unlock ends at the panel's own opacity, a *Fade unless hovered* panel resting low included, by the global and the per-panel unlock** | — | U | n/a | **—** (`:186` is a non-mouseover panel; `:203` is locked) | **—** (FADE-7 checks the lock direction) | **—** |
| F5-9 | The mouseover driver leaves a fading panel to the fader; a fade-in ends at the mouseover rest | — | n/a (suspended while unlocked) | n/a | `K:test_fade:203` | M:FADE-7, LOOK-33 | M:FOREVER-17, FOREVER-16 |
| F5-10 | A re-render mid-fade keeps the fade's alpha, no flash | — | n/a | n/a | `K:test_fade:216` | (in FADE-4, FADE-9) | (in FOREVER-17) |
| F5-11 | A delete mid-fade goes at once | — | n/a | n/a | `K:test_fade:227` | M:FADE-9 | **—** |
| F5-12 | A combat edge (General visibility) fades the panel out and back in | — | n/a (unlock put away in combat) | n/a | `K` end state only (`tests/test_canvas.lua`, instant fade) | M:FADE-9 | **—** |
| F5-13 | **An attached panel fades out after its target closes and in when it opens; at once with the fade off** | — | n/a (locked) | n/a | `K` end state only (`tests/test_attach.lua`, instant fade); the fade path is F5-2/F5-3's | **—** (ATTACH-5 predates the fade) | **—** (FOREVER-15) |
| F5-14 | Unlock over a hidden target fades the attached panel in at the target's place; lock fades it out | — | U | n/a | `K:test_attach` (end state, 2026-12-14 TS-2) + `K:test_fade:186` (the same `U:Decorate` path) | M:ATTACH-14 (signed after FF-2) | M:FOREVER-16 |
| F5-15 | The label, outline, accent bars and art fade as one unit with the panel | — | U | n/a | n/a (inherited alpha, no mock) | M:FADE-7 | M:FOREVER-17 |
| F5-16 | The debug console fades with the tab's settings | n/a | n/a | n/a | `K:test_fade:239` | M:FADE-8 | M:FOREVER-17 |
| F5-17 | The library-absent arm: plain `SetShown`, no Window tab | n/a | U | n/a | `K:test_libka0s_degraded` | M:DEGRADED rows (unchanged) | n/a |
| F5-18 | Secret values | n/a: the fader reads no client value (01, 1.5) | | | | | |

### Totals (F5, 18 rows)

| | Retail | Forever |
|---|---|---|
| Drawn by U | 7 (F5-2, 3, 6, 7, 8, 14, 15) | same |
| Covered by K and M | 13 | 10 |
| **Gaps (`—` in both K and M)** | **3** (F5-7, F5-8, F5-13) | **5** (adds F5-11, F5-12) |
| n/a rows | 1 (F5-18) | 1 |

## Event-driven features with no scenario step

No simulator is adopted (and none is owed: preview-mode's *The in-game simulator* is a MAY). Each is
reached in game by its smoke row, or is a gap above:

| Feature | Why no scenario | Covered by |
|---|---|---|
| A panel fades at a combat edge | A scenario cannot enter combat, and the display has no data a step could feed | M:FADE-9 (Retail); Forever is gap F5-12 |
| An attached panel fades with its target | The target is a client frame the player opens and closes; a step cannot open the character window | gap F5-13 |

## F1 and F4 re-checked for the fade

- **F1-7 (on lock a faded panel fades down from full):** still pinned (`tests/test_media.lua`, TS-6
  of 2026-12-14) and in game (LOOK-33, FADE-7). On lock the panel is still shown, so the fader does
  not run and the mouseover driver owns the descent. No change.
- **F4-4, F4-5 (hides with the target; unlocked over a hidden target, hidden again on lock):** the end
  states hold under the instant fade. The visible fade is F5-13 and F5-14 above.

## Standards check (v2.134.0)

| Rule | Where | Result |
|---|---|---|
| preview-mode, *A display fades in and out* (MUST from the v1.134.0 re-vendor) | every show and hide through `FadeSetShown` (`modules/Canvas.lua:651`, `modules/Unlock.lua:282`) | **Compliant** |
| standalone-windows, *Fading in and out*: through the fader, never by hand; every show of a routed frame | no bare `Show`/`SetShown` on a panel frame under `modules/` (the bare calls left are children: art frame, accent bars, overlay edges, label) | **Compliant** |
| standalone-windows, *Fading in and out*: frames toggled per update tick are not routed; a pooled frame finishes its fade | the label, edges, bars and art not routed; `release` calls `FadeFinish` (`modules/Canvas.lua:865`) | **Compliant** |
| standalone-windows, *Fading in and out*: a display with an opacity setting states its resting alpha | `Canvas.RestingAlpha` as `spec.alpha` of the fader (`modules/Canvas.lua:337`, `:658`) | **Compliant** |
| standalone-windows, *Fading in and out*: a toggle reads the logical state | PanelMaster's toggles write the record (Enabled) or the lock; none reads a panel's `IsShown()`. `modules/Diagnostics.lua:228`, `:235` read `f:IsShown()` for a report line, not a toggle (side finding in 03) | **Compliant** |
| standalone-windows, *Fading in and out*, Testing bullet: each routed toggle **SHOULD** carry one live case pressed twice inside a fade-out | Enabled: `tests/test_fade.lua:156`. **The unlock view's show (Lock frame) has none** | **SHOULD gap → TS-1** |
| preview-mode, *Exception* (unlock is the preview); *MUST clear the preview on re-lock* | unchanged; re-lock now fades a panel the view showed (F5-6) | Compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | unchanged (2026-12-09 TS rows); the show it forces now fades in | Compliant |
| preview-mode, marker rules (anti-patterns #97, #118) | outside the rule by the *Exception* | n/a |
| preview-mode, *The in-game simulator*, *Sample characters* (anti-patterns #112, #126, #128) | no simulator, no person drawn; `tests/test_sample_names.lua` guards the person literals | n/a, compliant |
| preview-mode, *Kept current at every release* | Coverage: F5 above. Currency: no game content named. Fidelity: no data set or step exists to go stale; the unlock view's draw path is the live one | Coverage gaps → 03; the release answer is **Refreshed** once 03's rows land |
| options-ui-§24 (the Window tab) | the library's rows, place between the addon's General tabs and Skin | Compliant |
| anti-patterns #134 (a display that does not fade through the library) | none found | Compliant |
| anti-patterns #135 (a grip on a locked window) | PanelMaster builds no resizable window of its own (R8B-RV1) | n/a |
| launcher, slash-commands (the *Locked* entry and `lock`/`unlock` onto one handler) | unchanged since 2026-12-09 | Compliant |
| events-frames-taint (sends under a preview) | the addon sends nothing | n/a |
| localization | the Window tab's words are the library's; no new addon string | Compliant |
| savedvariables | three profile-scoped additive keys with defaults, no migration owed (`defaults/Profile.lua:73-75`); the unlock state stays session-only | Compliant |
| testing (`-- red under:` on each new case) | all 13 fade cases carry one | Compliant |
| documentation, automated-tests (where the re-look is recorded) | `docs/test-sim/` is already in `docs/ARCHITECTURE.md`'s Documentation map; the release answer belongs to the next bump-version | Compliant; `docs/rendering.md` lacks the show and hide fade (TS-5) |
