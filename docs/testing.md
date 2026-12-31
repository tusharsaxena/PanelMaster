# Testing — Ka0s Panel Master

How to verify the addon. This is the contributor-facing page; the player-facing `README.md`
deliberately carries none of it, only the `[tests]` badge.

## The green gate

All five must pass **before every commit**. A commit with red tests or lint errors is
forbidden, and a logic change without a covering test is not done.

```sh
lua tests/run.lua     # all suites green; exits non-zero on any failure
KA0S_KIT_CLIENT=forever lua tests/run.lua   # the same under the kit's forever profile (clients-§6)
lua tests/run.lua --jobs auto   # the same suites fanned out across shards (see "Suite order and --jobs")
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto   # and sharded under the forever profile
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # 0 errors, 0 warnings
```

**`luacheck`'s figure is SCOPED, not repo-wide**, and reading it as repo-wide is how a clean run
gets mistaken for a clean checkout. `.luacheckrc` excludes `libs/` and `tests/_kit/` (both are
vendored from the LibKa0s repo, which lints them as source), `_dev/`, and the frozen bundles
under `docs/`. **The rest of `tests/` is in scope** — the suites, the mock and `run.lua` are this
addon's code and are linted as such, which is why the figure below was 104 files as measured on 2026-12-31, not the 26 it
was before the test tree came in. Before quoting 0/0, confirm what was actually opened:

```sh
~/.claude/dev-copilot/bin/ka0s-bounded luacheck . 2>&1 | tail -1   # and read the FILE COUNT it reports
```

## The suppression gate

`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` reporting 0/0 has to be a statement about the code rather than about `.luacheckrc`, and
nothing in the two commands above can tell the difference. `tests/test_lintconfig.lua` is what does:
it loads `.luacheckrc` as Lua under a sandbox — the table luacheck obeys, not text a different
spelling would slip past — and holds four rules.

| Rule | What it refuses |
| --- | --- |
| No top-level `ignore` | An entry there reaches every file `luacheck` opens, including every file with no business producing the code. |
| No wholesale class switch | `unused_args = false` and eight relatives are the same blanket spelled as a switch. |
| Every `files[...]` ignore is narrow | The stanza key names one `.lua` file, or the entry names the variable as well as the code (`212/self`). |
| Every inline `-- luacheck: ignore` names a code | Bare, it silences everything in scope; with only a variable after it, every code for that name. |

