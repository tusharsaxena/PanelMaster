# Test and sim mode re-look — 01 Inventory (2026-12-09)

`/dev-copilot:wow-test-sim-mode-data`, Phase 1. Read-only on addon code. Branch
`feat/2026-12-09-addon-polish`, HEAD `d9a340b`.

| Input | Value |
|---|---|
| Standard | **v2.128.0** (2026-12-08), fetched from `tusharsaxena/WowAddonStandards` `master` raw: `STANDARDS.md`, then `preview-mode`, `options-ui`, `launcher`, `slash-commands`, `skinning`, `standalone-windows`, `frame-layering`, `compat`, `clients`, `client-quirks`, `forever-quirks`, `events-frames-taint`, `localization`, `savedvariables`, `library-stack`, `testing`, `automated-tests`, `documentation`, `anti-patterns` by following the Sections list |
| LibKa0s | **v1.129.0** (`CLAUDE.md` provenance line). Sim major vendored at minor 7, not consumed. Its document at the tag is `docs/api/Sim/version-7.3.12.5-docs.md`; nothing in it binds an addon that does not adopt the major |
| Clients | `retail+forever` (`scripts/roster_clients.py PanelMaster`) |
| Previous deep re-look | none (`docs/test-sim/` did not exist) |
| Previous release answer | none. No `docs/automated-tests/*/ANALYSIS.md` carries `## Preview and simulation data`. The newest release bundle (`20261009-191730`, 1.3.0) predates v2.87.0, so the rule had not commenced (preview-mode, *Kept current at every release*; `docs/audits/2026-12-08/01_CURRENT_STATE.md:118-120`) |
| Fresh audit | `docs/audits/2026-12-08/`: no preview-mode finding. Roster row "Skin picker preview **unlock** · Sim mode checkbox **none**" (`01_CURRENT_STATE.md:15`) |
| Ratified deviations | `docs/ARCHITECTURE.md` → `## Documented deviations` holds no preview-mode or simulator row |

## What this addon is, for this command

Panel Master draws plain backdrop rectangles that the player creates, sizes, colors and places
(`docs/scope.md:7-9`). **The display is the player's own content.** It is drawn from the moment a
panel exists, with no in-game event needed to populate it, and there is **no placeholder data
anywhere in the addon**. The preview is the unlock view: unticking *Lock frame* (or `/pm unlock`)
shows every panel, disabled and faded ones included, with an outline and its name, and makes it
draggable (`modules/Unlock.lua:8-10`, `:223-260`). That is preview-mode's exception, under which
*Lock frame* is the switch and there is no separate test mode, row or `test` verb
(`settings/Schema.lua:723-727`, `lockIsPreview = true`).

An older build had a real test mode that wrote three sample panels into the registry. It was
removed; only the load-time sweep for orphaned sample records and its marker field survive
(`core/Database.lua:25-59`, `core/Constants.lua:603-613`), pinned gone by
`tests/test_schema.lua:401-414`.

No simulator is shipped (`LibKa0s-Sim-1.0` is vendored but not consumed, root `CLAUDE.md`).

## 1.1 What the addon draws

### Surfaces

| Surface | Source | Preview-relevant? |
|---|---|---|
| **Panel frame** (fill, border, accent bar and its border, artwork) | `modules/Canvas.lua:189-220` (`BuildSpec`), `:567-625` (`applySpec`) | The positionable display. Drawn live; the unlock view decorates it |
| **Unlock overlay** (outline on four edges, centered name label, on its own child frame lifted to the chrome strata) | `modules/Unlock.lua:105-137`, `:223-260` | The preview itself |
| Settings pages, the Panels editor | `settings/` | Not a positionable display (n/a) |
| Debug console, diagnostics report | `core/DebugLogSetup.lua`, `modules/Diagnostics.lua` | Library-drawn window, no placeholder data (n/a) |
| Launcher button, menu and tooltip | `core/LauncherSetup.lua` | Library-drawn (n/a); its *Locked* entry is a preview switch |
| Confirmation popups, chat lines, the one-time skin notice | `settings/Slash.lua`, `core/SkinSetup.lua` | Not a display (n/a) |

### Options that change what the panel frame draws

All per panel unless marked addon-wide, read by `Canvas.BuildSpec` and the `apply*` functions, field
list `core/Constants.lua:567-582`, defaults `:325-500`.

