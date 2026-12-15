# Test and sim mode re-look — 03 Fix list (2026-12-14)

Phase 2a. The cells under *Closes* refer to rows in `02_COVERAGE.md`'s matrices (F1 fade, F2 slider
preview, F3 label, F4 attach). Every row below is on one of the four focus features, so every row is
**APPROVED** (see *Owner approval*).

**No P1.** There is no MUST finding on the preview surface, no fidelity break (no data set or step
exists to go stale), and no currency error (the batch's data names no game content).

## Owner approval

The owner's instruction, given in the conversation that started this run (2026-12-14), is: *"add
test mode/sim mode data for all the new features you added - e.g. in AbsorbTracker, should add sim
mode data for the new heal absorbs"*. Under it, the run lead approves:

- every P1 row (there are none);
- every P2 and P3 row that closes a gap on one of the four features the 2026-12-13 issue batch added:
  the animated mouseover fade (#8), the live slider preview (#5), the text label (#2), and attaching
  to a target frame with per-side padding (#13). That covers test-mode data, a held state word, a
  characterization case, a smoke row and a doc line.

Rows about older features would be DEFERRED for the owner to choose later. This re-look found none
(see *Deferred*).

**What "test-mode data" means here.** Panel Master's preview is the unlock view of the player's own
panels (preview-mode, player-authored displays). There is no sample data set to grow, and the
standard rules out inventing one. So the instruction is carried out by making the unlock view draw
each new feature's states (TS-1, the one `state` row), pinning what it draws on entry and on exit
(TS-2, TS-3, TS-5, TS-6), pinning the previews and the secret path the batch left without cases
(TS-4, TS-7), and adding the in-game checks (TS-8 to TS-10) and the docs (TS-11).

## The fix list

| ID | Priority | Status | Gap | Closes | Fix kind | Files | Characterization test (red without the fix) | Smoke row owed | Clients |
|---|---|---|---|---|---|---|---|---|---|
| TS-1 | **P2** | **APPROVED** | The unlock view draws an attached panel exactly like a free one: an outline and its bare name (`modules/Unlock.lua:249-250`). The player learns it is attached only when a drag is refused. They do not learn that its target is hidden, so the panel vanishes on lock, or that it is waiting for a frame that does not exist. Those are three states the player meets live that the preview cannot show | F4-6 (and the words for F4-4, F4-8) | **state**: the overlay name carries the panel's attach state, as preview-mode's *Exception* allows (*its placeholder MAY show more than one state*, each instance its own). No switch, no verb | `modules/Unlock.lua` (`U:Decorate`: a published `U.OverlayName(f, rec)`, which reads `f.__attached`, `NS.PanelAttach.TargetName(rec)` and `NS.PanelAttach.Visible`) | `tests/test_attach.lua` "Attach: the unlock name says attached, hidden or waiting". Unlocked: a panel on a shown target reads `Docked (attached to PMTestDock)`. Its target hidden reads `Docked (attached to PMTestDock, which is hidden)`, and that updates through the target's `OnShow`/`OnHide` hook while unlocked. A panel naming `NoSuchFrame` reads `Waiting (waiting for NoSuchFrame)`. A free panel reads its bare name. With *Show names while unlocked* off, the label is hidden. `-- red under:` `U:Decorate` setting `rec.name` alone (today) | ATTACH-15 (with TS-3), FOREVER-16. **ATTACH-10's expectation is reworded** to the new name (it is unsigned, so no sign-off is lost) | R, F |
| TS-2 | P3 | **APPROVED** | The unlocked half of "hides with the target" is pinned (`tests/test_attach.lua:178-195`, last assertion), but re-locking, which puts the hide back, is not. preview-mode's *Placement outranks a visibility rule* says the rule applies again on re-lock. No smoke row unlocks a panel over a hidden target | F4-4, F4-5 | **suite-only** case + **smoke** | `tests/test_attach.lua` | "Attach: a panel shown over its hidden target while unlocked hides again on lock". Target hidden, unlock: shown. Lock: hidden. Show the target: shown. This characterizes today's behavior and passes before any change. `-- red under:` the lock path not re-rendering (`U:SetUnlocked(false)` skipping its `Canvas:RenderAll`), or `U:StripOverlay` re-showing the frame | ATTACH-14: attach to `CharacterFrame` and close it, then `/pm unlock`. The panel shows where the character window sits, with its outline. `/pm lock`: it is gone. Press C: it is back | R, F |
| TS-3 | P3 | **APPROVED** | A panel waiting for its target is not attached, so the unlock view lets it be dragged and the drop writes the manual geometry it falls back to. The code intends this ("it stays editable then", PM-13's commit message), but no case or smoke row pins it, and the refusal guard reads `frame.__attached`, so a change to read the record's name instead would silently freeze waiting panels | F4-8 | **suite-only** case (+ a step in TS-1's smoke row) | `tests/test_attach.lua` | "Attach: a waiting panel stays draggable while unlocked, and its drop writes the fallback geometry". `attachTo` is `NoSuchFrame`. Unlock, then `OnDragStart`: `StartMoving` is called with no refusal line. `OnDragStop` writes `x`/`y`. This characterizes today's behavior. `-- red under:` the drag guard reading `A.TargetName(rec)` in place of `frame.__attached` | in ATTACH-15 | R, F |
| TS-4 | P3 | **APPROVED** | The four paddings joined the live-preview set (`settings/PanelEditorTabs.lua:115-118`), but the only case checks set membership (`tests/test_panels_page.lua:812`). No case drags a padding and watches `Canvas:Preview` re-anchor the attached panel through `PanelAttach.Prepare` with no write. That path reads its pads from the record copy it is given | F2-7 | **suite-only** case | `tests/test_panels_page.lua` | "Panels page: dragging Left padding re-anchors an attached panel live and writes once, on release". Each `OnValueChanged` moves the frame's TOPLEFT x offset to `-v`, and the record's `padLeft` does not move. The release writes exactly one `Registry:Set`. `-- red under:` `A.Prepare` / `A.Pads` reading the stored record (`NS.Registry:Get(rec.id)`) in place of the record it is handed | none (ATTACH-3 already drags a padding live) | R, F |
| TS-5 | P3 | **APPROVED** | A preview repaints through `paint`, so an unlocked panel keeps its outline and its drag while a slider moves it (PANEL-41's last sentence). No case pins it. A preview that skipped the decorate step would leave an unlocked panel without its outline in mid-drag | F2-6 | **suite-only** case | `tests/test_panels_page.lua` | "Panels page: a live preview of an unlocked panel keeps its outline and its drag". Unlocked. A Width `OnValueChanged` leaves `f.overlay`'s edges shown at the new size and the frame movable and mouse-enabled. `-- red under:` `Canvas:Preview` painting without `NS.Unlock:Decorate` | none (PANEL-41 covers it in game) | R, F |
| TS-6 | P3 | **APPROVED** | #8 says that on lock a faded panel "fades down from here rather than snapping" (`modules/Canvas.lua:701-704`), which is how the player leaves the unlock view. No case pins it, and LOOK-27 was signed on 2026-10-10, before the fade was animated | F1-7 | **suite-only** case + **smoke** | `tests/test_media.lua` | "Canvas: locking a faded panel fades it down from full instead of snapping". Faded opacity 0. Unlock, then visit: alpha 1. Lock, then one frame of `dt` = 0.05: alpha strictly between 0 and 1. After `FADE_OUT`: 0. `-- red under:` `f.__fadeAlpha = spec.alpha` removed from the unlocked branch (`:703`) | LOOK-33: a panel with *Fade unless hovered* and *Faded opacity* 0, unlocked, so it shows fully. Cursor away, then `/pm lock`: it fades out over about 0.3 s rather than vanishing at once | R, F |
| TS-7 | P3 | **APPROVED** | `A.Visible` and `A.Measure` guard a secret answer with `NS.Compat.IsSecret` (client-quirks-§2, forever-quirks-§3), but no case feeds them one. Only plain values reach the path. The kit's `Kit.secret` alone cannot fail here: a secret's truthiness is not trapped (`A.Visible`'s `v and true`), and `type(v) ~= "number"` stops a table-shaped secret in `number()` even without the guard (testing-§12) | F4-15 | **suite-only** case (depth) | `tests/test_attach.lua` | "Attach: a secret visibility or size from the client counts as visible and unmeasured". On `Kit.secret` / `Kit.installSecretValue`, restored in teardown: a secret `IsVisible` answer gives `A.Visible` → true, **and a spy shows the value went through `NS.Compat.IsSecret`**. With the body's `type` answering a secret as the client does (`"number"`, the `clientType` device the 2026-12-09 TS-5 used in `tests/test_layers.lua`), a secret `GetWidth` gives `A.Measure` → nil, and the art fits the stored size. `-- red under:` `secret(v)` removed from `A.Visible` or from `number()` | none (cannot be forced in game) | R, F |
| TS-8 | P3 | **APPROVED** | Non-ASCII label text is cut safely in storage (`tests/test_label.lua:92`), but no smoke row draws it on a panel. Whether the default face draws accented letters, and how the ellipsis lands on them, is seen only in game | F3-6 | **smoke** | `docs/smoke-tests.md` | none (the result is visual, and the harness has no glyphs) | LABEL-12: label text `Übersicht · Dégâts` in **Friz Quadrata TT**: every letter draws, with no `?` or box. Narrow the panel until it truncates: the text ends in `...`, with no broken character | R, F |
| TS-9 | P3 | **APPROVED** | An attached panel's label box refits when its target resizes (`tests/test_attach.lua:197`), but ATTACH-4 resizes a target whose panel carries no label | F3-11 | **smoke** | `docs/smoke-tests.md` | none (K exists) | ATTACH-16: attached to `ChatFrame1` with a CENTER label longer than the window. Resize the chat window narrower and wider: the label stays centered on the panel and truncates at the new width, live | R |
| TS-10 | P3 | **APPROVED** | The animated fade has no in-game check on WoW Forever. FOREVER-13 to FOREVER-15 cover the other three features. The driver is the same code, but the frame clock and `MouseIsOver` are the client's | F1-10 | **smoke** | `docs/smoke-tests.md` | none | FOREVER-16: on the Forever client, run LOOK-30, LOOK-31, LOOK-33 and ATTACH-15 on one panel | F |
| TS-11 | P3 | **APPROVED** | No doc says what the unlock view does with the new features. `docs/rendering.md:29-30` says the fade is suspended while unlocked, but not that it fades down on lock. Nothing describes an attached panel under unlock: shown though its target is hidden, hidden again on lock, its overlay words, the drag refused, a waiting panel draggable | (doc for TS-1 to TS-10) | **doc** | `docs/rendering.md` (the unlock and fade paragraphs, the attach section), `docs/settings-panel.md` (*Attach to a frame*: what unlock shows), `docs/smoke-tests.md` (index rows: LOOK-1 to 33, LABEL-1 to 12, ATTACH-1 to 16, FOREVER-1 to 16, plus the "Owed by" note), `docs/test-cases.md` and the README test badge (regenerated), `docs/testing.md` suite rows if a count moves | none | none | R, F |

**Test churn.** No existing case changes its expectation. TS-1 changes the overlay text for attached
and waiting panels only. Every case that asserts the overlay reads `rec.name`
(`tests/test_unlock.lua:425`, `tests/test_skin_unlock.lua`) uses a free panel. TS-1 to TS-7 add seven
cases (TS-2 may instead extend `tests/test_attach.lua:178`, leaving six), so `docs/test-cases.md` and
the README badge move. ATTACH-10's wording moves with TS-1. Its Result is blank, so no sign-off is
cleared. LOOK-27 is left as signed: its steps and expectation are unchanged, and LOOK-33 adds the
fade down.

## Trade-offs

- **One data set against many states.** There is no data set. TS-1 is the "held state" this addon can
  have: each panel draws its own attach state from its own record, inside the unlocked view. That is
  the *Exception*'s v2.129.0 MAY, with no second switch and no `unlock <state>` verb (anti-pattern #80).
  Sample panels were rejected again, for the 2026-12-09 reason: the addon had them, and they leaked
  into SavedVariables.
- **TS-1's words.** Plain English in parentheses after the name, for three reasons. The overlay name
  is already the panel's identity, so the state follows it and never replaces it. The parentheses
  render in every face. The words say what the player will see on lock, which is what makes the state
  worth drawing. They are hidden with the name when *Show names while unlocked* is off, so they are
  never a second marker. The longer string spills past a small panel's outline, as FRAME-37 already
  accepts for a long name.
- **Overflow without noise.** TS-8 and TS-9 are tuned to the default face (Friz Quadrata TT, 14) and a
  chat-window-sized panel, where truncation is certain once the window narrows.
- **Determinism.** Nothing random in any preview.
- **A scenario against a suite case.** No scenario: see `02_COVERAGE.md`, *Event-driven features with
  no scenario step*. TS-2 to TS-7 are cheap cases on edge paths, which is where the command puts cases.
- **Per client.** All rows run under both kit profiles. TS-10 is the Forever in-game check, and TS-9
  runs on Retail (FOREVER-15 already attaches on Forever).

## Claude's calls (open decisions, made by the run lead under the owner's instruction)

1. **Rows taken:** all eleven, TS-1 to TS-11. Every one is on a focus feature.
2. **State words (TS-1):** `(attached to <target>)`, `(attached to <target>, which is hidden)` and
   `(waiting for <target>)`, appended to the overlay name. A panel whose attach is refused for a loop
   or by the client reads `(waiting for <target>)` too. The editor's status line says why, and the
   overlay does not repeat it. English literals, like the drag-refusal line beside them
   (`modules/Unlock.lua:365`, `docs/localization.md`).
3. **Scenario names:** none. No simulator is adopted (`02_COVERAGE.md`).
4. **Smoke IDs:** LOOK-33, LABEL-12, ATTACH-14 to ATTACH-16, FOREVER-16, continuing each series. The
   index rows move to match.
5. **TS-2's home:** a new case beside `tests/test_attach.lua:178` rather than extending it, so each
   case still pins one fact. Either is acceptable.
6. **TS-7's approach:** the kit's simulator plus an `IsSecret` spy for the boolean read, and the
   2026-12-09 `clientType` device for the size read. A bare `Kit.secret` case would be a test that
   cannot fail (testing-§12).

## Side findings (reported, left alone)

- **An attached panel on a frame that has never been laid out.** The size comes from the two anchors.
  A hidden target that has no size yet (sized only by anchors, never shown) leaves the panel at its
  paddings' size, possibly 0 x 0. While unlocked, its outline can then be too small to find.
  `A.Measure`'s `math.max(1, …)` sizes the art and label box, not the frame. This is a render edge,
  not seen in game, and belongs to `/dev-copilot:review`. TS-2's smoke row (`CharacterFrame`, laid out
  once opened) does not hit it.
- **The label's sliders do not preview live.** *Label X offset*, *Label Y offset* and *Font size*
  commit on release (`settings/PanelEditorLabel.lua:78`, `:107-110`), because #5 scoped the preview to the
  geometry fields. A player tuning a label sees each change only on release. This is a feature idea
  for an issue, not a test/sim gap.
- **The overlay name over a CENTER label.** By design the gold name draws over the label while
  unlocked (LABEL-7). TS-1's longer words widen that overlap on a small panel. This is accepted, and
  ATTACH-15 asks the tester to note how it reads.
- **The CurseForge showcase deck predates the batch.** No slide shows a label or an attached panel.
  That is `/dev-copilot:wow-screenshot-showcase`'s job, not test data.

## Upstream items

- **Library (LibKa0s): none new.** The 2026-12-09 run already recorded a kit helper for a client-shaped
  `type` of a secret, which TS-7 needs again.
- **Standard: two clarifications**, recorded for the run's gaps file:
  1. preview-mode's marker paragraph counts "an editor's live preview drawn on the real display" as a
     *flavor* of test mode that owes the marker. It does not say whether that covers an editor in a
     **player-authored** display whose live preview draws the player's own record with one value
     uncommitted (no test-mode switch exists, no synthetic data, and it lasts only for the drag). This
     bundle reads it as outside the rule (`02_COVERAGE.md`).
  2. *Placement outranks a visibility rule* names General visibility and a display's own visibility
     rules. It does not say whether a rule that hides a display with **another frame** (attach's hide
     with the target) is one of them. This bundle reads it as one, which is what the addon already
     does.

## Deferred

- **Carry-overs:** none. The 2026-12-09 bundle's five rows were all executed, and the 2.0.0 release
  answer recorded *Refreshed*.
- **Older features:** none found. The whole-addon inventory (01, groups A to H) shows no change to
  the older parts of the unlock view since 2026-12-09, and FRAME-34 to FRAME-37 are signed.