The fourth rule is this repo's own, and it is here because of what `M4c-06` found. `.luacheckrc`
carried `ignore = { "212/self", "212/event" }`; removing it reported **101** findings, all of them
`212/self` and not one `212/event`. Ten per-file stanzas answer the 101, each naming the calling
convention that forces the receiver. Next to the blanket sat nineteen files opening
`local addonName, NS = ...` over a folder name they never read, each behind an inline
`-- luacheck: ignore addonName` — narrow by the letter of the other three rules, and hiding dead code
in nineteen files. Those nineteen are fixed at source rather than re-parked; the one inline directive
the repo keeps reads `212/filter` (`settings/OptionsSetup.lua`, the descriptor's `rowsForPage`).

Adding a suppression is a two-minute job and removing one is an afternoon's. If a warning is genuine,
fix the code; if the code is right, put the narrowest suppression the gate allows beside it and say
in a comment which obligation forces it.

## The vendor gate

Neither gate above can see a stale vendored copy. `libs/LibKa0s/` and `tests/_kit/` are copied
whole-folder from the sibling `../LibKa0s` repo and are **never edited here** — but the library's
own suite passes against the library, and this addon's suite passes against a stale copy that still
works. Nothing goes red. Run these four whenever `../LibKa0s` has moved, and read them in pairs:

```sh
diff -r --strip-trailing-cr ../LibKa0s/LibKa0s libs/LibKa0s    # content — empty vs the CLAIMED tag
diff -r ../LibKa0s/LibKa0s libs/LibKa0s                        # bytes   — SHOULD be empty
diff -r --strip-trailing-cr ../LibKa0s/testkit tests/_kit      # content — empty vs the CLAIMED tag
diff -r ../LibKa0s/testkit tests/_kit                          # bytes   — SHOULD be empty
```

### When these diffs are supposed to be non-empty

They compare against the sibling checkout's **working tree** — whatever `../LibKa0s` happens to have
checked out — which is a different question from *"is the vendored payload the release this addon
claims?"*. The two questions give the same answer only while the library has tagged nothing newer
than the tag this addon has taken.

Between a library release and the re-vendor that carries it they disagree, and that disagreement is
the normal state rather than a defect. It was the state when this was written: `../LibKa0s` sat on
**v1.27.0** while [`CLAUDE.md`](../CLAUDE.md) named **v1.26.0**, and the commands above reported
**306** differing lines for the library and **947** for the test kit. Re-vendoring to quiet them
would have been the actual mistake — it would pull an untested library release for the sake of a
clean diff. The two converge again at each re-vendor, which is where the tree sits today: the
sibling and the vendored payload are both on the tag `CLAUDE.md` names.

**The authoritative comparison is against the tag `CLAUDE.md` names**, and that one must be empty at
every commit:

```sh
tag=$(grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+' CLAUDE.md \
        | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+')
rm -rf "/tmp/libka0s-$tag" && mkdir -p "/tmp/libka0s-$tag"
git -C ../LibKa0s archive "$tag" | tar -x -C "/tmp/libka0s-$tag"
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/LibKa0s" libs/LibKa0s   # MUST show only the pruned files
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/testkit" tests/_kit     # MUST be empty
```

`tests/test_vendor_sync.lua` asks exactly this question inside the suite — it greps the tag out of
`CLAUDE.md` and reads that blob out of git — so **a green suite has already answered it**, and the
block above is only the by-eye version for when you want to see the hunks. The library half is not
literally empty: it prints an `Only in` line for each file this addon prunes, the undeclared icons
under `media/icons/` and the Forever-only files the tag's `LibKa0sForever.xml` lists, with that file
itself (`LibKa0s forever: no.` in `CLAUDE.md`). Any other line, and any changed hunk, is drift; the
same goes for the working-tree library diffs above. Which leaves the
working-tree diffs above answering a real but different question: *how far behind the library is
this addon?* That is release planning, not a gate.


| Result | What it means | What to do |
|---|---|---|
| Both empty, the pruned files aside | The vendored copies are exactly what the library ships. | Nothing. |
| Content empty, bytes differ | A **line-ending** divergence, not a code one. Both repos are client-bound and pin `* text=auto eol=crlf` in an explicit `.gitattributes` (line-endings-§2), so the two sides should agree; if the bytes differ, one working tree has drifted from its own repo's policy — typically a file written by a tool that bypasses git's filters (see closed issue [`LIBKA0S-09`](https://github.com/tusharsaxena/PanelMaster/issues/33)). | Re-normalize whichever side drifted — `git add --renormalize .`. **Never** edit `libs/`, and note that re-vendoring will not converge it either: it just moves the wrong endings downstream. |
| Content differs | A real **fork** in a vendored folder, which is the forbidden state. | Re-vendor: `cp -r ../LibKa0s/LibKa0s/. libs/LibKa0s/`, whole-folder, never a file at a time, **then** `lua ../LibKa0s/tools/prune-icons.lua .` to cut `media/icons/` back to the `CLAUDE.md` declaration, and delete the files `LibKa0sForever.xml` lists and that file itself, which `LibKa0s forever: no.` leaves out (`/dev-copilot:wow-revendor-libka0s` does both). Every major but Core itself, Export, Tooltip and TooltipBlock resolves `LibKa0s-Core-1.0` before registering and refuses against an older minor than it names, so a partial copy silently loses whole modules. If the fork was a fix, it belongs upstream in `../LibKa0s` and comes back through a re-vendor. |

A fifth check answers "which LibKa0s is this?" without grepping minors out of source: the
`Bundles [LibKa0s] vX.Y.Z (MIT).` provenance line in the root **`CLAUDE.md`**, which moves with every
re-vendor. It lived in `README.md` until test kit revision 9 (LibKa0s v1.8.1) moved it to the page
that carries the build facts; `tests/test_vendor_sync.lua` reads it from `CLAUDE.md` only, with no
fallback, so a repo that re-vendors without moving its line goes red naming that file. The gate's
second input is the `LibKa0s icons:` line directly under it (test kit revision 40): the vendored
`media/icons/` must hold exactly the declared names plus `LICENSE-open-iconic.txt`, so an icon left
behind by a copy without the prune, or one the declaration names and the folder lacks, is red.

## The artwork gate

Three committed files are **generated from `media/artwork/`**: the catalog block in
`modules/Artwork.lua`, the contact sheet at `media/poster/artwork-poster.png` and the showcase deck's
grid at `media/poster/artwork-showcase.png`. Neither gate above can see any of them go stale. `luacheck` only walks Lua, and the harness derives
its load list from the TOC and cannot shell out to Python — so a piece added, renamed or deleted
without a regeneration leaves the suite green while the addon and its own README describe a set that
no longer exists. Run all three whenever anything under `media/artwork/` has moved:

```sh
python3 tools/artwork/update_catalog.py --check   # exit 1 if modules/Artwork.lua is out of date
python3 tools/artwork/make_poster.py --check      # exit 1 if the poster is missing or out of date
python3 tools/artwork/make_poster.py --showcase --check   # the same for the showcase deck's grid
```

**This is deliberately NOT part of the green gate**, on the precedent `testing-§7` sets for keeping
a benchmark suite outside it: the gate is Lua-only by design, and hooking a Python subprocess into
`tests/run.lua` to close this would buy staleness detection at the cost of the harness's one
dependency. It is written down here instead,
and the exposure is recorded in closed issue [`ARTWORK-05`](https://github.com/tusharsaxena/PanelMaster/issues/36).

The two fail differently, and the difference is the reason both are listed. A stale **catalog** is
loud — `tests/test_artwork.lua` asserts every row points at a file that exists, so a deletion goes
red on the next `lua tests/run.lua`. A stale **poster** is silent by construction: it is a PNG that
nothing loads, so it stays wrong indefinitely and only a reader notices.

`make_poster.py --check` compares the poster's **pixels**, not its bytes, so it does not go red
merely because your Pillow or zlib differs from whoever generated the committed file; when it does
go red it prints which toolchain component moved, read from `media/poster/artwork-poster.txt`. Two
things other than `media/artwork/` legitimately stale it: a **version bump**, since the poster is
stamped with the TOC's `## Version:`, and any edit to `make_poster.py`'s layout.

## The Sunn manifest

A third committed file is generated: the block in `modules/SunnArtPacks.lua`, which records what the
official Sunn - Viewport Art packs contain so the adapter survives SunnArt itself being disabled.

```sh
python3 tools/sunn/build_manifest.py --addons "/path/to/_retail_/Interface/AddOns"
python3 tools/sunn/build_manifest.py --addons "…" --check    # exit 1 if the manifest is stale
```

**This one cannot be checked on a clean clone at all**, which is what separates it from the artwork
gate above. `update_catalog.py` reads `media/artwork/`, which is in this repo; this reads *somebody's
WoW installation* with the packs installed, so `--check` is only meaningful on a machine that has
them and CI can never run it. Rerun it when a pack is updated or a new official pack appears.

The exposure is genuinely smaller than [`ARTWORK-05`](https://github.com/tusharsaxena/PanelMaster/issues/36)'s, and the reason is worth knowing before
worrying about it: a manifest row is consulted **only** when live registration is absent, live
registration overrides it per theme, and a row whose pack folder is not installed is never offered.
So a stale manifest costs a theme that draws nothing — never a wrong picture, and never a theme
offered to someone who does not have it. Recorded in closed issue
[`ARTWORK-10`](https://github.com/tusharsaxena/PanelMaster/issues/41).

The generator also warns, on stderr, when a pack's declared section count disagrees with the files
on disk, or when one theme's sections differ in size. Both are worth reading rather than ignoring —
they mean the pack changed shape — and neither is fatal: it trusts the files.

## The `layout-§1` size gate

The gate is the kit's: `tests/_kit/test_layout_cap.lua`, shipped with kit revision 25 (LibKa0s
v1.55.0) and declared in `tests/run.lua` as `{ name = "test_layout_cap", dir = "tests/_kit/" }`. It
compares every authored `.lua` git tracks against the census under `### Files over the 1500-line cap`,
which sits beneath `## Documented deviations` in [ARCHITECTURE.md](ARCHITECTURE.md). It reads them in
both directions, so an over-cap file the census does not name and a row left behind for a file that is
no longer over the cap are each a red, and so is a census heading that is missing, misplaced or
standing empty. Today the census states its empty result, "Nothing is over the cap today".

`layout-§1` binds **every authored file the repository tracks**, `tests/` included; vendored code
(`libs/`, `tests/_kit/`) is the only carve-out that reaches this repo, so `tests/run.lua` passes no
`Kit.layoutCap`. A red on a file **over the 1500 cap** is cleared only by one of the three terminal
states the rule allows — peel it, open an issue naming the seam a peel would follow, or ratify a
register row with a re-check trigger — and the census row then has to name the issue or the row. It
must not be cleared by dropping the suite from `SUITES`: `Kit.assertSuiteInventory` reddens on an
undeclared kit suite too, which is the point of having one.

**The 1000–1500 band is not gated here.** Until the v1.55.0 re-vendor this repo carried its own
`tests/test_layout_cap.lua`, which gated the band as well as the cap, keyed to a census headed
``Files by the `layout-§1` band``. `layout-§1` now puts the band in the release watch list alone —
`docs/automated-tests/RESULTS.md`, generated on every run, where a newly crossed file arrives with a
blank `Disposition` cell — so the local gate was deleted rather than kept beside the kit's, which
under the (basename, directory) suite key would have been a collision.

## The TOC comment-path gate

`tests/_kit/test_toc_paths.lua` arrived with kit revision 68 (LibKa0s v1.123.0, vendored here with v1.124.0, `toc-file-§5`) and is
declared in `tests/run.lua` as `{ name = "test_toc_paths", dir = "tests/_kit/" }`. Every `core\`,
`modules\` or `settings\` path that a comment line of `PanelMaster.toc` names has to resolve to a file
git tracks, or to a folder one sits in, so a comment left naming a renamed or deleted file goes red. The
v1.124.0 re-vendor found one: the DebugLogSetup comment still named the retired `modules/DebugLog.lua`,
and it was reworded in the same commit. The gate reads the tree through `git ls-files` and fails rather
than passes when git is unreachable (`DEPENDENCIES.md`). Its second case plants a stale path and a live
one to prove the check can fail.

## The `options-ui-§16` gate

`tests/test_options_groups.lua` guards the three canonical blocks on the Panels page.
`options-ui-§16`'s border, bar and font blocks are composed by the library. Until LibKa0s v1.31.0
this addon typed three of them out under three ratified register rows, because the composers emitted
path-keyed schema rows and the Panels page edits registry records. The record-backed arm
(`spec.bind`) closed that on 2026-09-12 ([#48](https://github.com/tusharsaxena/PanelMaster/issues/48)),
and the gate now holds the composed state three ways: no hand-written block on the page, both
`O.BorderGroup` calls and the `O.BarGroup` call carry a `bind`, and
[ARCHITECTURE.md](ARCHITECTURE.md) ▸ *Documented deviations* carries no `options-ui-§16` row, because
the register is not a graveyard.

A hand-written block is recognized by its leading row (*Font*, *Border style*, *Bar texture*, the
labels the rule itself names) on a `makeMediaDropdown` call, the helper a hand-written picker on this
page would use. *Background texture* is deliberately not a block head, since a group over a background
is not a bar group. It also keeps the scan from going blind: the background picker is still a
`makeMediaDropdown` call, and a scan that finds none fails rather than passes.

Below the gates, four cases characterize the composed blocks control by control, per tab: label,
widget type, width, row pairing, slider range and percent flag, media list and order, opening value,
tooltip title and body, a write landing through `NS.Registry:Set`, and a write made elsewhere reaching
the control through the page's refreshers. They were written against the typed-out blocks first and
passed across the swap. The one assertion tightened afterwards is the swatch label: the typed-out
swatch gained a gray `(opacity)` suffix under class color, and the composed one does not. The two
hand-drawn swatches dropped the suffix too (owner's decision, 2026-09-12), and a case in
`tests/test_panels_page.lua` holds every swatch on the page to its plain label in both class-color states.

## Automated test records — the consolidated run

All four out-of-game suites go through one vendored runner, and every run is recorded
(`automated-tests`):

```sh
tests/_kit/run-automated-tests.sh                            # all four, writes a bundle
tests/_kit/run-automated-tests.sh --suite complexity          # a subset
tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle   # the green gate, Retail; writes nothing
KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle   # and as WoW Forever
```

The runner passes the environment through, so `KA0S_KIT_CLIENT` picks the kit profile for its `tests` suite.
The addon serves Retail and WoW Forever, so the `tests` suite gates under **both** profiles (clients-§6).

There are **two** checkpoints — the commit and the tag — and a suite answers differently at each, so
the table names both. A single "Gates?" column could only ever describe one of them.

| Suite | Command | Gates the commit? | Gates the tag? |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **yes** | **yes** |
| `tests` | `lua tests/run.lua`, then `KA0S_KIT_CLIENT=forever lua tests/run.lua` | **yes**, both profiles | **yes**, both profiles |
| `perf` | `lua tests/perf.lua` | no — recorded only | **yes** |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (`lizard -l lua -L 1500` over the kit's sighted shadow, at the kit revision the `CLAUDE.md` provenance line pins; a function-count parity mismatch, or a crashed or bounded lizard run (reported in the kit-41 `crashed` bucket with the file named), is a fail; a crash is never a pass) | no — recorded only | **yes** |

**`perf` and `complexity` never fail a run and never block a commit** (`testing-§4`). They are
measured, recorded and diffed — a threshold on every commit teaches everyone to reach for
`--no-verify`, after which the gate protects nothing and the habit remains. They contribute `amber`,
which is a signal rather than a stop.

**They do gate the tag.** A release requires all four suites at `pass` plus **zero** functions above
CCN 15 (`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by the runner, whose exit code is unchanged because the
same script is the commit gate. **A missing tool is a skip recorded with its reason**, never a pass,
and at the release gate a skip is **NOT EVALUATED** rather than passed: install the tool and re-run.
`tests/perf.lua` holds the frame-budget scenarios (`performance-§13`, `docs/performance.md` → *Frame
budgets*): one `budget:` line per check, and exit 1 on any breach. Since 2026-12-20 `perf` is a real
suite here, no longer the sanctioned skip.

The runner is **vendored** from `LibKa0s`'s `testkit/`; never edit `tests/_kit/`. A kit fix goes
upstream and is re-vendored.

**At release, not at commit.** A full bundle is produced as part of every version bump, before the
tag, with an `ANALYSIS.md` write-up. The commit gate is lint + tests only.

Results live in [`automated-tests/`](./automated-tests/): `RESULTS.md` is one row per run across all
four suites plus the current complexity watch list — **one file, overwritten in place**, so its git
history is the trend line — and each `<YYYYMMDD-HHMMSS>/` is a frozen bundle of that run's raw
output. Bundles are never edited and never pruned.

`docs/complexity.md` was this addon's standalone complexity report through standard v2.18.0; it is
**retired** — its raw output is each bundle's `complexity.txt` and its trend line is `RESULTS.md`.

## Local toolchain

WoW runs Lua 5.1, so the harness targets 5.1.

```sh
sudo apt-get update && sudo apt-get install -y lua5.1 luarocks
sudo luarocks install luacheck
```

Syntax-check a single file with `luac -p path/to/file.lua`.

Everything else this repo needs — `lizard`, `git`, and the Python side of the artwork and Sunn
pipelines with the vendored upscaler's system libraries — is in
[`../DEPENDENCIES.md`](../DEPENDENCIES.md), with an install command and a verification command for
each. That file answers *what to install*; this one answers *how to verify*.

## How the harness works

```
tests/
  _kit/              -- the SHARED kit, vendored from ../LibKa0s/testkit; never edited here
    framework.lua    -- the case registry, the runner and the --list renderer; loads asserts.lua
    asserts.lua      -- the assertions and the surface-parity gate, installed by framework.lua
    loader.lua       -- loads each source with loadfile + setfenv over the mock env
    mock_base.lua    -- the base WoW/Ace mock every Ka0s addon starts from
  run.lua            -- a thin consumer of the kit; also the --list inventory mode
  wow_mock.lua       -- this addon's mock, EXTENDING _kit/mock_base.lua (a fresh env per run)
  degraded_env.lua   -- builds an addon env from a PARTIAL libs/ list; not a suite, not listed
  save_box_bench.lua -- edit boxes that behave as the client's, for test_save_boxes.lua; not a suite
  skin_surfaces.lua  -- the painted surfaces for Kit.skinSwitch (kit revision 58); not a suite
  mock_menu.lua      -- a MenuUtil stand-in, copied from LibKa0s's tests/; not a suite, not listed
  test_<module>.lua  -- one suite per module
```

The registry, the assertions, the `--list` renderer and the source loader are **not this addon's** —
they are the shared kit under `tests/_kit/`, vendored whole-folder alongside `libs/LibKa0s/` and
covered by the same vendor gate and the same never-edit-it rule. `run.lua` is a thin consumer
(`Kit.expose` + `Kit.run`) that keeps no copy of either load order: the addon's own files come from
the TOC via `Loader.tocFiles`, and the vendored library's come from `libs/LibKa0s/LibKa0s.xml` via
`Loader.xmlFiles`, which is how a `libs\` line the TOC scan deliberately skips still gets loaded.
The library half **was** hand-listed here, and it was hand-listed short — it named six scripts
when the XML pulled in eight — which nothing could see: a short load list does not raise, it leaves the missing
modules undefined for whichever cases never reach them.

`wow_mock.lua` **extends** `_kit/mock_base.lua` rather than replacing it. The base is the only source
of a `LibStub` with a real `NewLibrary` — without which no vendored LibKa0s major registers headlessly
— and of a fireable AceGUI, which is what makes the schema → widget → write path reachable at all.
The host overrides only what is genuinely its own, and that file's header states the reason for each
override one by one; the *Mock fidelity that is load-bearing* list below is the short form.

- `run.lua` builds the addon environment once by loading every source **in TOC order**, then calls
  `NS.addon:OnInitialize()` and `NS.addon:OnEnable()` — the addon's **real** lifecycle entry points.
  It exposes `NS`, the mocks and the assertion helpers to the suites through `_G.PM_TEST`, runs each
  case under `pcall`, and exits non-zero on any failure. Since kit revision 73 `Kit.expose` also
  publishes the secret-value simulator on `PM_TEST`: `tests/test_layers.lua` takes `T.secret`,
  `T.installSecretValue(M)` and `T.installSecretType(M)` from it for the Forever secret strata read,
  and `tests/test_attach.lua` for a secret visibility or size answer from an attach target (TS-7 of
  `docs/test-sim/2026-12-14/`, with an `NS.Compat.IsSecret` spy, because a secret's truthiness
  cannot be trapped), so the kit table itself is no longer passed through.

  **Never reproduce the lifecycle by hand here.** An earlier version of this harness listed the setup
  steps itself (`InitDB`, `Schema:Register`, `Slash:Register`, `Panel:Register`, `Canvas:Enable`),
  and because it called `Canvas:Enable()` directly, every bus test passed against wiring `OnEnable`
  did not actually do. In-game the result was that nothing was live: no settings change or panel edit
  reached the renderer, and only the two paths calling `Canvas:RenderAll()` directly (lock/unlock and
  the test mode it had then) repainted anything. Calling the real functions means a step dropped from either entry
  point fails the suite instead of hiding in it.
- `_kit/loader.lua` reproduces the TOC's two varargs by calling each chunk as
  `chunk("PanelMaster", NS)` under an environment where WoW globals resolve to the mock table first
  and fall back to real `_G`. Both are passed to every file; only the fourteen that use the folder
  name bind it — in `core/`, `Namespace.lua`, `EnvSetup.lua`, `Database.lua`, `PanelMaster.lua`,
  `MediaSetup.lua`, `LauncherSetup.lua`, `LifecycleSetup.lua`, `CoreSetup.lua`, `Compat.lua`,
  `DebugLogSetup.lua` and `SkinSetup.lua`, and beyond it `modules/Registry.lua`,
  `settings/Schema.lua` and `settings/OptionsSetup.lua` — nearly all to hand it to a vendored library
  that cannot know which folder it was copied into. The rest open `local _, NS = ...` (`M4c-06`).
- `wow_mock.lua` stubs time, combat, metadata and UI APIs plus a universal frame.

### The degradation stubs, and the gate over them

Eight adopted LibKa0s seams carry a degradation stub — Core, DebugLog, Launcher, Slash, Options,
Schema, Bus and Lifecycle — and each setup file carries an `if not lib then` branch that is what a
library-less install actually runs on. A branch like that is a second implementation of somebody
else's surface, so it drifts the moment the live half grows a
member the addon starts calling: the live path stays green and the degraded path raises in exactly
the install the branch exists for. That is not hypothetical — `Sl.FormatKV` was once assigned on the
live path and not in the branch, and `/pm panel <name>` raised on it.

`tests/test_surface_parity.lua` is the gate. One case per seam, each comparing the branch against the
live surface as a **set** through `Kit.assertSurfaceParity`, and each degraded arm built by a **real
load** with a partial `libs/` list (`tests/degraded_env.lua`) rather than by hand — hand-stubbing
`lib = nil` inside a seam tests a branch instead of an install. Five of the eight call the kit's
**by-name** form, `assertSurfaceParity(stub, major, ignore)`, which walks only `Kit.publicMembers`
and so drops every `__`-prefixed internal: DebugLog, Options and Launcher, Bus against the library
table, and Schema for its library half. `tests/run.lua` tells it where to look with
`Kit.setSurfaceSource`, because the DebugLog, Options, Launcher and Lifecycle stubs mirror the
**instance** `lib:New(descriptor)` returned and not the library table LibStub answers for the same
name. Core, Slash and Lifecycle (and Schema's instance half) use the two-table form, and the suite's
header says why for each.

The Skin seam has a ninth case of its own shape: its degraded facade is checked against every name in
the library's `VOCAB`, and the few members that must answer a value are checked for it.

A member left out on purpose goes in that case's `ignore` list **with its reason**, because otherwise
a deliberate omission and a bug read identically.

### Mock fidelity that is load-bearing

Do not "simplify" any of these — each exists because a lazier stub hides a whole bug class:

- **The frame stub models visibility, geometry, color and scripts.** A blanket self-returning no-op
  would make `IsShown()` permanently truthy and `GetPoint()` hand back the frame, so "we applied the
  stored position" and "we applied garbage" would look identical. Position and size *are* the product
  here, so they have to be real state. Scripts are recorded rather than dropped so the drag handler
  can actually be fired.
- **It also records the frame NAME, the backdrop and the applied textures/colors.** The name is this
  addon's public anchor contract (`PanelMaster_Panel_<slug>`), and a stub that dropped `CreateFrame`'s
  name argument would make it untestable. `SetBackdrop` / `SetBackdropBorderColor` /
  `SetColorTexture` / `SetVertexColor` are kept because "which edge texture, at what thickness, in
  what color" is exactly what the border and class-color suites assert on — and because the border
  color is only correct if it is applied *after* the backdrop, which is unprovable against a no-op.
- **Child regions are fresh stubs, not the parent.** A texture that *was* the frame would make all
  four border edges share one color slot.
- **`SetTexCoord` keeps the eight-argument form verbatim, and the artwork extras are recorded too** —
  the blend mode, `SetTexture`'s wrap arguments and `SetClipsChildren`. The coordinate list is the
  whole output of the artwork crop/flip/rotation math, so a stub that collapsed it to four numbers
  would make every fill type unprovable. The wrap arguments are the one part of a tiled spec the
  renderer cannot infer from the numbers, and the blend mode is asserted precisely *because* it is
  no longer a setting: the artwork texture is pooled, so a mode set on one panel would otherwise
  leak into the next panel that reuses the frame.
- **`UIParent` carries a real 1920×1080 size.** A 0×0 screen makes `Compat.GetScreenSize` return nil
  and silently skips every off-screen-recovery test.
- **`NS.addon` is built by the kit's AceAddon (kit revision 17)**, which embeds exactly the libraries
  `core/PanelMaster.lua` lists. So AceConsole's colliding `:Print` and `:Printf` mixins land on `NS`,
  and the tests exercise the real printer-reclaim path (`architecture-§2`, anti-pattern #36). Events
  are recorded per target on `NS.addon.__events`, an event name in `mocks.__badEvents` raises on
  registration as retail does, timers are AceTimer's with cancellation honored (`mocks.__fireTimers`
  answers how many ran), and chat commands land in `AceConsole.commands`. Until
  [#50](https://github.com/tusharsaxena/PanelMaster/issues/50) the harness replaced `NewAddon`
  wholesale, and none of that reached the addon object.
- **The message bus keys callbacks by `(message, target)`** and fans `SendMessage` out to every
  target, so a test can catch two receivers clobbering each other on a shared target. It is the kit's
  AceEvent, and `mocks.__msgRegistry` is its registry.
- **`Settings.RegisterCanvasLayout(Sub)category` keeps each frame it is handed** in
  `mocks.__settingsPanels`, so `test_panel.lua` can assert the `OnCommit` / `OnDefault` / `OnRefresh`
  contract on what the framework actually received (`options-ui-§1`).
- **AceDB's CALLBACK surface is modeled, not stubbed.** Switching profiles swaps `db.profile`
  wholesale, so `mocks.__switchProfile(name)` replaces the table and then fires `OnProfileChanged`
  exactly as AceDB does. Without that, "the previous profile's panels stayed on screen" — the actual
  failure mode — would be untestable. The mock also reproduces AceDB's own `defaultProfile` rule
  (`true` → the shared `"Default"`) and records what the addon asked for, since which profile every
  character lands on is a product decision a fixed-name stub would hide. It models the store surface
  `/pm profile` reads too: `GetProfiles` answers the stored names (`mocks.__addProfile(name)` seeds
  one), and `SetProfile` counts itself in `mocks.__setProfileCalls` before swapping, so a case can say
  an unknown name created nothing.
- **AceConfig / AceDBOptions / AceConfigDialog are present**, with `mocks.__profileOptions` recording
  what was registered. "We handed AceDB's own options table to the Profiles page" is that page's
  entire contract, and there is nothing else to assert about it headlessly.
- **LibSharedMedia is deliberately absent** from the mock library table. It is an `OptionalDep`, so
  the default headless environment is the one without it — which makes the soft-fallback path the
  tested path (`library-stack-§6`).
- **LibDataBroker-1.1 and LibDBIcon-1.0 are present**, and modeled rather than stubbed — the
  opposite call from LibSharedMedia's above, for a stated reason. LibSharedMedia has a shipped
  fallback, so its absence is a real code path worth being the default. The launcher has none: with
  no broker libraries there is no object, no button and nothing to click, so a default environment
  missing them could only assert that nothing happened. `LibDBIcon`'s `Show`/`Hide` write `hide`
  exactly as the real library does, because that is the key the *Minimap button* row inverts onto
  and a mock that flipped a flag of its own would let the two drift apart unseen. The degradation is
  its own case, built by handing `tests/degraded_env.lua` a `mutate` that takes the two back out
  (`tests/test_launcher.lua`).

A suite reads:

```lua
local T = _G.PM_TEST
local NS = T.NS
local test, assertEqual = T.test, T.assertEqual

test("Registry.New: creates a panel with the template's shape", function()
  assertEqual(NS.Registry:New("Chat BG").width, NS.Constants.PANEL_TEMPLATE.width)
end)
```

`assertNear` is available for the geometry and color maths, where an exact `==` would be a false
failure.

### Fades run instant, unless a case steps them

Kit revision 76's mock sets `LIBKA0S_FADE_MODE = "instant"`, so every show and hide through
`LibKa0s-Widgets-1.0`'s fader (LibKa0s#98: the panels, the debug console) completes inside its call
and an end-state assertion needs no change. `tests/test_fade.lua` is the suite that tests the ramp:
each case runs under its `live` wrapper, which sets `W.FadeMode("live")`, steps the clock with
`W.FadeStep(seconds)` or completes it with `W.FadeFinish()`, and always restores `W.FadeMode(nil)`
and the Window tab's defaults, pass or fail. A new case that leaves the mode live fails every later
suite that reads a hidden panel's `IsShown()`.

### Shared state

The suites share one addon environment, so any case that touches the registry starts by emptying it
(`R:DeleteAll()`, and `Canvas:RenderAll()` where frames matter). A case that inherits the previous
one's panels passes or fails depending on the order it ran in, which is the worst kind of flake.

### Suite order and `--jobs`

`--jobs N` (or `auto`) fans the run out to N child processes, each started with `--shard I/N`
(`tests/_kit/framework.lua`). Every shard loads all the suite files, so what a file publishes at load
time exists everywhere, but each shard runs only its own contiguous slice of `SUITES`. `auto` picks N
from the machine's CPUs and free memory, so the slice boundaries move from one machine, or one load,
to the next. Every suite therefore has to stand on its own: it may not rely on state an earlier suite
left behind, and it must put back what it changes, because the kit's only hook is `afterSuite`. A
suite that needs a setting sets it, and restores the old value pass or fail; for example the
launcher's color case pins Ka0s Default, since the Forever client's default skin is WoW Forever.
No shared stand-up helper is needed here: every suite already builds what it reads.

The isolation check runs each suite alone, as the first and only suite of its shard, with N the number
of entries in `SUITES` (65 on 2026-12-31):

```sh
for i in $(seq 1 65); do lua tests/run.lua --shard $i/65 || echo "suite $i is not self-sufficient"; done
```

Run it under both clients (`KA0S_KIT_CLIENT=forever` for the second). A green `--jobs auto` run alone
proves little, because it only tests the boundaries this machine happened to pick.

## Writing tests

Test-first: write or extend a **failing** test that pins the intended behavior, then implement until
it passes. Pure, testable logic — the registry's CRUD and sanitizing, `Canvas.BuildSpec`, the snap
maths, off-screen recovery, schema read/write, the debug formatters and every slash output shape — is
exercised headlessly. Genuinely in-client behavior (how a panel actually looks, dragging with a real
mouse, strata against other addons' frames) belongs in [`smoke-tests.md`](smoke-tests.md), which
complements rather than replaces the unit suites.

A few suites assert against the **source files** rather than behavior — one sender per bus message,
no `WOW_PROJECT_ID` branching. Those rules only break when someone adds a line years later, which is
exactly when nobody is looking.

### `tests/test_disabled.lua`, and what it may never be

`slash-commands-§7` MUSTs a stand-down conformance suite in every addon, and this is it. It is
listed in `tests/run.lua`'s suite list like any other and sits inside the green gate.

**Every assertion is on the registration set, never on a handler's return value.** The kit's
`M.__registrations()` (revision 22) answers over the LIVE set and loses entries when the addon gives
something up. "Call the handler and assert it returned early" would be the *draw gate* passing its
own test — an early return is precisely what a draw gate does — so a suite written that way
certifies the thing it exists to catch.

Two shapes it also avoids. `__fire` over an empty registry dispatches nothing whether the addon
stood down or the harness lost the ability to dispatch at all, so step 6 checks the bus half
against the message registry (the renderer's target holds no entry for either message) and drives
the game-event half through `__fireUnconditional`, asserting each count is 1 (kit revision 39
reaches the method-name handlers after unregister) before it asserts nothing was written, printed
or shown. It also calls the addon's own handler methods directly beside them.
And the SETUP survivors §7 exempts are asserted **by name and by count**, so a feature that joins the
exemption reddens the suite instead of passing quietly.

Steps 3, 5, 6 and 10 carry `testing-§12` falsification comments naming the mutation that reddens
each; all four have been run against that mutation.

Step 7c is not about the stand-down. It pins the diagnostics report's route while disabled: both
forms, `/pm diagnostics` and `/pm debug diagnostics`, reach `RunDiagnostics` exactly once and are
never refused (`debug-logging-§14`, and the standard's AUDIT.md diagnostics check). The kit's
`test_diagnostics_contract.lua` checks what the report writes; 7c checks that each form gets there.
Dropping either form's call to `RunDiagnostics` turns it red.

## The case inventory

[`test-cases.md`](test-cases.md) is the **generated**, authoritative enumeration of every case and
the addon's authoritative pass count. Never hand-edit it. Whenever a case is added, removed or
renamed — or the count moves — regenerate it and update the README's `[tests]` badge **in the same
change**:

```sh
lua tests/run.lua --list > docs/test-cases.md
```

There is no CI. This is deliberately local and hand-run.