| Group | Fields | States that draw differently |
|---|---|---|
| Geometry | `width`, `height`, `point`, `relPoint`, `x`, `y`, `scale` | size `C.MIN_SIZE` 8 to `C.MAX_SIZE` 4096 (`core/Constants.lua:88-89`); nine anchors; scale |
| Layering | `strata`, `level` | BACKGROUND to TOOLTIP; level |
| Opacity | `alpha`, `mouseover`, `mouseoverAlpha` | full, faded, fade on hover |
| Background | `bgTexture`, `bgColor`, `bgClassColor` | Solid, an LSM texture, an unresolvable name; class color |
| Border | `borderTexture`, `borderSize`, `borderOffset`, `borderColor`, `borderClassColor` | size 0 (default, none) to max; offset |
| Accent bar | `accentEnabled`, `accentEdges`, `accentTexture`, `accentAlpha`, `accentThickness`, `accentOffset`, `accentColor`, `accentClassColor` | off; each edge; every combination; the empty set (draws nothing) |
| Accent border | `accentBorderTexture`, `accentBorderSize`, `accentBorderOffset`, `accentBorderColor`, `accentBorderClassColor` | size 0 to max |
| Artwork | `artTexture`, `artCustomPath`, `artColor`, `artClassColor`, `artAlpha`, `artDesaturate`, `artBlend`, `artFill`, `artPoint`, `artX`, `artY`, `artScale`, `artRotation`, `artFlipH`, `artFlipV`, `artLayer` | None; a bundled catalog piece; Custom; an id that no longer resolves; a Sunn pack piece; five fills; blend; layer |
| Addon-wide | `settings.enabled`, `settings.visibility` (always, inCombat, outOfCombat, never), master `scale`, master `alpha` (`modules/Canvas.lua:80-91`, `:189-203`) | the four visibility modes; master multipliers |
| Unlock-only (addon-wide) | `settings.showLabels`, `settings.unlockOutlineSize` (1 to 12, default 2; `core/Constants.lua:642-647`), `settings.snapToGrid`, `settings.gridSize` | label on/off; outline thickness; snap |
| Skin | the profile's skin | outline color (`list.dropLine`) and label role (`accent`) only; the panel's own colors are never skinned (`modules/Unlock.lua:139-147`, `:278-294`) |

### States of the unlock view

| Category | States |
|---|---|
| Amount | **no panels** (unlock draws nothing); one panel; many panels; per-panel unlock of one among many |
| Values | outline 1 / 2 / 12 px and a hand-edited 0; a long name; a non-ASCII name; label hidden |
| Variety | a disabled panel; a faded (mouseover) panel; a panel hidden by General visibility; a panel at LOW behind the HUD; a panel at DIALOG and above over popups; a panel with artwork above the border |
| Time | unlocked this session; reloaded (locked again) |
| Mode | global unlock; per-panel unlock; locked; the addon stood down; the skin picker's eye; every skin |
| Client | identical on both clients; on Forever a strata read can come back secret (`modules/Unlock.lua:76-90`) |
| Combat | an unlock requested in combat is deferred; an unlock made before the pull is locked for the fight and replayed at its end (`modules/Unlock.lua:393-534`) |

### Event-driven features

| Feature, in the player's words | Code |
|---|---|
| Panels appear or hide when combat starts or ends, under *Only in combat* / *Only out of combat* | `modules/Canvas.lua:900-918` (`RenderForCombat`) |
| Unlocked panels lock themselves for a fight and unlock again after it | `modules/Unlock.lua:475-534` |
| A faded panel brightens while the cursor is over it | `modules/Canvas.lua:627-693` (10Hz ticker) |
| Switching profile swaps the whole panel set on screen | `core/Database.lua` profile callbacks |
| Installed Sunn - Viewport Art packs appear in the artwork list | `modules/SunnArt.lua` (at load) |
| The one-time skin notice prints, retried after combat | `core/SkinSetup.lua` |

## 1.2 Inventory of test and sim data

Discovery greps from the command run over tracked files outside `libs/`, `tests/_kit/` and `docs/`.
The name grep lists `tests/mock_menu.lua`, `tests/test_database.lua`, `tests/test_sample_names.lua`,
`tests/wow_mock.lua` and two artwork textures (`demon-hunter.tga`, `demon.tga`, name matches only).
The switch grep finds only the legacy marker and the comments that say there is no test mode.

### A. Test mode

**None, by the preview-mode exception.** No `Test mode` row (`settings/Schema.lua:723-727`,
`tests/test_schema.lua:386-399`), no `test` or `preview` verb (`tests/test_slash.lua:54`), no launcher
*Test mode* entry (`core/LauncherSetup.lua:23-31`, `:234-236`). No data set exists. Legacy: the
sample-panel sweep `NS:SweepPreviewPanels` (`core/Database.lua:43-59`), run from `OnInitialize` and on
every profile reload, and smoke row INSTALL (the old test-mode sweep, `docs/smoke-tests.md:88-90`).

### B. The unlock preview

