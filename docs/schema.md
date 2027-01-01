# Schema

What Panel Master persists: the two SavedVariables scopes, the panel record and every field on it,
the artwork fields, the sanitizing pass that runs before anything is stored, and the schema runtime
that reads and writes the settings rows. What is *drawn* from
these records is [data-flow.md](data-flow.md); the controls that edit them are
[settings-panel.md](settings-panel.md).

Saved to `PanelMasterDB`, in AceDB profiles, with every character starting on the **shared
"Default" profile** (`AceDB:New(..., true)`).

Shared rather than character-keyed because a panel layout is a description of a UI and most people
run one UI: under a per-character default, anyone wanting a common layout has to rebuild or copy it
on every alt, whereas under this one anyone wanting a private layout makes one on the Profiles page
in two clicks. The asymmetry favors the shared default.

Note AceDB's precedence — `sv.profileKeys[charKey] or defaultProfile or charKey` — so a character
that has already been assigned a profile keeps it. This governs where *new* characters land.

```
PanelMasterDB
  global.schemaVersion    -- the build's DB shape; migrations run once per SV file
  global.minimap          -- LibDBIcon's OWN table: `hide`, plus the `minimapPos` it writes itself
  global.skinNotice       -- account-wide one-time skin notice: the LibKa0s SKIN_NOTICE_VERSION last recorded
  profile.panels          -- array of panel records, creation order
  profile.nextID          -- monotonic id source; ids are never reused
  profile.settings        -- the schema-backed settings
  profile.skin            -- the skin this addon wears on this profile (skinning-§2)
```

`global.skinNotice` is a number with no declared default (`defaults/Global.lua` does not name it, so
an account that has never recorded the notice reads nil). Its storage key is `db.global.skinNotice`,
its owner `core/SkinSetup.lua`, and it is written only through that file's `noticeStore.set`, which
LibKa0s's `O.SkinNotice` calls on both its arms: the claim (this addon shows the picker and records
the version) and the record-only arm (another addon claimed it this session, or this one is stood
down and a seen record silences it). Account-wide on purpose, so a profile switch never shows the
notice twice; no schema row addresses it.

`profile.settings` gained three keys in the settings-revamp pass, all of them the stored half of the
Master controls tab (`options-ui-§15`) and all of them shipping at the identity so no existing
profile renders differently:

```
  settings.visibility     -- "always" | "inCombat" | "outOfCombat" | "never"
  settings.scale          -- addon-wide multiplier over each panel's own scale
  settings.alpha          -- addon-wide multiplier over each panel's own opacity
```

`profile.skin` arrived with the skinning rollout (2026-10-29), and `skin.outline` with LibKa0s
v1.82.0 (2026-10-30). Its eight keys are new keys with
defaults, so AceDB merges them into every existing profile and no migration was owed
(`NS.SCHEMA_VERSION` did not move). A sibling of `settings`, not inside it, because the skin is
not one of the General page's settings rows; the keys read as `/pm get skin.skin`:

```
  skin.source       -- "ka0s" (the Ka0s skins) | "eui" (EllesmereUI's)
  skin.skin         -- which Ka0s skin; NS.DEFAULT_SKIN for a new profile: "forever" on WoW Forever,
                    -- "ka0s" (Ka0s Default) on Retail (LibKa0s v1.94.0, skinning-§2)
  skin.ignorePanel  -- the Scope: leave the settings panel the client's (true for a new profile)
  skin.ignoreFonts  -- the Scope: leave every font the client's (false)
  skin.font         -- an LSM font key over the skin's default; "" is the skin's default
  skin.texture      -- an LSM statusbar key over the skin's default; "" is the skin's default
  skin.outline      -- the font outline: "all" | "hud" (HUD text only, the default since LibKa0s v1.83.0) | "off"
  skin.pickerSeen   -- the first-run skin picker was closed on this profile (false: every profile shows it once)
```

