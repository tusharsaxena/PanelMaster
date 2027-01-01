# CLAUDE.md — Ka0s Panel Master

**Ka0s WoW addon.** Adheres to the **Ka0s WoW Addon Standard** —
https://github.com/tusharsaxena/WowAddonStandards

## Standards compliance (read first)

This repo is built to the **Ka0s WoW Addon Standard**
(https://github.com/tusharsaxena/WowAddonStandards). All development here — features, refactors,
doc changes — MUST conform to it. The standard is the source of truth for layout, TOC shape, the
Ace substrate, schema-driven settings, slash/prefix conventions, locales, Compat, tests/lint, and
doc structure.

**If a change would deviate from the standard, STOP and flag the deviation explicitly.** Do not
silently deviate and do not silently "fix" to match. Surface it and let the user decide which of
two things it is:

1. **An accepted deviation** — this addon intentionally differs; record it as a row in
   `docs/ARCHITECTURE.md` → `## Documented deviations`, shaped
   `| Rule | What differs | Why | Decided | Re-check trigger |`, where Rule is the `filename-§N`
   reference. That register is the single home: the reasoning may live in the issue-audit GitHub
   issue or an audit bundle and the row cites it, but a deviation not in the register is not ratified.
2. **A change to the standard itself** — the standard's definition should evolve; the update
   belongs upstream in the WowAddonStandards repo, after which this addon conforms to the new rule.

When in doubt, treat standard conformance as a hard requirement and ask.

Start here, then read the docs:

- **`docs/ARCHITECTURE.md`** — what this addon is: module map, settings schema, message bus, slash
  surface, event wiring, taint notes, known limitations.
- **`docs/testing.md`** — how to verify: the headless harness, lint, and the green commit gate.
- **`DEPENDENCIES.md`** (root) — what to install to build, run, test or release this addon, split
  runtime / development / release-and-assets, with WSL2-Ubuntu commands.
- Topic detail in `docs/` — **Tier 1 is always present**: `scope.md`, `module-map.md`, `schema.md`, `settings-panel.md`, `data-flow.md`, `common-tasks.md`. Conditional and addon-specific docs vary; `docs/ARCHITECTURE.md` → `## Documentation map` lists every page under `docs/` and says which conditional ones do not apply here (`documentation-§3`).

Green gate before every commit: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` (the
addon serves Retail and WoW Forever, so the suite runs under both kit profiles, clients-§6), the same
two with `--jobs auto` (every suite stands on its own; `docs/testing.md` → *Suite order and `--jobs`*) and
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0; the kit bounds the suite on load, and
`luacheck` loads no kit, so it runs through the bounded runner, testing-§15). Plus, whenever
`../LibKa0s` has moved, the **vendor gate** — neither of the other two can see a stale vendored copy;
`docs/testing.md` has the four diffs and what each answer means. Never auto-stage/commit/push and
never bump the version without an explicit instruction.

This addon vendors **[LibKa0s](https://github.com/tusharsaxena/LibKa0s)** — the Ka0s shared library
— into `libs/LibKa0s/`, and its test kit into `tests/_kit/`. Fourteen of the thirty-two majors in the vendored v1.152.0 payload are adopted
(`Core`, `Env`, `Media`, `DebugLog`, `Slash`, `Options`, `Launcher`, `Lifecycle`, `Schema`, `Skin`,
`Bus` for its `Catalog` alone, `Compat` for its `IsSecret` guard alone, `Widgets` for its frame picker, #13, its fader, LibKa0s#98, and its loading state, and `Stepper` for the Panels page's first fill and the stepped repaint, PL-R-PanelMaster); `Perf` is declined, and `Pool`, `Item`, `Glow`,
`Sim`, `Toast`, `Charts`, `IconBrowser`, `Role`, `Callout`, `WaypointArrow`, `Tooltip`, `TooltipBlock`, `Feed`, `Verdict` and `Export` are vendored but not consumed (the two Forever-only majors, `ForeverDB` and `Recipes`, are pruned under `LibKa0s forever: no.`). **The look is the skin's** (`skinning`,
`docs/ARCHITECTURE.md` → *Skins*): every color, face and texture on a surface of this addon's own
(the unlock overlay, the console, and the settings pages unless the Scope leaves them the
client's) comes from `NS.Skin`, never a literal
(the kit's `tests/_kit/test_skin_values.lua`, and `tests/_kit/test_skin_switch.lua` over the surfaces `tests/skin_surfaces.lua` declares), while the panels themselves are the player's content and no skin
or upgrade restyles them. **Never edit anything
under `libs/` or `tests/_kit/`**: a library problem is fixed in `../LibKa0s` and re-vendored back, because the next
re-vendor silently reverts a local edit. See `docs/module-map.md` for the seam files and the load
order they pin, and its `## Declined adoptions` table for every adoption this addon declined, with
the date, the reason and the issue or `docs/revendor/` bundle that holds the reasoning. A re-vendor
that declines a candidate appends a row there; it files no issue.

Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT).
LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.
LibKa0s forever: no.

