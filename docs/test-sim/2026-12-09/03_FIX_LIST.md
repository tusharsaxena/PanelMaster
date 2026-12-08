# Test and sim mode re-look — 03 Fix list (2026-12-09)

Phase 2a, proposed. Nothing here is executed until the owner (or a run lead acting on the owner's
recorded go-ahead) approves rows. Matrix cells are `02_COVERAGE.md` matrix 1 row numbers.

**No P1.** No MUST finding on the preview surface, no fidelity break, no currency error (the data
names no game content).

## The fix list

| ID | Priority | Gap | Closes | Fix kind | Files | Characterization test (red without the fix) | Smoke row owed | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | **P2** | Unlocking a profile with no panels draws nothing and prints only `state.locked = false`; the player sees no sign the preview is on and no way forward. The empty-state line exists for `/pm panels` alone (`settings/Slash.lua:195`) | row 21 | **state**: the unlock's empty view, one chat line from the one handler | `modules/Unlock.lua` (`U:SetUnlocked`, so the verbs, *Lock frame*, the launcher's *Locked* and the picker's eye all get it), `settings/Slash.lua` (reuse the line's text, `:195`) | `tests/test_unlock.lua` "Unlock: unlocking with no panels says how to make one" — fresh profile, `U:SetUnlocked(true)`, assert one chat line containing `/pm new`; and with one panel, assert no such line. `-- red under:` the line removed | FRAME-34: on a fresh profile, `/pm unlock` → one line naming `/pm new <name>`; Result blank | R, F |
| TS-2 | P3 | Unlocking shows a panel General visibility is hiding (`U:Decorate` shows it whatever `spec.shown` says, `modules/Unlock.lua:250-255`), and re-locking hides it again. No case and no smoke row pins either half | row 9 | **suite-only** case + **smoke** | `tests/test_unlock.lua` | "Unlock: a panel General visibility hides is shown while unlocked and hidden again on lock" — visibility `never`, unlock → frame shown; lock → hidden. Characterizes today's behavior (it passes now): `-- red under:` `f:Show()` dropped from `U:Decorate`, or `StripOverlay` not re-hiding | FRAME-35: General visibility *Never*, `/pm unlock` → every panel shows with its outline; `/pm lock` → all gone; Result blank | R, F |
| TS-3 | P3 | *Show names while unlocked* off hides the label, but the only case asserts a repaint count (`tests/test_canvas.lua:276`) and would stay green if `U:Decorate` ignored the setting (testing-§12); no smoke row toggles it | row 5 | **suite-only** case + **smoke** | `tests/test_unlock.lua` (or strengthen `tests/test_canvas.lua:276`) | "Unlock: Show names off hides the overlay label, on shows the panel's name" — assert the label's text and shown state both ways. `-- red under:` `showLabels` ignored at `modules/Unlock.lua:246-248` | FRAME-36: unlocked, untick **Show names while unlocked** → outlines stay, names go; tick → names return; Result blank | R, F |
| TS-4 | P3 | The overlay label is a centered FontString with no width bound (`modules/Unlock.lua:130-131`), and a panel can be as small as 8 x 8 (`core/Constants.lua:88`). How a long name, or a non-ASCII one, reads on the overlay has never been checked in game (LOC-1 checks the picker, the box and `/pm panels`) | row 6 | **smoke** | `docs/smoke-tests.md` | none: the result is visual, and the harness has no font metrics | FRAME-37: a panel named with 30 letters at 8 x 8, and one named `Übersicht`, unlocked → each name is readable and centered on its panel (spilling past a small outline is acceptable), with no `?` or mojibake; Result blank | R, F |
| TS-5 | P3 | The Forever secret-strata case uses a stand-in secret and a hand-installed `issecretvalue` (`tests/test_layers.lua:185-230`), not the kit's simulator | row 22 | **suite-only** (depth) | `tests/test_layers.lua` | Rewrite the three `U.PanelStrata` secret cases on `Kit.secret` / `Kit.installSecretValue` with the restore in teardown, keeping the armed rank table. `-- red under:` the `NS.Compat.IsSecret` guard removed at `modules/Unlock.lua:87` | none (FOREVER-7 already covers it in game) | F |

**Test churn.** None of these moves an existing case's expectations. TS-3 either adds a case or
strengthens `tests/test_canvas.lua:276`; TS-5 rewrites three cases in place, so the case count does
not move for it. TS-1, TS-2 and TS-3 add up to three cases, which moves `docs/test-cases.md` and the
README badge.

## Trade-offs

- **One data set against many states.** There is no data set to grow: the preview shows the player's
  own panels. Every row above pins a state of the overlay, not new placeholder content. Adding sample
  panels back was rejected: the addon had them, they leaked into SavedVariables on a `/reload` with
  test mode on, and the sweep that cleans up after them still runs (`core/Database.lua:25-59`).
- **TS-1's shape.** A chat line from the one handler, rather than a placeholder rectangle on screen.
  A placeholder panel is exactly the retired machinery. One line costs nothing when there are
  panels, because it prints only when the registry is empty. Put in `U:SetUnlocked`, not in
  `Sl:CliLock`, so every surface onto the switch gets it (preview-mode: one handler). It must not
  print on a lock, on a deferred unlock (combat) or while stood down.
- **Overflow without noise.** TS-4 is tuned to the minimum panel size (8 x 8) at the default font,
  where overflow is certain; the expectation accepts a label wider than its panel, because clipping a
  name the player is trying to find is worse.
- **Determinism.** Nothing random anywhere in the preview.
- **A scenario against a suite case.** No scenario: see `02_COVERAGE.md`, *Event-driven features with
  no scenario step*. TS-2 and TS-3 are cheap cases on edge paths, as the command advises.
- **Per-client.** The overlay is one code path; TS-1 to TS-4 apply to both clients and their smoke
  rows run on Retail with the client column saying both. TS-5 is Forever's secret read.

## Side findings (reported, left alone)

- **The overlay label is unbounded** (`modules/Unlock.lua:130-131`). Not a defect on its own; TS-4
  checks how it reads. If FRAME-37 fails, the fix is a render change for `/dev-copilot:review`'s lane,
  not this command's.

## Upstream items

- **Library (LibKa0s): none.** The addon consumes no Sim, Widgets strip or sample data.
- **Standard: one gap row**, written to the run's gaps file: preview-mode and options-ui-§15 word the
  unlock exception around "placeholder content", and *Kept current at every release* assumes a
  placeholder data set. Neither says what an addon whose display is entirely the player's own content
  owes: its empty state (TS-1's question), or which release answer fits when *Coverage* and
  *Currency* have nothing to count (*Current* reads as if a re-look of data happened; *Not applicable*
  is reserved for frameless addons).

## Deferred carry-overs

None. No earlier `docs/test-sim/` bundle, and no release answer recorded.

## Open decisions (recommendations)

1. **Which rows to take now.** Recommend **all five**: TS-1 is the one player-visible gap, and TS-2 to
   TS-5 are small cases and smoke rows.
2. **TS-1's wording.** Recommend the existing line's text, so the two empty states read alike:
   `No panels yet — make one with /pm new <name>` (`settings/Slash.lua:195`).
3. **TS-3's home.** Recommend a new case in `tests/test_unlock.lua` and leaving
   `tests/test_canvas.lua:276` as it is (it pins the repaint, which is its own fact).
4. **Smoke IDs.** FRAME-34 to FRAME-37 continue the FRAME series (FRAME-1 to 33 today); the index row
   in `docs/smoke-tests.md` moves to "FRAME-1 to 37".
