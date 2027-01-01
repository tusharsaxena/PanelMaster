# 03 - Evidence (2026-12-31, second run)

All commands ran from the repo root at `139226e`. `ka0s-bounded` is `~/.claude/dev-copilot/bin/ka0s-bounded`.
"Authored Lua" is `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`: 102 files.

## 1. Gates

| Command | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 102 files |
| `lua tests/run.lua --jobs 4`, and with `KA0S_KIT_CLIENT=forever` | 1395 passed, 0 failed, 1 skipped, 1396 total, on each |
| `ka0s-bounded lua tests/perf.lua`, twice | `budget: 42 checks, 0 over (factor 2)`; same byte figures both times |
| `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 3317 functions, highest CCN 15 |

## 2. PM-074

From the `tests/perf.lua` output, and the ceilings in the file:

```
tabAccentbar bytes=478676/699600      tests/perf.lua:108   tabAccentbar  = { bytes = 699600, api = 4, widgets = 40, frames = 0 },
tabLabel     bytes=723596/865600      tests/perf.lua:110   tabLabel      = { bytes = 865600, api = 4, widgets = 34, frames = 0 },
```

The same script in an extracted copy of earlier commits (`git archive <sha>` into a scratch folder):

| Commit | `tabAccentbar` | `tabLabel` |
|---|---|---|
| `813d34e` | 688302 | 851372 |
| `96108a3` | 688302 | 851372 |
| `d9186c9` | 629428 | 724574 |
| `037a909` | 478708 | 724590 |
| `139226e` | 478676 | 723596 |

Rule: `performance-§13`, "A ceiling is the measured figure plus a small margin (about 2%), with the measured figures
and the date in a comment beside it, so a later run can tell a regression from a margin."

## 3. PM-075

- `settings/Schema.lua:99`: `tooltip = "How thick the gold outline around an unlocked panel is, in pixels. Raise it if "`
- `modules/Unlock.lua`, `paintOutline`: `local r, g, b, a = NS.Skin.Color("list.dropLine")`. Its comment says "every other
  skin draws its own accent at 0.9".
- `libs/LibKa0s/SkinDefs.lua:442`: Ka0s Default's `["list.dropLine"] = { 1, 0.82, 0, 0.9 }`.
- `libs/LibKa0s/SkinDefsOthers.lua:202`: `{ "list.dropLine", 0.9 }` in the list of accent washes for the other skins;
  `:355`: WoW Forever's `FV_TAN` is `#C9A07A`; `:859`: `accent = FV_TAN`.
- `core/SkinSetup.lua:12`: the client's default skin is "forever" on WoW Forever.
- `README.md:57`: "every panel shows at full opacity with a gold outline"; `:149`: "the gold outline and name draw above the
  action bars".
- `docs/settings-panel.md:50` repeats the tooltip; `:283`: "its gold outline and name"; `docs/data-flow.md:106`: "the gold";
  `docs/rendering.md:129`: "whose gold name draws".

Sweep: `git grep -n 'gold' -- '*.md' 'settings' 'modules' 'core'`, read by hand. Left out: artwork prose, console colors and the
frozen stores. Also left out: five rows of `docs/smoke-tests.md` and three code comments
that say "gold outline". A row the owner has passed is a record.

## 4. PM-044

- `docs/midnight-quirks.md:344`: `## Interface: 120105, 16001`; `:347`: "Retail Midnight 12.1.5 and Forever 1.60.1".
  `PanelMaster.toc:1`: `## Interface: 120107, 16001`. `README.md:3`: `Midnight-12.1.7`.
- `docs/testing.md:23`: "the figure below was 104 files as measured on 2026-12-31". Section 1 gives 102.
- `docs/testing.md:511`: "`SUITES` (65 on 2026-12-31)"; `:514`: `seq 1 65`. The suite names in `tests/run.lua`:
  `grep -oE '"test_[a-z_0-9]+"' tests/run.lua | sort -u | wc -l` prints 64 (54 of this repo's, 10 of the kit's).
  `lua tests/run.lua --shard 65/65` prints `__KIT_SHARD passed=0 failed=0 skipped=0`.

## 5. The disabled state

Read over the 41 authored files the TOC loads. A clean result, so it was checked twice.

| What | Where it stops |
|---|---|
| The four game events in `STAND_UP_EVENTS` (`core/LifecycleSetup.lua:74`) | unregistered in `NS.StandDown` |
| The renderer's three bus messages | `modules/Canvas.lua:1136`, `UnregisterAllMessages` |
| The next-frame starts | `NS.CancelNextFrame()` (`core/LifecycleSetup.lua:138`) |
| The hover fade's `OnUpdate` | `modules/CanvasMouseover.lua:158`, `SetScript("OnUpdate", nil)` |
| The stepped repaint, the stepped report, the skin picker's timer, its combat wait and the frame picker | canceled in the stand-down |
| Hooks on a target frame (`modules/PanelAttach.lua:176-178`) | `HookScript` cannot be undone; the bodies return while the latch is down |
| Still registered on purpose | `PLAYER_LOGIN` (setup), the Panels page's two bus messages (`settings/PanelEditor.lua:818`, `:829`, so the page works while disabled) and AceDB's profile callbacks |

No game event can write a saved variable while the addon is off. `tests/test_disabled.lua` covers all ten steps, and
steps 3, 6 and 10 carry their `red under` comments.

## 6. Vendored library

`CLAUDE.md:62`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT).`, with the icons line at `:63` and
`LibKa0s forever: no.` at `:64`. `README.md` has no such line. Compared with the tag `v1.152.0` (`dab58d1d`) in the sibling repo,
line endings ignored: the ship folder differs only by the files those declarations prune; `testkit/` against `tests/_kit/` has no difference.

## 7. Other sweeps

| Sweep | Scope | Result |
|---|---|---|
| Files that disagree with the line-ending pin (`line-endings-§7`'s script) | every tracked file | 0 |
| Files over 1500 lines | authored Lua | none; largest `tests/test_panels_page.lua`, 1173 |
| Own console, dispatcher, options toolkit, perf harness or test framework | loaded files | none; the library's modules are used |
| Private copies of library art (by sha1) | every tracked file outside `libs/` | none |
| Word, glyph or atlas controls outside the settings pages | loaded files | none |
| `docs/` pages missing from the documentation map | `docs/**/*.md`, frozen stores left out | none |
| Open issues | `gh issue list --state all` | #10 and #11, both `state:triaged`; no decline without a register row |