There is **no one-time HUD style reset** and no `fromSkin` key: the look on screen is the panels',
every value of it a per-panel choice the player made in `profile.panels`, and no skin repaints it
(`docs/ARCHITECTURE.md` → *Skins*).

`global.minimap` is the one stored thing here that is not this addon's own shape. It is the table
**LibDBIcon-1.0** reads and writes, handed to it whole by `core/LauncherSetup.lua` (`launcher-§3`):
`hide` is the boolean the *Minimap button* row writes (through `NS.Launcher:SetShown`), and
`minimapPos` is the angle it writes when they drag the button. There is deliberately no second key
of ours beside them — a parallel `show` would be a copy of one state, free to disagree the first
time either surface is used.

It is **global** rather than profile-scoped because a minimap button belongs to the installation:
switching profiles must not move a player's buttons. `defaults/Global.lua` declares `hide = false`,
and that declaration is what materializes the table — nothing seeds it at runtime
(`architecture-§5`). The *Minimap button* settings row is `/pm get global.minimap.shown`, stored at
`db.global.minimap.hide`, and **inverts**: the row says shown, the key says hidden, and both halves
of the negation live on the row itself, as the `get` / `set` `S:InstallMaster` wires onto it. The
write seam calls them on every surface's write. The row's path is its CLI name and is never stored
or declared — a `shown` key beside `hide` would be the copy the paragraph above rules out — so the
old `/pm get global.minimap.hide` answers *Setting not found*, and no SavedVariables migration was
owed when the path was renamed: the stored key never moved.

That it **survives a reset** is a separate property of the setting rather than a consequence of that
scope (`launcher-§3`, amended at standard v2.54.0): it must survive *Reset all settings* **and** a
page-scoped **Defaults** button. Neither reaches it here, for two different reasons (`defaults/Global.lua` carries the same note
beside the declaration):

| Reset | Reaches `global.minimap.shown` (stored at `db.global.minimap.hide`)? | Why |
|---|---|---|
| *Reset all settings* — `/pm resetall`, the header **Defaults** button, the composed *Reset all settings* button | no | All three funnel into `Sl:DoResetAll`, which is `db:ResetProfile()` on the active profile. This addon **has** a profile and keeps everything the player configures in it, so the store AceDB replaces is `db.profile`; `db.global` is a different table. |
| The General page's **Defaults** button, and the Blizzard footer control that forwards to it | no | It is **not** the library's row walk here. `settings/Panel.lua` rebinds `ctx.panel.defaultsOnClick` to `P:RestoreDefaults`, which is the same profile reset, and `O.CreatePanel`'s `OnDefault` forwards to that same closure. `O.RestoreDefaults` *would* reach the row — `rowsForPage("general")` answers the whole schema and the composed row is spliced at its head — but nothing in this addon calls it. |

No exemption is owed and none is invented. `tests/test_launcher.lua` drives **both** controls for
real against a hidden button and asserts it is still hidden, so dropping the `defaultsOnClick`
rebinding turns the suite red instead of quietly un-hiding buttons.

#### The panel record

```lua
{ id, name, frameName, enabled, visibility, width, height, point, relPoint, x, y, strata, level, scale, alpha,
  bgTexture,     bgColor,    bgClassColor,
  borderTexture, borderSize, borderOffset, borderColor, borderClassColor,
  mouseover, mouseoverAlpha, mouseoverFadeIn, mouseoverFadeOut,
  accentEnabled, accentEdges, accentTexture, accentAlpha, accentThickness, accentOffset,
                 accentColor, accentClassColor,
  accentBorderTexture, accentBorderSize, accentBorderOffset,
                       accentBorderColor, accentBorderClassColor,
  artTexture, artCustomPath, artColor, artClassColor, artDesaturate, artBlend, artAlpha,
  artFill, artPoint, artX, artY, artScale,
  artRotation, artFlipH, artFlipV, artLayer,
  labelEnabled, labelText, labelFont, labelFontSize, labelColor, labelClassColor,
  labelOutline, labelShadow, labelPoint, labelX, labelY,
  attachTo, padLeft, padRight, padTop, padBottom }
```

