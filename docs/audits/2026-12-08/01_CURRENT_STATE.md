# 01 — Current state (2026-12-08)

Snapshot of **Ka0s Panel Master** at `b61dbcc` (branch `feat/2026-12-08-collection-sweep`, clean tree),
walked section by section against the standard. Evidence for every claim is in `03_EVIDENCE.md`;
gaps are cataloged in `02_DEVIATIONS.md`.

## Provenance of this run

| Item | Value |
|---|---|
| Standard audited against | **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)** — `standards/STANDARDS.md` line 1 |
| Source of the standard | **Sibling checkout** `../WowAddonStandards` at `969d90b`. All three playbook checks passed: `git status --porcelain` empty; `git rev-parse HEAD` = `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f` = `git ls-remote origin refs/heads/master`. No network copy was fetched, so the third (diff) check had nothing to compare and is moot. |
| Read | `AUDIT.md` (1893 lines), `standards/STANDARDS.md`, all **32** section files its Sections list links (32 files under `standards/standards/`), `standards/ADDONS.md`, `standards/CHANGELOG.md` (dates of v2.77.0–v2.126.0 only) |
| Repo kind | **Addon** (`dev-copilot-profile`: `profile=wow kind=addon reason=toc:## Interface`; confirmed against `ADDONS.md` row 31). Measured against the whole addon rule set. |
| Roster row | `Ka0s Panel Master` · Clients **`Retail · Forever`** · Launcher menu entries **Enabled · Locked** · Skin picker preview **unlock** · Sim mode checkbox **none** |
| Previous audit | `docs/audits/2026-10-07/` (v2.76.1, tree `06f3c28`); 183 commits since |
| Prefix | `PM-` (reused) |
| Bundle folder | `docs/audits/2026-12-08/` (no same-day folder existed) |

## Layout (`layout`)