| Item | Evidence |
|---|---|
| The one handler | `NS.Unlock:SetUnlocked` (`modules/Unlock.lua:407-429`), reached through the `state.locked` session row's write seam |
| Surfaces onto it | *Lock frame* in General ▸ Master controls (composed, `settings/Schema.lua:690-745`, `lockIsPreview` at `:727`); `/pm lock`, `/pm unlock` = `Sl:CliLock` → `CliSet("state.locked …")` (`settings/Slash.lua:382-388`, `:443-468`); the launcher menu's *Locked* entry → `Sl:CliLock` (`core/LauncherSetup.lua:115-126`); the skin picker's eye, `mode = "unlock"` (`core/SkinSetup.lua:300-345`) |
| Per-panel unlock | *Unlock this panel* on Panels ▸ General → `U:SetPanelUnlocked` (`modules/Unlock.lua:195-219`) |
| What it draws | outline (`U.OutlineSize`, clamped 1 to 12, `:157-163`) in the skin's `list.dropLine` (`:144-147`); the name label when `showLabels` is on (`:246-248`); every panel shown whatever `spec.shown` says, at full alpha (`:250-255`); the overlay lifted to max(panel strata, HIGH) (`:63-74`, `:237-240`) |
| Feeds the same render path | yes: `Canvas:Render` → `applySpec` → `U:Decorate` (`modules/Canvas.lua:842-848`) |
| What re-locking clears | `U:StripOverlay` (`modules/Unlock.lua:263-276`) on the next render; a global lock also drops every per-panel unlock and held request (`:386-391`) |
| Session-only | `state.locked` and `NS.State.unlockedPanels` are never persisted (`core/State.lua`; `tests/test_schema.lua:113`) |
| Combat | deferred in combat (`:407-414`); locked at combat entry and replayed at exit (`:475-534`) |
| Stand-down | the render strips the overlay while the latch is down (`modules/Canvas.lua:811-818`, `:844-845`) |
| **Empty registry** | with no panels, the unlock writes `state.locked = false` and draws nothing; no line says why (`settings/Slash.lua:385`, `modules/Unlock.lua:415-428`). The empty-state line exists for `/pm panels` only (`settings/Slash.lua:195`) |

### C. The simulator

None. `LibKa0s-Sim-1.0` is vendored and not consumed. No seam setup file, descriptor or scenario
table, no `sim` verb, no launcher *Sim mode* entry, no *Sim mode* row.

### D. One-shot previews and showcases

The skin picker's preview is the unlock view (B). The media pickers' per-entry swatches are the
library's (options-ui-§23) and draw no panel data. No showcase, no `debug hold`.

### E. Sample people

None. The addon draws no person. `tests/test_sample_names.lua:105-124` asserts no `Sample…`/`Mock…`
person literal lives outside `tests/`, `libs/` and the frozen docs, and `:126-135` that the library
publishes `Sim.Sample` and `Sim.SampleCrowd` for any future sample. Test fixtures use panel names
(`"Ghost One"`, `"Labeled"`), not people.

### F. Suites

