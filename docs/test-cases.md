# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_util.lua (37)

- Util.DeepEqual: compares plain data by value, nested tables included
- Util.SplitPath: splits a dotted path
- Util.SplitPath: a single segment is one part
- Util.EffectiveScale: the own scale clamped to the panel bounds, times the master scale
- Util.Clamp: passes a value already in range
- Util.Clamp: clamps below and above
- Util.Clamp: a non-number falls back, then to the low bound
- Util.IsFinite: true for ordinary numbers, false for NaN, infinities and non-numbers
- Util.Clamp: a non-finite value falls back like a non-number, then to the low bound
- Util.Round: rounds away from zero on both signs
- Util.Snap: a grid of 1 or less is the identity
- Util.Snap: rounds to the nearest multiple
- Util.ParseBool: accepts every documented token, in any casing
- Util.ParseBool: a boolean passes straight through
- Util.ParseBool: an unrecognized token is nil, NOT false (F-023)
- Util.Color: fills a missing alpha with 1
- Util.Color: clamps out-of-range components
- Util.Color: a non-table falls back rather than erroring
- Util.ParseColor: reads a 0-1 triple and defaults alpha
- Util.ParseColor: reads a 0-255 tuple and scales it
- Util.ParseColor: the byte decision reads RGB only
- Util.ParseColor: a byte triple's alpha of 1 or less is already fractional (PANELMASTER-R-03)
- Util.ParseColor: rejects junk and wrong-length input
- Util.FormatColor: round-trips through ParseColor
- Util.FormatColor: round-trips the mixed-scale byte form too (PANELMASTER-R-03)
- Util.CleanName: trims and collapses whitespace
- Util.CleanName: empty and whitespace-only names are nil
- Util.Slugify: distinct non-Latin names give distinct slugs (PM-R-01)
- Util.Slugify: bytes >= 0x80 are written as upper-case hex, joined to the ASCII text
- Util.Slugify: ASCII names keep the slug they always had
- Util.FoldName: folds case across Latin-1, Latin Extended-A, Greek and Cyrillic
- Util.DeepCopy: copies nested tables rather than aliasing
- Util.IsPoint / IsStrata: accept valid tokens, reject the rest
- NS.SafeToString: renders ordinary values and booleans
- NS.IsConcatSafe: a plain value is concat-safe
- NS.Print: prepends the cyan [PM] tag
- NS.Print survived the AceConsole embed (architecture-§2)

### test_compat.lua (16)

- Compat.GetScreenSize: returns the UIParent dimensions
- Compat.GetUIScale: defaults to 1 when the frame cannot answer
- Compat.FetchMedia: degrades to the flat texture when LibSharedMedia is absent
- Compat.FetchMedia: an unresolvable name falls back rather than rendering nothing
- Compat.FetchMedia: 'None' is an explicit choice and resolves to nil
- Compat.MediaList: always offers None first, then the built-in flat texture
- Compat.MediaList: never lists a name twice
- Compat.RegisterMedia: reports failure without LibSharedMedia rather than erroring
- Compat: the class-color lookup is the library's, not a private copy here
- Compat.MouseIsOver: answers without the frame taking mouse input
- Compat.InCombat follows UnitAffectingCombat, not lockdown
- Compat.InCombat falls back to InCombatLockdown when UnitAffectingCombat is absent
- Compat.InCombat answers false when neither combat API exists
- Compat owns the deprecated-API surface: no flavor branching in the addon
- Compat.AddOnFolders: ignores bare GetNumAddOns/GetAddOnInfo when C_AddOns is absent
- NS.Meta: ignores a bare GetAddOnMetadata when Env and C_AddOns are absent

### test_constants.lua (20)

- Constants: the strata list runs lowest to highest and starts at BACKGROUND
- Constants: new panels default to LOW
- Constants: new panels default to CENTER at 0,0
- Constants: new panels default to an unscaled 1.0
- Constants: STRATA_SET agrees with STRATA
- Constants: nine anchor points, all in POINT_SET
- Constants: STRATA_OPTIONS is dropdown-shaped
- Constants: every template field has a declared type
- Constants: every typed field appears in the display order
- Constants: the template's own values are valid by its own rules
- Constants: the editor's offset reach is named, symmetric and wide enough to be useful
- Constants: no slider in the panel editor decides its own bounds
- Constants: the panel level bounds are named, and the highest stack fits the client
- Constants: the mono font and logo point at this addon's folder
- Constants: the logo file named by LOGO_PATH exists
- Constants: the logo is a Targa, which is the only format WoW loads at runtime
- Constants: the icon file named by ICON_PATH exists
- Constants: the icon is an uncompressed 32-bit 128x128 Targa, by its own header bytes
- Constants: ICON_PATH and the TOC's ## IconTexture are the same file
- Constants: the debug console's mono font exists

### test_mediasetup.lua (10)

- MediaSetup: NS.Icon answers the vendored path, extensionless
- MediaSetup: an icon the library does not ship answers nil
- MediaSetup: NS.MediaFont answers the vendored face, extension and all
- MediaSetup: the font this addon names is the face the library registers
- MediaSetup: the console's font is the payload's, not a copy of it
- MediaSetup: every mark the library draws for this addon is one it ships
- MediaSetup: the CLAUDE.md icon declaration names exactly the marks the library draws for this addon
- MediaSetup: the face the seam names exists in the vendored copy
- MediaSetup: the TOC loads it before the file that resolves the font path
- MediaSetup: with no library there is no art and no face, and that is not an error

### test_envsetup.lua (4)

- EnvSetup: NS.Meta reads this addon's TOC, asking about the FOLDER name
- EnvSetup: NS.Version answers the TOC version, preferring it over the constant
- EnvSetup: NS.Version falls back to this addon's own constant
- EnvSetup: the deleted shim is gone from Compat

### test_registry.lua (54)

- Registry.New: creates a panel with the template's shape
- Registry.New: rejects an empty name
- Registry.New: rejects a duplicate name, case-insensitively
- Registry.New: two Cyrillic and two Han panels coexist with distinct frame names
- Registry.New: a non-ASCII name differing only in case is a duplicate
- Registry.ReloadProfile: a stored frame name is never re-derived under the new slug
- Registry.New: ids are never reused after a delete
- Registry.New: applies the profile's default strata and alpha
- Registry.New: overrides are applied but cannot set the id
- Registry.New: does not alias the shared template
- Registry.Delete: removes the panel and reports its name
- Registry.Delete: an unknown panel is an error, not a silent no-op
- Registry.DeleteAll: empties the registry and reports the count
- Registry.DeleteAll: drops the session state keyed on the panels it removed (F-020)
- Registry.Resolve: finds by name and by id
- Registry.Resolve: a name wins over an id that looks like it
- Registry.Rename: renames and reports the old name
- Registry.Rename: re-casing a panel's own name is allowed
- Registry.Rename: rejects a collision with a different panel
- Registry.Sanitize: clamps size into range
- Registry.Sanitize: repairs invalid anchor and strata tokens
- Registry.Sanitize: a string size from a hand-edited SV becomes a number
- Registry.Sanitize: does NOT clamp offsets to the screen
- Registry.Sanitize: enabled defaults to true, and only explicit false disables
- Registry.SanitizeField: every template field has a repair rule or is declared unrepaired
- Registry.Sanitize: fills and repairs the accent colors, artBlend and artDesaturate
- Registry.Set: writes a number field
- Registry.Set: coerces a CLI string to the field's type
- Registry.Set: an unreadable boolean is refused, not stored as false (F-023)
- Registry.Set: parses a color string
- Registry.Set: rejects an unknown field
- Registry.Set: rejects an invalid anchor with a helpful message
- Registry.Set: accepts a lower-case anchor and stores it upper-case
- Registry.Set: writing `name` routes through Rename's uniqueness check
- Registry.Set: clamps out-of-range input rather than rejecting it
- Registry.Set: the panel level clamps to the named level bounds
- Registry.SetPosition: writes both coordinates at once
- Registry.SetPosition: drops a non-finite coordinate the way it drops a non-number
- Registry.Recover: repairs a non-finite position in one run; a second run moves nothing
- Registry.Sanitize: a non-finite free number falls back to the template value
- Registry.FormatField: renders each field type readably
- Registry.Recover: leaves an on-screen TOPLEFT panel alone
- Registry.Recover: still rescues a genuinely off-screen TOPLEFT panel
- Registry.Recover: survives a record whose anchor is missing or junk (F-006)
- Registry.Recover: leaves on-screen panels alone
- Registry.Recover: pulls an off-screen panel back into view
- Registry.Recover: at an effective scale of 0.5 a visible TOPLEFT panel at 1.5 x screen width is left alone
- Registry.Recover: at an effective scale of 2 a panel at 0.75 x screen width is off-screen and is moved
- Registry: the panel messages have exactly one sender
- Registry.New: a panel really lands on the documented defaults, not just the template
- Registry.Reset: puts position and scale back to the defaults too
- Registry: a new panel is born at the profile's default size
- Registry.Reset: lands on the same state a new panel is born in
- Registry.ResetPositions: moves every panel back to where a new one starts

### test_panel_schema.lua (21)

- Panel verbs: R:Set stores the value and repaints that one panel once
- Panel verbs: R:Set of `name` is a rename -- the SET changed, so PANELS and no PANEL
- Panel verbs: R:Reset lands on the new-panel state, keeps identity, one PANEL
- Panel verbs: R:CopyFrom copies appearance, not identity or position, one PANEL
- Panel verbs: R:FitToArtwork adopts the art's size with one PANEL; a refusal sends none
- Panel verbs: R:Recover moves every lost panel and sends ONE PANELS, no per-panel PANEL
- Panel verbs: R:ResetPositions re-homes every panel and sends ONE PANELS
- Panel verbs: a drag-stop stores point, relPoint and both offsets, with ONE PANEL
- Panel verbs: R:SetPosition writes both offsets with ONE PANEL
- Panel rows: S.ResolveRoot answers the record and first = 2 for a known panel id
- Panel rows: S.ResolveRoot refuses an unknown or missing id, and still answers the profile
- Panel rows: one hidden panel.<field> row per panel field but name, defaulting to the template
- Panel rows: a seam write stores, clamps, refuses in the coercer's words, repaints once
- Panel rows: a non-finite number is refused as 'expected a number' and nothing is stored
- Panel rows: a panel write logs ONE [Set] line in the library's shape, naming the panel
- Panel rows: R:Set and every record verb write through the seam with the panel id
- Panel rows: a drag-stop writes point, relPoint, x and y as ONE act
- Panel rows: the profile surfaces never see a panel row
- Panel rows: the boot shape check resolves every panel row against the template
- Panel rows: R:Reset drops a key the template does not declare, as the wipe did
- Panel rows: a library-less Schema load drives the same panel writes

### test_canvas.lua (44)

