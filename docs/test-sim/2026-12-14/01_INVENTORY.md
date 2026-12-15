# Test and sim mode re-look — 01 Inventory (2026-12-14)

`/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0), Phase 1. Read-only on addon code. Branch
`feat/2026-12-14-test-sim`, HEAD `86b78d6` (the merge of `feat/2026-12-13-issue-batch`).

**Focus area:** the four features the 2026-12-13 issue batch added (merged 2026-12-14):

| Issue | Feature | Commit |
|---|---|---|
| #8 | The mouseover fade is animated instead of snapping | `7c079e8` PM-8 |
| #5 | The editor's geometry sliders preview live, one write per gesture | `596a279` PM-5 |
| #2 | An optional text label inside a panel | `624e765` PM-2, `f76eb6c` PM-REV |
| #13 | Attach a panel to a target frame, with per-side padding | `8bd367b` PM-13 |

The inventory and the standards check still cover the whole addon. The matrix in `02_COVERAGE.md`
holds the four features' rows only. The rest of the unlock preview was re-looked on 2026-12-09
(`docs/test-sim/2026-12-09/`) and has not changed apart from the attach hooks in `modules/Unlock.lua`.

| Input | Value |
|---|---|
| Standard | **v2.132.0** (2026-12-14), fetched raw from `tusharsaxena/WowAddonStandards` `master`: `STANDARDS.md`, then by following its Sections list `preview-mode`, `options-ui`, `launcher`, `slash-commands`, `skinning`, `standalone-windows`, `frame-layering`, `compat`, `clients`, `client-quirks`, `forever-quirks`, `events-frames-taint`, `localization`, `savedvariables`, `library-stack`, `testing`, `automated-tests`, `documentation`, `anti-patterns` |
| LibKa0s | **v1.133.0** (`CLAUDE.md` provenance line). `LibKa0s-Sim-1.0` is vendored at minor 9 and not consumed. Its document at the tag is `docs/api/Sim/version-9.3.13.7-docs.md`. Nothing in it binds an addon that has not adopted the major. `LibKa0s-Widgets-1.0` is adopted for its frame picker alone (#13, `core/Compat.lua` `ResolveFrame`, `PickFrame`, `StopFramePick`), and none of its preview surfaces (`TestStrip`, `DragHandle`) are used |
| Clients | `retail+forever` (`scripts/roster_clients.py PanelMaster`) |
| Previous deep re-look | `docs/test-sim/2026-12-09/`. All five rows (TS-1 to TS-5) were executed. FRAME-34 to FRAME-37 have no deferred row and are signed off (owner-marked 2026-12-10) |
| Previous release answer | `docs/automated-tests/20261210-233338/ANALYSIS.md` → `## Preview and simulation data`: **Refreshed** (2.0.0, 2026-12-10), citing the 2026-12-09 bundle. The four focus features came after it, so the next release's answer has to cover them |
| Fresh audit | `docs/audits/2026-12-08/`, no preview-mode finding. It predates the batch |
| Ratified deviations | `docs/ARCHITECTURE.md` → `## Documented deviations` has no preview-mode or simulator row. The `performance-§1` (Perf) row was re-argued for the fade's per-frame phase (#8), and it has nothing to do with the preview |

## What this addon is, for this command

Panel Master draws plain backdrop panels that the player creates and places. **The display is
entirely player-authored**, so preview-mode's v2.129.0 paragraph on player-authored displays
applies. Its representative content is the player's own panels drawn with their edit chrome (an
outline and a name label). It ships no made-up sample rows. Its preview is the **unlock view**, under
the test-mode bullet's *Exception*: *Lock frame* is the switch, and there is no separate test mode,
row or `test` verb (`settings/Schema.lua:723-727`, `lockIsPreview = true`). No simulator is shipped.

So for this addon, "test-mode data for a new feature" means two things: **what the unlock view draws
for that feature's states**, and the cases and smoke rows that pin those states. Inventing sample
panels is not an option. That machinery was retired, and only its load-time sweep is left
(`core/Database.lua:25-59`).

## 1.1 What the four features draw

### #8 Animated mouseover fade

