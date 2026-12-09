# Test and sim mode re-look — 02 Coverage and standards check (2026-12-09)

Marks as the command defines them: `U` the unlock preview draws it; `K:<file>:<line>` a headless
case covers it; `M:<ID>` a smoke row checks it in game; `—` not covered; `n/a` cannot apply. There is
no test-mode data set (`T`), no scenario (`S`) and no one-shot showcase (`P`) in this addon (01, groups
A, C, D), so those columns are omitted and every row reads `n/a` in them: the display is the player's
own panels, drawn without any event, and the unlock view is its only preview.

The addon is `retail+forever`. The unlock view is one code path on both clients, so one `U` column
serves both; the client column says where a row's in-game check runs, and the one row whose behavior
differs per client (22) is called out.

## Matrix 1 — the unlock preview

| # | Row (state) | U | K | M | Clients |
|---|---|---|---|---|---|
| 1 | Outline and drag on every panel, global unlock | U | K:test_unlock:112 | M:FRAME-2, M:FOREVER-3 | R, F |
| 2 | Outline thickness 1 / 2 / 12 px, a hand-edited 0 clamped | U | K:test_unlock:227, :242 | M:FRAME-7, M:FRAME-8 | R |
| 3 | Outline color in every skin, repainted live | U | K:test_skin_unlock:59-112 | M:SKIN-6 | R |
| 4 | Name label shown (`showLabels` on) | U | K:test_skin_unlock:114 | M:FRAME-2 | R, F |
| 5 | **Name label hidden (`showLabels` off)** | U | — (`test_canvas:276` asserts the repaint only) | — | R, F |
| 6 | **A long name on a small panel; a non-ASCII name on the overlay** | U | — | — | R, F |
| 7 | A disabled panel is shown while unlocked | U | K:test_unlock:122 | M:FRAME-10 | R |
| 8 | A faded (mouseover) panel is held at full alpha | U | K:test_media:680 | M:LOOK-27 | R |
| 9 | **A panel General visibility hides (*Never*, *Only in combat* out of combat) is shown while unlocked** | U | — (`test_canvas:352`, `:369` cover visibility locked only) | — | R, F |
| 10 | Per-panel unlock of one panel among many | U | K:test_unlock:326, K:test_media:701 | M:PANEL-23, M:PROFILE-9 | R |
| 11 | A LOW panel's outline over the HUD (strata lift) | U | K:test_layers (ChromeStrata), K:test_unlock:177 | M:FRAME-30 | R |
| 12 | A DIALOG-and-above panel: outline not buried, popups answerable | U | K:test_layers (CoversModals) | M:FRAME-31, M:FRAME-32 | R |
| 13 | Overlay above fill, border, accent and artwork | U | K:test_unlock:177, :211 | M:FRAME-11, M:FRAME-33 | R |
| 14 | Re-locking clears the overlay and the drag | U | K:test_unlock:51, :112 | M:PANEL-6 | R |
| 15 | A reload locks every panel (session-only) | n/a (draws the locked view) | K:test_schema:113 | M:FRAME-5 | R |
| 16 | Combat: an unlock requested in combat is deferred; a pre-pull unlock is put away and replayed | n/a (the overlay never draws in combat) | K:test_unlock:67, :76, :91, :102, :306, :326, :344 | M:COMBAT-2, M:COMBAT-8 | R |
| 17 | Stood down: the overlay is stripped; held unlocks dropped | n/a (the stand-down hides every panel) | K:test_disabled:253, :686, :714 | M:STATE-7, M:COMBAT-7, M:FOREVER-12 | R, F |
| 18 | The skin picker's eye enters and leaves the unlock view | U | K:test_skin_picker:350-491 | M:SKIN-16, M:SKIN-19 | R |
| 19 | The launcher's *Locked* entry | U | K:test_launcher:174, :221 | M:LAUNCH-3, M:FOREVER-10 | R, F |
| 20 | *Lock frame* and `/pm lock` / `/pm unlock` onto the one seam | U | K:test_slash:64 | M:PANEL-6, M:FRAME-2 | R |
| 21 | **No panels: unlocking an empty profile** | — (draws nothing, says nothing) | — | — | R, F |
| 22 | Forever: a secret strata read never reaches the rank table | U | K:test_layers:224 (stand-in secret) | M:FOREVER-7 | F |
| 23 | Snap to grid; the drop writes point and offset | U | K:test_unlock:13-45, :134 | M:FRAME-6 | R |
| 24 | A panel deleted while unlocked or held | n/a (nothing to draw) | K:test_unlock:155, K:test_media:772 | n/a (an edge, no visible state) | R |