- Canvas.BuildSpec: carries the record's geometry through
- Canvas.BuildSpec: repairs invalid values rather than passing them to a frame
- Canvas.BuildSpec: shown requires BOTH the master switch and the panel's own
- Canvas.BuildSpec: a missing settings table means shown
- Canvas.BuildSpec: a zero border is honored, not floored to 1
- Canvas.BuildSpec: normalizes colors to four clamped components
- Canvas.BuildSpec: a non-table record is nil, not a crash
- Canvas.Render: builds a frame and applies the spec's size
- Canvas.Render: applies the anchor point and offsets
- Canvas.Render: re-rendering does not accumulate anchor points
- Canvas.Render: reuses the same frame for the same panel
- Canvas.Render: a disabled panel's frame is hidden, not destroyed
- Canvas.Render: the master switch hides every panel
- Canvas.Render: a deleted record retires its frame
- Canvas.RenderAll: renders every record and retires nothing else
- Canvas: frames are pooled, not leaked (hard rule #14)
- Canvas: a delete returns its frame to the pool
- Canvas: a released frame is inert, not merely hidden
- Canvas: a re-created panel gets its own frame back
- Canvas: a DIFFERENT panel name gets a different frame
- Canvas: a released frame is mouse-disabled again
- Canvas: a released frame stops claiming a panel id (F-024)
- Canvas: the bus repaints on a registry change
- Canvas: a settings change repaints
- Canvas: a grid-only settings write does NOT repaint (F-012)
- Canvas: showLabels still repaints — the unlock overlay reads it (F-012)
- Canvas: OnEnable subscribes the renderer to the bus
- Canvas: consumers register on their own bus target (architecture-§4)
- Canvas: each panel level gets a frame-level band of its own
- Canvas: one level apart is enough to separate two panels completely
- Canvas.VisibilityShows: the two combat modes are the answers a boolean could not give
- Canvas.BuildSpec: general visibility gates the panel alongside the two enables
- Canvas.BuildSpec: a panel's own visibility combines with General visibility
- Canvas.RenderForCombat: repaints only the panels whose own visibility depends on combat
- Registry: visibility takes its three words in any case, refuses never, and is copied
- Canvas.BuildSpec: master scale MULTIPLIES the panel's own rather than replacing it
- Canvas.BuildSpec: master alpha fades the panel AND its mouseover floor
- Canvas.RenderForCombat: repaints only for the two settings that depend on combat
- Canvas: leaving and entering combat both reach the renderer
- Canvas: an Only-in-combat panel appears at the combat-start event, not a repaint later
- Canvas: a repaint of many panels renders none in the caller's frame and all in steps
- Canvas: a repaint of few panels, and the one-frame RenderAll, stay in the caller's frame
- Canvas: a create among many panels is drawn by the stepped repaint
- Canvas: a per-id render before the stepped repaint's first step creates no duplicate frame

### test_unlock.lua (33)

- Unlock.SnapPosition: snapping off just rounds
- Unlock.SnapPosition: snaps to the configured grid
- Unlock.SnapPosition: snapping is symmetric across zero
- Unlock.SnapPosition: an out-of-range grid is clamped, not obeyed
- Unlock.SnapPosition: a grid above the slider's 64 snaps on a grid of 64
- Unlock.SnapPosition: a missing settings table does not error
- Unlock.SetUnlocked: flips the session flag
- Unlock.Toggle: alternates
- Unlock: unlocking during combat is deferred, not applied
- Unlock: the deferred unlock is replayed when combat ends
- Unlock: ResumePending is a no-op with nothing queued
- Unlock: LOCKING during combat is never deferred
- Unlock: locking clears a queued unlock
- Unlock: an unlocked panel takes the mouse; a locked one does not
- Unlock: a DISABLED panel is still shown while unlocked
- Unlock: the drag handler writes the dropped position back to the record
- Unlock: the drag handler ignores a frame whose record is gone
- Unlock: the global combat gate still defers a plain unlock (F-014)
- Unlock: the overlay outranks every rung of the panel's own ladder
- Unlock: the overlay follows the panel's level when the panel's level changes
- Unlock: the outline thickness comes from the setting, and ships at the old literal
- Unlock: a hand-edited outline thickness is clamped, not drawn
- Unlock.PendingSnapshot: reports the combat queue as a copy, and reading it changes nothing
- Unlock: an unlock made before a pull is locked at combat entry and replayed at its exit
- Unlock: a per-panel unlock made before a pull is locked at combat entry and replayed at its exit
- Unlock: a lock made in combat drops the held pre-pull unlock
- Unlock: a panel's own visibility gives way to the unlock, governs the fight, and applies again on lock
- Unlock: unlocking with no panels says how to make one
- Unlock: a panel General visibility hides is shown while unlocked and hidden again on lock
- Unlock: Show names off hides the overlay label, on shows the panel's name
- Unlock: test mode (unlocked) never shows the player's real name
- Unlock among many panels: no outline in the caller's frame, every panel outlined and draggable after the steps
- Unlock among many panels: a lock, combat start or stand-down one step into the run leaves no panel outlined or draggable

### test_fade.lua (19)

- Window tab: the library's rows sit between New panels and Skin, at settings.fade*
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: a new Tool window scale reaches the open debug console at once
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a composed row's tooltip says its default once
- Window tab: the fader reads the active profile's three settings, and the range holds
- Window tab: the General page's Defaults puts the four rows back
- Panels fade: a hide fades the panel out, then hides it and puts its resting alpha back
- Panels fade: a show fades in from 0 to the panel's own opacity
- Panels fade: a first show fades in too, the frame is built hidden
- Panels fade: showing a panel again mid-fade-out reverses it, it never hides
- Panels fade: 0 s and the switch off are both instant
- Panels fade: unlocking shows a hidden panel through the fader, locking fades it out
- Panels fade: unlocking mid fade-out reverses it, the panel stays with its outline
- Panels fade: unlocking a hidden faded panel fades it in to its full opacity, globally and on its own
- Panels fade: the mouseover driver leaves a fading panel's alpha to the fader
- Panels fade: a re-render mid-fade-out keeps the fade's alpha, no flash
- Panels fade: a panel deleted mid-fade is retired at once, its fade completed
- Library windows: the debug console follows the Window tab

### test_layers.lua (21)

- LAYERS names the strata this addon writes or compares against
- LAYERS: the panel ladder is strictly increasing and ends under the stride (PAN-Z01, Z08)
- LAYERS: the highest panel level's whole stack fits the client's level ceiling
- a new panel frame states the backdrop strata at creation, then takes its own (PAN-Z07)
- a panel root is not toplevel, not clamped, and sits at level x stride
- every child frame takes an explicit rung of the ladder, accent bars, their border and the label included (PAN-Z02, Z08)
- the accent rungs follow the panel when its level changes
- U.ChromeStrata lifts to HIGH and never below the panel (PAN-Z04)
- U.PanelStrata: the panel's own stored strata wins over the live read
- U.PanelStrata: with no spec it falls back to the live read, then to the template
- U.PanelStrata: a secret live read never reaches the rank table
- an unlocked panel whose strata read is secret decorates, yields and locks without raising
- an unlocked LOW panel's overlay floats at HIGH while the panel stays LOW (PAN-Z04)
- the overlay of a FULLSCREEN panel stays FULLSCREEN, and follows a strata change (PAN-Z04)
- locking puts the overlay back in the panel's strata, unfixed (PAN-Z04)
- every confirmation popup yields the mouse from unlocked DIALOG-and-up panels while shown
- two popups up at once: the panels re-arm only when the last one closes
- a locked panel is not touched by a popup
- the Default frame strata row's tooltip is the library's O.StrataTooltip over its values
- the panel editor's Frame strata row reads O.StrataTooltip, and Frame level says panels interleave
- every strata and level write in the addon reads LAYERS

### test_media.lua (94)

- Util.Slugify: keeps alphanumerics and collapses everything else
- Util.Slugify: trims leading and trailing separators
- Util.Slugify: preserves case
- Util.Slugify: a name with no alphanumerics falls back rather than slugging to empty
- Util.Slugify: is deterministic
- Util.FrameName: prefixes the slug
- Registry.FrameName: matches Util.FrameName for a record
- Registry.FrameName: is stamped onto the record at create, not derived on every read
- Registry.FrameName: derives one for a record that predates the stored field
- Registry.New: refuses a name whose frame name a RENAMED panel still carries
- Canvas: the frame is created under its deterministic global name
- Registry.New: refuses a name whose slug collides with an existing panel
- Registry.Rename: does NOT refuse a slug collision, because renaming claims no frame name
- Registry.Rename: a panel may still be renamed to its own slug
- Registry.Rename: keeps the panel on the frame it already had
- Canvas: renaming a panel N times leaves no abandoned frames
- Constants: new panels default to the solid texture on both surfaces
- Constants: both media fields declare their LSM media type
- Canvas.BuildSpec: carries both texture names
- Canvas.BuildSpec: a missing texture name falls back to the template's
- Canvas: the background is drawn with the resolved texture path
- Canvas: the border is drawn as a backdrop edge, at the set thickness
- Canvas: the border color is applied AFTER the backdrop
- Canvas: the border picks up a color change
- Canvas: the border takes the class color too
- Canvas: a zero border applies no backdrop at all
- Canvas: the 'None' border texture removes the border
- Canvas: dropping the border to zero clears an existing backdrop
- Canvas.BuildSpec: carries the border offset
- Canvas.BuildSpec: clamps the border offset
- Canvas: a positive border offset pushes the border outward
- Canvas: a negative border offset pulls the border inward
- Canvas: a zero border offset sits exactly on the panel edge
- Canvas: the border frame is re-anchored, not accumulated, on repaint
- Registry.Sanitize: clamps the border offset
- Registry.Reset: restores every appearance field to the template
- Registry.Reset: restores position and anchor too
- Registry.Reset: keeps the panel's id and name
- Registry.Reset: applies the profile's New-Panel-Defaults, like New does
- Registry.Reset: clears class-color flags
- Registry.Reset: does not alias the shared template
- Registry.Reset: repaints the panel
- Registry.Reset: an unknown panel is an error, not a silent no-op
- Registry.Reset: leaves other panels alone
- Border: class color and a picked color produce the same backdrop
- Border: class color preserves the picked color's ALPHA exactly
- Border: only the RGB differs between the two modes
- Accent bar: class color likewise preserves alpha
- Canvas: the background color is applied to the fill texture
- Canvas: the background picks up a color change
- Registry.Set: a media name is matched case-insensitively against the live list
- Registry.Set: an unknown media name is refused with the available list
- Registry.Sanitize: does NOT rewrite an unresolvable texture name
- Registry.Sanitize: an empty or non-string texture falls back to the default
- Constants: every class-color flag names a real color field
- Util.ResolveColor: returns the stored color when the flag is off
- Util.ResolveColor: the class color replaces RGB but keeps the stored alpha
- Util.ResolveColor: falls back to the stored color when the class is unknown
- Util.ResolveColor: a color with no class-color companion is returned as stored
- Canvas.BuildSpec: applies the class color to the background
- Canvas.BuildSpec: applies the class color to the border independently
- Registry.Set: the class-color flags coerce from the CLI
- Registry.Sanitize: class-color flags are always booleans
- Canvas.BuildSpec: mouseover off means the resting alpha IS the alpha
- Canvas.BuildSpec: mouseover on carries the faded resting alpha
- Canvas.BuildSpec: a faded alpha above the hover alpha is clamped down
- Canvas: a mouseover panel rests at its faded alpha
- Canvas: a mouseover panel rises to full alpha under the cursor
- Canvas: a mouseover panel never takes mouse input
- Canvas: only mouseover panels are tracked by the ticker
- Canvas: turning mouseover off untracks the panel and restores its alpha
- Canvas: a deleted mouseover panel leaves the ticker
- Canvas: the ticker unhooks when the last tracked panel leaves, and comes back
- Canvas: an unlocked mouseover panel is held fully visible
- Canvas: a panel unlocked ON ITS OWN also suspends the fade
- Canvas: the fade rises over C.MOUSEOVER_FADE_IN instead of snapping
- Canvas: the fade falls over C.MOUSEOVER_FADE_OUT, slower than it rises
- Canvas: a panel fades over its own two lengths, and 0 is at once
- Canvas: a reversal mid-fade turns round from where it is, with no jump
- Canvas: the driver polls at 10Hz when settled and runs every frame while fading
- Canvas: a re-render under the cursor keeps the alpha the fade had reached
- Canvas: a render does not reset the running driver's clock
- Canvas: a released frame forgets the alpha its fade reached
- Canvas: locking a faded panel fades it down from full instead of snapping
- Canvas: on lock each faded panel goes down over its own fade-out length
- Unlock.IsPanelUnlocked: false by default
- Unlock.SetPanelUnlocked: unlocks just that panel
- Unlock.IsPanelUnlocked: the global unlock covers every panel
- Unlock: a global lock clears the per-panel unlocks
- Unlock: a per-panel unlock during combat is deferred
- Unlock: a deferred per-panel unlock is replayed when combat ends
- Unlock: a panel deleted mid-combat is not resurrected on replay
- Registry.Delete: drops the panel's session unlock state
- Database: per-panel unlock state is NOT persisted

### test_accent.lua (65)

- Accent: ON by default — the accent bar is the shipped look
- Accent: the panel's OWN border is off, so only one thing defines the edge
- Accent: defaults to the top edge only
- Accent: defaults to 5px thick, flush against the panel
- Accent: the default bar texture is one LibSharedMedia always ships
- Accent: defaults to CLASS color
- Accent: the class-color flag is wired into the generic color map
- Accent: the bar texture selects from the statusbar pool
- Accent: every accent field is typed and in the dump order
- Util.EdgeSet: keeps only real edges, normalized to true
- Util.EdgeSet: a non-table is the empty set, not an error
- Util.ParseEdges: reads a comma list, any casing
- Util.ParseEdges: 'none' is the empty set
- Util.ParseEdges: rejects an unknown edge rather than dropping it
- Util.FormatEdges: always renders in the declared order
- Util.FormatEdges: the empty set prints (none)
- Util.FormatEdges: round-trips through ParseEdges
- Registry.Set: parses an edge list from the CLI
- Registry.Set: an unknown edge is refused with the valid list
- Registry.Set: an edge set is copied, not aliased
- Registry.Sanitize: an EMPTY edge set is preserved, not repopulated
- Registry.Sanitize: a non-table edge set falls back to the template's
- Registry.Sanitize: clamps thickness and offset
- Registry.Sanitize: thickness has a floor of 1, not 0
- Registry.FormatField: renders an edge set readably
- Registry.Reset: puts the accent bar back to the shipped defaults
- Canvas.BuildSpec: carries the accent settings
- Canvas.BuildSpec: clamps accent thickness and offset
- Canvas.BuildSpec: the accent color goes through the shared resolver
- Canvas.BuildSpec: accent class color is independent of the others
- Canvas: no accent bar is shown when the feature is off
- Canvas: enabling shows only the chosen edges
- Canvas: all four edges at once is legal
- Canvas: an empty edge set draws nothing even when enabled
- Canvas: the top bar spans the full edge and is offset outward
- Canvas: the bottom bar is offset downward
- Canvas: the left bar is vertical and offset leftward
- Canvas: the right bar is offset rightward
- Canvas: a negative offset pulls the bar over the panel
- Canvas: the bar is painted with the resolved color
- Canvas: the bar takes the class color by default
- Canvas: the bar is re-anchored, not accumulated, on repaint
- Canvas: toggling accents off hides the bars again
- Canvas: the accent bar draws ABOVE the border
- Canvas: the accent/border stacking survives a frame-level change
- Canvas: the accent bars live on their own child frame
- Accent border: a 1px BLACK hairline by default
- Accent border: its class-color flag is wired into the generic color map
- Accent border: selects from the BORDER media pool, not statusbar
- Canvas.BuildSpec: carries the accent border settings
- Canvas.BuildSpec: clamps the accent border to the panel border's bounds
- Canvas: no border frame is built when the bar has no border
- Canvas: the bar border is a backdrop edge at the set thickness
- Canvas: the bar border color is applied AFTER the backdrop
- Canvas: the bar border takes the class color
- Canvas: the bar border is offset from the bar
- Canvas: dropping the bar border to zero clears it
- Canvas: a 'None' bar border texture removes it
- Registry.Reset: puts the bar border back to the shipped hairline
- Canvas: a released frame hides its accent bars
- Canvas: a vertical bar rotates its texture 90 degrees
- Canvas: a horizontal bar draws its texture as authored
- Canvas: the orientation is re-applied on every repaint, not just the first
- Accent bar: Bar opacity multiplies the bar color's own alpha
- Accent bar: Bar opacity is stored, clamped and reachable from the CLI

### test_artwork.lua (50)

- Artwork: every catalog id is unique
- Artwork: no catalog row claims one of the two reserved ids
- Artwork: every catalog row carries a non-empty category
- Artwork: every catalog row declares the fields the fill math needs
- Artwork: every catalog row's derived path points at a file that exists
- Artwork: every catalog row is square and a power of two
- Artwork.Entry: finds a row by id and forgives its case
- Artwork.List: brackets the catalog with None first and Custom last
- Artwork.List: a catalog label carries its category as a prefix
- Artwork.List: a second call answers the same sorted list, built once
- Artwork.List: a row appended to or swapped into the catalog is in the next list
- Artwork.List: Artwork.ForgetList drops the kept list
- Artwork.List: SunnArt.Inject drops the kept list (it replaces rows in place)
- Artwork.List: orders the catalog by category, then by label
- Artwork: a panel straight from the template renders no artwork at all
- Artwork: a record that predates the feature entirely renders no artwork
- Artwork: Canvas.BuildSpec fits the art to the CLAMPED panel size
- Artwork: Sanitize leaves a fully-specified artwork record alone
- Artwork: every art field is in the template, the type map and the dump order
- Artwork: Registry.CopyFrom carries every art field across
- Artwork: a copy deep-copies the art color rather than sharing it
- Artwork: a profile round-trip keeps every art field intact
- Artwork: R:Set stores an art field through the normal write seam
- Canvas: a panel with artwork shows its art frame and applies the resolved path
- Canvas: the art frame takes the level its layer names, for all three layers
- Canvas: there is ONE art frame, whose level is reassigned per render
- Canvas: the artwork ladder interleaves with the fill, the border and the accent
- Canvas: the fill lives on its own child frame, so BELOW_BG is reachable
- Canvas: the art frame clips its children, so offset art stays inside the panel
- Canvas: the art texture takes the spec's size, anchor and texture coordinates
- Canvas: tiled artwork asks SetTexture to wrap; nothing else does
- Canvas: the artwork tint and blend mode reach the texture
- Canvas: turning artwork off clears the texture as well as hiding the frame
- Canvas: a released frame keeps no artwork for the next panel to inherit
- Canvas: a reused frame draws the new panel's artwork, not the old panel's
- Canvas: a panel with no artwork never shows its art frame
- Artwork composite: a bar splits into one quad per section
- Artwork composite: the sections tile the bar rect with no gap and no double-cover
- Artwork composite: each section samples its whole file
- Artwork composite: a FILL crop drops the sections it pushed off the panel
- Artwork composite: a quarter turn stacks the sections instead of ranging them
- Artwork composite: a horizontal flip reverses the section order
- Artwork composite: a tiled bar repeats the whole bar, not each section
- Artwork composite: a tiled bar is clamped rather than allowed to cost hundreds of textures
- Artwork composite: the overlap crop moves the sampled window off the transparent band
- Artwork composite: a tiled bar drops the overlap crop rather than applying it wrongly
- Artwork: a single texture is a one-quad spec that matches the flat rect
- Canvas: a composed bar draws one texture per section
- Canvas: switching from a bar to a single piece clears the sections it no longer draws
- Artwork composite: an anchored FIT offsets each section from the same edge

### test_artwork_geometry.lua (52)

- Artwork FIT: the whole image lands inside the panel at every aspect pairing
- Artwork FIT: never crops — the texture coordinates stay the full image
- Artwork FIT: scale multiplies the fitted size and nothing else
- Artwork FIT: scale is clamped to the artwork bounds, not applied raw
- Artwork FILL: covers the panel exactly, at every panel and art aspect
- Artwork FILL: the crop preserves the art's aspect
- Artwork FILL: crops the binding axis not at all, and centers what it does crop
- Artwork FILL: a wide panel crops vertically and a tall panel crops horizontally
- Artwork FILL: scale tightens both surviving ranges, so a bigger scale zooms in
- Artwork STATIC: draws at the authored pixel size and ignores the panel entirely
- Artwork STATIC: scale multiplies the authored size
- Artwork STRETCH: matches the panel exactly, at every panel and art aspect
- Artwork STRETCH: deliberately ignores scale
- Artwork TILE: the uv range is how many copies fit across the panel
- Artwork TILE: the copy count scales linearly with the panel
- Artwork TILE: scale sizes the tile, so a bigger scale means fewer copies
- Artwork: only TILE asks the renderer to wrap
- Artwork: all five fills behave as the panel is resized
- Artwork: position is honored by STATIC and FIT, which leave room to move
- Artwork: STRETCH, FILL and TILE force center, since they already cover the panel
- Artwork: a nonsense art anchor falls back to the template's own
- Artwork: an unturned, unflipped quad is the identity texture coordinate
- Artwork: one quarter turn reproduces C.ACCENT_TEXCOORD_ROT90 exactly
- Artwork: half a turn is the identity quad reversed
- Artwork: three quarter turns are the quarter turn applied three times
- Artwork: a horizontal flip swaps the left and right columns
- Artwork: a vertical flip swaps the top and bottom rows
- Artwork: flipping both ways is the same as turning it half way round
- Artwork: flips are applied BEFORE the turn, and the order is part of the contract
- Artwork: a quarter turn transposes a FILL crop rather than discarding it
- Artwork FILL: every quarter turn preserves the art's aspect
- Artwork FIT: every quarter turn preserves the art's aspect
- Artwork STATIC: every quarter turn preserves the art's aspect
- Artwork TILE: every quarter turn preserves the art's aspect
- Artwork: a rotation that is not a quarter turn falls back to the template's
- Artwork: the tint carries the stored color through
- Artwork: artAlpha multiplies the tint's own alpha rather than replacing it
- Artwork: artClassColor overrides the RGB and keeps the computed alpha
- Artwork: the class-color row is wired up in C.COLOR_FIELDS
- Artwork: the tint reaches every piece, full-color included
- Artwork: class color reaches full-color art too
- Artwork: desaturate and blend mode are resolved into the spec
- Artwork: a custom path takes the tint like anything else
- Artwork.BuildArtSpec: no artwork selected is nil, the cheapest possible answer
- Artwork.BuildArtSpec: an id that no longer exists draws nothing, not an error
- Artwork.BuildArtSpec: Custom with nothing typed yet draws nothing
- Artwork.BuildArtSpec: a zero-sized panel is nil rather than a division by zero
- Artwork.BuildArtSpec: a catalog row with a broken native size draws nothing
- Artwork.BuildArtSpec: a catalog row with NO declared size falls back to the nominal one
- Artwork.BuildArtSpec: a non-table record is nil, not a crash
- Artwork.BuildArtSpec: an unknown fill or layer falls back to the template
- Artwork.BuildArtSpec: the layer resolves to the frame level the renderer must use

### test_label.lua (30)

- Label: every field is in the template, typed, and in the dump order
- Label: OFF and empty by default, so no existing panel changes on upgrade
- Label: class color is one C.COLOR_FIELDS row, declared as the player's
- Label: the face is a LibSharedMedia font, with a fallback name and a fallback path
- Label: Sanitize clamps the size and offsets to the named bounds
- Label: Sanitize snaps junk outline, point and font back to the template
- Label: the text keeps an empty string and folds line breaks to spaces
- Label: the text is held to C.MAX_LABEL_TEXT without cutting a character in half
- Label CLI: labelText takes the rest of the line as its value, no quoting
- Label CLI: the switch, the outline and the point coerce like every other field
- Label CLI: an unknown font is refused naming the live font list
- Label CLI: copy-settings carries the label to another panel
- Compat.FetchFont: no LibSharedMedia draws in the client's own face
- Compat.FetchFont: a name that no longer resolves falls to the fallback face, never nil
- Compat.MediaList: a font list carries no None and no Solid, and always the fallback face
- Label spec: hidden while off, and while on with no text
- Label spec: the outline token maps to the client's flags, NONE to the empty string
- Label spec: justification follows the anchor point
- Label spec: the one-line box is the panel's width less the offset, never below 1
- Label spec: the color resolves through the shared resolver, class color included
- Label paint: a panel with no label builds no label frame
- Label paint: draws the text with its face, size, outline, color and anchor
- Label paint: the label never takes the mouse, so the panel stays click-through
- Label paint: the shadow toggle draws a one-pixel shadow, and off clears it
- Label paint: the label sits on its own rung, above the art and under the unlock overlay
- Label paint: switching it off hides the frame and drops the text
- Label paint: a released frame keeps no label for the next panel to show
- Label paint: a face the client cannot load falls back to its own
- Label paint: a SetFont that answers nothing keeps the picked face
- Label paint: a SetFont that raises falls back instead of breaking the paint

### test_attach.lua (21)

- Attach: every field is in the template, typed, and in the dump order
- Attach: unattached and unpadded by default, so no existing panel moves on upgrade
- Attach: Sanitize clamps the paddings, trims the name and drops one too long
- Attach: the CLI sets a name, 'none' detaches, and a name with a space is refused
- Attach: a panel cannot be attached to itself, nor to a panel attached to it
- Attach: an attached panel is pinned to its target's corners, pushed out by each padding
- Attach: a missing target falls back to the manual geometry and is found on ADDON_LOADED
- Attach: the panel hides with its target and comes back with it
- Attach: a panel shown over its hidden target while unlocked hides again on lock
- Attach: a target resize repaints only a panel whose art or label is sized by it
- Attach: a panel can back another panel, whichever is drawn first
- Attach: a target the client will not anchor to falls back instead of raising
- Attach: a secret visibility or size from the client counts as visible and unmeasured
- Attach: an attached panel refuses the unlock drag, and says why
- Attach: a waiting panel stays draggable while unlocked, and its drop writes the fallback geometry
- Attach: the unlock name says attached, hidden or waiting
- Attach: the picker offers other panels but never the addon's other frames or a loop
- Attach: a pick writes the picked name, from the editor's seam and from /pm
- Attach: the stand-down stops a pick and the target hooks go inert
- Attach: Copy settings carries the paddings but not the target, which is position
- Attach: the editor's attached answer is the render's resolve, not a frame read

### test_database.lua (25)

- Database: InitDB opened both scopes
- Database: InitDB runs the migration runner, so the live DB comes back stamped
- Database.RunMigrations: a v1 SavedVariables file reaches the v1 -> v2 body
- Database: the panel registry is per-profile, not global
- Database: every character starts on the shared 'Default' profile
- Database: a fresh profile ships no panels
- Database: the debug flag is NOT persisted (debug-logging-§5)
- Database: unlock state is NOT persisted
- Database.RunMigrations: is idempotent
- Database: defaults declare schemaVersion 0
- Database.RunMigrations: stamps a version onto an unstamped DB
- Database.RunMigrations: a legacy record in a NON-active stored profile gets its frame name
- Database.RunMigrations: the stamp lands above the declared default
- Database.RunMigrations: upgrades an older DB to the current version
- Database.RunMigrations: v2 stamps a frame name onto every unstamped panel
- Database.RunMigrations: v2 leaves an already-stamped frame name alone
- Database.RunMigrations: survives being called before the DB exists
- Database.MigrationSummary: is a pure, readable line
- Database.InitSummary: names the addon, version, schema, profile and count
- Database.SweepPreviewPanels: removes the marked records and nothing else
- Database.SweepPreviewPanels: is idempotent
- Database.SweepPreviewPanels: survives being called before the DB exists
- Database: InitDB sweeps preview orphans before anything can read the panels
- Database.InitSummary: survives a missing DB
- Database.RunMigrations: v3 moves a stored Ka0s Friz Quadrata TT to Ka0s Ubuntu in every profile, Blizzard's Friz kept

### test_debuglog.lua (52)

- DebugLog.FormatPlain: '<ts> | [<tag>] <msg>' with no color codes
- DebugLog.FormatPlain: a nil tag renders as empty brackets, not 'nil'
- DebugLog.FormatColored: colors the timestamp and the tag
- DebugLog.FormatColored / FormatPlain: the two carry the same content
- DebugLog.Add: appends to the copy buffer
- DebugLog.Clear: empties the buffer
- NS.Debug: is a no-op when logging is off (zero-alloc gate)
- NS.Debug: writes when logging is on
- NS.Debug: formats varargs through the secret-safe stringifier
- NS.Debug: a boolean arg survives (booleans are never secret)
- DebugLog.SetEnabled: flips the session flag and brackets the log
- DebugLog.SetEnabled: the disable line lands AFTER the flag flips off
- DebugLog.SetEnabled: emits no [Init] summary on disable
- DebugLog.SetEnabled: the chat ack is color-coded ON green / OFF red
- DebugLog: the title-bar toggle drives the same seam
- DebugLog: window visibility is independent of the logging flag
- DebugLog.Toggle: alternates window visibility
- NS.Debug: call sites do not restate the gate
- NS.Debug: the ungated call sites still log when logging is on
- NS.Debug: deleting every panel at once is traced, with the count (debug-logging-§8)
- NS.Debug: the ungated call sites stay silent when logging is off
- NS.DebugBuild: does not call its builder when logging is off
- NS.DebugBuild: calls the builder and logs when logging is on
- NS.DebugBuild: passes the builder's arguments through unbound
- bulk log: R:Reset is one [Set] line counting the fields it rewrote
- bulk log: R:CopyFrom is one [Set] line counting the fields it rewrote
- bulk log: R:ResetPositions is one [Set] line counting the position fields it changed
- bulk log: R:Recover is one [Set] line counting the position fields it changed
- bulk log: a reset-all that raises logs one marked line, unmutes and re-raises
- bulk log: a page Defaults that raises logs one marked line, unmutes and re-raises
- bulk log: the global reset is ONE line in total, counting the rows it changed
- bulk log: Profiles' own Reset Profile sweeps the session rows too, in its one line
- bulk log: a profile copy and a profile switch are each worded by their event
- bulk log: an act inside another logs once, the outermost, with the total
- bulk log: the Options page reset is one [Set] line, N the rows it changed
- bulk log: bulkEnd adds nothing when the act was a whole-profile reset
- coverage: a combat-held unlock logs its hold and its flush
- coverage: a hold that ends in a lock or a profile change says where it went
- coverage: a combat exit with nothing held writes nothing
- coverage: the combat edge is logged only when the renderer acts on it
- coverage: a loading screen names itself ahead of the repaint it causes
- coverage: the render summary carries how many panels the ladder left shown
- coverage: a refused panel verb logs the guard's reason
- coverage: the [Init] summary names the optional dependencies
- NS.DebugOnce: one line per distinct key, and a key met while off still logs once on
- NS.DebugOnce: each logging enable re-arms the seen-set
- coverage: a page closure's failure is keyed on the closure, not only the message
- coverage: a /pm panel refusal made before any Registry verb logs its reason
- coverage: a recover that cannot measure the screen says so
- quiet steady state: 100 mouseover ticks with nothing changing write nothing
- quiet steady state: an error the tick swallows is one line, not ten a second
- quiet steady state: a missing texture is one line however often it repaints

### test_library_debug.lua (11)

- library lines: a feature verb refused while disabled is one [Cmd] line, and chat is unchanged
- library lines: an unknown verb is one [Cmd] line
- library lines: a /pm set the parser refuses is one [Cmd] line and no [Set] line
- library lines: /pm get of an unknown path and /pm profile to the current one are one line each
- library lines: a verb that succeeds writes no [Cmd] line
- library lines: each stand-down and stand-up edge is one [Lifecycle] line, with its holds
- library lines: a latch call that fires no edge writes no [Lifecycle] line
- library lines: the settings panel refused in combat is one [Cfg] line
- library lines: NS.DebugOnce is re-armed by a console Clear
- library lines: NS.DebugOnce keys on site and key together
- library lines: the launcher's registration and the Sunn scan land the first time logging is on

### test_debug_trace.lua (21)

- trace: Reset all settings copies and compares nothing while logging is off
- trace: a reset with no snapshot still reports itself landed
- trace: a copy and a reset name their act only while logging is on
- trace: a migration writes its summary only while logging is on
- trace: no debug call turns a value to text before the gate
- trace: the repaint line says why each hidden panel is hidden
- trace: a stood-down repaint says so once
- trace: a panel says whether it is attached to its target, or why it waits
- trace: a rebuild speaks after it has settled, not on each panel's turn
- trace: a panel hidden with its target says so once, however often the target comes and goes
- trace: a target's hide is not blamed for a panel off by its own switch, or unlocked
- trace: with logging off an attached panel's trace reads and builds nothing
- trace: the report says whether an attached panel's target is showing
- trace: missing artwork is named once, by a repaint and never by the report
- trace: a command of this addon typed without what it needs is one [Cmd] line
- trace: a drag on an attached panel logs why it did not move
- trace: a frame pick that is canceled or does not start says so
- trace: no settings page to open, and no panel to delete, each leave a line
- trace: the skin picker says when it is held, shown and closed
- trace: a picker behind another addon's says it is queued
- trace: an unlock and a lock are one line each, and a replayed hold still has its own

### test_diagnostics.lua (22)

- Diagnostics: the report carries the brand and this addon's sections, in order
- Diagnostics: the identity section names the schema, the profile, the switch and the latch
- Diagnostics: stood down, every section still runs and the renderer says it is stood down
- Diagnostics: the master switches and the individually unlocked panels
- Diagnostics: the combat unlock queue is reported and left exactly as it was
- Diagnostics: settings print only where they differ, plus the two always-print rows
- Diagnostics: each panel prints its id, name, frame name and what differs from the template
- Diagnostics: a live frame that drifted from its record is flagged
- Diagnostics: the alpha line compares the live alpha with the mouseover target
- Diagnostics: an anchor beyond the screen edge is flagged off-screen, without moving it
- Diagnostics: media names report how they resolved, and the fallback when they did not
- Diagnostics: artwork prints a custom path verbatim and a vanished catalog id as such
- Diagnostics: frames count active, pooled and orphaned
- Diagnostics: the mouseover ticker reports what it tracks and whether it is running
- Diagnostics: the artwork catalog and the Sunn packs are counted
- Diagnostics: the rejected-events record reads 0 rather than going quiet
- Diagnostics: a raising section costs exactly one line and the report goes on
- Diagnostics: one panel that raises costs one line, and the next panel still prints
- Diagnostics: an over-cap report ends in the truncated line, then the end marker
- Diagnostics: a secret value reads as <secret> and raises nothing
- Diagnostics: running the report writes no setting, moves no frame and repairs nothing
- Diagnostics: /pm debug dump is an ordinary unknown word now, and toggles the window

### test_schema.lua (50)

- Schema.Register: every path resolves against the defaults (architecture-§5)
- Schema: EVERY row declares a group, and a label and a type with it
- Schema: every row has a tooltip
- Schema: paths are unique
- Schema: session-only rows supply their own get and set
- Schema.FindRow: finds a real path and rejects a bogus one
- Schema.Get / Set: round-trip a boolean
- Schema.Set: rejects an unknown path
- Schema.Set: a failing validate blocks the write
- Schema.Set: validates the strata dropdown
- Schema.Set: a session-only row never touches the DB
- Schema: Lock frame is the unlock state un-inverted, and negates in BOTH directions
- Schema.Set: a session-only row reads back through its own get
- Schema.Set: fires onChange
- Schema.Set: a table value is deep-copied, not aliased
- Schema.Default: returns the row's default, deep-copied
- Schema: the defaults match the shipped profile
- Schema: the master switch reaches the renderer
- Schema: a gridSize write still changes where the next drag lands (F-012)
- Schema: the settings message has exactly one sender
- Schema: the numeric rows declare min and max
- Schema: defaultAlpha stays a fraction
- Schema: the General page's tabs are the designed partition, in strip order
- Schema: a group's rows are contiguous, so no tab's heading prints twice
- Schema: the Panels page's tab strip is the designed one, in strip order
- Schema: Master controls is the FIRST tab, and holds exactly the rows it is entitled to
- Schema: no Test mode row — Lock frame is this addon's switch (options-ui-§15)
- Preview: the sample-panel machinery is gone, and only the sweep's marker remains
- Schema: the Master controls rows are the COMPOSER's, not eight literals here
- Schema: no color row is ever disabled by its class-color companion
- Schema seam: a refusal answers the host's own words, and stores nothing
- Schema seam: a write answers exactly true
- Schema seam: a write logs its [Set] line, then runs onChange once
- Schema seam: a raising onChange propagates, and the write has already landed
- Schema seam: a read of an interior path answers the stored table itself
- Schema seam: the library's RestoreDefaults walk over General closes an open debug console
- Schema seam: /pm reset state.debugConsole closes an open debug console
- Schema stub: a host verb's write lands, reacts, and refuses in the host's own words
- Schema stub: Reset All, the page Defaults and a Registry bulk act all complete
- Schema stub: with no LibKa0s at all, the boot check is silent and a write still lands
- Schema stub: SetMany stores every entry in order and runs each onChange
- Schema stub: SetMany is all-or-nothing
- Schema stub: SetMany with opts.act runs inside one bracket
- Schema: the live runtime and the stub answer SetMany identically
- Schema stub: row.normalize replaces the value, and a nil from it refuses
- Schema stub: Get and ApplyDefault forward the instance id
- Schema stub: a writeThrough path is stored without a row; any other row-less path is refused
- Schema seam: the live instance writes a writeThrough path through when Options is absent
- Schema seam: the live seam is the library's instance, and NS.Schema's names answer it
- Schema: the grid-size slider and the write seam share one maximum

### test_slash.lua (81)

- Slash.Register: registers both the short verb and the full-name alias
- Slash.Version: prefers the TOC metadata over the in-code fallback
- Slash.PrintHelp: one row per command, plus a header
- Slash.PrintHelp: no line ends in a colon (slash-commands-§4)
- Slash: no `test` or `preview` verb — `/pm lock` and `/pm unlock` are the switch
- Slash: `/pm lock` and `/pm unlock` write the checkbox's path through the ONE seam (§8)
- Slash.OnSlash: a bare command runs `config` (slash-commands-§4)
- Slash.OnSlash: a whitespace-only command is bare too
- Slash.OnSlash: `help` prints the index
- Slash.OnSlash: dispatches from the COMMANDS table
- Slash.OnSlash: the verb is case-insensitive
- Slash.OnSlash: an unknown verb reports it and prints help
- Slash.BuildListLines: the header, then group headers, then rows
- Slash.BuildListLines: indentation is two spaces for groups, four for rows
- Slash.BuildListLines: lists every schema row exactly once
- Slash.BuildListLines: groups appear in schema DECLARATION order
- Slash.BuildListLines: every group in the schema reaches the listing
- Slash value rendering: a row's fmt still reaches the number
- Slash value rendering: booleans render true/false
- Slash.FormatKV: gold key, white value, no trailing colon
- Slash.CliGet: prints the key = value line
- Slash.CliGet: an unknown path is reported
- Slash.CliGet: with no argument, prints usage
- Slash.CliSet: writes and echoes the STORED value
- Slash.CliSet: coerces booleans from words
- Slash.CliSet: an unreadable boolean is refused, not stored as false (F-023)
- Slash.CliSet: accepts a lower-case dropdown token
- Slash.CliSet: a dropdown token followed by more words is refused, and the token alone takes
- Slash.CliSet: an enum row matches its own values in any case and stores their spelling
- Slash.CliSet: a non-number for a number row is refused
- Slash.CliSet: an out-of-range number CLAMPS to the row's max (LIBKA0S-17)
- Slash.CliReset: restores one setting's default
- Slash.CliResetAll: CONFIRMS first, and never resets on the call itself
- Slash: accepting the reset empties the PROFILE, panels included
- Slash: the reset's blast radius -- every panel, this profile only, session rows swept
- Slash.CliVersion: prints v<version>
- Slash.CliNew: creates a panel and confirms
- Slash.CliNew: with no name, prints usage
- Slash.CliNew: a duplicate is reported as an error
- Slash.CliDelete: removes the panel
- Slash.CliRename: renames and reports both names
- Slash.CliRename: with one word, prints usage
- Slash.BuildPanelLines: an empty registry says so and suggests the next step
- Slash.BuildPanelLines: one row per panel, plus a header
- Slash.BuildPanelLines: a disabled panel is dimmed, not hidden
- Slash.BuildPanelLines: a record with enabled = nil lists as enabled (PM-R-07)
- Slash /pm panels: a report, written to the console with logging off and one chat pointer
- Slash /pm panels: an empty registry is a short answer, said in chat, nothing written
- Slash.CliPanel: with no field, dumps every field in the declared order to the console
- Slash.CliPanel: the report is titled by the panel's own name, not by what was typed
- Slash.CliPanel: a refusal inside the report verb stays in chat and writes nothing
- Slash.CliPanel: with a field, prints just that field
- Slash.CliPanel: with a value, sets it and echoes the stored result
- Slash.CliPanel: the echo reflects clamping, not what was typed
- Slash.CliPanel: sets a color from a string
- Slash.CliPanel: an unknown panel is reported
- Slash.CliPanel: an unknown field lists the valid ones
- Slash.CliPanel deleteall: goes through the confirm popup
- Slash.CliPanel deleteall: the confirm names the active profile, not 'this character' (PM-R-02)
- Slash.CliPanel: a panel genuinely named 'deleteall' is still reachable (F-022)
- Slash.CliRecover: reports when nothing needed moving
- Slash.CliRecover: reports how many it moved
- Slash: every printed line carries the shared cyan tag
- COMMANDS: the table is defined beside its dispatcher
- COMMANDS: every entry is a { name, description, handler } triple
- COMMANDS: names are unique and lower-case
- COMMANDS: the standard's required verbs are present (slash-commands-§3)
- COMMANDS: the descs name the sub-verbs their handlers accept (F-011)
- PrintHelp: the generated rows carry the sub-verbs too
- Slash.CliPanel: fitart is an action in the field slot, and reshapes the panel
- Slash.CliPanel: fitart explains itself when there is nothing to fit to
- Slash.CliPanel: artAutosize is no longer a field anyone can set
- Verbs: /pm enable and /pm disable write the Enable row's own path
- Verbs: they hold no state of their own -- the checkbox drives them too
- Verbs: the acknowledgment is the shared path = value echo, read back from the store
- Verbs: the dispatcher survives the disabled state, so the pair is never one-way
- Disabled: every feature verb refuses on ONE line naming /pm enable
- Disabled: a feature verb does not ACT -- the refusal is instead of the work, not before it
- Disabled: the live verbs are never refused (slash-commands-§2)
- Disabled: the gate is the VERB TABLE's, so the live set is the standard's own
- Disabled: the refusal is the COLLECTION'S line, built by the library (slash-commands-§7)

### test_slash_profile.lua (8)

- COMMANDS: `profile` sits beside the settings verbs, described through NS.L
- COMMANDS: the verb order is pinned, twenty-two verbs
- Profile verb: bare `/pm profile` lists the profiles, current marked, then the hint
- Profile verb: an existing name switches, and the profile handler runs
- Profile verb: the current profile answers 'already', and switches nothing
- Profile verb: an unknown name is refused with the list, and nothing is created
- Profile verb: surrounding quotes are stripped, inner spaces and case kept
- Profile verb: a switch in combat is refused, and the list still answers

### test_panel.lua (53)

- PanelEditor: the editor is its own module (architecture-§3)
- PanelEditor: the bus is wired at registration, not at first paint
- Panel: all four categories survive the peel and still build on OnShow (options-ui-§5)
- Panel.Register: the category is registered EAGERLY at load (options-ui-§1)
- Panel.Register: both subcategories are registered
- Panel.Register: is idempotent
- Panel.Register: a second attempt is made on PLAYER_LOGIN (F-013)
- Panel.Register: the retry is SUBSCRIBED before PLAYER_LOGIN fires (F-013)
- PanelEditor: a slider REACHES an out-of-range value rather than clamping it (F-003)
- Panel: every registered frame carries the framework contract (options-ui-§1)
- Panel: the body is built lazily — each page has an OnShow
- Panel: the Defaults button is NOT created at registration (anti-pattern #42)
- Panel: the pages that want a Defaults button declare the intent and park a callback
- Panel: the header Defaults action and Blizzard's OnDefault reach ONE implementation
- Panel: the landing page is the parent category, not a subcategory
- Panel: the landing page is drawn by the library's BuildLandingPage, logo and commands
- Panel.Open: refuses during combat and does NOT open (options-ui-§2)
- Panel.Open: the combat refusal is gray
- Panel.Open: does NOT defer-and-replay on leaving combat
- Panel.Open: opens out of combat
- Panel.Open: says so when there is no category to open (F-013)
- Panel.Refresh: a hidden page is not refreshed
- Panel.RestoreDefaults: CONFIRMS, because the reset now deletes panels
- Panel: every render context owns its own dropdown registry
- Panel: one page's rebuild does not deregister another page's dropdowns
- Panel: closing dropdowns dispatches on widget TYPE, not on field presence
- Panel: closing an unopened dropdown is a no-op, not an error
- Panel: an unknown widget type is skipped rather than guessed at
- Panel: the tracking registry is emptied between rebuilds
- Panel: deleting from the page rebuilds it exactly once (F-002)
- Panel: renaming from the page rebuilds it exactly once
- Panel: a rejected rename answers no and does not rebuild
- Panel: creating from the page rebuilds once and lands on the NEW panel
- Panel: a refused create answers no and does not rebuild
- Panel: deleting the LAST panel reaches the empty-state branch cleanly
- Panel: the editor's Delete asks first, naming the panel, and deletes nothing (PM-R-05)
- Panel: the editor's Reset asks first, naming the panel, and changes nothing (PM-R-05)
- Panel: accepting a confirm for a panel deleted meanwhile is a no-op (PM-R-05)
- Panel: without StaticPopup the editor's Delete and Reset act at once (headless)
- Panel: a field change on the SELECTED panel refreshes in place and never rebuilds
- Panel: a field change on a DIFFERENT panel neither refreshes nor rebuilds
- Panel: a hidden page is only marked dirty by a field change, never refreshed
- Panel: the deferred repaint actually lands on the next show
- Panel: a profile switch drops the editor's selection
- Panel: a rebuild drops the old refreshers before it releases their widgets
- Panel: the Panels page's Defaults action is confirm-gated
- Panel: the Panels page's Defaults confirm names the active profile (PM-R-02)
- Tagline: the landing page, the TOC Notes and the README say one thing (F-019)
- PanelEditor: the panel dropdowns are ordered by name, not by creation
- Panel scale: defaults to 1, which is the identity
- Panel scale: is clamped to its own bounds, not the artwork's
- Panel scale: reaches the frame, and does not change the stored size
- Panel scale: a junk value falls back rather than reaching SetScale

### test_panels_page.lua (33)

- Panels page: only the active tab's controls are built
- Panels page: the band's block is the library's PageHeader group, asked for as a List
- Panels page: the band's block is shown even when AceGUI hands it back from the pool
- Panels page: a size change re-lays the band's row out
- Panels page: the create box is labeled for the act, not for its contents
- Panels page: Fade unless hovered leads Faded opacity on its line, below Panel opacity
- Panels page: an unknown active tab heals to the first one rather than drawing nothing
- Panels page: creating and picking a panel are ABOVE the strip, in the chrome band
- Panels page: the panel-wide acts are on the General FIRST tab, and the band keeps the picker
- Panels page: the acts follow the picker rather than the panel they were built on
- Panels page: the strip is drawn with ZERO panels, and the empty state is content
- Panels page: the Master controls tab closes on the canonical button pair
- Panels page: the Reset all settings tooltip says it resets this profile, as Profiles -> Reset Profile does
- Options descriptor: resetProfile resets the live db's active profile, exactly once
- Panels page: every color swatch is followed by a 'Use class color' companion
- Panels page: no swatch label carries '(opacity)', class color on or off
- Panels page: every color declares WHOSE class it means, and all five are the player's
- Panels page: the per-panel Unlock tick tracks global, per-panel and deferred unlocks
- Panels page: the geometry sliders are the preview set, and only they
- Panels page: dragging Left padding (px) re-anchors an attached panel live and writes once, on release
- Panels page: a live preview of an unlocked panel keeps its outline and its drag
- Panels page: dragging Width paints the frame live and writes once, on release
- Panels page: a change with no release (the wheel) commits after the debounce
- Panels page: the debounce waits while the button is held, and a repaint does not snap the slider
- Panels page: a non-geometry slider does not preview, and still commits once
- Panels page: a tab clicked back to re-shows its kept body and makes no widget
- Panels page: a re-shown body re-reads every value it shows
- Panels page: a panel change and a structural rebuild let the kept bodies go
- Panels page: the first fill draws the editor a frame after the band
- Panels page: a rebuild before the first fill's frame fills the page once
- Panels page: with no C_Timer.NewTimer the first fill builds the editor at once
- Panels page: a stand-down between the first show and its fill still fills the page
- Panels page: a first fill whose frame lands in combat waits for combat's end

### test_save_boxes.lua (35)

- Panel name: typing, leaving and a page redraw store nothing and keep the text
- Panel name: a tab click away and back keeps the unsaved text
- Panel name: Enter stores the text, and so does the Save button
- Panel name: Escape puts the stored text back and lets go of the keys
- Panel name: unsaved text stays with its panel, and is there when that panel is picked again
- Panel name: a value written elsewhere shows at once, or waits under unsaved text
- Panel name: a profile change drops the unsaved text
- Target frame: typing, leaving and a page redraw store nothing and keep the text
- Target frame: a tab click away and back keeps the unsaved text
- Target frame: Enter stores the text, and so does the Save button
- Target frame: Escape puts the stored text back and lets go of the keys
- Target frame: unsaved text stays with its panel, and is there when that panel is picked again
- Target frame: a value written elsewhere shows at once, or waits under unsaved text
- Target frame: a profile change drops the unsaved text
- Custom texture path: typing, leaving and a page redraw store nothing and keep the text
- Custom texture path: a tab click away and back keeps the unsaved text
- Custom texture path: Enter stores the text, and so does the Save button
- Custom texture path: Escape puts the stored text back and lets go of the keys
- Custom texture path: unsaved text stays with its panel, and is there when that panel is picked again
- Custom texture path: a value written elsewhere shows at once, or waits under unsaved text
- Custom texture path: a profile change drops the unsaved text
- Label text: typing, leaving and a page redraw store nothing and keep the text
- Label text: a tab click away and back keeps the unsaved text
- Label text: Enter stores the text, and so does the Save button
- Label text: Escape puts the stored text back and lets go of the keys
- Label text: unsaved text stays with its panel, and is there when that panel is picked again
- Label text: a value written elsewhere shows at once, or waits under unsaved text
- Label text: a profile change drops the unsaved text
- Panel name: a taken or empty name is refused, said in chat, and stays in the box unsaved
- Target frame: a name that would back the panel with itself is refused and stays unsaved
- Target frame, Custom texture path and Label text: emptied and saved, each stores nothing
- Custom texture path: while another artwork is picked the box is off and saves nothing
- New panel: an add box, which holds unsaved text until it makes the panel and is then empty
- New panel: a taken name is refused and stays unsaved; Escape empties the box
- Save boxes: every EditBox the settings files make is handed to the library's save box

### test_confirm_combat.lua (6)

- Confirm in combat: the editor's Delete and Reset presses are refused and show nothing
- Confirm in combat: accepting the editor's Delete or Reset popup changes nothing
- Confirm in combat: Reset all settings, the header Defaults and the Panels Defaults are refused on the press
- Confirm in combat: a settings-opened Reset all or Delete all popup accepted in combat changes nothing
- Confirm: out of combat each settings control opens its popup marked as a settings opening
- Confirm in combat: /pm resetall and /pm deleteall keep their own rule and still act

### test_profiles.lua (27)

- Registry.CopyFrom: copies appearance across
- Registry.CopyFrom: does NOT copy position
- Registry.CopyFrom: does NOT copy identity
- Registry.CopyFrom: DOES copy size
- Registry.CopyFrom: colors are deep-copied, not shared
- Registry.CopyFrom: edge sets are deep-copied too
- Registry.CopyFrom: refuses to copy from itself
- Registry.CopyFrom: an unknown panel on either side is an error
- Registry.CopyFrom: reports the source's name on success
- Registry.CopyFrom: repaints the target
- Registry.CopyFrom: the copy is sanitized
- Database: profile callbacks are registered
- Database: switching profile re-renders the panels
- Database: an incoming profile is repaired per RECORD, not by re-running migrations
- Database: switching profile sanitizes the incoming records
- Database: a profile switch drops per-panel unlocks rather than reissuing them
- Database: a profile switch drops a queued per-panel unlock but keeps a queued global one
- Database: the profile reload goes through Registry, keeping one sender
- Profiles: swapping frame names across ids creates no second named frame
- Profiles: a switch, a copy and a reset each drop the boxes' unsaved text, before the panels reload
- Panel: the Profiles subcategory is registered
- Panel: Profiles registers AceDB's own options table
- Panel: the Profiles page carries the framework contract like every other
- Panel: the Profiles page has NO Defaults button
- Panel: the Profiles page builds lazily on OnShow
- Panel: the Profiles container is inset to the library's PADDING_X on both edges
- AceDB fake: OnProfileReset fires with (event, db) and no key, as AceDB-3.0 does

### test_skinsetup.lua (16)

- Skin seam: the owner is the folder name, and NS.Skin is its facade
- Skin seam: the read answers the client's default skin before the profile store exists
- Skin seam: the TOC loads the seam after Namespace and before the first file that reads it
- Skin seam: the TOC lists EllesmereUI as an optional dependency
- Skin seam: the skin.* keys default to the client's default skin, as skipRender Appearance rows
- Skin seam: the skin row's values are every registered skin, in the library's order
- Skin seam: /pm set refuses a skin that is not registered and applies one that is
- Skin seam: /pm set reaches an exception, and only its own half
- Skin seam: the write seam stores media's halves, "" for the skin's own
- Skin seam: the Skin tab is the General page's last tab, keyed Appearance
- Skin seam: one tab pick is one effective SetChoice, one repaint and no reload
- Skin seam: the tab's Ignore fonts reaches the library and the profile, one repaint
- Skin seam: another addon's copy to every Ka0s addon repaints PanelMaster once
- Skin seam: a profile switch applies the new profile's skin first, before the panels reload
- Skin seam: a profile reset puts the skin, its exceptions and overrides back to the client's default skin
- Skin seam: a profile's stored exceptions and overrides are applied with its skin

### test_skin_outline.lua (11)

- Skin outline: a fresh profile stores HUD text only, the library's default
- Skin outline: a stored All text stays, with no migration (D-10)
- Skin outline: the reader answers the new default before the store exists
- Skin outline: the schema row offers the library's three modes, in its order
- Skin outline: the write seam stores media.outline, and leaves it alone when it is nil
- Skin outline: another addon's copy reaches the store through WriteChoice
- Skin outline: the row's write applies the mode live
- Skin outline: /pm set takes a known mode and refuses one the library does not know
- Skin outline: the stored mode is applied with the stored pair (load, profile events)
- Skin outline: a profile switch applies the incoming profile's mode
- Skin outline: a profile reset puts the outline back to HUD text only

### test_skin_literals.lua (9)

- Skin literals: the host copy of Ka0s Default equals the library's Ka0s Default
- Skin literals: NS.SkinEscape keeps the bytes of the literal it replaced
- Skin literals: the picker's (disabled) marker is today's gray on Ka0s Default
- Skin literals: the picker's (disabled) marker follows the skin's text.disabled
- Skin literals: the picker's (disabled) marker stays today's gray while the panel is ignored
- Skin literals: the editor tooltips' emphasis is today's yellow on Ka0s Default
- Skin literals: the editor tooltips' emphasis follows gtip.emphasis with the Scope cleared
- Skin literals: the editor tooltips' emphasis stays today's yellow while the panel is ignored
- Skin fonts: an editor heading is the library's Section, so the skin keeps its face

### test_skin_unlock.lua (5)

- Skin unlock: the outline is today's gold on Ka0s Default
- Skin unlock: the outline reads the skin's list.dropLine
- Skin unlock: a skin switch repaints an unlocked panel's outline live
- Skin unlock: the repaint touches unlocked panels only, and never the panel's own colors
- Skin unlock: the label takes the skin's accent text role once, at creation

### test_skin_picker.lua (31)

- Skin picker: the spec names this owner, its seams, the General page's Skin tab, the unlock eye
- Skin picker: an unseen profile shows it; a seen one does not
- Skin picker: it shows once after login, two seconds in, from OnEnterWorld
- Skin picker: the stand-down cancels an unfired login start and gives it back
- Skin picker: in combat a start waits for PLAYER_REGEN_ENABLED, once
- Skin picker: a start held by combat shows a frame after it ends, never in its frame
- Skin picker: a held start is dropped by the stand-down's HideSkinPicker
- Skin picker: never while the addon is switched off
- Skin picker: a new profile and a reset profile show it again
- Skin picker: the player's close marks it seen; this addon's own hide does not
- Skin picker: a profile that has seen it takes a shown picker down, unmarked
- Skin picker: Apply saves the pick through the write seam and marks the picker seen
- Skin picker: a profile event takes a shown picker down before the new profile's skin
- Skin picker: the stand-down takes a shown picker down unseen
- Skin picker preview: shown with the panels locked, it unlocks them through the write seam
- Skin picker preview: the eye locks and unlocks, through the seam each time
- Skin picker preview: the close control locks the panels it unlocked
- Skin picker preview: Escape locks the panels it unlocked
- Skin picker preview: Apply locks the panels it unlocked
- Skin picker preview: Apply to all locks the panels it unlocked
- Skin picker preview: the gear locks the panels it unlocked
- Skin picker preview: the library's HideSkinPicker locks the panels it unlocked
- Skin picker preview: this addon's own hide (stand-down, profile event) locks the panels it unlocked
- Skin picker preview: an eye that locked again leaves the close nothing to undo
- Skin picker preview: panels already unlocked are left alone, and stay unlocked
- Skin picker preview: opened unlocked, locked by the eye, the close unlocks again
- Skin picker preview: a panel unlocked on its own is unlocked again after the close
- Skin picker preview: a profile event forgets the per-panel unlocks the preview found
- Skin picker preview: in combat the eye refuses the unlock rather than queue it
- Skin picker preview: in combat the close still locks what the picker unlocked
- Skin picker preview: a list the close did not use is dropped, not replayed by a later eye

### test_skin_notice.lua (4)

- Skin notice: a combat retry is canceled by the stand-down and never raises the picker
- Skin notice: a profile switch between two disabled profiles takes only the record-only arm
- Skin notice: a combat retry asks again once combat ends, and claims the notice then
- Skin notice: the retry is the library's O.SkinNoticeArm, on this addon's AceTimer

### test_skin_verb.lua (6)

- Skin verb: the row sits right after config, with the library's help words
- Skin verb: /pm skin shows the picker on a profile that has closed it
- Skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's first-run spec
- Skin verb: in combat every call prints the library's gray line and shows nothing
- Skin verb: refused while the addon is disabled, and no picker shows
- Skin verb: without LibKa0s the verb prints the library-absent line

### test_skin_settings.lua (7)

- skin settings: with the panel painted, every editor widget is painted for this owner
- skin settings: Ka0s Default paints the editor like every other skin once the panel is
- skin settings: with the panel ignored (the default) the editor is left stock
- skin settings: a release hands every painted editor widget back stock
- skin settings: the band's picker and create box follow the Scope and a switch in place
- skin settings: the Profiles page paints the tree AceConfigDialog drew, after every Open
- skin settings: degraded, PaintAce and PaintAceTree paint nothing

### test_glyphs.lua (1)

- glyphs: display strings use only characters every shipped skin face draws

### test_launcher.lua (37)

- Launcher: one object is registered with BOTH libraries, under the FOLDER name
- Launcher: the object is type 'launcher' and wears the addon's own icon
- Launcher: the label is the BRAND NAME in plain text, not the Title and not the folder
- Launcher.Register: a second call builds no second button
- Launcher: LEFT-click opens the settings panel and touches nothing else
- Launcher: RIGHT-click opens the options menu, titled with the brand, and not the panel
- Launcher menu: exactly Enabled and Locked, in that order (the ADDONS.md row)
- Launcher menu: the checkboxes read the current state on every open
- Launcher menu: Locked routes to /pm lock|unlock's own handler, both ways
- Launcher menu: Locked drives the SAME state the Lock frame checkbox drives
- Launcher menu: Locked goes through the write seam, so it is traced once and echoed
- Launcher menu: Locked respects the unlock's combat deferral
- Launcher menu: Enabled routes to /pm enable|disable's own handler, both ways
- Launcher menu: while DISABLED, Enabled is live and Locked is grayed and writes nothing
- Launcher: with no context-menu API, RIGHT-click falls back to the settings panel
- Launcher tooltip: enabled and locked, the whole block in the library's order
- Launcher tooltip: the version is the TOC's, through the addon's own version seam
- Launcher tooltip: Locked is read on EVERY show, and the hints stay fixed
- Launcher tooltip: the status values are green for Yes and red for No
- Launcher tooltip: no Test mode line, and nothing of the addon's own
- Launcher tooltip: it still shows while DISABLED, with the same fixed hints
- Launcher: a DISABLED left click opens the panel, prints nothing and writes nothing
- Minimap row: it is a STORED row in the canonical position, not a session flag
- Minimap row: the path reads SHOWN, and the store is LibDBIcon's own key in the GLOBAL store
- Minimap row: get INVERTS, so the label and the stored key disagree on purpose
- Minimap row: set INVERTS and moves the button in the same act
- Minimap row: the write seam inverts on its own, not only through the library
- Minimap row: LibDBIcon holds the very table the row writes, not a copy
- Launcher: /pm get global.minimap.shown answers true while the button shows, and writes land on hide
- Minimap row: a legacy store keeps its setting across the rename, with no migration
- Minimap row: Reset all settings does not un-hide the button
- Minimap row: the General page's Defaults button does not un-hide the button
- Minimap row: Register validates it, rather than exempting it
- Degraded install: no LibDataBroker and no LibDBIcon must not raise
- Degraded install: LibDataBroker alone gets the broker plugin and no button
- Degraded install: no LibKa0s leaves a launcher stub that answers and never raises
- Degraded install: the launcher stub announces nothing at login

### test_launcher_skin_entry.lua (1)

- launcher descriptor passes openSkinPicker, which runs the skin verb

### test_disabled.lua (27)

- Disabled 1: enabled, the addon registers, draws and arms its ticker
- Disabled 3: every registration the addon owns is UNREGISTERED, not gated
- Disabled 4: no timer, ticker or OnUpdate is left armed
- Disabled 5: every frame that was shown is hidden, and stays hidden
- Disabled 5b: an unlocked panel is hidden, stripped and undraggable while stood down (routes A, B, C)
- Disabled 6: firing the events anyway writes nothing, prints nothing, shows nothing
- Next frame: the loading screen's repaint runs once, a frame after the event
- Next frame: a held unlock is replayed a frame after combat ends, and waits out a second pull
- Next frame: the visibility repaint stays in the combat-end frame
- Next frame: the stand-down cancels every start still owed
- Disabled 7: every reserved verb answers, and only FEATURE verbs are refused
- Disabled 7b: a reserved verb this addon never registered answers the SAME in both states
- Disabled 7c: both diagnostics forms reach RunDiagnostics, each once, with no refusal
- Disabled 7d: `/pm profile` answers while disabled, and a switch can bring the addon up
- Disabled 8: left-click opens the panel and writes nothing; the menu grays Locked
- Disabled 9: re-enabling restores the registration set, from state as it is NOW
- Disabled 9b: the boot stand-up leaves the painting to PLAYER_ENTERING_WORLD
- Disabled 10: releasing one hold does not resurrect an addon the other still holds down
- Disabled 10b: the hold keys are the library's exported constants, not local literals
- Disabled 11: a combat-held unlock is dropped by the stand-down, not replayed at a later combat exit
- Disabled 11b: while stood down an unlock applies at once rather than queueing
- Disabled: a profile switch that flips the enable path re-evaluates the latch
- Disabled: `/pm disable` and the checkbox are one write, and the latch is its only reader
- Events: a rejected event name is recorded and the rest still register
- Events: with no C_EventUtils the refused name is still caught and recorded
- Events: the report says 'rejected events (0)' when nothing was refused
- Events: the degraded Core stub's SafeRegisterEvent pcalls and records once

### test_sunnart.lua (53)

- SunnArt: nothing is installed — the adapter is completely silent
- SunnArt: an official pack is discovered through SunnArt's options table
- SunnArt: a community pack is discovered with NO SunnArt addon present
- SunnArt: both kinds of pack are merged into one list
- SunnArt: a theme with no declared section count defaults to 3, as SunnArt does
- SunnArt: a declared section count is honored
- SunnArt: a nonsense section count is clamped rather than trusted
- SunnArt: a multi-section theme yields ONE row -- the whole bar
- SunnArt: no row anywhere points at a single section of a multi-section theme
- SunnArt: a one-section theme yields exactly one row, not a duplicate pair
- SunnArt: the texture path is extensionless and rooted at Interface\Addons
- SunnArt: rows are grouped under a readable pack category
- SunnArt: the order is stable across scans
- SunnArt: injected rows resolve through the normal artwork seam
- SunnArt: Inject is idempotent — a re-scan replaces rather than duplicates
- SunnArt: injection never disturbs the bundled catalog
- SunnArt: an uninstalled pack degrades to drawing nothing, and recovers
- SunnArt: a theme is labeled by its own name, whatever its section count
- SunnArt: the dropdown renders as Sunn -> <Pack>: <Texture>
- Fit: nothing is reshaped until it is asked for
- Fit: there is no artAutosize field left to set
- Fit: the panel takes the artwork's exact pixel size, on BOTH axes
- Fit: a composed bar takes the VIRTUAL bar's size, not one section's
- Fit: an overlap crop is fitted to the VISIBLE art, and lands on a whole pixel
- Fit: a custom path falls back to the nominal square
- Fit: a resized panel returns to the artwork's size when it is pressed again
- Fit: a size set by hand afterwards stays put
- Fit: pressing it twice changes nothing the second time
- Fit: a panel with no artwork is told so rather than reshaped
- Fit: an unknown panel is refused by name
- Fit: the adopted size is clamped like any stored size
- SunnArt: a pack's section count beats a stale entry in the player's saved globals
- SunnArt: a hand-edited SunnCustomPanels is honored, which SunnArt itself never does
- SunnArt: overlap becomes a content crop, not a wider bar
- SunnArt: a theme with no overlap carries no crop at all
- SunnArt: a broken or extreme overlap value cannot crop the art out of existence
- SunnArt: autosize shapes a panel around the visible art, not the transparent band
- SunnArt: the packs manifest loaded and is keyed by unescaped theme paths
- SunnArt: with no Sunn globals at all, an installed pack folder still yields its themes
- SunnArt: a pack that is NOT installed is never offered
- SunnArt: live registration beats the manifest for a theme they both name
- SunnArt: a theme the manifest measured is drawn at its real shape, not the declared 2:1
- SunnArt: an unreadable addon roster does not silently disable a working install
- SunnArt: a theme left in saved variables by an UNINSTALLED pack is not offered
- SunnArt: a hand-edited custom theme naming a missing folder is not offered
- SunnArt: a SunnArt whose every theme is uninstalled offers nothing
- SunnArt: Inject offers only what is installed, across both discovery paths
- Fit: a quarter turn transposes the fitted size
- Fit: the artwork scale multiplies the fitted size
- Fit: scale and rotation compose, and the result is a whole pixel
- Fit: after fitting, STATIC draws the art at exactly the panel's size
- Fit: FIT still shrinks below a scale of 1, and fitting does not spiral
- Fit: a junk rotation or scale fits to what will actually be drawn

### test_libka0s.lua (45)

- LibKa0s: the vendored library registered for real
- LibKa0s: NS.Core is the live Core library, not a stub
- Core seam: NS.Print is the library's printer, not the fallback
- Core seam: NS.Print survived the AceConsole embed and both keys are one object
- Core seam: the rendered line is byte-identical to the printer this replaced
- Core seam: the secret guard survived the swap
- DebugLog seam: the console is the library's instance, not a host re-implementation
- DebugLog seam: the survivors kept their names and their shapes
- DebugLog seam: the frame globals are byte-for-byte the ones this addon shipped
- DebugLog seam: the console's title bar is five marks, at the icon pitch
- DebugLog seam: the library is told the FOLDER name, not just the frame name
- Options seam: the descriptor is told the FOLDER name, so IdList help art can resolve
- Options seam: info is declared, and no page here builds an IdList
- Core seam: MakeCloseButton is wrapped to say which addon folder is asking
- L trap (DebugLog): every rendered console string resolves to prose, not to its own key
- Slash seam: the dispatcher is the library's, not a host re-implementation
- Convergence #2: the landing page and the chat help render the SAME rows
- Convergence #2: settings/Panel.lua no longer carries a second row formatter
- Convergence #1: /pm reset takes a PATH and /pm resetall is the global form
- L trap (Slash): the ONE overridden string lands, and nothing renders as its own key
- Options seam: NS.Helpers IS the library instance, not a wrapper around one
- Options seam: all four pages built, and each is registered with Blizzard
- Options: the General page renders one widget per schema row, by type
- Options: Recover panels is drawn on the Master controls tab, and only there
- Options: a widget's OnValueChanged reaches the addon's single write seam
- Options: a slider commits on release and snaps to the row's step
- Options: the enum row's dropdown is populated from the schema's `values`
- Options ADAPTER: a library-built dropdown lands in this addon's open-dropdown registry
- Options ADAPTER: the scroll frame keeps this addon's dropdown-close hooks
- L trap (Options tripwire): Options reads no descriptor L
- L trap (Core tripwire): Core cannot express the trap
- L trap (matcher): the guard catches every offending spelling, not one
- Bus seam: a mistyped Registry message key raises at the read
- Bus seam: a mistyped Schema message key raises at the read
- Bus seam: with no library the same reads answer nil and do not raise
- L trap: no seam file hands a descriptor this addon's locale table
- L trap: the seam-file list covers every file that calls lib:New
- Options seam: the font preload and the skin picker's warm wait for the idle slot
- Options: a General tab drawn in steps is the tab drawn whole (LibKa0s#160)
- DebugLog seam: a long report fills a step a frame (stepReports)
- DebugLog seam: /pm diagnostics at 40 panels fills a step a frame (LibKa0s#154)
- DebugLog seam: the stand-down stops a report still filling
- Timing: a Panels tab click and a picker change are timed
- Timing: the diagnostics report carries the timing section
- Timing: the long-frame watch runs while logging is on, and only then

### test_libka0s_degraded.lua (17)

- Degraded install: the addon loads with no LibKa0s at all
- Degraded install: the shared cause clause is set on BOTH paths
- Degraded install: the notice is announced exactly ONCE, before the first line
- Degraded install: the console explains itself once and every member still answers
- Degraded install: /pm debug on|off still flips the flag and acknowledges
- Degraded install: both report forms answer with the library-absent line
- Degraded install: the diagnostics report says the library is absent and writes nothing
- Degraded install: the fallback printer renders the same bytes as the library's
- Degraded install: /pm config answers on EVERY invocation, not once
- Degraded install: a bare /pm runs `config`, and falls back to help without one
- Degraded install: /pm disable and /pm enable write through and flip the latch without raising
- Degraded install: /pm unlock and /pm lock print the library-absent line and change nothing
- Degraded install: /pm profile prints the library-absent line and switches nothing
- Degraded install: the help index still lists every verb
- Degraded install: the report verbs print their report in chat, with no pointer
- Degraded install: the schema loses the composed Master controls and Window rows and NOTHING else
- Degraded install: with no Stepper, NS.NewStepper answers nil and work runs at once

### test_surface_parity.lua (9)

- Parity: the Core seam's degraded surface matches the live one
- Parity: the DebugLog seam's degraded surface matches the live one
- Parity: the Launcher seam's degraded surface matches the live one
- Parity: the Slash seam's degraded surface matches the live one
- Parity: the Options seam's degraded surface matches the live one
- Parity: the Schema seam's degraded surface matches the live one, on both levels
- Parity: the Bus seam's degraded surface matches the live one
- Parity: the Lifecycle seam's degraded surface matches the live one
- Parity: the Skin seam's degraded facade answers every name of the library's VOCAB

### test_harness.lua (18)

- Harness: the suite list and tests/test_*.lua agree in both directions
- Harness: the shared kit is present and is reached through tests/_kit
- Harness: wow_mock extends the kit's mock_base rather than replacing it
- Harness: a bus target carries the kit's recorded event half (kit revision 16)
- Harness: NS.addon's timers can be canceled, and the queue counts what ran
- Harness: NS.addon refuses an event the client does not know
- Harness: NS.addon is the kit's AceAddon object, with Printf and UnregisterAllEvents (#50)
- Harness: the runner derives the addon's load list from the TOC
- Harness: the runner derives the vendored library's load list from LibKa0s.xml
- Harness: every module LibKa0s.xml declares is live in the loaded environment
- Mock frame: visibility starts shown and Show/Hide/SetShown flip it
- Mock frame: Hide fires each OnHide hook once, and only from shown
- Mock frame: SetPoint records both overloads and GetPoint hands them back
- Mock frame: a recorded 0 survives and GetScale defaults to 1
- Mock frame: a lowercase or custom key misses through to nil
- Mock frame: child regions are fresh stubs, never the parent
- Mock frame: SetTexture keeps the wrap arguments and SetTexCoord the flat list
- Mock frame: the recorded odds and ends round-trip

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_options_groups.lua (17)

- optionsgroups: the Panels editor types out no canonical block
- optionsgroups: the three blocks are composed through the record-backed arm (#48)
- optionsgroups: the deviation register carries no options-ui-§16 row
- optionsgroups: the Background and border tab draws its canonical blocks control by control (#48)
- optionsgroups: the Background and border blocks follow a write made elsewhere (#48)
- optionsgroups: the Accent bar tab draws its canonical blocks control by control (#48)
- optionsgroups: the Accent bar blocks follow a write made elsewhere (#48)
- optionsgroups: the editor's tune tables carry no tooltip, only structure
- optionsgroups: every composed block opts out of the skin's companions (owner U-23)
- optionsgroups: the Background and border tab draws no Use the skin's row (owner U-23)
- optionsgroups: the Accent bar tab draws no Use the skin's row (owner U-23)
- optionsgroups: a new panel record stores no FromSkin field (owner U-23)
- optionsgroups: the descriptor passes getLSM, so LSMValues and the font preload work
- optionsgroups: every panel media field has a preview picker
- optionsgroups: a media row the library draws is tracked, so a scroll closes its list
- optionsgroups: the addon loads no second media widget library
- optionsgroups: the hand-drawn media picker is the library's public CreateMediaPicker

### test_settings_guard.lua (2)

- Settings guard: every stored profile path keeps its default, type and range
- Settings guard: every panel record field keeps its template default

### test_settings_layout.lua (19)

- Layout: the Panels page's tabs draw their designed lines and headings
- Layout: every editor heading is the library's Section, drawn into the editor, never the page scroll
- Layout: the Panels strip is six tabs, General first and no Opacity and fade
- Layout: General's acts line sits a subsection gap below the Visibility block
- Layout: the band's create box is labeled New panel and says where new panels start
- Layout: the General tab's reworded labels and tooltips
- Layout: the copy tooltip's exclusions are exactly what Registry.CopyFrom skips
- Layout: the Size and position, Accent bar, Artwork and Visibility tooltips
- Layout: every hand-drawn Panels row states its default, and what it needs last
- Layout: a Panels row that does nothing right now is gray, and comes back with what it needs
- Layout: the paddings are gray while not attached, the size and position rows while attached
- Layout: the two anchor rows write one point each, and the panel hangs from both
- Layout: Moving panels pairs each switch with what it governs
- Layout: the Moving panels and New panels rows state their unit and their default
- Layout: each New panels default says where panels are made
- Layout: Master controls carries the composer's words, this addon's only as notes
- Layout: Lock frame shows the exact options-ui-§15 lockIsPreview tooltip
- Layout: Reset position names the panels, and the header Defaults says what Reset all says
- Layout: Recover panels leads the Master controls tab's buttons, above the resets

### test_register.lua (1)

- every deviation id the register cites is assigned by a bundle in docs/audits/

### test_docs.lua (1)

- docs/smoke-tests.md carries a non-English-client section

### test_lintconfig.lua (4)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lintconfig: every inline luacheck ignore names the code it answers

### test_sample_names.lua (3)

- Sample names: the matcher flags a person or realm literal and passes prose
- Sample names: no Sample/Mock person literal lives outside tests/, libs/ and frozen docs
- Sample names: the library publishes the surfaces a future sample would read

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (10)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: the unlock outline changes
- skin switch: the unlock outline changes with the Scope ignored
- skin switch: the unlock name label changes
- skin switch: the unlock name label changes with the Scope ignored
- skin switch: the panel picker's (disabled) marker changes
- skin switch: an editor tooltip's emphasis changes
- skin switch: the band's create box changes
- skin switch: an editor heading changes

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

## Totals

| Suite | Cases |
|-------|------:|
| test_util.lua | 37 |
| test_compat.lua | 16 |
| test_constants.lua | 20 |
| test_mediasetup.lua | 10 |
| test_envsetup.lua | 4 |
| test_registry.lua | 54 |
| test_panel_schema.lua | 21 |
| test_canvas.lua | 44 |
| test_unlock.lua | 33 |
| test_fade.lua | 19 |
| test_layers.lua | 21 |
| test_media.lua | 94 |
| test_accent.lua | 65 |
| test_artwork.lua | 50 |
| test_artwork_geometry.lua | 52 |
| test_label.lua | 30 |
| test_attach.lua | 21 |
| test_database.lua | 25 |
| test_debuglog.lua | 52 |
| test_library_debug.lua | 11 |
| test_debug_trace.lua | 21 |
| test_diagnostics.lua | 22 |
| test_schema.lua | 50 |
| test_slash.lua | 81 |
| test_slash_profile.lua | 8 |
| test_panel.lua | 53 |
| test_panels_page.lua | 33 |
| test_save_boxes.lua | 35 |
| test_confirm_combat.lua | 6 |
| test_profiles.lua | 27 |
| test_skinsetup.lua | 16 |
| test_skin_outline.lua | 11 |
| test_skin_literals.lua | 9 |
| test_skin_unlock.lua | 5 |
| test_skin_picker.lua | 31 |
| test_skin_notice.lua | 4 |
| test_skin_verb.lua | 6 |
| test_skin_settings.lua | 7 |
| test_glyphs.lua | 1 |
| test_launcher.lua | 37 |
| test_launcher_skin_entry.lua | 1 |
| test_disabled.lua | 27 |
| test_sunnart.lua | 53 |
| test_libka0s.lua | 45 |
| test_libka0s_degraded.lua | 17 |
| test_surface_parity.lua | 9 |
| test_harness.lua | 18 |
| test_prose.lua | 16 |
| test_vendor_sync.lua | 3 |
| test_layout_cap.lua | 13 |
| test_options_groups.lua | 17 |
| test_settings_guard.lua | 2 |
| test_settings_layout.lua | 19 |
| test_register.lua | 1 |
| test_docs.lua | 1 |
| test_lintconfig.lua | 4 |
| test_sample_names.lua | 3 |
| test_eol.lua | 2 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 10 |
| test_client_globals.lua | 3 |
| test_foreverdb_loads.lua | 3 |
| test_toc_paths.lua | 2 |
| Skipped | 1 |
| **Total** | **1431** |