The first of those three lines is the **provenance line**, and it is an input rather than a note:
`tests/test_vendor_sync.lua` greps this file for it and compares both vendored payloads —
`libs/LibKa0s/` and `tests/_kit/` — against that tag in the sibling checkout. So it moves in the
**same commit** as the vendored bytes; a line and a payload that disagree is the drift the gate
exists to catch. It used to live in `README.md`, which is written for players; kit revision 9 moved
it here, where the build facts already are, and there is no fallback to the old location. The
second line is the **icon declaration** (kit revision 40, `library-stack-§7`): the same gate holds
`libs/LibKa0s/media/icons/` to exactly the declared names plus Open Iconic's
`LICENSE-open-iconic.txt`, the re-vendor prunes the folder to it with the tag's
`tools/prune-icons.lua`, and both lines move in the same commit as the bytes. The fourteen names are
the marks the library draws for this addon: the debug console's copy and clear buttons, its
minimize mark's two faces (`minimise` and `expand`, DebugLogWindow minor 6, LibKa0s v1.133.0) and its
close button, the skin picker's settings gear and its `eye` (the preview is the unlock mode,
`spec.preview`, since R6-PV of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, which
overturned the old no-eye ruling X6), and the seven small
marks LibKa0s v1.85.0 draws beside skinned controls, which it owes every consumer. No code here passes a catalog name of its own (`NS.Icon` has no caller, and stays because `library-stack-§8` requires the seam to publish it).

The `Perf` decline is **ratified**, as of 2026-08-25. It carries a row in `docs/ARCHITECTURE.md`
▸ *Documented deviations* citing `performance-§1` directly, on the bounded-cost argument reasoned in
[`PLAN-06`](https://github.com/tusharsaxena/PanelMaster/issues/24) and settled over
[#31](https://github.com/tusharsaxena/PanelMaster/issues/31) and
[#44](https://github.com/tusharsaxena/PanelMaster/issues/44). It is a deviation from `§1` itself and
**not** a `performance-§12` exemption — `§12` is neither claimed nor claimable here, because its
no-combat-path criterion (a) fails: `modules/CanvasMouseover.lua`'s `mouseoverTick` runs a shared `OnUpdate`, a 10Hz poll that goes per-frame
only while an animated mouseover fade is running (#8).
`docs/performance.md` carries the sweep and the cost argument.

At **release** — the same change that bumps the version and rolls the README forward, before the tag
— also produce a full automated-test bundle with `tests/_kit/run-automated-tests.sh` from
the repo root, read its diff, and refresh its watch list. This is a **release** step and **not** a
commit gate: nothing about it may ever block a commit (`performance-§10`; `docs/testing.md` ▸
*Automated test records*).

## The `docs/` set — there is no `agent-context.md`

The canonical `docs/` set is the trio **`ARCHITECTURE.md`** (what this addon is), **`testing.md`**
(how to verify) and **`smoke-tests.md`** (in-game checks), plus the verification-and-record docs
`test-cases.md`, `performance.md`, `automated-tests/README.md` and `automated-tests/RESULTS.md`
(`perf-analysis/README.md` is the conditional fifth and is not shipped here), and the six
unconditional **Tier 1** topic-detail docs `scope.md`, `module-map.md`, `schema.md`,
`settings-panel.md`, `data-flow.md` and `common-tasks.md` — plus whatever **Tier 2** triggers have
fired and any **Tier 3** docs this addon ships. `docs/ARCHITECTURE.md` → `## Documentation map`
names every one and says which conditional ones do not apply (`documentation-§3`).

**`docs/agent-context.md` does not exist in this repo and MUST NOT be created.** The standard
deleted it in **v2.17.0**; shipping it is **anti-pattern #49**. It held `NEW_ADDON_CONTEXT.md` —
the scaffolding pack — which is fetched at runtime and never stored: a copy in the repo describes
the addon on the day it was born, forever, and because it loads as *working context* a stale copy
does not go quiet, it gets **followed** (documentation-§3). This root `CLAUDE.md` is the repo's
only agent brief.

Older audit bundles, review bundles and plans under `docs/` predate v2.17.0 and still
name the file, and some describe a four-file or a pre-v2.3.0 `agent-context.md`-based set. Those
are **frozen history** — never treat them as a live requirement, and never "restore" the file.