**Totals, matrix 1.** 24 rows. Drawn by `U`: 19 (rows 1-14, 18-20, 22, 23). `K`/`M` only, with `U`
`n/a` because the state is the absence of the overlay: 4 (15, 16, 17, 24). Not covered at all: 1
(21). Of the 19 `U` rows, 3 have no case that pins what the player sees and no smoke row (5, 6, 9).
Per client: every `U` row draws on both clients (one code path); in-game checks on Forever exist for
rows 1, 4, 17, 19 and 22 (FOREVER-3, -7, -10, -12), and the rest run on Retail.

## Matrix 2 — the panel frame's rendering options

The panel is live content, drawn the same locked or unlocked; the unlock view adds only the overlay.
So every row reads `U (as configured)`: the preview shows exactly what the player has set, and there
is no placeholder data to cover or keep current. This matrix records where each option is pinned,
because a rendering option with no case and no smoke row would be a gap in the preview's fidelity.

| Group | U | K | M | Clients |
|---|---|---|---|---|
| Geometry: size 8 to 4096, anchor, offset, panel scale | as configured | K:test_canvas, K:test_registry (Recover) | M:FRAME-1 to FRAME-9 | R, F (FOREVER-3) |
| Layering: strata, level | as configured | K:test_layers, K:test_canvas | M:FRAME-30 to FRAME-33 | R, F (FOREVER-6, -7) |
| Opacity, mouseover fade, master opacity | as configured | K:test_canvas:392, K:test_media | M:LOOK-24 to LOOK-29 | R |
| Background: texture, color, class color | as configured | K:test_media, K:test_canvas | M:LOOK-1 to LOOK-23 | R, F (FOREVER-4) |
| Border: size 0 to max, offset, texture, color, class | as configured | K:test_media | M:LOOK series | R, F (FOREVER-4) |
| Accent bar and its border: each edge, the empty set, thickness, offset, color, alpha | as configured | K:test_accent (65 cases) | M:ACCENT-1 to ACCENT-14 | R |
| Artwork: None, catalog, Custom, unresolved id, five fills, point, scale, rotation, flips, layer, blend, desaturate, tint | as configured | K:test_artwork (46), K:test_artwork_geometry (48) | M:ART-1 to ART-30 | R, F (FOREVER-5) |
| Artwork from Sunn packs, installed or not | as configured | K:test_sunnart (53) | M:ART series (Sunn) | R, F (FOREVER-5) |
| General visibility, four modes, and the combat repaint | as configured | K:test_canvas:352, :369 | M:COMBAT-6 | R |
| Master enable and the stand-down | as configured | K:test_disabled | M:STATE-1 to STATE-7 | R, F (FOREVER-12) |

**Totals, matrix 2.** 10 groups, each pinned by `K` and `M`; none `—`.

## Event-driven features with no scenario step

The addon ships no simulator, which preview-mode, *The in-game simulator*, makes a **MAY**. For each
event-driven feature (01, 1.1):

| Feature | Why no scenario | Covered by |
|---|---|---|
| Panels appear or hide on combat under *Only in combat* / *Only out of combat* | A combat edge; a simulator would need the seam over `NS.Compat.InCombat`, and the player can watch it on any target dummy | K:test_canvas:352, :369; M:COMBAT-6 |
| Unlocks put away for a fight and replayed | A combat edge, as above | K:test_unlock:306-356; M:COMBAT-8 |
| A faded panel brightens under the cursor | Player-driven on demand, nothing to script | K:test_media:680; M:LOOK-24 |
| A profile switch swaps the panel set | Player-driven on demand from the Profiles page | M:PROFILE series |
| Sunn packs join the artwork list | Load-time discovery of installed addons, not an event a player waits for | K:test_sunnart |
| The one-time skin notice, retried after combat | A chat line at first login | K (skin notice suites); M:SKIN (one-time notice) |

None of these is a feature a player has to wait for a real event to see, so a simulator would add
a `LibKa0s-Sim-1.0` adoption, a *Sim mode* row, a launcher entry and the step panel for nothing a
player cannot already trigger. Recorded as the "or why not" preview-mode, *Kept current at every
release*, asks for.

