# Dependencies — Ka0s Panel Master

Everything you need installed to build, run, test or release this addon, with commands that work on
**WSL2 / Ubuntu** — the collection's development environment. Every entry names the evidence for why
it is here. Nothing is listed on a hunch; where something is only plausible, it says so.

This file answers **what to install**. [`docs/testing.md`](docs/testing.md) answers **how to
verify**. Neither repeats the other.

Read only the section you need:

| You are… | Read |
|---|---|
| A player installing the addon | [Runtime](#runtime-in-game) — one line long |
| A contributor fixing a bug or writing a test | [Runtime](#runtime-in-game) + [Development](#development) |
| Regenerating the bundled artwork, the poster or the Sunn manifest | all three, including [Release and assets](#release-and-assets) |

---

## Runtime (in-game)

**World of Warcraft, Retail or WoW Forever. Nothing else.**

- The TOC declares the interface for each client: `## Interface: 120107, 16001`, Retail's number
  first and Forever's second (`PanelMaster.toc`, its `## Interface:` line; toc-file-§3). One codebase
  serves both clients.

- The TOC declares **no `## Dependencies`** — no other addon is required. Evidence: the
  `PanelMaster.toc` header (its `##` fields).
- `## OptionalDeps: Ace3, LibStub, CallbackHandler-1.0, LibSharedMedia-3.0, LibDataBroker-1.1,
  LibDBIcon-1.0, EllesmereUI` (`PanelMaster.toc`) lists libraries that are **already
  vendored** under `libs/` and loaded from there (the TOC's `# Libraries` block), plus EllesmereUI,
  which is not a library and is not vendored. The line only lets the
  client load a standalone copy, or EllesmereUI, first if one is installed; a player installs none of it.
  EllesmereUI is read only as a skin source when the player already runs it (`docs/ARCHITECTURE.md`
  ▸ *Skins*).
  Ace3: WoWUIDev/Ace3@ac3d1225 (untagged master; LibKa0s#76).
- `LibDataBroker-1.1` and `LibDBIcon-1.0` back the launcher (`launcher-§1`): one broker object,
  registered twice. Both are resolved with `LibStub(..., true)` inside `LibKa0s-Launcher-1.0`, so a
  client carrying neither loses the minimap button and the broker row and raises nothing — which is
  what `tests/test_launcher.lua` pins.
- `LibSharedMedia-3.0` is genuinely optional at runtime — the addon has a tested soft-fallback path
  for its absence, which is why the headless mock deliberately omits it
  (`docs/testing.md` ▸ *Mock fidelity that is load-bearing*).
- **Sunn - Viewport Art** is *adapted*, not required: its themes are offered when its texture folders
  are present and the feature simply offers nothing when they are not
  (`modules/SunnArt.lua`, closed issue [`ARTWORK-10`](https://github.com/tusharsaxena/PanelMaster/issues/41)).
- **Large data: none** (`performance-§14`). No LoadOnDemand dependency, no ForeverDB or QuestieDB, and
  no SavedVariables walk at login. The 103 bundled artwork TGAs (`media/artwork`) load one at a time,
  when a panel draws one (`docs/performance.md` ▸ *Large data*).

Libraries are vendored and committed on purpose. Listing one here does not license fetching it at
build time — `.pkgmeta` has no `externals` block for exactly that reason (`.pkgmeta:3`).

---

## Development

The toolchain to run the tests and the lint. Roughly five minutes on a fresh WSL2 Ubuntu.

```sh
sudo apt update
sudo apt install -y lua5.1 luarocks git
sudo luarocks install luacheck
sudo apt install -y pipx && pipx ensurepath && pipx install lizard
```

| Tool | Version | Why — evidence | Verify |
|---|---|---|---|
| **Lua 5.1** | **5.1 exactly — a hard requirement** | The headless harness loads every source with `loadfile` + **`setfenv`** (`tests/_kit/loader.lua`, `Loader.load`). `setfenv` was **removed in Lua 5.2**, so 5.2/5.3/5.4 do not merely warn — they fail. This is also the interpreter WoW itself runs, so it is the version the addon is written against. `.luacheckrc:1` pins `std = "lua51"` for the same reason. | `lua -v` → `Lua 5.1.5` |
| **luacheck** | any recent (verified with 1.2.0) | Half the green gate. Config at `.luacheckrc`; run per `docs/testing.md` ▸ *The green gate*. Pinning a version would be false precision — no rule in `.luacheckrc` depends on one. | `luacheck --version` |
| **lizard** | any recent (verified with 1.24.0) | Drives the `complexity` suite of the automated-test run at release, per `performance-§10`. Optional day to day: without it the report is simply **stale**, which is a visible state, not a compliance failure. | `lizard --version` |
| **ka0s-bounded** | the installed `dev-copilot` plugin | Runs `luacheck` in the green gate, at `~/.claude/dev-copilot/bin/ka0s-bounded`, because `luacheck` loads no kit and so bounds nothing itself; a hook refuses it bare (`testing-§15`). It caps memory, time and concurrent runs. It comes with the `dev-copilot` Claude Code plugin, not from a package manager. The kit bounds `lua tests/run.lua` on load, so the suite needs no wrapper. | `ls ~/.claude/dev-copilot/bin/ka0s-bounded` |
| **git** | any recent | Beyond version control, every kit gate over the tracked set shells out to it through `io.popen`, and each one **fails** without git rather than passes: the line-ending gate (`tests/_kit/test_eol.lua`, `git ls-files -z \| git check-attr`), the prose gate (`tests/_kit/test_prose.lua`, `git ls-files -z`), the layout cap gate (`tests/_kit/test_layout_cap.lua`, `git ls-files -z`), the skin-values gate (`tests/_kit/skin_values.lua`, `git ls-files`, run by `test_skin_values`), the display-glyph guard (`tests/_kit/glyphs.lua` `Kit.assertDisplayGlyphs`, `git ls-files -z -- '*.lua'`, run by `tests/test_glyphs.lua`), the client-globals gate (`tests/_kit/client_globals.lua` `CG.collect`, `git ls-files`) and the TOC comment-path gate (`tests/_kit/toc_paths.lua` `TP.collect`, `git ls-files -z`). `tests/_kit/vendor_sync.lua` asks git too, and degrades rather than errors when it cannot: `gitOut` (local to `VendorSync.register`) runs `git -C <sibling> …` to read the LibKa0s tag the vendored payload claims, and `rootGit` reads this repo's own index (`git ls-files -s`) to check the runner's file mode, a declared skip without `io.popen` or git. | `git --version` |
| **A POSIX shell with `ls` and `find`** | — | `tests/_kit/inventory.lua` `listDir` enumerates the suite files behind `Kit.assertSuiteInventory` (`ls -A`, with a `dir /b` fallback for cmd.exe), and `tests/_kit/vendor_sync.lua` `localNames` lists the vendored trees the same way but recursively (`find . -type f`, with `dir /b /s` as the cmd.exe fallback). Lua 5.1 has no directory API and this repo declines a LuaFileSystem dependency — see the LuaFileSystem note on `listDir` (`tests/_kit/inventory.lua`). Any WSL2/Ubuntu shell has this; it is listed because it is a real, invisible assumption. | `ls --version` |
| **The sibling `../LibKa0s` checkout** | matching tag | Not a package — a **checked-out repo next to this one**, needed only to run the vendor gate's four `diff -r` commands (`docs/testing.md` ▸ *The vendor gate*) or to re-vendor. The addon builds, runs and tests without it; `tests/test_vendor_sync.lua` skips what it cannot reach. | `ls ../LibKa0s/LibKa0s` |

**`pip install lizard` does not work on Ubuntu 24.04.** Its Python is marked
`EXTERNALLY-MANAGED` (PEP 668) and `pip` refuses outright. Use the `pipx` line above. The documented
alternative, if you would rather not have pipx, is
`pip3 install --user --break-system-packages lizard` — it works, but the flag name is the warning:
you are overriding the distribution's package manager. Prefer pipx.

`luarocks install luacheck` needs `sudo` because it installs to the system tree. A user-local install
(`luarocks install --local luacheck`) also works, but then `luacheck` is on your `PATH` only after
`eval "$(luarocks path)"`.

### The commands this repo is verified with

```sh
lua tests/run.lua                                    # the headless suite — must be green
KA0S_KIT_CLIENT=forever lua tests/run.lua            # the same suite under the Forever kit profile (clients-§6)
lua tests/run.lua --jobs auto                        # the suite sharded across child processes
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto  # and sharded under the Forever profile
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .  # must be 0 errors, 0 warnings
bash tests/_kit/run-automated-tests.sh --suite complexity  # sighted lizard report (release only)
```

The first five are the commit gate. The sixth is a **release** step, not a commit gate
(`performance-§10`). What each one means, what it does and does not cover, and the vendor and
artwork gates that none of them can see, are all in [`docs/testing.md`](docs/testing.md).

---

## Release and assets

**None of this is needed to build, run or test the addon.** You can fix a bug, write a test, run
the commit gate and ship a change with nothing from this section installed. It exists only to
**regenerate committed assets** — the artwork catalog, the contact-sheet poster and the Sunn
manifest — and `.pkgmeta:18` excludes `tools` from the packaged addon entirely, so none of it
reaches a player.

If you are not touching `media/artwork/` or the Sunn packs, skip the rest of this file.

### Python and its packages

Four `python3` scripts are committed:

| Script | Needs | Evidence |
|---|---|---|
| `tools/artwork/update_catalog.py` | Pillow | `update_catalog.py`'s imports — `from PIL import Image` |
| `tools/artwork/make_poster.py` | Pillow | `make_poster.py`'s imports — `import PIL`, `from PIL import Image, ImageDraw, ImageFont, features` |
| `tools/artwork/artwork_cleaner.py` | Pillow **and** numpy | `artwork_cleaner.py`'s imports — `import numpy as np`, `from PIL import Image, ImageFilter` |
| `tools/sunn/build_manifest.py` | **stdlib only** | `build_manifest.py`'s imports — `argparse`, `os`, `re`, `struct`, `sys`. It reads TGA headers by hand precisely so it needs nothing installed. |

So: **Pillow for three of the four, numpy for `artwork_cleaner.py` alone.**

```sh
sudo apt install -y python3 python3-pil python3-numpy
```

| Tool | Version | Verify |
|---|---|---|
| **python3** | any Python 3 (verified with 3.12.3). No script declares a minimum and none uses syntax newer than 3.6. | `python3 --version` |
| **Pillow** | any recent (verified with 10.2.0) | `python3 -c "import PIL; print(PIL.__version__)"` |
| **numpy** | any recent (verified with 2.5.1) | `python3 -c "import numpy; print(numpy.__version__)"` |

Two notes on Pillow specifically. `make_poster.py --check` compares the poster's **pixels**, not its
bytes, so a differing Pillow or zlib does not by itself stale the poster ([`ARTWORK-05`](https://github.com/tusharsaxena/PanelMaster/issues/36),
[`ARTWORK-06`](https://github.com/tusharsaxena/PanelMaster/issues/37)). And it reports its own toolchain — Pillow, **FreeType** and **zlib** versions
(`make_poster.py`, `toolchain()`) — into `media/poster/artwork-poster.txt`, so when the pixels *do* move you
can see which component moved. FreeType and zlib arrive with Pillow; they are not separately
installed.

If you prefer pipx-managed installs here too, note that Pillow and numpy are *libraries*, not
applications, so `apt` (or a venv) is the right tool — `pipx` installs commands, not imports.

### The vendored upscaler

`tools/artwork/bin/realesrgan-ncnn-vulkan` (~11 MB) is a **vendored binary**: committed to this
repo, **not installed through any package manager**, and with no upstream to `apt upgrade` it from.
It is already there after a clone — there is nothing to install and nothing to keep current. The
reasoning is recorded in closed issue [`ARTWORK-04`](https://github.com/tusharsaxena/PanelMaster/issues/35): the
import pipeline's one irreplaceable step should not be a download link that can rot, and re-deriving
the bundled plates from a different binary would not be byte-reproducible. Its models sit beside it
at `tools/artwork/bin/models/` (`artwork_cleaner.py`, `MODEL_DIR`), and it is invoked as a subprocess by
`artwork_cleaner.py`'s `_run_upscaler`.

It is dynamically linked, so it does need **system libraries** — this is the one part of this
section that is a real install:

| Library | Ubuntu package | Evidence |
|---|---|---|
| `libvulkan.so.1` | **`libvulkan1`** | `ldd tools/artwork/bin/realesrgan-ncnn-vulkan` resolves it; the binary is a Vulkan-compute build (the name says so). |
| `libgomp.so.1` | `libgomp1` | Same `ldd`. Normally already present — it ships with the GCC runtime — so it is listed for completeness, not as a likely gap. |

```sh
sudo apt install -y libvulkan1
```

Verify — the check is `ldd`, and what you are looking for is that **no line says "not found"**:

```sh
ldd tools/artwork/bin/realesrgan-ncnn-vulkan | grep -i "vulkan\|not found"
```

A working answer looks like `libvulkan.so.1 => /lib/x86_64-linux-gnu/libvulkan.so.1 (0x…)`. A
`not found` on that line is the whole failure, and it is worth knowing that `libvulkan1` gets you
the **loader**, not a **driver**: under WSL2 the driver comes from the WSLg/Mesa side, and whether
this machine can actually run compute is a separate question the loader will not answer. If the
upscaler runs but produces nothing, install `vulkan-tools` and read `vulkaninfo`.

`artwork_cleaner.py` has a `--no-ai` path that falls back to Lanczos resampling
(`artwork_cleaner.py`, `run_batch`), so a machine with no working Vulkan can still run the pipeline — at
lower quality, and **not** reproducing the committed assets byte for byte.

### What is deliberately NOT listed here

- **Bundled assets are not dependencies.** `tools/artwork/fonts/DejaVuSans*.ttf` are committed
  ([`ARTWORK-06`](https://github.com/tusharsaxena/PanelMaster/issues/37)) and `media/` ships the addon's own art. They are in the repo after a clone; there
  is nothing to install. A font you must not install is the point — `make_poster.py` resolves fonts
  *only* from `tools/artwork/fonts/` and fails loudly rather than falling back to a system font.
- **`realesrgan-ncnn-vulkan` model files** — same: committed at `tools/artwork/bin/models/`.
- **Nothing for CI.** There is no CI in this repo; every gate is local and hand-run
  (`docs/testing.md`, last line).
- **No packaging tool.** The addon is packaged from `.pkgmeta` by CurseForge's own packager, which
  runs on their infrastructure. Nothing local is needed to produce a release zip.

---

## Keeping this file honest

It is checked at **release**, alongside the rest of the doc set (`documentation-§5`, `documentation-§7`).
A new script, a new import, a new vendored binary or a dropped tool changes this file **in the same
change** — a dependency list that is wrong is what turns a new contributor's first hour into their
last.
