# Rendering detail

The drawing decisions behind a rendered panel: the mouseover fade ticker, showing and hiding through
the fader, the four accent bars, the text label, an attached panel under the unlock view, the artwork pipeline, and the Sunn composite
adapter. The frame ladder and pool that host all of this are
[data-flow.md](data-flow.md); authoring artwork for the addon is
[artwork-spec.md](artwork-spec.md).

One shared `OnUpdate` drives every mouseover panel, rather than a script per panel. Settled, it
polls the cursor at 10Hz.

The fade is **animated** ([#8](https://github.com/tusharsaxena/PanelMaster/issues/8)). Each panel
carries the alpha its fade has reached (`f.__fadeAlpha`), and each visit moves it toward the target
at a fixed rate: the whole way between **Faded opacity** and the panel's opacity takes
the panel's own `mouseoverFadeIn` rising and `mouseoverFadeOut` falling. They default to
`C.MOUSEOVER_FADE_IN` (0.15 s) and `C.MOUSEOVER_FADE_OUT` (0.3 s), a fast reveal and a slower hide; the
player sets either from 0 to 1 s, and 0 goes the whole way in one visit. A visit steps from where the fade already is, so a cursor that leaves halfway
through a fade-in turns it round from there, with no restart and no jump. While any panel is
between its two alphas the driver visits every frame with that frame's delta; once all have
settled it drops back to the 10Hz poll. A poll that finds a new hover state steps by the one
frame's delta, not the 0.1 s it waited, so a fade never opens with a jump. There is no second
timer, and the step allocates nothing. A re-render (entering combat, a zone change, a settings
drag) keeps the alpha the fade had reached, pulled into the panel's new range
(`Canvas.RenderAlpha`), so a panel under a still cursor does not flash out and fade back in.

It **polls** `MouseIsOver` rather than using `OnEnter`/`OnLeave`, because those require the frame to
take mouse input — and a panel that takes the mouse stops being click-through, which is the one
guarantee a backdrop must never break. Polling reads the cursor without claiming it.

While a panel is unlocked (globally or on its own) the fade is suspended and it is held at full
alpha: a panel resting at 0 alpha would be impossible to find and drag. The driver records that held
alpha as the alpha the fade has reached, so on lock the panel **fades down from full** over
its own fade-out length rather than snapping to its faded alpha (`tests/test_media.lua`, LOOK-33, LOOK-34).

#### Showing and hiding

Every show and hide of a panel goes through the library's fader (LibKa0s#98, `NS.Compat.FadeSetShown`
in `core/Compat.lua`), timed by the General page's **Window** tab: a show fades in from 0, a hide
fades out and then hides, a show during a fade-out turns it round from the alpha reached, and 0 s or
the switch off is instant. `applySpec` (`modules/Canvas.lua`) routes `spec.shown` through it, so the
enabled flag, the visibility rules (combat, the attach hide with its target) and the
addon's stand-down all fade; a new frame is built hidden, so its first show fades in too. Without the
library the seam is a plain `SetShown`.

- **The resting alpha** a fade-in ends at, and a finished fade-out leaves on the hidden frame, is
  `Canvas.RestingAlpha`: the panel's own opacity while it is unlocked (globally or on its own), else
  the alpha the mouseover fade has reached, else the panel's opacity.
- **The mouseover driver and the fader take turns.** While the fader runs, the driver skips the
  panel and a re-render leaves its alpha alone, so a settings drag mid-fade does not flash it; the
  driver picks the panel up on its next visit after the fade ends (`tests/test_fade.lua`).
- **The unlock view shows through the fader** (`U:Decorate`, `modules/Unlock.lua`): a hidden panel
  fades in with its outline, and fades out again on lock. An unlock during a fade-out turns it round
  and the panel stays, which a plain `Show` would not do: the running fade-out would hide it under
  the unlock view (FADE-10). Because the resting alpha reads the unlock first, a hidden
  *Fade unless hovered* panel whose faded opacity is 0 fades in to full rather than to nothing, under
  either unlock (FADE-11).
- **The unlock outranks a panel's own visibility out of combat only.** A pull puts the unlock away and the
  panel's own rule decides for the fight; the unlock comes back after it, and on lock the rule applies again
  (`tests/test_unlock.lua`, COMBAT-11).
- **An attached panel fades after its target.** The client's frame hides or shows at once; its hook
  re-renders the panel, whose hide or show then fades like any other (ATTACH-17).
- **A delete goes at once.** Releasing a panel's frame completes any fade under way and hides it, so
  no emptying frame fades and the pooled frame carries no fade into its next panel (FADE-9).

#### Accent bars

A thin strip along one or more of a panel's edges, in the style of BenikUI's panels. **On by
default**, with the panel's own border off to match: the shipped look leans on the bar for
definition, and a panel wearing both an outline and a bar reads as busy rather than framed. The bar
ships with a 1px **black** hairline of its own — black rather than the panel border's gray because
its job is to separate the bar from what is behind it, and against a bright background a bare class
color bleeds into the scenery. Four textures
are created up front on the panel frame — one per edge — and shown or hidden per render; four
textures is cheaper than creating and destroying them as the edge set changes, and it keeps the
render path allocation-free.

They live on their **own child frame** (`accentFrame`), separate from the border's. That is purely
z-order: a child frame always draws above its parent's textures whatever draw layer those use, so
with the border on a child frame and the bars directly on the panel, the border covered the bars
regardless. Their explicit levels — `borderFrame` at `+4`, `accentFrame` at `+5` — come from the
ladder above, which is where the reasoning for the whole stack lives.

Being a child of the panel is still what makes the bars inherit its strata and alpha: an accent bar
cannot end up on a different layer from the panel it accents, and it fades with the mouseover fade
with no extra bookkeeping.

Each bar is pinned to **both corners** of its edge, which makes "covers the entirety of that edge"
true by construction — the bar tracks the panel's size with no recalculation. `accentOffset` pushes
it outward (the detached look) or, when negative, over the panel's own area.

The **left and right bars turn their texture a quarter turn** (`C.ACCENT_TEXCOORD_ROT90`). A
LibSharedMedia statusbar texture is authored as a horizontal bar — its height carries the bevel, its
width is the fill direction — so stretched into a tall thin strip unrotated, the bevel runs along the
bar's length instead of across its thickness and reads as a smear. The rotation uses the
**eight-argument** `SetTexCoord`, which maps a texture coordinate to each screen corner and is the
only form that can transpose the axes; the four-argument form crops and flips but cannot rotate. It
is re-applied on every repaint rather than once at creation, because `SetTexture` resets a texture's
coords and a pooled frame would otherwise inherit the previous panel's orientation. Left and right
take the *same* rotation, matching top and bottom, which are also drawn identically rather than
mirrored.

`accentEdges` is a **set**, not a single value, because any combination is legal. Two consequences:
`Util.EdgeSet` normalizes it on the way in so a hand-edited SavedVariables file cannot smuggle a
fifth "edge" into the render loop; and an **empty** set is preserved rather than defaulted back to
`TOP`, since unticking every edge is a legitimate state that must not be silently undone.

Bar textures come from LibSharedMedia's **statusbar** pool rather than `background` — statusbar
textures are authored to read as thin strips, and it is the pool a user has already curated for their
bars.

Each bar is a **frame**, not a bare texture, because it can carry a border of its own: a backdrop
needs a frame to live on. The fill is a texture filling that frame, and the bar's border gets a
further child frame so it can be offset — the same shape as the panel's border, built **lazily**
the first time a bar is painted with a border. It ships at size 1, so most panels do build it; a player
who sets the size to 0 never does. Without that laziness every panel would carry
four more frames created for nothing.

#### Text label

One optional line of text inside the panel ([#2](https://github.com/tusharsaxena/PanelMaster/issues/2)),
drawn by `modules/PanelLabel.lua`. `PanelLabel.BuildSpec` is pure, like `Canvas.BuildSpec`, which
calls it for `spec.label`; `PanelLabel.Apply` paints it last in `applySpec`, and
`PanelLabel.Release` empties it when the pool takes the frame back.

- **Off and empty by default.** Nothing is built until a panel first shows a label, the same lazy
  bargain as the accent bar's border, and a label whose text is empty draws nothing even when it is
  switched on.
- **Its own child frame, on its own rung** (`C.LAYERS.LEVEL.LABEL`, `+9`): above the artwork, so a
  label is never hidden under its own panel's art, and under the unlock overlay, whose gold name draws
  over it while unlocked because that is temporary chrome. A child of the panel, so it inherits the
  strata and the alpha and fades with the mouseover fade; there is no separate label opacity.
- **One line, truncated.** The FontString does not wrap, and its box is the panel's width less the
  horizontal offset (both sides for a centered point), so long text ends in the client's ellipsis at
  the panel's edge. The text justifies toward the anchor point's edge.
- **The anchor is one point used twice.** `labelPoint` is both the label's point and the panel's,
  so `TOPLEFT` puts the text's top-left corner on the panel's and the offsets read as an inset.
- **The face degrades, never vanishes.** `NS.Compat.FetchFont` reads the stored LibSharedMedia name,
  then `C.MEDIA_FALLBACK.font` ("Friz Quadrata TT"), then `C.FONT_FALLBACK`, the client's
  `STANDARD_TEXT_FONT`; if `SetFont` still refuses the file, the paint retries with that last one.
- **Not interactive, not skinned, not named.** The frame is mouse-off and a FontString takes no
  mouse, so the panel stays click-through. Its face, color and shadow are the record's alone. It
  has no global name: the panel frame's name is the anchor contract.

#### Attached panels under the unlock view

A panel attached to a target frame ([#13](https://github.com/tusharsaxena/PanelMaster/issues/13),
`modules/PanelAttach.lua`) is placed and sized by its target, and the unlock view, this addon's
preview, draws it with its outline like any other panel. What differs:

- **Shown though its target is hidden, hidden again on lock.** The unlock outranks the hide with the
  target (preview-mode's *Placement outranks a visibility rule*), so a panel whose target is closed
  shows where the target sits. The lock re-renders, and the hide applies again
  (`tests/test_attach.lua`, ATTACH-14).
- **The overlay name says the attach state** (`U.OverlayName`, `modules/Unlock.lua`): `<name>
  (attached to <target>)`; `<name> (attached to <target>, which is hidden)` when only the unlock is
  showing it, updated by the target's `OnShow` / `OnHide` hook while unlocked; and `<name> (waiting
  for <target>)` when the target is missing, would close a loop, or refused the anchor. A free panel
  reads its bare name. The words go with the name when *Show names while unlocked* is off
  (ATTACH-15).
- **The drag is refused** for an attached panel, with a chat line saying how to detach it: its place
  is its target's. A **waiting** panel is not attached, so it drags, and the drop writes the manual
  geometry it falls back to (`tests/test_attach.lua`, ATTACH-15).
- **The live slider preview** of a padding re-anchors the panel through `PanelAttach.Prepare` from the
  previewed record copy, and an unlocked panel keeps its outline and drag through any preview
  (`tests/test_panels_page.lua`, PANEL-41, ATTACH-3).
- **A secret answer** from the client for the target's visibility counts as visible, and one for its
  size leaves the art and the label at the panel's stored size (`tests/test_attach.lua`).

#### Icon art (`skinning-§11`)

The standard's 0.08 icon crop (`lib.ICON_CROP`, LibKa0s v1.138.0; anti-pattern #140) has no site
here: PanelMaster draws no game icon art (no item, spell, profession or class icon by file id or
`Interface\Icons\` path). Its two `SetTexCoord` calls in `modules/Canvas.lua` are exempt under
the standard's list (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/03_SPEC.md` §1.2):
the accent bar's quarter turn of a statusbar texture (`C.ACCENT_TEXCOORD_ROT90` / `_FLAT`) and the
artwork quads' UV transforms below, which are the player's own artwork. The launcher's logo is the
addon's own (`## IconTexture`), and `core/SkinSetup.lua`'s `S.MarkText` stub draws Ka0s Media glyphs;
neither is cropped. A later feature that draws game icon art crops it through `lib.CropIcon`,
`lib.SetIcon`, `S.IconBorder` or `lib.IconText`, never a constant of its own (IR-R-PanelMaster).

#### Artwork

`NS.Artwork` owns two things and touches no frames: `Artwork.Catalog`, the list of bundled art, in
`modules/Artwork.lua`, and `Artwork.BuildArtSpec(rec, panelW, panelH)`, the record-to-geometry math,
in `modules/ArtworkGeometry.lua`.
`Canvas.BuildSpec` calls it with the panel's **clamped** render size and hangs the result on
`spec.art`, `nil` meaning "this panel draws no artwork" — the default, and the cheapest answer.
`applyArtwork` then applies that spec and decides nothing.

The math lives outside the renderer for the same reason `BuildSpec` is pure. Fill math is the part
of artwork most likely to be wrong and hardest to eyeball in-game — a `FILL` crop off by half a
pixel of texture space looks fine until the panel is resized — so all five fill types can be checked
against resize in the headless harness instead of by launching the client and squinting.

A catalog row is `{ id, category, label, file, w, h }`, and **every row is
generated** by `tools/artwork/update_catalog.py` from what is actually in `media/artwork/`. That
script's scan is also imported and reused by `tools/artwork/make_poster.py`, so the catalog and the
contact sheet it draws are two renderings of one list and cannot disagree about what shipped:

- `id` is the **stored** value and part of the saved-variables contract. It is never renamed —
  renaming one degrades every panel using it to "no artwork" on the next load, silently.
- `file` is a bare stem; the path is rebuilt from `C.ARTWORK_PATH_PREFIX` at render time, so the art
  survives the addon folder being moved or renamed. Same reasoning as storing LSM *names*, not paths.
- `category` is **derived from the folder** the art sits in, so
  `media/artwork/faction/expansion/12-midnight/harati.tga` becomes
  `"Faction -> Expansion -> 12 Midnight"`. There is no fixed category list: a declared one could
  only be a second opinion about the same thing, and would need editing every time a folder appears.
- `w` / `h` are the pixel size measured at generation time and then **declared** in the row rather
  than read at runtime: `Texture:GetWidth()` returns 0 until the file has loaded, which is not
  guaranteed on the first render pass, and `STATIC`, `FIT` and `TILE` cannot compute anything
  without a native size. Declaring it is also what keeps this module frame-free.
- There is no `tintable` field. Every piece takes the per-panel tint, whose default is white and
  therefore a no-op. Tinting finished full-color art does muddy it — multiplication can only drag
  every hue toward the tint — which is what `artDesaturate` is for: it drains the art to grayscale
  in hardware first, so the tint multiplies against neutral gray and returns a clean, saturated
  version of the chosen color.

`applyArtwork` writes both of the tone controls onto every quad's texture, in the order the effect
requires: `SetDesaturated` **before** `SetVertexColor`, since the two compose and grayscale-then-tint
is the whole point; then `SetBlendMode(art.blend)`. Both are written unconditionally rather than only
when they differ from the default, because these textures are **pooled** — a value one panel set
would otherwise leak into the next panel that reused the object. `SetDesaturated` is guarded on
existing, an absence rather than a rename, so it does not go through `Compat`.

Two reserved ids sit outside the catalog: `"None"` (the default, draws nothing) and `"Custom"`
(draw `artCustomPath`). Custom assumes a nominal `Artwork.CUSTOM_NATIVE_SIZE` of 256, since learning a user file's real pixel size
would need a frame and a load round-trip. `Artwork.Entry` is a linear scan rather than a prebuilt
index precisely so a runtime append to `Artwork.Catalog` works; `Artwork.List` is the ordered
dropdown source (`None` first, catalog sorted by category then label, both alphabetically, `Custom` last, with
`"Category: Label"` prefixes because the widget is a flat list).

Every division in the fill math is guarded — a nil, zero or negative `W`, `H`, `w` or `h` returns
`nil` rather than reaching a division, because WoW accepts inf/nan texture coordinates silently and
renders them as a garbage smear. `STRETCH` deliberately ignores `artScale`: stretching *is* "match
the panel exactly". Position is honored for `STATIC` and `FIT` only; the other three cover the
panel exactly, so the spec forces `CENTER, 0, 0` rather than letting an offset shove panel-filling
art out through the clip.

Crop, flip and rotation compose on the same four UV corners in that fixed order — flip then rotate
is not the same transform as rotate then flip, and stating the order is what makes the two
checkboxes and the dropdown mean something stable together — and are emitted as the eight-argument
`SetTexCoord` list in its own `UL, LL, UR, LR` order. Quarter turns only: an exact axis transpose
needs no resampling and never samples outside the crop, whereas rotating a *cropped* quad by an
arbitrary angle samples beyond it and, under CLAMP, drags the edge pixels across the corners.
Applying the transpose once to the identity quad reproduces `C.ACCENT_TEXCOORD_ROT90` exactly — the
accent bars' rotation and the artwork's are one rotation. `Texture:SetRotation` was rejected: it is
implemented in terms of texture coordinates internally and therefore fights `SetTexCoord`, which
every fill type but `STRETCH` needs.

`f.artFrame` gets `SetClipsChildren(true)`, guarded on the method existing the way `SetBackdrop`
already is so the headless harness degrades rather than errors. That clip is what makes "artwork
renders inside the panel's bounds" true for offset and scaled art. It is on the **art** frame
specifically, never on the panel, because the accent bars deliberately hang outside the panel's
bounds and a clip one level up would eat them.

`release()` clears **every** art texture and hides the art frame, so a pooled frame reused by another
panel cannot inherit the previous panel's artwork.

**Fitting a panel to its art is an action, not a stored mode.** `Registry:FitToArtwork(key)` sets
**both axes** to the art's PRESENTED size — `Artwork.NativeSize`'s answer (the whole piece, which
for a composed row is the virtual bar rather than one section), transposed when `artRotation` is 90
or 270, then multiplied by `artScale`. Both are read through the same enum and clamp seams the fill
math uses, so a record holding junk fits to the size it will actually be drawn at. It sanitizes
afterwards so the result meets the
same MIN/MAX clamp as any stored size, fires `MSG.PANEL`, and returns `false` plus a printable
reason when there is nothing to fit to.

Adopting the native size outright was rejected while fitting was an always-on flag, on the grounds
that it would throw a 1024px wall across the screen for one piece and a letterbox for another. As a
button the trade inverts: nothing happens unless it is pressed, so the honest answer to "fit this
panel to its artwork" is the artwork's actual size, and a panel that comes out too big is resized by
the same hand that asked.

The target is the size **`STATIC`** draws at. `FIT` is the one fill that still will not fill the
panel afterwards, and that is `FIT`'s own definition rather than a miss: it contains the art in the
panel and *then* applies `artScale`, so fitting to its output would be a fixed point only at scale 1
and a shrinking spiral below it — press twice at 0.5 and the panel is a quarter the size. Its two callers are the editor's
**Fit to artwork** button and `/pm panel <name> fitart`, which sits in the field slot the way
`deleteall` sits in the name slot.

It was a boolean record field once (`artAutosize`, with a `C.ART_AUTOSIZE_FIELDS` set naming the
writes that re-derived). That shape had two problems a button does not: it silently overwrote a
height the user had typed, and it needed `height` explicitly carved out of the re-derive set or
typing one undid itself on every keystroke. Neither the field nor the trigger set exists any more,
so `height` is an ordinary field with nothing reaching behind the user to change it.

#### Composites, and the Sunn adapter

`modules/SunnArt.lua` discovers user-installed **Sunn - Viewport Art** packs and appends catalog rows
for them. It ships no pack bytes and draws nothing: it reads another addon's globals and synthesizes
rows, which the ordinary `Artwork` and `Canvas` seams then resolve and draw. Injection runs at
`OnEnable` rather than at file scope, because a pack is a separate addon whose Lua has not
necessarily run when this module loads, and it is idempotent — a second call replaces its own rows
rather than duplicating them, identified by the `sunn-` id prefix so nothing but our additions is
ever removed.

**One row per theme** — the whole bar, under the theme's own name. A **composed row** carries
`sections`, the ordered list of absolute section paths, and is the only row in the addon that is not
one texture; a one-section theme is a composite of one and carries no `sections`, so it takes the
ordinary single-texture route. Every Sunn row also carries an absolute `path`, which wins over the
bundled derivation: `C.ARTWORK_PATH_PREFIX` is rooted at *this* addon and cannot reach another's
folder by construction.

Per-section rows (`Blackrock (left)`, and a `-1`/`-2`/`-3` id each) were dropped. They turned the
twelve official packs' 88 themes into 270 dropdown entries, four fifths of them fragments of
something listed three lines above; a single strip is still reachable through **Custom path**, which
is what that control is for. The `-bar` suffix on a multi-section id survives the removal even
though nothing needs disambiguating any more — ids are the saved-variables contract, and a rename is
a breaking change whether or not the reason for the name still holds.

A composite is rendered as a **virtual atlas**: the bar is treated as one image of the whole bar's
size, `BuildArtSpec` runs against it completely unchanged, and only then is its single rectangle cut
into N. That is the whole design, and it is what keeps fill, scale, anchor, crop, flip, rotation,
tint, desaturate and blend meaning exactly what they mean for a single texture — the alternative
was a second set of semantics to define, document and keep in agreement with the first.

- Section *i* owns the band `[(i-1)/N, i/N]` of the virtual image, and each band is intersected with
  the crop the fill already chose. A `FILL` that pushes the left section off the panel therefore
  simply does not emit it, rather than needing a rule about it. The intersection is tested against a
  fraction of the span rather than `hi > lo`, because a crop landing exactly on a band edge is the
  common case (`FILL` centers its window) and in floating point the vanishing sections otherwise
  survive by an ulp as sub-pixel slivers, which draw as a bright seam.
- Placement is `transformRect`, the screen-space counterpart of `composeUV`. Both take fractions of
  the unturned art and compose flip-then-turns in the **same order**, and the turn permutation is
  read off `composeUV`'s own corner shuffle rather than derived independently: one turn there makes
  the screen's horizontal axis run along *reversed v* and its vertical along *u*. A rotated bar
  therefore stacks its sections vertically and a horizontal flip reverses their order, neither
  special-cased anywhere.
- Quads are anchored at the **same** `art.point` as the whole rect, offset from whichever edge that
  point names. Re-anchoring each to `CENTER` would have been shorter and drifts the bar apart on
  resize whenever the rect is anchored by an edge.
- `TILE` splits only the horizontal axis — the vertical repeat stays a `REPEAT` wrap, since that one
  is inside a single file — so a tiled bar is `copies × sections` quads, each `CLAMP` horizontally
  and `REPEAT` vertically. `Artwork.MAX_ART_QUADS` (24) caps the total; over budget the copy count
  drops and each tile grows, so the panel stays **covered** rather than going partly bare, and
  `art.tileClamped` records it for the harness.

Sunn's per-theme `overlap` is **not** an overlap between sections — sections are flush
(Sunn - Viewport Art's `SunnArt_Core.lua`, its section-anchoring loop, anchors each to the previous one's `TOPRIGHT`). It is the transparent band at
the top of the artwork, and it is consumed as a **content window**: a row declares `h` net of the
band and `contentV0` as where its content starts in the file, and `BuildArtSpec` maps content space
onto file space at the last moment. Because that is a row-level property, the per-section rows get
the same crop through the ordinary single-texture path, and `Artwork.NativeSize` needs no change at
all — which is what makes autosize shape a panel around visible art rather than padding. `TILE`
forces the crop to zero, because a `REPEAT` wrap repeats a whole file and not a sub-range of one.
See closed issues [`ARTWORK-07`](https://github.com/tusharsaxena/PanelMaster/issues/38), [`ARTWORK-08`](https://github.com/tusharsaxena/PanelMaster/issues/39) and [`ARTWORK-09`](https://github.com/tusharsaxena/PanelMaster/issues/40) for the
declared section size, the crop interpretation and the two merge orders.

**The known-pack fallback.** Discovery from a pack's own registration needs that pack's Lua to have
run, and every official pack TOC carries `## Dependencies: SunnArt` — enforced by the client before
any Lua executes. So a disabled or unloadable SunnArt means nothing registers and the feature goes
silent, even though the textures are ordinary files that WoW draws regardless. Since Sunn has not
shipped since 2024-08, that is the expected end state rather than a hypothesis.
`modules/SunnArtPacks.lua` is the list that survives it: 88 themes across 12 packs, generated by
`tools/sunn/build_manifest.py` from an installation that has them. Two rules keep it from becoming a
competing source of truth — **live registration wins per theme** (the `seen` set is the whole test,
so precedence is structural rather than an ordering rule that can be got backwards), and a theme is
offered only when its pack's **folder is actually installed**, read via `Compat.AddOnFolders`, which
lists folders on disk including disabled ones.

**The folder gate applies to live discovery too**, which is not obvious — a theme that registered
must have had its Lua run, so surely its folder is there. Two of the four sources break that.
`SunnArt.db.global.themes` is saved variables, so a theme the player built in SunnArt's Advanced
options outlives the pack being deleted; and `SunnCustomTheme` is a hand-edited file that can name
anything at all. Both produce a dropdown entry that draws nothing, which reads as this addon being
broken rather than the art being absent. WoW exposes no way to ask whether a texture *file* exists,
so the pack folder is the only evidence available — and for a manifest theme it is a real check,
since the generator verified the files when it measured them.

A nil roster means "cannot tell" and offers the theme anyway, because withholding every theme would
disable a working feature where offering a missing one merely draws nothing.

The manifest also carries the one fact registration never does: **measured** section dimensions.
SunnArt hard-codes 2:1 and 250 of the 270 section files are indeed 512×256 — but five official themes
are square and three are 1024 wide, and SunnArt draws those squashed because its own arithmetic
cannot express them. `sectionSize` therefore prefers the manifest for every theme it knows, however
that theme was discovered; `S.SECTION_W`/`S.SECTION_H` remain only as the fallback for a theme
nobody has measured. See [`ARTWORK-07`](https://github.com/tusharsaxena/PanelMaster/issues/38) and `ARTWORK-10`.

Every spec therefore carries `art.quads`, and a single texture is a **one-element list** — so
`applyArtwork` has one path and no branch that can rot. The flat `width`/`height`/`point`/`x`/`y`/`uv`
fields remain as the whole-bar rect: for a composite that is not any single quad but the rectangle
they collectively fill, and for everything else it is `quads[1]` exactly, which the suite asserts.
`f.artTextures` holds the textures, index 1 built eagerly as the lone texture always was and the
rest created lazily by `ensureArtTexture`; unused ones are cleared and hidden but never destroyed,
so a panel toggling between art types does not churn objects.