## 1.6 Standards check (v2.128.0)

| Rule | Status | Evidence |
|---|---|---|
| preview-mode (opening bullets): a positionable display ships a preview; the test mode, or the exception where unlocking is the preview and *Lock frame* is its switch | **Compliant, by the exception** (see the note under this table) | `settings/Schema.lua:723-727` (`lockIsPreview = true`); `modules/Unlock.lua:8-10`; no `test` verb (`tests/test_slash.lua:54`) |
| options-ui-§15: no *Test mode* row in an addon whose unlocked view is its test mode; *Lock frame* the switch; the composed rows' words the composer's with `notes` | Compliant | `settings/Schema.lua:690-745`; `tests/test_schema.lua:386` |
| preview-mode: same render path as live data (SHOULD) | Compliant | `modules/Canvas.lua:842-848` |
| preview-mode: cleared on re-lock where unlocking is the preview | Compliant | `modules/Unlock.lua:223-227`, `:263-276`; matrix 1 row 14 |
| preview-mode: the marker and the strip (anti-pattern #97, anti-pattern #118) | Not applicable: the rule covers the explicit test mode only, and not the unlock exception | preview-mode, the marker paragraph's last sentence |
| launcher-§2: the *Locked* entry drives the same handler; grayed while disabled | Compliant | `core/LauncherSetup.lua:115-126`; `tests/test_launcher.lua:174`, `:221` |
| skinning-§10: the picker enters the unlock view, its eye toggles it through the same handler, every close restores it | Compliant | `core/SkinSetup.lua:283-345`; `tests/test_skin_picker.lua:350-491` |
| slash-commands-§8: `lock` / `unlock` as the reserved pair, through the one write seam with a read-back echo | Compliant | `settings/Slash.lua:443-468`; `tests/test_slash.lua:64` |
| slash-commands-§7: unlock does not beat the stand-down | Compliant | `modules/Canvas.lua:811-848`; `tests/test_disabled.lua:253` |
| frame-layering-§2: the overlay sits in the chrome band and takes no mouse | Compliant | `modules/Unlock.lua:63-74`, `:120-123`, `:237-240` |
| events-frames-taint-§2: no unlock handed out in combat | Compliant | `modules/Unlock.lua:393-414`, `:467-495` |
| client-quirks-§2 and forever-quirks: a secret strata read is guarded | Compliant; the case uses a stand-in rather than the kit's simulator (fix list TS-5) | `modules/Unlock.lua:81-90`; `tests/test_layers.lua:224` |
| savedvariables: the preview's state is session-only | Compliant | `core/State.lua`; `tests/test_schema.lua:113` |
| preview-mode, *The in-game simulator* (MAY), anti-pattern #112, anti-pattern #126 | Not applicable: no simulator | 01, group C |
| preview-mode, *Sample characters*, rules 1 to 6, anti-pattern #128 | Not applicable: no person is drawn. The suite asserts none is typed (the SHOULD in that section) | `tests/test_sample_names.lua:105` |
| preview-mode, *Kept current at every release* | Not yet owed: the last release (1.3.0) predates v2.87.0. **The next release owes the `## Preview and simulation data` section** (automated-tests-§5); this bundle is the evidence for its answer | 01, header table |
| testing-§12: a test that cannot fail | One weak case: `tests/test_canvas.lua:276` stays green if `U:Decorate` ignores `showLabels` (fix list TS-3) | matrix 1 row 5 |
| documentation-§3: register `docs/test-sim/` in the Documentation map | Owed at Phase 2b, as the command's step 6 says | `docs/ARCHITECTURE.md` → `## Documentation map` |
| localization | Nothing new is labeled in Phase 1. The addon prints hardcoded English by scope (`docs/smoke-tests.md` *Non-English client*), so a new chat line (TS-1) follows the file it lands in | — |

**A note on the exception's wording.** preview-mode and options-ui-§15 word the exception as unlocking
"shows the display with its placeholder content". Panel Master's unlocked view shows the player's
own panels, and the addon has no placeholder content at all. The exception has been read to cover it
since standard v2.49.0, and every audit since has graded it compliant, which this bundle keeps. The
standard does not say what an addon whose display is entirely player-authored owes for its empty
state (no panels yet) or under *Kept current at every release*, where *Coverage* and *Currency* have
nothing to count. That silence is recorded as a gap row for the standard (03, *Upstream items*).