| Item | Evidence |
|---|---|
| What it draws | A panel with *Fade unless hovered* rests at *Faded opacity*. Under the cursor it ramps to *Opacity* over `C.MOUSEOVER_FADE_IN` (0.15 s) and back down over `C.MOUSEOVER_FADE_OUT` (0.3 s) (`core/Constants.lua:156-157`). There is no per-panel duration setting (the PM-8 decision) |
| Driver | One shared `OnUpdate` (`modules/Canvas.lua:693-760`). It polls at 10 Hz when settled and runs every frame while any panel is fading. Each frame remembers the alpha its fade reached (`f.__fadeAlpha`), and a re-render keeps that alpha (`Canvas.RenderAlpha`, `:659-672`) |
| Under the unlock view | The fade is suspended. The panel is held at full alpha every visit (`:701-704`) and by `U:Decorate` (`modules/Unlock.lua:252-257`). The code comment says that **on lock it fades down from there rather than snapping** (`modules/Canvas.lua:701-703`) |
| States | resting faded, rising, falling, reversed mid-fade, settled at hover, a re-render mid-hover, unlocked (held full), locked again (fades down), released frame (forgets the reached alpha), Faded opacity 0 and 1, combat (the driver runs in combat) |
| Client | One code path. On both clients `Compat.MouseIsOver` is `pcall`-wrapped (`core/Compat.lua`) |

### #5 Live slider preview in the editor

| Item | Evidence |
|---|---|
| What it draws | While a geometry slider is dragged, the panel frame follows on every step through `Canvas:Preview` (`modules/Canvas.lua:957-964`). It paints a copy of the record built through `BuildSpec`, so the border, accent bars, artwork, label box and unlock overlay follow too. There is no record write and no bus message. The release commits one `Registry:Set`. A change with no release (the mouse wheel) commits after `C.EDITOR_COMMIT_DELAY`, re-armed while the button is held |
| Preview set | `E.PREVIEW_FIELDS` = width, height, x, y, scale, plus the four attach paddings padLeft/padRight/padTop/padBottom (`settings/PanelEditorTabs.lua:115-118`). Every other slider commits on release with no preview: opacity, frame level, artwork, and the label's font size and offsets |
| Path | `paint(rec)` (`modules/Canvas.lua:881`): the show ladder, the stand-down rung, `PanelAttach.Prepare` (`:935`), `applySpec`, then `U:Decorate` (`:940`). A preview is a render of a record that is not stored |
| States | a drag step, a release, a wheel nudge, a button held still, a refused write (repaint from the record, `settings/PanelEditorTabs.lua:214`), **the panel unlocked while previewed** (the overlay follows), **an attached panel's padding previewed** (Prepare re-anchors from the copy), a stood-down addon |

### #2 Optional text label

| Item | Evidence |
|---|---|
| What it draws | One line of text on a child frame of the panel (`modules/PanelLabel.lua:84-99`), styled per panel: text, face, size (`C.MIN/MAX_LABEL_FONT_SIZE`), outline, shadow, color with class color, one of nine points, X/Y offsets. Its one-line box is the panel's width less the offset, never below 1 (`:43-48`). Long text truncates with the client's ellipsis and never wraps |
| Off and empty | `shown` is false while *Enable label* is off and while the text is empty (`:50-53`, `:63`). Both default off and empty (`core/Constants.lua:534-535`), so no existing panel changed on upgrade |
| Layering | Its own rung, `C.LAYERS.LEVEL.LABEL` = 9, above the artwork and accent bars and **under** the unlock overlay (`UNLOCK` = 10, `core/Constants.lua:333-337`). While the panel is unlocked, the gold overlay name draws over a centered label on purpose: the name is temporary edit chrome (`docs/rendering.md:95-96`) |
| Under the unlock view | It is drawn as configured. The overlay name and a CENTER label (the default point) overlap. The label fades with the panel because it inherits the panel's alpha |
| Face | `Compat.FetchFont`, with a fallback when the face does not load. A `SetFont` that raises or answers `false` falls back, and one that answers nil keeps the face (`modules/PanelLabel.lua:107-110`, PM-REV) |
| States | off, on and empty, short, long (truncated), at the minimum panel size, non-ASCII text (the stored cut is byte-safe, `tests/test_label.lua:92`), each point, each outline, shadow, class color, a missing font, on an attached panel (the box refits to the measured size, `modules/PanelAttach.lua:192-199`), faded, unlocked |