`visibility` (settings review 2026-12-30, D-2) is an enum over `C.PANEL_VISIBILITY`: `always` (the
default, so no stored record moves), `inCombat` or `outOfCombat`, General visibility's own stored words
without `never`, which is what `enabled` is for. A token is matched in any case, so
`/pm panel <name> visibility incombat` works.

`mouseoverFadeIn` and `mouseoverFadeOut` (the same review, D-3) are the seconds the hover fade takes
each way, clamped to `C.MIN_MOUSEOVER_FADE`..`C.MAX_MOUSEOVER_FADE` (0 to 1). They default to the 0.15 and
0.3 the fade had as constants, and 0 is at once.

The attach fields ([#13](https://github.com/tusharsaxena/PanelMaster/issues/13)) are additive in the
same way: `attachTo` empty (not attached) and the four paddings 0, so no stored record moves.
`attachTo` is a global frame name of kind `frame`: trimmed, held to `C.MAX_ATTACH_NAME` (128 bytes,
longer is dropped rather than cut into another name), `none` at the CLI clears it, and it is not
checked against the live globals, because the frame may belong to an addon that loads later. `R:Set`
refuses a name that would close a loop (the panel's own frame, or a panel attached to it, through
`PanelAttach.CycleReason`). The paddings clamp to `C.MIN_ATTACH_PAD`..`C.MAX_ATTACH_PAD` (-256..256).
They sit in the dump order beside `x` and `y` (in the code list above they are listed last).

The `label*` fields ([#2](https://github.com/tusharsaxena/PanelMaster/issues/2)) are additive and
filled by `Registry.Sanitize` from the template, off and empty, so no stored record moves and
`NS.SCHEMA_VERSION` does not either. Their rules: `labelFontSize` clamps to
`C.MIN_LABEL_FONT_SIZE`..`C.MAX_LABEL_FONT_SIZE` (6-48), `labelX` / `labelY` to
`C.MIN_LABEL_OFFSET`..`C.MAX_LABEL_OFFSET` (-512..512), `labelOutline` is an enum over
`C.LABEL_OUTLINES`, `labelPoint` one of the nine points, `labelFont` a non-empty LibSharedMedia
`font` name, and `labelText` any string, an empty one included, with control characters folded to
spaces and the length held to `C.MAX_LABEL_TEXT` (128 bytes, cut on a whole UTF-8 character).

`id`, `name` and `frameName` are the record's **identity** — what the panel *is* rather than how it
looks — and the three seams that rewrite a record wholesale all preserve them: `R:Reset` restores
them after the template rewrite, `COPY_EXCLUDED` keeps `CopyFrom` off them, and `R:Rename` writes
only `name`. `frameName` and the legacy preview marker (which only the load sweep reads, to remove
an older build's sample panels) are deliberately absent from `PANEL_TEMPLATE` and
from `PANEL_FIELD_TYPE`, so neither is a settable field.

`core/Constants.lua`'s `PANEL_TEMPLATE` is the single definition of that shape — the shipped default
AND the source every missing field is repaired from. Six sibling maps derive everything else from
it, so adding a field is one template entry plus one row in whichever of these applies:

| Map | Drives |
|---|---|
| `PANEL_FIELD_TYPE` | CLI coercion and validation |
| `PANEL_FIELD_ORDER` | the `/pm panel <name>` dump order |
| `PANEL_FIELD_MEDIA` | which LibSharedMedia type a media field selects from |
| `PANEL_FIELD_ENUM` | which closed value list an `enum` field is validated against |
| `COLOR_FIELDS` | which boolean class-colors which color |
| `COLOR_CLASS_SOURCE` | **whose** class each color means — `"player"` or `"unit"` |

`COLOR_FIELDS` is the generic seam the class-color feature is built on: every color read goes
through `Util.ResolveColor`, which consults it. A class color replaces only the **RGB**; the stored
**alpha** is kept, because "class colored" is a statement about hue, not about how solid the result
is. Tests pin that a picked color and a class color produce an otherwise identical backdrop — same
edge texture, same edge size, same alpha, same anchoring — since a drift there would make a
class-colored border genuinely render fainter than a picked one.

**The lookup itself is `LibKa0s-Core-1.0`'s, not this addon's.** `options-ui-§17` allows exactly one
resolver in the collection, and `Core.ResolveColor` / `Core.ClassColor` are it; `Compat.GetClassColor`
read `RAID_CLASS_COLORS` here and is gone. This addon's recorded argument is the one the library
adopted — `RAID_CLASS_COLORS` is the table every other UI on the player's screen is already reading —
so the source did not change, only who owns it, and the library also memoizes the player's answer on
success where this copy never did. What stays host-side is the two things the library cannot know:
which flag pairs with which color (`COLOR_FIELDS`), and whose class each color means
(`COLOR_CLASS_SOURCE`). All six are `"player"`, and the argument is the same for every one: a panel
is chrome — it is a backdrop the player put behind their own UI, it tracks no unit, and it has no
unit token to ask about. The declaration is per field anyway, because that is what an audit reads,
and because the day a panel gains a tracked unit the change is one row.

Because the alpha is still the user's, the color picker stays **enabled** while class color is on —
and `disabledIf` on a color row is now forbidden outright (anti-pattern #74). It is the only control
that sets opacity, so graying it out contradicted its own tooltip and left a washed-out class color
unfixable. Every swatch keeps its label while its companion is ticked: the two hand-drawn ones
(Background color, Artwork color) and the four composed ones (both border colors and Bar color,
[#48](https://github.com/tusharsaxena/PanelMaster/issues/48), and the label's Font color). None gains
an `(opacity)` suffix (owner's decision, 2026-09-12), and every swatch's tooltip carries the collection's own sentence for it (`H.CLASS_COLOR_NOTE`) rather than
a paraphrase. The companion
is labeled **`Use class color`**, which is the name the standard gives it. A color added later gets class-color support in
the renderer, the CLI and the settings page from that one row — nothing re-decides "does this color
support class color?" at a call site. The accent bar proved this out: adding a third class-colorable
color was one `COLOR_FIELDS` row and no new class-color logic anywhere.

**The panel set is a structural registry (`architecture-§5`), and `NS.Registry` is its one writer.**
Membership and bookkeeping (`db.profile.panels`, `nextID`, and each record's `id` and `frameName`)
are written by `modules/Registry.lua` at runtime and by the load pass, `NS:SweepPreviewPanels` with
`NS:RunMigrations`' frame-name backfill, at init and on a profile change. `ARCHITECTURE.md` →
Settings Schema names all three. The fields **on** a panel are a separate question, and since
[#54](https://github.com/tusharsaxena/PanelMaster/issues/54) they are schema rows: one
`panel.<field>` row per field, addressed by the panel id. The field controls and the CLI reach them
through `NS.Registry:Set`, a drag through `:SetPosition` (point, relPoint and both offsets in one
act), and the whole-record and bulk verbs through `SetMany`; see
[Instance rows](#instance-rows-panel). The register row this section used to cite (`architecture-§5`,
the fields on a panel, [#49](https://github.com/tusharsaxena/PanelMaster/issues/49)) is retired.

#### The artwork fields

Sixteen `art*` fields carry the per-panel art layer, prefixed to match the existing `accent*`
convention and added to the template, `PANEL_FIELD_TYPE` and `PANEL_FIELD_ORDER` like any other
field — which is precisely why `Registry.Sanitize`, `R:Reset`, `R:CopyFrom`, profile switching and
the whole `/pm panel` surface pick them up with no per-field work.

| Field | Default | Kind | Meaning |
|---|---|---|---|
| `artTexture` | `"None"` | `artwork` | Catalog id, or the two reserved values `None` / `Custom` |
| `artCustomPath` | `""` | `string` | Texture path, read only when `artTexture == "Custom"` |
| `artColor` | `{1,1,1,1}` | `color` | Tint |
| `artClassColor` | `false` | `boolean` | Class-color override for `artColor` |
| `artDesaturate` | `false` | `boolean` | Collapse the art to grayscale **before** the tint multiplies against it; `Sanitize` coerces it to a real boolean |
| `artBlend` | `"BLEND"` | `enum` | `BLEND` / `ADD` — the texture's blend mode; `ADD` is the "Glow" look. `Sanitize` snaps a non-member back to `BLEND` |
| `artAlpha` | `1.0` | `number` | Art opacity, multiplied onto the resolved tint's alpha |
| `artFill` | `"FIT"` | `enum` | `STATIC` / `STRETCH` / `FILL` / `FIT` / `TILE` |
| `artPoint` | `"CENTER"` | `point` | Anchor within the art frame |
| `artX` / `artY` | `0` | `number` | Offset from that anchor |
| `artScale` | `1.0` | `number` | Size multiplier, clamped to `C.MIN_ART_SCALE`…`C.MAX_ART_SCALE` (0.1–4) |
| `artRotation` | `0` | `enum` | `0` / `90` / `180` / `270`, stored as **numbers** |
| `artFlipH` / `artFlipV` | `false` | `boolean` | Mirror horizontally / vertically |
| `artLayer` | `"ABOVE_BG"` | `enum` | `BELOW_BG` / `ABOVE_BG` / `ABOVE_ALL` |

`artColor` is one more `COLOR_FIELDS` row (`artColor → artClassColor`) and no new class-color code
anywhere — the third time that seam has paid for itself.

`artTexture` defaults to `"None"`, so a record that predates this change renders exactly as before —
`BuildArtSpec` returns `nil` for it before touching anything else.

The closed lists are **not** a branch each in the field parser (`settings/PanelSchema.lua`). One generic `"enum"` kind reads
`C.PANEL_FIELD_ENUM` — six rows now, `visibility`, `artFill`, `artRotation`, `artLayer`, `artBlend` and
the label's `labelOutline` — so a further enum field later costs one row and no code; `artPoint` rides the shared `"point"` kind that
the panel's own anchor already uses; and `artTexture` has its own `"artwork"` kind validated
case-insensitively against `Artwork.List()`, mirroring how `"media"` already validates against the
live LibSharedMedia list and refuses a typo with the real list.

Two deliberate asymmetries in `Sanitize`:

- **`artTexture` is not validated against the catalog on write**, exactly as the LSM media names
  are not. An id that resolves to nothing now can be valid a moment later (an art pack appending to
  `Artwork.Catalog` loads after this addon), and `BuildArtSpec` already degrades an unresolvable
  id to "draw nothing". Rewriting it to `"None"` on first touch would destroy the user's choice
  permanently to fix a problem that fixes itself. `R:Set` still refuses a typo up front, which is
  when there is somebody to tell: its row parses what the player typed. A record-to-record verb
  (copy, reset) repairs instead of parsing, so a texture copied from a panel whose media addon has
  not loaded yet still copies.
- **`artX` / `artY` are unbounded**, like the panel's own offsets: the offset is measured against a
  panel size `Sanitize` does not know, so an invented bound would clamp a good placement on a large
  panel the first time the record was touched.

An **empty** `artCustomPath` is a legitimate state — Custom is picked and the path is not typed yet
— so only a non-string falls back to the template, the same distinction the accent edge set makes.
All five of the artwork's closed lists — `artFill`, `artRotation`, `artLayer`, `artBlend` and `artPoint` — snap back
to their template default when what is stored is not a member (case-normalized, so `add` is repaired
to `ADD`), because an unknown `artFill` would otherwise produce a nil size that lands in `SetSize` and
aborts the rest of that panel's paint. `artBlend` is also defended a step later, in `BuildArtSpec`,
which falls back to the template value for anything outside `C.ART_BLEND_SET`; it is repaired in
`Sanitize` as well so that a junk value is not stored and carried on by `CopyFrom`.

#### Sanitizing

`Registry.Sanitize` runs on the way **in**, not on the way out. Its per-field half,
`R.SanitizeField`, is every `panel.<field>` row's normalize, so each write is repaired at the seam;
the whole record is repaired at create, on a profile switch, and once after every single-record
write (the Registry's `announce`). The stored file is therefore always already valid: a record
missing a field added in a later build is repaired the first time it is touched, and a hand-edited
SavedVariables file cannot feed a string width into `SetWidth`. Both halves read one `REPAIR` table,
so they cannot disagree.

Every `PANEL_TEMPLATE` key has a rule in that table, the six colors (`bgColor`, `borderColor`,
`accentColor`, `accentBorderColor`, `artColor`, `labelColor`) included: a junk color falls back to the template's,
so a bad `accentBorderColor` repairs to black rather than white, and the editor's swatches read with
the same fallback. The keys stored as given are declared in `R.UNREPAIRED_FIELDS` (`name`,
`frameName`, `id` — identity, cleaned or stamped by their own verbs), and a headless property case
proves every other template key has a rule, so a field added later without one fails the suite.

One deliberate exception: **offsets are not clamped to the screen.** A legitimate multi-monitor
layout carries offsets far outside the current `UIParent`, and clamping on every write would quietly
destroy it the first time the user logged in at a lower resolution. Recovering a genuinely
unreachable panel is `Registry:Recover` — `/pm recover` and the settings button — and it is opt-in.

`Registry:Recover` derives the legal offset range from the record's **anchor**, not from a fixed
half-screen: the offset is measured from `relPoint`, so a `LEFT`-anchored panel legally runs `0…w`, a
`RIGHT`-anchored one `-w…0`, and only a `CENTER`-anchored one `-w/2…+w/2` (the vertical axis the same
way, keyed on `TOP`/`BOTTOM`). Applying the CENTER range to all nine points is what used to drag a
perfectly visible `TOPLEFT` panel inward.

The range is also measured in the panel's **own scaled units**, not `UIParent`'s: the renderer calls
`SetScale` before `SetPoint`, so a stored offset is in units of the effective scale `s` (the panel's
own scale times the Master scale) and the screen spans `w / s` by `h / s` of them. `Util.EffectiveScale`
is the one definition both the renderer and `Registry:Recover` read, so at `s = 0.5` a visible panel
is no longer dragged inward and at `s = 2` a genuinely lost one is no longer left where it is.

## The schema runtime

`settings/Schema.lua` holds one row per setting and is the sole sender of `SettingsChanged`. It
carries **27 rows in 5 groups** (as measured 2026-12-28), and since the tabbed-panel pass a `group` is a **tab**
(`options-ui-§13`): `H.RenderTabbedSchema` partitions the rows by `group` in declaration order, so
the array's order is the strip a player sees on the General page — `Master controls` (7),
`Moving panels` (4), `New panels` (4), `Window` (4), `Appearance` (8). The four `Window` rows are
the library's (`O.FadeRows`, LibKa0s v1.134.0, LibKa0s#98, and v1.148.0, LibKa0s#167), composed and spliced in before the
`Appearance` rows by `S:InstallWindow` from `settings/OptionsSetup.lua`'s live arm, at the paths
`settings.fade` (bool), `settings.fadeIn` and `settings.fadeOut` (0 to 1 s, step 0.05), and `settings.toolScale`
(Tool window scale, 0.5 to 2, step 0.05: the size of the library's own windows); their defaults
(on, 0.2, 0.2, 1) are in `defaults/Profile.lua`, new keys that need no migration, and the library-less
stub composes none of them. The eight `Appearance` rows are the
`skin.*` keys: every one carries `skipRender`, because the library's Skin tab (`O.AppearanceTab`,
keyed `Appearance`, labeled **Skin**) draws them as its own controls in that group's place on the
strip; they stay rows so the defaults resolve, the profile reset reaches them and `/pm get|set`
validates them, and each `onChange` applies only its own half (`core/SkinSetup.lua` says why).
`skin.pickerSeen` is drawn by nothing. Two of the twenty-seven are session-only `state.*` rows that route
through their own `get`/`set` and are never persisted; both resets — `Sl:DoResetAll` and the Profiles
page's Reset Profile — put them back to their defaults after the profile reset, by their
`sessionOnly` flag, from the `OnProfileReset` handler in `core/Database.lua` (`options-ui-§12`).

#### The Master controls composition

The **first** seven rows are not literals in that file. `Master controls` is COMPOSED, out of
`LibKa0s-Options-1.0`'s `MasterControls` (`options-ui-§15`), and spliced at the head of the array by
`S:InstallMaster` — which `settings/OptionsSetup.lua` calls the moment the library instance exists,
because that instance is what carries the composer and it is built after this file loads. A row
carries no `widget` field: the flow engine dispatches on `type` alone, so a second field naming the
widget was a selector with no reader.

**The enable path when the row is missing.** `settings.enabled` (`S.ENABLED_PATH`) is one of the
composed rows, so whenever the Options composer is absent — the whole library, or Options alone —
it has no row. The descriptor lists it in `writeThrough` (Schema minor 2; `options-ui-§1` route (a),
`slash-commands-§1`): `Set` and `SetMany` store a listed path that has no row **raw** — a copy, no
`validate`, `normalize` or `onChange` — and announce it with a synthetic `{ path, writeThrough }`
row, while every other row-less path is still refused. `Sl:CliEnable` (`settings/Slash.lua`) takes
the row when it exists, else writes through and re-evaluates the latch itself with
`NS.RefreshEnabled()`, which is what the row's `onChange` would have done; if even that is refused
it prints the library-absent line. On a full load the composed row takes the write, list or no
list. `/pm lock` / `/pm unlock` take route (b) instead: session state with its own `get`/`set`.

#### The minimap row: `global.minimap.shown`

**One** row — `global.minimap.shown`, the *Minimap button* row — is stored but lives in `db.global`
rather than `db.profile`, the only row in the schema that does (`launcher-§3`). Its path is its CLI
name and reads in the row's own sense, so `/pm get global.minimap.shown` answers `true` while the
button shows; the state is stored at `db.global.minimap.hide`, LibDBIcon's own key and the only
stored one (`S.MINIMAP_STORE`). The row carries its own `get`/`set`, wired onto it by
`S:InstallMaster`. They read and write the store from the DB root, and they NEGATE, because the row
says shown while LibDBIcon's key says hidden. Nothing is ever written or declared at the row's path
(anti-pattern #81), so `S:Register` skips that path and checks the store against the global
defaults instead.

#### The library instance

**The runtime is `LibKa0s-Schema-1.0`** (adopted at LibKa0s v1.55.0;
`docs/revendor/2026-09-23-v1.55.0/`). The rows are this addon's. The machinery around them is one
library instance, `NS.SchemaRuntime`, built in `settings/Schema.lua`: the path walk, the row index,
the single write seam, the bulk bracket (`debug-logging-§10`) and the boot shape check. The seam
**keeps this addon's names**: `NS.Schema:Set`, `:Get`, `:SetMany`, `:FindRow`, `:Default` and
`:Register`, plus `S.BulkBegin` and `S.BulkEnd`, each delegate to the instance, so no caller moved;
`:Set` and `:Get` forward an instance id for the panel rows. The Options and Slash descriptors take
the instance's members **as values** (`set = NS.SchemaRuntime.Set`, and the same for `get`,
`applyDefault` and the bracket pair), and the row lookups as the profile view (`findRow =
S.FindProfileRow`, `allRows = S.ProfileRows`). That is safe because nothing sits in front of the seam: the minimap inversion is the row's
own `get`/`set`, and a refusal belongs in a row's `validate`, which `ApplyDefault` reaches too.
Stored profile rows resolve against the active profile (`S.ResolveRoot`), and `panel.*` rows
against one panel's record. The refusal texts are this addon's
own (`unknown path: <path>`, `invalid value`), restored through the descriptor's plain-table `L`.
`S:Register` is the instance's `Validate` with a `global.`-aware defaults root, and it counts shape
errors as well as unresolved paths. The profile reset's row count stays host-side
(`S:SnapshotPersisted` / `S:CountChangedSince`), as the design allows.

#### Instance rows (`panel.*`)

**Every per-panel field is a schema row, addressed by the panel id**
([#54](https://github.com/tusharsaxena/PanelMaster/issues/54)). `settings/PanelSchema.lua` generates
one row per `C.PANEL_FIELD_ORDER` field except `name` (69 rows as measured 2026-12-31) from the field tables in
`core/Constants.lua`, so a new field gets its row with no edit there:

- **Path and default.** `panel.<field>`, defaulting to `C.PANEL_TEMPLATE[field]`. `S:Register`
  resolves these paths against the template from segment 2, so the boot shape check covers every
  panel field.
- **Normalize.** The field's parser (the `kind → coerce` table moved here from the Registry), then
  `R.SanitizeField`. A `number` field takes only a finite number: `Util.IsFinite` refuses `nan`,
  `inf`, `-inf` and `1e999` with `expected a number`, and the repair side (`Util.Clamp` for a clamped
  field, the template value for `x`, `y`, `artX` and `artY`) treats a stored non-finite value as
  absent (PanelMaster-R-03). A refusal is `false, "invalid value", <the parser's sentence>`, and `R:Set`
  hands the sentence back. A record-to-record verb (`R.InRecordWrite()`) skips the parse and only
  repairs, as the old raw copy plus `Sanitize` did.
- **The resolver.** `S.ResolveRoot(parts, id)` answers the record whose id is `id`, `first = 2` and
  the id; with no such panel it answers `nil, "no such panel"`, and with no id `nil, "panel rows
  need a panel"`. It looks the record up at call time, because ids are per profile.
- **The `[Set]` line.** The descriptor's `format` renders a panel row through `R.FormatValue` and
  names the panel the write resolved to: `[Set] panel.width = 300 on 'Alpha'`. A profile row keeps
  the library's `tostring` line. The Registry's own per-write `[Panel]` line is gone.
- **The announce.** `NS.Registry.AnnounceWrite` / `AnnounceBatch` repair the record and send
  `PanelChanged` once per act. `Recover` and `ResetPositions` hold them back and send one
  `PanelsChanged`. The Registry stays the sole sender.
- **Off the profile surfaces.** The rows are `hidden` and `skipRender`, and the descriptors take
  `S.ProfileRows` / `S.FindProfileRow`, so `/pm list|get|set|reset|resetall`, the General page, the
  reset snapshot and the diagnostics dump never see them. `/pm set panel.width 5` is an unknown
  setting; `/pm panel <name> width 5` is the panel CLI.

`name` and `frameName` have no row: they are identity. `create`, `destroy` and `Rename` stay
structural, in the Registry.

#### The degradation stub

**Without the library** the seam degrades to `hostSchemaStub`, which stands in for both the
library's pure primitives and the instance. The stub is **write-completing and log-silent**
(`docs/api/Schema/version-2-docs.md`, "The degradation stub"). Reads, writes (`Set` and the
all-or-nothing `SetMany`), each row's `validate`, `normalize` and `onChange`, the `writeThrough`
list above, and the bracket's depth all work, so the host writers keep writing: `/pm set` and
`/pm disable` where the Slash major survives, Reset All, the page Defaults sweep, and the
Registry's bulk verbs. The stub does not reproduce the per-write `[Set]` line or the bracket's
tally, and it skips the boot shape check silently. This is a documented duplication of a runtime
write path, not of a rendering helper. `tests/test_surface_parity.lua` holds both of its levels to
the live surface, and `tests/test_schema.lua` drives one degraded write per writer kind.