Root: `PanelMaster.toc`, `README.md`, `CLAUDE.md`, `DEPENDENCIES.md`, `LICENSE`, `.gitattributes`,
`.gitignore`, `.luacheckrc`, `.pkgmeta`; folders `core/ defaults/ docs/ libs/ locales/ media/ modules/
settings/ tests/ tools/`. No `Bindings.xml`, no `_dev/`, no stray root files.
**87** authored, tracked `.lua` files (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`),
none over the 1500-line cap; largest `tests/test_slash.lua` at 1259 (in the 1000–1500 band, on the
watch list). Authored generators (`tools/artwork/*.py`, `tools/sunn/build_manifest.py`) sit under
`tools/`, outside the TOC, `.pkgmeta`-ignored.

## TOC (`toc-file`)

`## Interface: 120105, 16001` (dual client, no load-gating line), `## Title: Ka0s Panel Master`,
`## Version: 1.3.0`, `## IconTexture` → `media\logos\panelmaster.logo.128.tga` (TGA header: type 2,
128×128, 32-bit), `## SavedVariables: PanelMasterDB`, `## OptionalDeps` incl. `EllesmereUI`,
`## X-Curse-Project-ID: 1642836`, `## X-Standard`. Libraries listed with `libs\LibKa0s\LibKa0s.xml`
once, after Ace3. Load-bearing positions annotated (`PanelMaster.toc:48-51`, `:59-60`, `:65-70`, `:71-73`,
`:122-128`); `tests/_kit/test_toc_paths.lua` declared and green.

## Libraries (`library-stack`)

Vendors **LibKa0s v1.124.1** (root `CLAUDE.md:61`), whole ship folder, plus test kit **revision 68**
(`tests/_kit/framework.lua:20`). `diff -r` against the `v1.124.1` tag: ship folder differs only by the
pruned icons (215 `Only in <LibKa0s>/media/icons` lines) and the undeclared voice pack folder
(`Only in <LibKa0s>/media/sounds: callout`); kit diff empty. Icon declaration `CLAUDE.md:62` names 12
icons; the folder holds exactly those plus `CREDITS.txt` and `LICENSE-open-iconic.txt`. No sounds line
(= `none`), and `media/sounds/` is empty. The library sibling is at `v1.128.0`; the four releases since
the vendored tag are a re-vendor scheduling question, not a compliance one.
**Adopted majors (12 of 29):** Core, Env, Media, DebugLog, Slash, Options, Launcher, Lifecycle, Schema,
Skin, Bus (`Catalog` only), Compat (`IsSecret` only). Perf declined (ratified row); 16 vendored, not
consumed. Each adopted major has a setup file with a library-absent stub (`core/CoreSetup.lua`,
`core/EnvSetup.lua`, `core/MediaSetup.lua`, `core/DebugLogSetup.lua`, `settings/Slash.lua`,
`settings/OptionsSetup.lua`, `core/LauncherSetup.lua`, `core/LifecycleSetup.lua`, `core/SkinSetup.lua`,
`core/BusSetup.lua`), pinned by `tests/test_surface_parity.lua`.

## Patterns (`architecture`, `events-frames-taint`)

AceAddon shell `core/PanelMaster.lua`; closed bus of three messages declared as constants
(`modules/Registry.lua:25-26`, `settings/Schema.lua:34`), no literal at a call site, PascalCase tails.
Events registered through Core's pcalled `NS.SafeRegisterEvent` (`core/LifecycleSetup.lua:150-153`)
with rejected names in `NS.State.rejectedEvents` (printed by diagnostics). No `hooksecurefunc`; the one
`HookScript` is on the library-built settings scroll frame's scrollbar (`settings/Panel.lua:185-186`).
No `SendChatMessage`/`macrotext` (events-frames-taint-§11 has no instance), no Blizzard `*_On*`
handler calls (events-frames-taint-§10 has no instance), no `WOW_PROJECT_`/`GetBuildInfo` read.

## Settings (`savedvariables`, `options-ui`, `skinning`)

AceDB `PanelMasterDB`, migration runner `NS:RunMigrations` (`core/Database.lua:248-260`, stamp
`schemaVersion`). Schema on `LibKa0s-Schema-1.0`: 23 profile rows on the General page in four tabs
(Master controls composed, Moving panels, New panels, Skin), 50 per-panel `panel.<field>` rows, one
`global.minimap.shown` row. Four canvas pages (landing via `O.BuildLandingPage`, `logoSize` 300;
General; Panels; Profiles). Skins **adopted**: `Skin:RegisterOwner` at file load
(`core/SkinSetup.lua:583`), Skin tab drawn by `O.AppearanceTab`, picker preview `mode = "unlock"`
(`core/SkinSetup.lua:344-348`) matching the roster, `test_skin_values`/`test_skin_switch` declared.
The global reset now restores the session-only rows (closes PM-049).

## Slash (`slash-commands`)

`/pm`, 22 `NS.COMMANDS` rows (`settings/Slash.lua:400-502`), dispatcher on `LibKa0s-Slash-1.0`,
live verbs from `lib.LIVE_VERBS` plus `profile`; `enable`/`disable` route through `CliSet` onto
`settings.enabled`; `lock`/`unlock` (MAY) write `state.locked`. No `probe` verb (the addon ships no
client probe).

## Disabled state (`slash-commands-§7`)

One latch, `LibKa0s-Lifecycle-1.0`, holds `disabled` and `perf`. `NS.StandDown`
(`core/LifecycleSetup.lua:103-123`) un-registers the three game events, the renderer's three bus
subscriptions (`Canvas:Disable`), the 10 Hz `OnUpdate`, drops the unlock queue and the skin-picker
timer/deferral. Survivors are setup: `PLAYER_LOGIN` bootstrap, the Panels page's two refresh
subscriptions (an open-evolutions question, not filed), AceDB's three profile callbacks. **One
survivor the stand-down cannot reach: the skin-notice retry, a bare `C_Timer.After`
(`core/SkinSetup.lua:438-443`)** — the instance v2.127.0 names (PM-056). `tests/test_disabled.lua`
walks all ten steps with `-- red under:` comments on 3, 6 and 10.

## Launcher (`launcher`)

One broker object, label `NS.BRAND` ("Ka0s Panel Master"), `isEnabled`/`setEnabled`,
`isLocked`/`toggleLock` (onto `Sl:CliLock`), `debug` and `debugAtEnable` passed
(`core/LauncherSetup.lua:199-230`). Matches the roster's `Enabled · Locked`.

## Debug (`debug-logging`)

Console on `LibKa0s-DebugLog-1.0`, `D:Report` adopted for `/pm panels` and `/pm panel` read-outs
(`settings/Slash.lua:209-214`), stub answers `Report`, `Serialize`, `DebugVerb`, the four gates
(`core/DebugLogSetup.lua:84-121`). `diagnostics` is one `COMMANDS` row plus the `debug diagnostics`
word; no alias.

## Tests and lint (`testing`, `lint`)

`lua tests/run.lua`: **1216 passed, 0 failed, 1 skipped, 1217 total** under both kit profiles.
`luacheck .`: **0 warnings / 0 errors in 87 files**. `.luacheckrc` has no top-level `ignore`;
`exclude_files` narrows the test tree to `tests/_kit/` only. Kit gates declared: layout cap, EOL,
lizard-sighted, skin values/switch, client globals, toc paths, vendor sync.

## Performance (`performance`)

Perf harness declined under a ratified `performance-§1` row (not a §12 exemption). One `OnUpdate`
(`modules/Canvas.lua:670`). Complexity re-measured at HEAD through the vendored runner: 0 warnings,
max CCN 15, 2688 functions, 21108 NLOC. Newest bundle `20261104-042117` (`43855eb`, clean) is 66
commits behind HEAD; newest release bundle `20261009-191730` (1.3.0) predates v2.87.0, so it owes no
`## Preview and simulation data` section.

## Packaging (`packaging`)

`.pkgmeta` ignores every root dot-entry, `docs`, `tests`, `tools`, `_dev`, `CLAUDE.md`,
`DEPENDENCIES.md`, `media/screenshots`, logo renders and the poster. All three packaging checks print
nothing.

## `.gitattributes` (`line-endings`)

Pin `* text=auto eol=crlf` (`.gitattributes:26`), carve-outs `*.sh`/`*.py text eol=lf` (`:36-37`), 21
`binary` lines. First 84 lines byte-identical to the client-bound canonical body; the tail is a
conforming `# --- line-endings-§5 appendix ---` block marking the extension-less ELF. Working-tree
check (e): **0** files disagree with the pin.

## Root doc set (`documentation-§1/§2/§7`)

`README.md`: H1 `# Panel Master` (brand dropped, permitted since TOC title and launcher label carry
it), five-badge row with the dual-client `[wow]` badge and `Tests-1216%2F1216` (equal to
`docs/test-cases.md` Total), bare standard badge, "Supports Retail and WoW Forever." first, no logo,
no library inventory heading, no numbered list, no angle-bracket placeholder, no font text, Usage
names `/pm skin`, `## Reporting a bug` verbatim. `## Credits` credits the wiki artwork and Open
Iconic, but names `LibKa0s` twice (PM-061). `CLAUDE.md`: stub items in order, provenance line and
icons line adjacent. `DEPENDENCIES.md` present.

## `docs/` (`documentation-§3`)

Tier 1 complete. Tier 2 present: `slash-dispatch.md`, `profiles.md`, `debug.md`, `compat-layer.md`,
`midnight-quirks.md`, `forever-quirks.md` (both vendored blocks byte-identical to v2.127.0's catalogs).
*Not applicable* rows: `message-bus.md`, `perf-analysis/README.md`. **No row at all** for
`known-limitations.md`, `taint.md`, `forever-probes.md` (PM-058). Documentation map has the four
tables; every live `.md` registered once, no dangling row, no hub self-row (MAY, not filed). Hub is
**525** lines (PM-042). No retired or non-canonical doc names. `docs/superpowers/` holds nothing newer
than the previous audit.

## Register and issue store

`## Documented deviations` holds four live rows (`performance-§1`, `events-frames-taint-§8`,
`frame-layering-§1`, `localization-§1`) and five retired entries. Issue store read with
`gh issue list --state all`: 55 issues, every one labeled; no `[status]` prefix; no `docs/pending/`.
Every `state:will-not-do` is either covered by a row or declines an optional adoption or a MAY.