### #13 Attach to a target frame

| Item | Evidence |
|---|---|
| What it draws | A panel whose `attachTo` names a frame that resolves is pinned TOPLEFT and BOTTOMRIGHT to the target, each side pushed out by its padding (`modules/PanelAttach.lua:131-140`, clamped `C.MIN/MAX_ATTACH_PAD` -256..256). It hides with the target, because `spec.shown` folds in `A.Visible` (`:191`). It follows moves through the anchors and resizes through the `OnSizeChanged` hook (`:148-174`) |
| Not attached | An unresolved target, a loop, or an anchor the client refuses falls back to the manual geometry (`:182-199`, `:226` case). The name is re-resolved on `ADDON_LOADED` and on every `RenderAll` (`A.Settle`, `:207-224`) |
| Under the unlock view | `U:Decorate` shows the panel whatever `spec.shown` says (`modules/Unlock.lua:258`), so **an attached panel whose target is hidden is shown while unlocked**, at the hidden target's place. The outline and name are the same as on any other panel. **The drag is refused** with a chat line naming the target and how to detach (`modules/Unlock.lua:355-374`). A panel that names a target but is not attached (*waiting*) has no `__attached`, so it stays draggable and its drop writes the manual geometry it falls back to |
| Client reads | `A.Visible` and `A.Measure` treat a secret or refused answer as visible and unmeasured (`modules/PanelAttach.lua:103-128`), through `NS.Compat.IsSecret` |
| States | attached and visible, attached with the target hidden, padding positive and negative, target moved or resized, waiting (no such frame), found later (an addon that loads later), loop refused, anchor refused, detach, panel-to-panel, picker (start, pick, cancel, refused in combat), stood down (hooks inert), copy (paddings carried, target not), unlocked (shown, drag refused), unlocked while waiting (draggable), secret reads |

### Event-driven features the batch added

| Feature, in the player's words | Code |
|---|---|
| A faded panel brightens smoothly under the cursor and dims more slowly when it leaves | `modules/Canvas.lua:693-760` |
| On lock, a faded panel fades down from full instead of snapping | `modules/Canvas.lua:701-704` |
| An attached panel moves, resizes, hides and shows with its target | `modules/PanelAttach.lua:148-174` (hooks) |
| A panel waiting for a frame attaches when that frame's addon loads | `core/PanelMaster.lua` (`ADDON_LOADED`), `A.Settle` |
| A panel follows a slider while it is dragged | `settings/PanelEditorTabs.lua:182-240` |

## 1.2 Inventory of test and sim data

The command's discovery greps were run over tracked files outside `libs/`, `tests/_kit/` and `docs/`.
The name grep lists the artwork `demon*.tga` (a name match only), the CurseForge showcase media
(`media/screenshots/showcase*`, `media/poster/artwork-showcase.*`), `tests/mock_menu.lua`,
`tests/test_database.lua`, `tests/test_sample_names.lua` and `tests/wow_mock.lua`. The switch grep
finds the legacy sweep marker `C.PREVIEW_FIELD`, the comments that say there is no test mode, and
the batch's own `E.PREVIEW_FIELDS` (the live slider preview, `settings/PanelEditorTabs.lua:115-118`).
Nothing new.

### A. Test mode

**None, by the preview-mode exception** (unchanged since 2026-12-09). There is no *Test mode* row
(`settings/Schema.lua:723-727`), no `test` or `preview` verb, and no launcher *Test mode* entry. No
data set exists. The batch added none. The unlock view draws every new feature from the player's own
records (B).

### B. The unlock preview

As inventoried on 2026-12-09 (`docs/test-sim/2026-12-09/01_INVENTORY.md`, group B), with these
changes from the batch:

