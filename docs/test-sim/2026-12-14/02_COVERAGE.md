# Test and sim mode re-look — 02 Coverage and standards check (2026-12-14)

Marks as the command defines them:

- `U`: the unlock preview draws it.
- `P`: a one-shot preview draws it (here, the editor's live slider preview).
- `L`: the **live display** draws it on demand, with no event to wait for (a hover, a typed setting).
  This addon's display is the player's own content, so a state the locked panel shows the moment the
  player sets it is not a gap in the sense of preview-mode. It is marked so that it is not confused
  with `U`.
- `K:<file>:<line>`: a headless case covers it.
- `M:<ID>`: a smoke row checks it in game (`*` = unsigned).
- `—`: not covered.
- `n/a`: cannot apply.

There is no test-mode data set (`T`) and no scenario (`S`), so those columns are left out.

The addon is `retail+forever`, and all four features are one code path on both clients. The last
column says where an in-game check runs. A Forever `M` exists only where a FOREVER row names it.

## Matrix F1 — Animated mouseover fade (#8)

| # | Row (state) | U | P / L | K | M | Clients |
|---|---|---|---|---|---|---|
| 1 | Rests at *Faded opacity* (0 to *Opacity*) | n/a (held full while unlocked) | L | K:test_media:613, :596-611 | M:LOOK-24 | R |
| 2 | Rises over `FADE_IN` (0.15 s) | n/a | L (hover) | K:test_media:708 | M:LOOK-30* | R |
| 3 | Falls over `FADE_OUT` (0.3 s), slower | n/a | L | K:test_media:721 | M:LOOK-30* | R |
| 4 | Reversal mid-fade, no jump | n/a | L | K:test_media:736 | M:LOOK-31* | R |
| 5 | A re-render mid-hover keeps the reached alpha | n/a | L | K:test_media:768, :784 | M:LOOK-32* | R |
| 6 | Unlocked (global or per panel): held at full alpha | U | — | K:test_media:680, :690 | M:LOOK-27 (signed before #8) | R |
| 7 | **Locked again: fades down from full instead of snapping** | U (exit) | — | **—** | **—** (LOOK-27 says only "the fade resumes") | R, F |
| 8 | The label fades with the panel | n/a | L | — (client alpha inheritance, no harness) | M:LABEL-7* | R |
| 9 | Released frame forgets the reached alpha | n/a | — | K:test_media:800 | n/a (no visible state) | R |
| 10 | **On the Forever client** | n/a | L | (suite runs under both profiles) | **—** (FOREVER-13 to FOREVER-15 cover the other three features) | F |
| 11 | In combat the driver keeps running; `MouseIsOver` is pcalled | n/a (unlock is put away) | L | K:test_media (plain booleans) | M:LOOK-30* (out of combat) | R |

## Matrix F2 — Live slider preview (#5)

| # | Row (state) | U | P / L | K | M | Clients |
|---|---|---|---|---|---|---|
| 1 | Width / Height / scale / X / Y follow the drag, no write, no bus | U (if unlocked) | P | K:test_panels_page:821 | M:PANEL-41*, M:FOREVER-13* | R, F |
| 2 | One write per gesture | n/a | P | K:test_panels_page:821 | M:PANEL-42* | R |
| 3 | Wheel nudge commits after the debounce | n/a | P | K:test_panels_page:848 | M:PANEL-43* | R |
| 4 | Button held still: no commit, no snap-back | n/a | P | K:test_panels_page:865 | M:PANEL-42*, M:FOREVER-13* | R, F |
| 5 | A non-geometry slider (opacity, level, art, label size and offsets) commits on release, no preview | n/a | — | K:test_panels_page:893 | — (nothing to see mid-drag) | R |
| 6 | **Previewed while unlocked: outline and name follow, the panel stays draggable** | U | P | **—** | M:PANEL-41* (last sentence) | R |
| 7 | **A padding drag re-anchors an attached panel live** | U (if unlocked) | P | **—** (`:812` checks set membership only) | M:ATTACH-3* | R, F |
| 8 | Border, accent, artwork and label box follow the previewed size | U | P | K:test_panels_page:821 (asserts `__spec.width`; the parts are BuildSpec's) | M:PANEL-41* | R |
| 9 | A refused write repaints from the record | n/a | P | — (edge; no visible state beyond the snap-back) | — | R |

## Matrix F3 — Text label (#2)

| # | Row (state) | U | P / L | K | M | Clients |
|---|---|---|---|---|---|---|
| 1 | Off, and on with empty text: nothing drawn | U | L | K:test_label:187, :222 | M:LABEL-1*, M:LABEL-2* | R |
| 2 | Text, face, size 6 to 48, outline, shadow | U | L | K:test_label:228, :260, :193 | M:LABEL-3*, M:FOREVER-14* | R, F |
| 3 | Color, class color | U | L | K:test_label:212 | M:LABEL-4* | R |
| 4 | Nine points, offsets, justification | U | L | K:test_label:200 | M:LABEL-5*, M:FOREVER-14* | R, F |
| 5 | Long text: one line, ellipsis; box never below 1 | U | L | K:test_label:206 | M:LABEL-6* | R |
| 6 | **Non-ASCII text on the panel** | U | L | K:test_label:92 (byte-safe stored cut only) | **—** | R, F |
| 7 | Above art and accent, under the unlock overlay; the gold name over a centered label | U | L | K:test_label:271 | M:LABEL-7* | R |
| 8 | Click-through | n/a | L | K:test_label:252 | M:LABEL-8* | R |
| 9 | A missing font; SetFont nil, false or raising | U | L | K:test_label:299, :316, :340 | M:LABEL-11* | R |
| 10 | A released frame keeps no label | n/a | L | K:test_label:290 | M:LABEL-10* | R |
| 11 | **On an attached panel: the box refits as the target resizes** | U | L | K:test_attach:197 | **—** (ATTACH-4 carries no label) | R, F |

## Matrix F4 — Attach to a target frame (#13)

| # | Row (state) | U | P / L | K | M | Clients |
|---|---|---|---|---|---|---|
| 1 | Pinned to the target with four paddings, + and − | U | L, P | K:test_attach:126 | M:ATTACH-2*, M:ATTACH-3*, M:FOREVER-15* | R, F |
| 2 | Follows a move and a resize | U | L | K:test_attach:197 | M:ATTACH-4* | R |
| 3 | Hides with the target, locked | n/a (unlock shows it) | L | K:test_attach:178 | M:ATTACH-5*, M:FOREVER-15* | R, F |
| 4 | **Unlocked: shown though its target is hidden** (placement outranks visibility) | U | — | K:test_attach:178 (last assertion) | **—** | R, F |
| 5 | **Locked again: hidden again with its hidden target** | U (exit) | — | **—** | **—** | R, F |
| 6 | **Unlocked: the overlay does not say the panel is attached, that its target is hidden, or that it is waiting**; the drag is refused with a line | U (outline and name only) | — | K:test_attach:244 (the refusal) | M:ATTACH-10* (the refusal) | R, F |
| 7 | Waiting for a missing target: manual geometry, found on `ADDON_LOADED` | U | L | K:test_attach:156 | M:ATTACH-7* | R |
| 8 | **Waiting, unlocked: draggable, and the drop writes the fallback geometry** | U | — | **—** | **—** | R, F |
| 9 | Panel-to-panel; the loop guard | U | L | K:test_attach:106, :211 | M:ATTACH-9* | R |
| 10 | An anchor the client refuses falls back | U | L | K:test_attach:226 | M:ATTACH-13* | R |
| 11 | Picker: offered frames, pick, cancel, combat refusal | n/a | L | K:test_attach:265, :277 | M:ATTACH-6*, M:ATTACH-11*, M:FOREVER-15* | R, F |
| 12 | Stood down: hooks inert, nothing shows | n/a | — | K:test_attach:299 | M:ATTACH-12* | R |
| 13 | Copy carries the paddings, not the target | n/a | L | K:test_attach:313 | M:ATTACH-12* | R |
| 14 | The editor's attached answer is the render's | n/a | L | K:test_attach:324 | M:ATTACH-1*, M:ATTACH-2* | R |
| 15 | **A secret visibility or size answer: treated as visible and unmeasured** | n/a | — | **—** (plain values only) | n/a (cannot be forced in game) | R, F |
| 16 | A target that hides or shows in combat | n/a | L | — (the hook reads no combat state) | M:ATTACH-11* | R |

## Totals (focus rows only)

| Matrix | Rows | Drawn by U or P | L only (live, on demand) | Neither (K/M only) | Rows with a gap |
|---|---|---|---|---|---|
| F1 fade | 11 | 2 (6, 7) | 8 (1-5, 8, 10, 11) | 1 (9) | 7 (no K, no M), 10 (no Forever M) |
| F2 preview | 9 | 8 (1-4, 6-9) | 0 | 1 (5) | 6, 7 (no K) |
| F3 label | 11 | 9 (1-7, 9, 11) | 2 (8, 10) | 0 | 6, 11 (no M) |
| F4 attach | 16 | 9 (1, 2, 4-10) | 5 (3, 11, 13, 14, 16) | 2 (12, 15) | 4 (no M), 5 (no K, no M), 6 (the state is not drawn), 8 (no K, no M), 15 (no K) |
| **All** | **47** | **28** | **15** | **4** | **11** |

**Per client.** Every row runs the same code on both clients, and both kit profiles run every `K`. The
in-game Forever checks exist for F2 (FOREVER-13), F3 (FOREVER-14) and F4 (FOREVER-15), and **not for
F1**.

**Shape of the gaps.** Every new feature is drawn by the preview or the live display, and the batch
gave each a broad set of cases and smoke rows. What is missing sits at the edges of the unlock view:
leaving it (F1-7, F4-5), what it says about a state the player is about to meet (F4-6), a state only
the unlock reaches (F4-8), a preview through the unlock (F2-6, F2-7), a defensive secret path (F4-15)
and four in-game checks (F1-10, F3-6, F3-11, F4-4).

## Event-driven features with no scenario step

No simulator is shipped. preview-mode, *The in-game simulator*, makes one a **MAY**. For each
event-driven feature the batch added:

| Feature | Why no scenario | Covered by |
|---|---|---|
| The fade rises and falls under the cursor | Player-driven on demand (a hover). Nothing to script | K:test_media:708-807; M:LOOK-30 to LOOK-32 |
| On lock, a faded panel fades down | Player-driven (the lock). Nothing to script | **—** (fix list TS-6) |
| An attached panel moves, resizes, hides and shows with its target | The player opens and closes the target (a bag, the character window) on demand. A scenario would only fake a `Show` the player can do with one key | K:test_attach:178, :197; M:ATTACH-4, ATTACH-5 |
| A waiting panel attaches when its addon loads | One-off load. The player triggers it by opening a load-on-demand window | K:test_attach:156; M:ATTACH-7 |
| A panel follows a slider | Player-driven | K:test_panels_page:821-905; M:PANEL-41 to PANEL-43 |

None of these makes the player wait for a real event, so the 2026-12-09 answer still holds: a
simulator would add a `LibKa0s-Sim-1.0` adoption, a *Sim mode* row, a launcher entry and a step
panel, and none of them would show anything the player cannot trigger already. This is the "or why
not" that preview-mode, *Kept current at every release*, asks for.

## 1.6 Standards check (v2.132.0)

| Rule | Status | Evidence |
|---|---|---|
| preview-mode, opening, *A display made entirely of player-authored content (v2.129.0)*: the representative content is the player's own content with its edit chrome, and no made-up sample rows | **Compliant.** Every new feature is drawn from the player's records with the unlock chrome. The batch added no sample data | 01, groups A and B |
| preview-mode, test-mode bullet, *Exception*: *Lock frame* is the switch, with no test row or verb. *Its placeholder MAY show more than one state* (each instance its own) | **Compliant.** The batch added no switch. The MAY is the means fix TS-1 uses to show the attach state in the unlock view, which adds no switch and no verb | `settings/Schema.lua:723-727` |
| preview-mode, *The lock verbs take no state argument (MUST NOT)*, anti-pattern #80 | Compliant. No `unlock <state>`. TS-1 keeps to it: the attach state comes from each panel's own record, never from a word the player types | `settings/Slash.lua` lock and unlock |
| preview-mode, *Placement outranks a visibility rule out of combat (MUST, v2.129.0)* | **Compliant for the attach hide** (an attached panel whose target is hidden shows while unlocked, K:test_attach:178). The rule's second half, that the rule applies again on re-lock, **has no case or smoke row for attach** (TS-2). The rule names General visibility and per-display visibility rules. Hide-with-the-target is treated as one here, because the owner ruled it a visibility rule ("the panel is shown only while the target is visible", `modules/PanelAttach.lua:13-15`) | matrix F4 rows 4, 5 |
| preview-mode, the marker (anti-pattern #97) | Not applicable to the unlock view (the rule's own carve-out for the *Exception*) | preview-mode, marker paragraph |
| preview-mode, the marker, *A flavor is … an editor's live preview drawn on the real display* | **Compliant: outside the rule, by reading.** The slider preview is not turned on by a test-mode switch family (this addon has none). It draws the player's own record with the one value they are dragging, not placeholder or synthetic data, and it lasts only for the drag and its 0.3 s debounce. The text does not say how a live editor preview in a player-authored display is graded, so this is recorded as an upstream clarification (`03_FIX_LIST.md`) | 01, group D |
| preview-mode: same render path as live data (SHOULD) | **Compliant.** `Canvas:Preview` paints through `paint`, the render's own body, including attach and decorate | `modules/Canvas.lua:881-964` |
| preview-mode: cleared on re-lock where unlocking is the preview | Compliant for the overlay (2026-12-09). **The fade's exit and the attach hide's return are not pinned** (TS-6, TS-2) | matrix F1-7, F4-5 |
| preview-mode, *Kept current at every release*, **Coverage** (for a player-authored display, the edit chrome and the empty-state line) | **Owed at the next release.** The batch changed what the edit chrome does for two features (the drag refusal, the fade held at full). A configurable display state the unlock view does not draw (the faded state, row F1-1) is recorded here, with the reason: the unlock view holds faded panels at full alpha so they can be found, and the locked live panel shows the faded state on demand. The next `## Preview and simulation data` should cite this bundle | matrices above |
| preview-mode, *Kept current*, **Currency** | Satisfied: the batch's data names no game content | 01, 1.4 |
| preview-mode, *Kept current*, **Fidelity** | Compliant: no data or step exists to go stale. Every field the editor previews is in the schema (`K:test_panels_page:812`) | — |
| preview-mode, *Sample characters* (rules 1 to 6), anti-pattern #128 | Not applicable: no person is drawn. `tests/test_sample_names.lua:105` still guards it | 01, group E |
| preview-mode, *The in-game simulator* (MAY), anti-patterns #112 and #126 | Not applicable: no simulator | 01, group C |
| options-ui-§15: Master controls, *Lock frame* only, no *Test mode* row | Compliant (unchanged) | `tests/test_schema.lua:386` |
| skinning-§10: the picker enters the unlock view | Compliant (unchanged). The new overlay words (TS-1) use the label's existing `accent` role and no new color | `modules/Unlock.lua:133-135` |
| frame-layering-§2: edit chrome in the chrome band | Compliant. The label sits at rung 9, under the overlay's rung 10. The overlay stays in the chrome band | `core/Constants.lua:333-337`; K:test_label:271 |
| slash-commands-§7: the stand-down is total | Compliant. Attach hooks are inert while stood down, and a preview paints through the stand-down rung | K:test_attach:299; `modules/Canvas.lua:881-930` |
| slash-commands-§8: `lock` / `unlock` | Compliant (unchanged) | — |
| events-frames-taint: hooks on another addon's or Blizzard's frame | Compliant. `HookScript` post-hooks, once per target, pcalled (`modules/PanelAttach.lua:168-174`). Nothing is sent | — |
| client-quirks-§2, forever-quirks-§3: secret reads | The guard exists. **No case drives it with a secret** (TS-7). The kit's simulator alone cannot fail on it, because of the Lua 5.1 limits in `tests/_kit/secrets.lua`'s header | 01, 1.5 |
| testing-§12: a test that cannot fail | No such case among the batch's. TS-7's design has to avoid writing one (see its row) | 01, group F |
| testing-§13: characterization first | Owed at Phase 2b. Every TS row names its case and the mutation that turns it red | `03_FIX_LIST.md` |
| localization | The addon's chat and overlay words are English by scope (`docs/localization.md`). The drag refusal (PM-13) is a literal, and TS-1's words follow that file | `modules/Unlock.lua:365` |
| documentation-§3: `docs/test-sim/` in the Documentation map | Already registered (`docs/ARCHITECTURE.md:311`) | — |
| automated-tests-§5: the release answer | The next release owes `## Preview and simulation data`. This bundle and its Phase 2 commits are the evidence for *Refreshed* | — |