| File | Cases | What they pin of the preview |
|---|---|---|
| `tests/test_unlock.lua` | 26 | snap maths; the session flag; combat deferral, replay, lock-for-combat, a lock in combat dropping the hold; an unlocked panel takes the mouse; a **disabled** panel is shown while unlocked; drag writes the position; the overlay outranks the panel's ladder and follows its level; outline thickness and clamp; the pending snapshot |
| `tests/test_skin_unlock.lua` | 5 | the outline in the skin's `list.dropLine`, repainted on a skin switch, unlocked panels only; the label's accent role |
| `tests/test_layers.lua` | 21 (6 on the overlay) | `U.ChromeStrata`, `U.CoversModals`, `U.PanelStrata` incl. **a secret strata read never reaching the rank table** (`:185-230`, a stand-in secret, not the kit's `Kit.secret`) |
| `tests/test_media.lua` | `:680` an unlocked mouseover panel is held fully visible; `:701` `IsPanelUnlocked` false by default; `:772` a delete drops session unlock state |
| `tests/test_canvas.lua` | `:276` turning `showLabels` off repaints (asserts the repaint count only, **not that the label hides**); `:352`, `:369` visibility rules with the panel **locked** |
| `tests/test_disabled.lua` | `:253` an unlocked panel is hidden, stripped and undraggable while stood down; `:686`, `:714` the stand-down and held unlocks |
| `tests/test_skin_picker.lua` | `:92`, `:350-491` the eye: enter and exit through the seam, panels already unlocked left alone, per-panel unlocks restored, combat refusal, profile events |
| `tests/test_launcher.lua` | `:174`, `:221` *Locked* routes to `/pm lock|unlock`'s handler and keeps the combat deferral |
| `tests/test_slash.lua` | `:54` no `test`/`preview` verb; `:64` lock/unlock write the checkbox's path through the one seam |
| `tests/test_schema.lua` | `:386` no Test mode row; `:401` the sample-panel machinery gone |
| `tests/test_database.lua` | `:218-234` the legacy sweep |

Each case above drives the real `Canvas:Render` / `U:Decorate` path or the real seam; none would stay
green if the overlay stopped reaching the frame, except `tests/test_canvas.lua:276`, which would stay
green if `U:Decorate` ignored `showLabels` (testing-§12).

### G. Smoke rows

All signed off (owner-marked 2026-10-10 or later) unless noted. FRAME-2 (unlock and drag), FRAME-5
(position persists, unlock does not), FRAME-6 (snapping), FRAME-7 and FRAME-8 (outline thickness and
clamp), FRAME-10 (disabled panel shown while unlocked), FRAME-11 (overlay on top), FRAME-30 to 33
(layering while unlocked), LOOK-27 (unlocked panels ignore the fade), PANEL-6 (*Lock frame*),
PANEL-23 (per-panel Unlock), PROFILE-9 (per-panel unlock across a switch), STATE-7 (unlock does not
beat the stand-down), COMBAT-2, COMBAT-7, COMBAT-8 (combat), LAUNCH-3 (*Locked* entry), SKIN-6
(overlay follows the skin), SKIN-15 to SKIN-19 (the picker and its eye), FOREVER-3, FOREVER-7,
FOREVER-10, FOREVER-12 (Forever client), INSTALL legacy sweep (`docs/smoke-tests.md:88-90`).
**None** toggles *Show names while unlocked* off, unlocks under a hiding General visibility, unlocks
an empty profile, or reads a long or non-ASCII name on the overlay (LOC-1 reads the name in the
picker, box and `/pm panels`, not on the overlay, `docs/smoke-tests.md:1099-1103`).

### H. Docs

`docs/scope.md` (no hosting, the product), `docs/slash-dispatch.md` (lock/unlock), `docs/rendering.md`,
`docs/settings-panel.md` (*Lock frame*, *Moving panels*), `docs/skins.md` (the overlay and the
picker's eye), `docs/testing.md`. The README's usage lines name `/pm unlock`.

## 1.4 The client split

`retail+forever`. The unlock view is the same code on both clients; no feature is gated by client.

| Item | Retail | Forever |
|---|---|---|
| Overlay, outline, label | yes | yes (FOREVER-3) |
| Strata read | plain | **can come back secret** (`Enum.SecretAspect.FrameStrata`); `U.PanelStrata` reads the stored strata first and guards the live read with `NS.Compat.IsSecret` (`modules/Unlock.lua:76-90`); FOREVER-7 |
| Class color on the panel | the player's class through LibKa0s-Core `ResolveColor` | same; Forever's class set |
| Artwork | bundled catalog | same files; FOREVER-5 |
| Identity shapes | n/a: no person is drawn | n/a |

**Currency.** The addon's data names no item, spell, encounter, instance, currency or affix id. The
artwork catalog is bundled texture paths, checked by `tests/test_artwork.lua`. Nothing to check per
patch.

## 1.5 Secret values and combat

- **Combat-only states.** None in the preview: the unlock view is put away when combat starts and a
  request in combat is deferred, so the overlay is never drawn in combat. The panel frame itself
  renders in combat (General visibility *Only in combat*; the 10Hz mouseover ticker).
- **Values that arrive secret.** On Forever, `GetFrameStrata` on a panel frame (above). On Retail no
  value the render path reads is listed secret: the panel's own geometry, colors and strata are the
  addon's stored values. `Compat.MouseIsOver` is `pcall`-wrapped (`core/Compat.lua:205-213`).
- **Cases with secrets.** `tests/test_layers.lua:224-230` drives `U.PanelStrata` with a stand-in
  secret (a table answered true by a mock `issecretvalue`) and arms the rank table to raise if it is
  indexed with it. It is a real trap, but not the kit's simulator (`tests/_kit/secrets.lua`,
  `Kit.secret`, `Kit.installSecretValue`).
- **The combat transition.** `tests/test_unlock.lua:67-110`, `:306-356` and smoke COMBAT-2, COMBAT-8
  cover deferral and lock-for-combat; `tests/test_canvas.lua:352-390` and COMBAT-6 the visibility
  repaint.
- **Restriction model.** None (the addon sends nothing).

## 1.7 The baseline

Through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

| Run | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 88 files |
| `lua tests/run.lua` (Retail) | 1230 passed, 0 failed, 1 skipped, 1231 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 1230 passed, 0 failed, 1 skipped, 1231 total |

Green on both clients.