| Change | Evidence |
|---|---|
| An attached panel refuses the drag and the drop, and prints why | `modules/Unlock.lua:355-374` (PM-13) |
| `paint` attaches before `applySpec`, so the overlay is laid on the attached frame | `modules/Canvas.lua:935-940` |
| A held-full fade alpha is recorded, so the lock fades down | `modules/Canvas.lua:701-704` (PM-8) |
| A live preview repaints through `paint`, so it runs `U:Decorate` | `modules/Canvas.lua:957-964` (PM-5) |
| The label sits one rung under the overlay | `core/Constants.lua:333-337` (PM-2) |

The overlay's name label still reads `rec.name` alone (`modules/Unlock.lua:249-251`). Nothing in the
unlock view says that a panel is attached, that its target is hidden (it will vanish on lock), or that
it is waiting for a target.

### C. The simulator

None. `LibKa0s-Sim-1.0` is vendored and not consumed.

### D. One-shot previews and showcases

| Item | What it draws |
|---|---|
| **The live slider preview (#5), new** | The panel frame at the slider's uncommitted value, for the length of a drag or a debounce (at most `C.EDITOR_COMMIT_DELAY` after the last change). It is the player's own record with one field changed, through the real paint. No marker. See `02_COVERAGE.md`'s standards check for why none is owed |
| The skin picker's eye | The unlock view (unchanged) |
| The label's **Font** picker | The library's per-entry face preview (options-ui-§23). It draws no panel data |
| The CurseForge showcase deck | `media/screenshots/showcase/01-06` predate the batch, so no slide shows a label or an attached panel. This is a showcase concern, not test data (side finding in `03_FIX_LIST.md`) |

### E. Sample people

None. The batch added no person. `tests/test_sample_names.lua:105-124` still asserts that no
`Sample…`/`Mock…` person literal lives outside `tests/`. The new fixtures name panels (`Docked`,
`Follower`, `Grower`) and mock frames (`PMTestDock`, `PMTestShy`, `PMTestGrow`), not people.

### F. Suites (the batch's cases)

| File | Cases | What they pin of the focus features |
|---|---|---|
| `tests/test_media.lua` | `:596-:807` (15 fade cases) | The spec's faded alpha. The rise over `FADE_IN` and the fall over `FADE_OUT` (`:708`, `:721`). A reversal mid-fade (`:736`). 10 Hz settled against per-frame fading. A re-render keeping the reached alpha (`:768`). The clock not reset by a render (`:784`). A released frame forgetting it (`:800`). Unlocked panels held at full alpha, globally and per panel (`:680`, `:690`). **No case locks again and asserts the fade down from full** |
| `tests/test_panels_page.lua` | `:812-:905` (5 preview cases) | The preview set (`:812`, membership only). A Width drag painting live with one write (`:821`). The wheel debounce (`:848`). The held button and no snap (`:865`). A non-geometry slider not previewing (`:893`). **No case previews a padding on an attached panel, and none previews while unlocked** |
| `tests/test_label.lua` | 31 | Fields, defaults, sanitize, CLI, `FetchFont`, the spec (shown, flags, justify, box width, color) and the paint (face, mouse, shadow, the rung under the overlay `:271`, off, release, three face fallbacks). Every paint case drives the real `L.Apply` through `Canvas:Render` |
| `tests/test_attach.lua` | 18 | Fields, sanitize, CLI, the loop guard, pinned with paddings (`:126`), missing then found (`:156`), hiding with the target, with **an unlocked panel shown though its target is hidden** as the case's last assertion (`:178-195`), resize repaint (`:197`), panel-to-panel (`:211`), a refused anchor (`:226`), **the unlock drag refused** (`:244`), picker, stand-down, copy, the editor's answer. **No case re-locks after the unlocked half of `:178`, none drags a waiting panel, and none feeds `A.Visible` or `A.Measure` a secret** |

All of these drive the real render path or the real seam. None is a case that cannot fail in the sense
of testing-§12, but three paths have no case at all (the bold text above).

### G. Smoke rows (the batch's)

All were added by the batch, **unsigned** (`Result:` blank): LOOK-30 to LOOK-32 (the fade), PANEL-41
to PANEL-43 (the preview, including "repeat once with the panel unlocked → the outline and name label
follow"), LABEL-1 to LABEL-11, ATTACH-1 to ATTACH-13, and FOREVER-13 (the preview), FOREVER-14 (the
label) and FOREVER-15 (attach) on the Forever client. Signed rows that touch the focus features:
LOOK-27 (unlocked panels ignore the fade, signed 2026-10-10, before #8 changed what the lock does).

None of them:
- locks a faded panel and watches it fade down (LOOK-27 predates the animation);
- runs the animated fade on Forever (FOREVER-13 to FOREVER-15 cover the other three features);
- unlocks a panel attached to a **hidden** target, or re-locks it (ATTACH-5 is locked only);
- drags a **waiting** panel while unlocked (ATTACH-7 is locked only);
- types a non-ASCII label (LABEL-6 is long ASCII text);
- resizes the target of an attached panel that **carries a label** (ATTACH-4 has no label).

### H. Docs

`docs/rendering.md` (the fade, `:25-30`; the label's layering, `:95-96`; attach), `docs/settings-panel.md`
(the editor, the preview, the attach block), `docs/slash-dispatch.md` (`attachTo`, `pickframe`),
`docs/scope.md`, `docs/smoke-tests.md` (index rows `:24-36`). `docs/rendering.md`'s unlock paragraph
(`:29-30`) says the fade is suspended while unlocked, but not that it fades down on lock. No doc says
what the unlock view does with an attached panel whose target is hidden, or with a waiting one.

## 1.4 The client split

`retail+forever`. All four features are one code path on both clients. None is gated by client.

| Item | Retail | Forever |
|---|---|---|
| Animated fade | yes, LOOK-30 to LOOK-32 | yes, same driver. **No Forever smoke row** |
| Live slider preview | PANEL-41 to PANEL-43 | FOREVER-13 |
| Label | LABEL-1 to LABEL-11 | FOREVER-14 (the face list is that client's LibSharedMedia set) |
| Attach | ATTACH-1 to ATTACH-13 | FOREVER-15. ATTACH-13 (a frame that refuses the anchor) is Retail |
| Identity shapes | n/a: no person is drawn | n/a |

**Currency.** The batch's data names no item, spell, encounter, instance, currency or affix id. The
smoke rows name client frames (`ChatFrame1`, `CharacterFrame`, `EncounterJournal`, `BuffFrame`), and
those are read in game, never assumed. Nothing to check per patch.

## 1.5 Secret values and combat

- **Combat-only states.** The unlock view is put away in combat, as before. Three of the focus
  features act in combat: the fade's driver, the attach hooks (a bag or a character window that opens
  or closes mid-fight) and an attached panel's resize repaint. The slider preview runs from the settings
  window only. A panel is not a protected frame, so a preview in combat paints like any render.
- **Values that may arrive secret.** `A.Visible` reads `target:IsVisible()`, and `A.Measure` reads
  `GetWidth`, `GetHeight` and `GetEffectiveScale` on a frame the addon does not own. Both guard with
  `NS.Compat.IsSecret` (client-quirks-§2; on Forever, forever-quirks-§3) and treat a secret as
  *visible* and *unmeasured* (`modules/PanelAttach.lua:103-128`). Whether either client ever answers
  these secret on an ordinary frame has not been measured. The guard is defensive.
- **Cases with secrets.** None. No case in `tests/test_attach.lua` uses `Kit.secret` or any stand-in.
  Under 1.5's rule these paths are marked `—`, because only plain values reach them. The Lua 5.1 limit
  is that the kit cannot trap a boolean test (`v and true`, `A.Visible`), and `type(v) ~= "number"` in
  `number()` stops a table-shaped secret even without the guard. So a case has to assert the guard
  explicitly. The 2026-12-09 TS-5 found the same and answered it with a `clientType` that reports a
  secret's `type` the way the client does.
- **The combat transition.** ATTACH-11 checks a target opening and closing in combat in game. No
  case drives the hooks with `InCombat` true. The hooks do not read combat, and the render they call
  is the one `tests/test_canvas.lua`'s combat cases cover.
- **Restriction model.** None. The addon sends nothing.

## 1.7 The baseline

Through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output in the session scratchpad:

| Run | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 95 files |
| `lua tests/run.lua` (Retail) | 1301 passed, 0 failed, 1 skipped, 1302 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 1301 passed, 0 failed, 1 skipped, 1302 total |

Green on both clients. Phase 2 may start from it.
