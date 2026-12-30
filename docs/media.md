# Shipped media

Five logo assets, two of which the game can actually load:

| File | Size | Ships to players | Purpose |
|---|---|---|---|
| `panelmaster.logo.tga` | 512×512, 24-bit RLE | **yes** | The runtime asset — `C.LOGO_PATH`, drawn on the settings landing page |
| `panelmaster.logo.128.tga` | 128×128, uncompressed 32-bit | **yes** | The addon's icon — `## IconTexture` in the AddOns list, the minimap button and any broker display, one file for all three (`launcher-§4`, `layout-§4`) |
| `panelmaster.logo.png` | 2000×2000 | no | Master art; the source the `.tga` and the 256 avatar are rendered from |
| `panelmaster.logo.jpg` | 2000×2000 | no | Project page / CDN. Supplied alongside the master at full size, not downscaled from it |
| `panelmaster.logo.256.jpg` | 256×256 | no | README, thumbnails |

WoW cannot load `.png` or `.jpg` at runtime **at all**, and rescales any texture that is not a power
of two — hence a 512 TGA rather than the 2000 master. `.pkgmeta` excludes the three non-runtime
renders, so a player's download does not carry megabytes of files their client physically cannot use.

The **128** file is the one exception to *whatever the export produced*, and `layout-§4` fixes both
its format and its recipe. It MUST be TGA **image type 2 at 32 bpp** — uncompressed, which is what
`convert("RGBA")` buys — because that is the one combination proven to render as an `IconTexture`,
and the RLE-compressed logos the collection also ships are unproven in that role. 128×128 is a power
of two, so nothing rescales it. It costs about 64 KB. Regenerate rather than hand-edit:

```sh
python3 -c "from PIL import Image; Image.open('media/logos/panelmaster.logo.png').convert('RGBA').resize((128,128), Image.LANCZOS).save('media/logos/panelmaster.logo.128.tga', format='TGA')"
```

The failure mode here is silent: a missing or wrongly-named texture renders **nothing** and raises
**no error**, so it surfaces as a blank settings page that reads like a layout bug. A test therefore
asserts that the file `C.LOGO_PATH` names exists on disk, and the same for the debug console's
monospace face — which is no longer this addon's to ship. JetBrains Mono lives in the LibKa0s
payload (`libs/LibKa0s/media/fonts/`) and is reached through `NS.MediaFont`; `media/fonts/` here is
gone, along with the second copy of its license. The shared icon set the console's title bar draws
from arrives the same way. What stays under `media/` is this addon's own product — the artwork
catalog, the logo, the project-page plates — not chrome.

Bundled artwork lives under `media/artwork/`, one 1024×1024 32-bit TGA per catalog row — 101 of them
as it ships, with the catalog's declared `w`/`h` matching to the pixel — addressed at runtime through
`C.ARTWORK_PATH_PREFIX` plus the row's `file` stem. The same silent failure mode applies, which is
why a row's path is worth asserting against the filesystem the way the logo's is.
`tools/artwork/artwork_cleaner.py` is what produces those files. It converts art authored *outside* the repo
with Pillow — luminance-to-alpha for a white-on-black plate, or a magenta chroma key for full-color
art, which is the only one of the two that can separate dark art from a dark background. It also erases a generator's watermark,
letterboxes a non-square plate rather than distorting it, and normalizes the RGB of fully
transparent pixels, which is invisible under normal blending but is read by other blend modes and
was otherwise left to whichever code path a plate happened to take.

`media/artwork/raw/` is the **reserved** home for the source plate an asset was converted from,
named for the catalog id it produces, so a piece can be re-derived at a different size or with a
corrected margin without going back to whoever made it. It is excluded from packaging by `.pkgmeta`
and skipped by the catalog generator (`update_catalog.py`'s `SKIP_DIRS`) — the same reasoning as the
logo's master renders, since the client cannot load a `.png` at all. **No plates are committed
there today**: the folder is absent from the working tree, and the shipped `.tga` set is the only
copy in the repo. See [artwork-spec.md](artwork-spec.md) for what belongs in it.

`media/poster/artwork-poster.png` is another non-runtime media asset, and one of the two
**generated** ones (the showcase grid below is the other): a single contact sheet of every catalog
row, labeled, drawn by `tools/artwork/make_poster.py`, so the artwork set can be browsed without a
running client. The README no longer embeds it; its *Bundled artwork* image is the showcase deck's
`04-artwork-set` slide. `.pkgmeta` excludes it on the same reasoning again. Two properties are load-bearing rather than incidental. It is built
from `update_catalog.py`'s scan rather than its own walk, so it cannot show a set the addon does not
have; and it renders from fonts vendored at `tools/artwork/fonts/` with no system fallback, so the
same tree renders the same picture on any machine. Its identity is that picture — `--check` compares
a fingerprint of the decoded pixels, not of the file, because PNG bytes are deflate's output and can
differ between zlib builds for pixels that are identical. It has an `artwork-poster.jpg` twin, made for
the CurseForge 2 MB upload cap when the README still showed the poster; `make_poster.py` does not
write it, so it has to be re-exported by hand after the poster is regenerated. The `--check` fingerprint
is the PNG's, since that is the generated master and the JPEG is a lossy derivative of it.
`media/poster/artwork-poster.txt` records
the fingerprint and the toolchain that produced it, so a mismatch can be attributed rather than
guessed at. Nothing in the addon reads any of it, which is exactly why staleness is undetectable by
either green-gate command — hence the `--check` mode and `docs/testing.md` ▸ *The artwork gate*.

`media/poster/artwork-showcase.png` is the same set drawn a second way, by `make_poster.py
--showcase`, for the CurseForge showcase deck (`media/screenshots/`): a landscape grid with one
section per top-level category, no labels and no header, in the deck's own colors and typefaces
(Oxanium and Fira Sans, read from the vendored `libs/LibKa0s/media/fonts/` that the showcase renderer
draws with). The deck's `04-artwork-set` slide frames it with the title, copy and numbered callouts,
from a copy at `media/screenshots/captures/raw/05-artwork-set.png`; regenerate the grid and replace
that copy when the artwork set changes. It is pinned like the poster and has its own fingerprint
record, `media/poster/artwork-showcase.txt`, which `--showcase --check` compares against.

`media/screenshots/` holds the CurseForge showcase deck, written by
`/dev-copilot:wow-screenshot-showcase`: `showcase.json` (the shot list, each shot's setup and slide
copy), `captures/raw/` (the owner's in-game captures), `captures/cleaned/` and `captures/crops/`
(the cleaned and cropped captures, with the crop QC under `crops/qc/`), and `showcase/` (the six
rendered 1920×1080 slides, each as a PNG master and the JPEG that was uploaded, plus the
animated deck as `showcase.webp` and `showcase.gif`, each with a `-hires` twin, and
`social-preview.png`). The README's animated showcase WebP, its `## Screenshots` section and its *Bundled
artwork* image all point at the **CurseForge CDN** copies of those slides rather than at these
paths: CurseForge serves the project page from its own CDN, so a repo-relative path renders on
GitHub and nowhere else. Like every non-runtime asset above they are committed but excluded
wholesale by `.pkgmeta`. These are the sources those uploads were made from; the showcase command
renders the slides, the animations and the social preview, and the owner supplies the captures.

Both the asset requirements and the contribution rules are in
[artwork-spec.md](artwork-spec.md) and the README; `tools/` is an **accepted, documented deviation**
from the Ka0s WoW Addon Standard (approved 2026-07-31 — the standard defines no build-tooling
location, and this is the first non-Lua source in the tree).
