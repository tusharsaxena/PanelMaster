# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (base from 3a), the CHANGELOG blocks v1.125.0 to
v1.129.0 (`git -C ../LibKa0s show v1.129.0:CHANGELOG.md`), the moved API documents, and the M3 hand-off of
Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/m3-handoff.md`. The 3g blocker (the Options stub's
`SkinNoticeArm`) is not a candidate; it was fixed in the re-vendor commit.

## Class A: delivered on the copy

- The LKA-7 lint hygiene in every moved file of the consumed majors (Core, Lifecycle, Bus, Schema, Skin, DebugLog,
  Slash, Launcher, Options): no member moved (LibKa0s@v1.129.0 `CHANGELOG.md` *No top-level lint ignore (LKA-7)*).
- The library's own flush notes: the Skin tab's skin note and the Callout sample line gain an 8px gap under them
  (OptionsWidgets minor 47, LibKa0s@v1.129.0 `CHANGELOG.md:89`), on the library-drawn Appearance tab.
- The icon-browser peel, the TooltipBlock, ForeverDB, Recipes, Feed, Toast, Verdict, Charts and Callout changes, all
  under majors this addon does not look up.
- Kit revisions 69 to 72 (mocks, `afterSuite`, `flushNotes`, a cheaper `M.__fire`).

## Class B: host change required

| # | Candidate | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.SkinNoticeArm(spec, store, opts)`, the skin notice's combat retry (LIB-PCS-25) | LibKa0s@v1.129.0 `CHANGELOG.md:109-111` | `core/SkinSetup.lua` | Replaces the hand-rolled `NOTICE_RETRY` block | **Mandated** (01_SPEC.md §6). Adopt |
| B2 | `lib.CreateMediaPicker(kind [, opts])` (OptionsMedia minor 5) | LibKa0s@v1.129.0 `CHANGELOG.md:103-105` | `settings/OptionsSetup.lua`, `settings/Panel.lua`, `settings/PanelEditor.lua` | Replaces `NS.MediaWidgetType`, a read of the private `lib.__MediaWidgetType` | Adopt: retires a `__` read, same widget |
| B3 | `O.TextRow` `gapBelow` / `O.Section` `gapAbove` (#127) | LibKa0s@v1.129.0 `CHANGELOG.md:88-92`; issue-LK-127.md:241 | none | Additive | Not applicable: no site |
| B4 | Row `tooltip` as `fun(): string?` (#133) | LibKa0s@v1.129.0 `CHANGELOG.md:96-99` | none | Additive | Decline: no live tooltip |
| B5 | Slash `isPerfHeld` | LibKa0s@v1.129.0 `CHANGELOG.md:123-125` | none | Additive | Decline: no perf hold |
| B6 | DebugLog `unchangedSuffix` | LibKa0s@v1.129.0 `CHANGELOG.md:142-144` | none | Additive | Decline: no counted line |
| B7 | Skin `Escape(token, text, owner)` | LibKa0s@v1.129.0 `CHANGELOG.md:154-156` | `core/SkinSetup.lua:133`, `:141` | Replaces a helper of a different shape | Decline |
| B8 | Core `PixelStop` / `RefreshPixels`, Footer `pixelStopAt` (#132) | LibKa0s@v1.129.0 `CHANGELOG.md:74-77` | none | Additive | Decline: own frames, no Widgets |
| B9 | WidgetsDragPlace `place.width` (#131) | LibKa0s@v1.129.0 `CHANGELOG.md:79-84` | none | Additive | Decline: no placed handle |
| B10 | Test kit 72 `M.__hooks` / `M.__fireHooks` | `docs/api/testkit/version-72-docs.md` | none | Test-only | Decline |

## Class C: whole-module adoption

| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new) | LibKa0s@v1.129.0 `CHANGELOG.md:197-205` | Decline: no table view to export |
| C2 | `LibKa0s-Recipes-1.0` (new at v1.127.0) | LibKa0s@v1.129.0 `CHANGELOG.md:259` | Decline: no recipe domain |
| C3 | IconBrowser (`fileIdOnly`, `onPickerOpen`) and Sim (`onShown`, `close = false`) members | LibKa0s@v1.129.0 `CHANGELOG.md:115-138` | Settled: neither major is consumed (`docs/module-map.md` *Declined adoptions*) |

The earlier whole-module declines (Widgets #43, Item #45, Pool #46, Compat beyond IsSecret #53, Perf #31/#44) are
settled; nothing in this range moves their premise.
