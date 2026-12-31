# Settings panel

The Blizzard-canvas options UI: the four pages, what each covers, and the two widget workarounds
that keep AceGUI usable inside a canvas.

Blizzard `Settings.RegisterCanvasLayoutCategory` + raw AceGUI (`options-ui`). A parent category and
three subcategories:

- **Ka0s Panel Master** (parent) — logo, tagline, the generated slash-command list. One of the
  **two** pages `options-ui-§13` exempts from the strip, and it is exempt because the host draws it
  outside the flow engine: it declares no `group` and names no sections, so there is nothing for a
  strip to be a strip of.
- **General** — the schema rows, in a two-column grid under a five-tab strip, the last tab the
  library's **Skin** tab.
- **Panels** — create, edit and delete the panels themselves; the editor sits under a six-tab
  strip whose **General** first tab carries everything that acts on the panel as a whole, with the
  picker and the create box on the one row of band **above** it.
- **Profiles** — AceDBOptions' own options table, rendered by AceConfigDialog into a container
  parented to our canvas. The other exempt page, and for the same reason rather than a different
  one: AceConfigDialog draws it whole and it never reaches the flow engine.

## What each page covers

The page-granularity summary, moved here out of the README when documentation-§1 made that section
prose (standard v2.41.0). Open the pages with `/pm config`, or find **Ka0s Panel Master** in the
game's own Settings ▸ AddOns list.

| Page | Covers |
|---|---|
| Ka0s Panel Master | The landing page — the logo, one line on what the addon does, and the same slash-command list `/pm help` prints. Drawn by LibKa0s-Options' `O.BuildLandingPage`, which hides the logo when AceGUI recycles its frame. |
| General | Every addon-wide setting, under five tabs: **Master controls**, **Moving panels**, **New panels**, **Window** and **Skin**. |
| Panels | The panels themselves — make one and choose which to edit from the band at the top, then rename, copy, reset, delete and style the selected one under six tabs: **General** (with a **Visibility** block for its opacity and mouseover fade), **Size and position**, **Background and border**, **Accent bar**, **Artwork** and **Label**. |
| Profiles | Ace's standard profile management: create, switch between, copy and reset profiles, or bind one per character, class, realm or faction. |

**General** carries these, a tab at a time:

| Tab | Setting | What it does |
|---|---|---|
| Master controls | Enable Ka0s Panel Master | Master switch. Off **stands the addon down** (`slash-commands-§7`): every panel hidden, every event and message unregistered, the mouseover ticker stopped. No panel is deleted, and the slash commands and this page keep working. The tooltip is the library's sentence plus a one-sentence note saying so. |
| Master controls | General visibility | When your panels are drawn at all: always, only in combat, only out of combat, or never. |
| Master controls | Master scale | Magnifies every panel at once. It multiplies each panel's own **Panel scale**, and its tooltip's note says so. |
| Master controls | Master opacity | Fades every panel at once. It multiplies each panel's own **Panel opacity**, and its tooltip's note says so. |
| Master controls | Lock frame | Ticked (the default) means locked. Unticking gives every panel a drag handle and a name label, which is this addon's test mode, so the tooltip is the library's `lockIsPreview` sentence (`options-ui-§15`). Its note adds that it is session-only, so a reload locks every panel again, and that combat locks them for the fight and unlocks them when it ends. **Reset all settings** (or **Profiles → Reset Profile**, the same act) locks them too. |
| Master controls | Debug console | Show the debug window. Resets when you reload, and **Reset all settings** (or **Profiles → Reset Profile**) closes it. |
| Master controls | Minimap button | Show this addon's button on the minimap. Unlike the two rows above it, this one is **remembered** — a button you hide stays hidden across a reload, across a profile switch, and across **both** resets on this page — the **Defaults** button in the header and **Reset all settings** below. Where the button sits is a per-installation display preference, like the angle you dragged it to, and no reset touches either (`launcher-§3`). Untick it and the button goes at once, and it comes back at the angle you left it. The button itself is drawn by `LibKa0s-Launcher-1.0` (`launcher-§2`, standard v2.67.0): **left-click opens this settings page**, in either state; **right-click opens the options menu**, whose entries here are **Enabled** (the *Enable Ka0s Panel Master* row above, through `/pm enable` / `disable`'s handler) and **Locked** (the *Lock frame* row, through `/pm lock` / `unlock`'s handler) — no *Test mode* (unlocking is the preview) and no *Show window* (no primary window) — then **Open settings** and **Open skin selector** (the picker `/pm skin` shows). While the addon is disabled, **Locked** and **Open skin selector** are grayed with the note *enable the addon first*. Hovering shows the status tooltip (`launcher-§1`), disabled included: `Ka0s Panel Master  v<version>`, **Enabled** and **Locked** (Yes/No, green/red), `Left-click: Open settings` and `Right-click: Options menu`. |
| Master controls | Recover panels | A button under the tab rather than a setting, on its own row above the two resets: brings any panel whose anchor has ended up beyond a screen edge back into view. Unlike **Reset position** below it, panels that are on screen stay where they are. The same thing `/pm recover` does. |
| Master controls | Reset position | A button under the tab rather than a setting: puts every panel back in the middle of the screen. Sizes, colors and artwork are left alone. Its tooltip is the composer's `resetPositionTooltip`: *"Move every panel back to the middle of the screen."* |
| Master controls | Reset all settings | The other button: resets this profile to the addon's defaults — settings **and** panels. It asks first. The same thing `/pm resetall`, the header **Defaults** button and **Profiles → Reset Profile** do, and its tooltip says so: *"Reset the current profile to its defaults — the same thing Profiles -> Reset Profile does. Your other profiles are not affected."* |
| Moving panels | Show names while unlocked | Print each panel's name across it while unlocked. Beside it on the same line, because both set how an unlocked panel looks. |
| Moving panels | Unlock outline thickness (px) | How thick the gold outline around an unlocked panel is, in pixels. Raise it if you are hunting for a small panel on a busy screen. |
| Moving panels | Snap to grid | Round a dragged panel's position to the grid size beside it. |
| Moving panels | Grid size (px) | The grid a dragged panel snaps to, in pixels. Grayed while **Snap to grid** is off. |
| New panels | Default width (px), Default height (px) | The size new panels start at. Existing panels are not touched. |
| New panels | Default frame strata | The layer new panels start in. Its tooltip is the library's `O.StrataTooltip(C.STRATA)`, after the row's own sentences, so it says what `DIALOG` and above cover (`frame-layering-§1`). |
| New panels | Default opacity | How see-through new panels start out, as a percent. |
| Window | Fade windows and displays, Fade-in duration (s), Fade-out duration (s) | The library's three rows (`O.FadeRows`, LibKa0s v1.134.0, LibKa0s#98) at `settings.fade`, `settings.fadeIn` and `settings.fadeOut`: every panel fades in when it shows (General visibility, the master switch, its own Enabled tick, unlocking) and out when it hides, and so do the debug console and the skin picker (in only). On by default, 0.2 s each way; the sliders run 0 to 1 s in 0.05 s steps, 0 is no fade, and both are grayed while the fade is off. The words are the library's. A deleted panel goes at once, never with a fade. |
| Window | Tool window scale | The library's fourth row (`O.FadeRows{ toolScale = { windows, masterScale } }`, LibKa0s#167, #179) at `settings.toolScale`, 0.5 to 2, step 0.05, default 1. Scales the debug console, copy and skin picker windows; separate from Master scale. A change resizes the open ones at once, each around its own center. Its tooltip is the library's, composed from the windows `settings/Schema.lua`'s `TOOL_SCALE` names: "Scales this addon's debug console, copy and skin picker windows. Separate from Master scale." |
| Skin | Skin source, the skins, Font and texture, the Scope, Copy to every Ka0s addon… | The library's Skin tab (`O.AppearanceTab`), drawn for this addon's skin owner: where the look comes from (the Ka0s skins or EllesmereUI), which of the nine Ka0s skins, a font and a texture over the skin's default (each with its reset button), the **Font outline** (All text, HUD text only, the default, or Off), **Ignore settings panel** (on for a new profile) and **Ignore fonts**, and the copy to every other loaded Ka0s addon that uses skins. It changes the settings pages (while the panel is not ignored), the debug console and the unlock overlay, never the panels themselves. |

Every **Moving panels** tooltip carries the same sentence, because the switch those rows depend on is
a fixed element of another tab (`options-ui-§15`): *"These only matter while panels are unlocked:
untick Lock frame on the General page > Master controls, or tick Unlock this panel on Panels >
General."* Every **New panels** tooltip carries *"Panels are made on the Panels page."*. After it
comes the default (*"Default: 4 px."*, `options-ui-§32`), and last of all what the row needs (*"Needs
Snap to grid."*). The
Panels page's **New panel** box and **Reset panel…** button point back: *"New panels start at the
size, layer and opacity set on the General page > New panels."* Location strings are written
`<Page> > <Tab>` with an ASCII `>`, and say *the General page* because the Panels page has a General
tab (`options-ui-§21`).

**The Skin tab is the library's** (skinning-§3). `settings/Panel.lua` builds its entry once with
`O.AppearanceTab({ owner, get = NS.SkinChoice, set = NS.WriteSkinChoice })` and hands it to
`O.RenderTabbedSchema` as a host tab; its key, `Appearance`, is the group of the eight `skipRender`
`skin.*` rows (`settings/Schema.lua`), so it takes that group's place on the strip, **last**, since
there is no Keybindings tab here. The same call passes `untabbedSkipRender`, which keeps the hidden,
all-`skipRender` `panel.*` rows' group from drawing an empty **Panel** tab. The first-run skin
picker's gear opens this tab (`page = "general"`, `tab = "Appearance"`).

**What the skin paints on these pages.** The landing, General and Profiles chrome and every widget
acquired through the Options proxy are the library's to paint. Three sets are acquired past it, so
this addon paints them: the Panels editor's AceGUI rows (both editor files acquire through one
`acquire()` that calls `NS.SkinPaintAce`), the page band's **Panel** picker and **New panel** box,
which are kept for the session and so repainted in place on `NS.Skin.OnLooksChanged` (or handed
back stock when the Scope ignores the panel), and the Profiles tree, which `NS.SkinPaintAceTree`
paints after every `AceConfigDialog:Open`. The picker's *(disabled)* marker reads `text.disabled`
and the editor tooltips' highlighted words `gtip.emphasis`, both through `NS.SkinPanelEscape`, and an
editor heading sets its font through `O.LabelFont`, which keeps the skin's face. While **Ignore
settings panel** is on, the default, none of it is painted, and the two keep Ka0s Default's gray and
yellow. The media pickers' pull-outs paint with the skin as well. The color picker window and the
confirmation popups stay stock under every skin.

On **Profiles**, everyone starts on the shared **Default** profile, and switching profiles redraws
your panels immediately.

On **Panels**, type a name in the box at the top and press Enter (or click **Save** inside the box), then pick any
panel from the **Panel** picker beside it to edit it. One panel is shown at a time, so the page stays
the same size whether you have two panels or twenty. The controls, in full:

| Control | What it does |
|---|---|
| New panel (the band) | A **save box** (below) that is empty again once the panel is made: type a name and press Enter, or click Save. The panel starts at the size, layer and opacity set on **the General page > New panels**. |
| Enable this panel | Draw this panel at all. |
| Unlock this panel | Give **just this panel** a drag handle, without unlocking the rest. |
| Reset panel… | Put the panel back to how a new one starts (the **General page > New panels** defaults). Its name and frame name are kept, so anything anchored to it stays anchored. It asks first, naming the panel: *Reset the panel "<name>" to how a new panel starts? Its size, position, textures and colors are lost; its name is kept.* |
| Delete panel… | Remove the panel. It asks first, naming the panel: *Delete the panel "<name>"? This cannot be undone.* |
| Panel name | Rename the panel. A save box: Enter or Save applies, and a taken or empty name is refused and stays in the box. Its tooltip shows the frame name other addons can anchor to — renaming does not change it. |
| Copy settings from panel | Copy everything from another panel except its name and its position (anchor and offsets): size and scale, layer, visibility, opacity and fade, background, border, accent bar, artwork, label, and whether it is enabled. The *Target frame* is not copied, because it places the panel; its four paddings are. This panel stays where it is. |
| Panel visibility | When this panel is shown: **Always**, **Only in combat** or **Only out of combat**, under the *General* tab's **Visibility** heading. It works together with **General visibility** on the General page, which still applies to every panel, so a panel shows only when both allow it. An unlocked panel shows either way. Copied by *Copy settings from panel*. |
| Panel opacity | How visible the whole panel is: background, border, accent bars and artwork together, under the *General* tab's **Visibility** heading. Multiplies with the opacity in each color, and **Master opacity** on the General page > Master controls multiplies it in turn. |
| Fade unless hovered | Keep the panel faded until your cursor is over it. Leads its line, because it is what makes the three rows after it do anything. |
| Faded opacity | How visible it is the rest of the time. 0% hides it completely. Needs *Fade unless hovered*, and is gray without it. |
| Hover fade-in duration (seconds), Hover fade-out duration (seconds) | How long the panel takes to fade in once the cursor is over it, and out once it leaves: 0 to 1, starting at 0.15 and 0.3. 0 is at once. Named *Hover* so they do not read as **Window**'s two durations, which time a panel showing and hiding altogether. Need *Fade unless hovered*. |
| Target frame | The global name of a frame for the panel to sit behind (#13). While that frame exists the panel is pinned to its corners, follows it when it moves or resizes, and hides while it is hidden. A save box: Enter or Save applies; emptying the box and saving detaches. A frame that does not exist yet (its addon not loaded, or a typo) leaves the panel on its own size and position, and it looks again whenever an addon loads. A panel cannot be attached to itself or to a panel attached to it. Same field as `/pm panel <name> attachTo <frame>` (`none` detaches). |
| Pick a frame | Starts the LibKa0s frame picker: point at a frame and left-click it; right-click or Escape cancels. It picks the nearest *named* frame. Another panel is pickable only while unlocked (a locked panel never takes the mouse). Refused in combat. Same as `/pm panel <name> pickframe`. |
| Detach | Clears *Target frame*. Disabled while there is nothing to detach. While unlocked, an attached panel shows its outline and its name followed by its state, *(attached to <frame>)*, *(attached to <frame>, which is hidden)* or *(waiting for <frame>)*, and it cannot be dragged (a waiting panel can). One whose target is hidden shows while unlocked and hides again on lock. |
| Left / Right / Top / Bottom padding | How far that side of the panel reaches past the target's same side, -256 to 256, in the panel's own scaled units: positive is a margin, negative pulls the side in. They preview live while dragged. |
| Width, Height | The panel's size, under the *Size and position* tab's **Size** heading. Disabled while the panel is attached. |
| Anchor point, Screen anchor point | The two points a panel hangs from, side by side under **Position**, above the offsets measured from them. **Anchor point** is the point of the panel (`point`), **Screen anchor point** the point of the screen it is pinned to (`relPoint`). Both start at CENTER, and dragging a panel writes both. Until 2026-12-31 there was one row, named for the screen's point and writing the panel's own; the screen's point could be set only from chat. |
| X offset, Y offset | Where the panel sits, in pixels, measured from the screen anchor point. |
| Frame strata | Which layer the panel sits in, beside **Frame level** under the **Layer** heading. Its tooltip is the library's `O.StrataTooltip(C.STRATA)`: the tiers, and what `DIALOG` and above cover (confirmation popups, the debug console, the Settings window) and what `FULLSCREEN_DIALOG` and `TOOLTIP` cover (dropdowns and tooltips). |
| Frame level | Orders panels that share a frame strata, 0 to 100: a higher level draws entirely in front of a lower one (*Panel levels are strided* in [data-flow.md](data-flow.md)). Strata decides first. Panels on the same strata **and** level can **interleave**: parts of one may show through the other, because both get the same base and their rungs alternate. Give overlapping panels different levels. Same field as `/pm panel <name> level <n>`. |
| Panel scale | Magnifies the whole panel — its size, its border, its accent bars and its artwork — as one piece, the way the game's own UI scale does. Not the same as changing Width and Height: those resize the panel and leave the border and bars at the thickness you set. Width and Height keep showing the numbers you typed; what changes is how big they turn out on screen. A scaled panel is anchored in its own scaled units, so it also shifts relative to its anchor — nudge the offsets afterwards if it matters. **Master scale** on the General page > Master controls multiplies it. |
| Background texture | Any background texture LibSharedMedia knows about, or **None** for no fill. |
| Background color / Use class color | The fill color, or your class color. Its opacity controls the fill alone. |
| Border style | Any border style LibSharedMedia knows about, or **None** for no border. |
| Border thickness (px) | Thickness. Starts at 0 — the accent bar defines the edge instead. |
| Border color / Use class color | The border color, or your class color. The opacity you set applies either way. |
| Border offset (px) | How far the border sits from the panel's edge. Positive pushes it out, negative pulls it in. |
| Enable accent bar | Draw a thin strip along the panel's edges. **On** by default. It leads the tab with no heading of its own, and its tooltip says that everything below on the tab applies only while it is ticked. While it is off, everything below is gray. |
| Bar texture | Any status-bar texture LibSharedMedia knows about. |
| Bar opacity | How solid the bar's own fill is, as a percent, on top of the opacity in the bar color. |
| Bar color / Use class color | The bar color. Class color is **on** by default. |
| Bar thickness (px) | How thick the bar is. |
| Bar offset (px) | How far the bar sits from the panel. 0 sits flush (the default), positive detaches it, negative overlaps the panel. |
| Edges | Which edges get a bar — Top, Bottom, Left, Right, in any combination. Left and right bars turn the texture a quarter turn, so a bar reads the same way round whichever edge it is on. |
| Border style, Border thickness (px), Border color / Use class color, Border offset (px) (under the *Accent bar* tab's **Border** heading) | The bar's own outline, with the same four controls the panel's border has. Defaults to a 1px black hairline. |
| Enable label | Draw a line of text inside the panel ([#2](https://github.com/tusharsaxena/PanelMaster/issues/2)). **Off** by default. It leads the *Label* tab with no heading, like *Enable accent bar*; nothing draws while the text below is empty. While it is off, everything below is gray. |
| Label text | The words, one line. Text wider than the panel is cut short with an ellipsis rather than wrapped. A save box: Enter or Save applies. Held to 128 characters; a line break becomes a space, and spaces at either end are dropped. |
| Font, Font size, Font color / Use class color, Font flags, Font shadow (under the *Label* tab's **Font** heading) | The canonical font block, composed by `O.FontGroup` with `fromSkin = false`: any LibSharedMedia font (a font that is no longer installed draws in the game's standard face), 6 to 48 points, the color or your class color, None / Outline / Thick outline (Outline by default), and a one-pixel black drop shadow. |
| Label anchor point | Which of the nine points of the panel the label is pinned to. The label's own matching point goes there, and the text justifies toward that edge. |
| Label X offset (px), Label Y offset (px) | Nudge the label from its anchor point, -512 to 512. |
| Artwork | Which piece, under the *Artwork* tab's **Image** heading: **None** (the default), one of the bundled pieces, a Sunn theme you have installed, or **Custom path…** for your own file. While it is None, everything below on the tab is gray. |
| Custom texture path | The texture to draw when **Custom path…** is picked. A save box, off while any other artwork is picked. Switching to a bundled piece and back keeps what you typed. |
| Fit to artwork | A button beside the custom texture path box that resizes the panel to the art's exact pixel size, taking scale and rotation into account: a bundled piece gives 1024×1024, or 512×512 at scale 0.5, and a three-section Sunn bar turned 90° gives 256×1536. With no artwork, or art that is not installed, it says so and changes nothing. Same as `/pm panel <name> fitart`. |
| Fill | **Native size** draws the art at its authored pixel size; **Stretch** fills the panel exactly and ignores scale; **Fill (crop)** covers the panel and crops the overflow; **Fit (contain)**, the default, fits the whole image inside the panel; **Tile** repeats it across the panel. |
| Artwork scale | 0.1 to 4. On **Fill (crop)** it zooms the crop; **Stretch** ignores it, so it is gray there. |
| Artwork anchor point, Artwork X offset (px), Artwork Y offset (px) | Where the art sits in the panel: the point of the artwork pinned to the same point of the panel, and a nudge from it. Only **Native size** and **Fit (contain)** use them; the other fills cover the panel, so there is nothing to move and the three are gray. |
| Draw layer | **Behind background**, **Above background** (the default), or **Above border and accent**. |
| Rotation, Flip horizontal, Flip vertical | Quarter turns and a horizontal and vertical mirror. The flips apply first, then the rotation. |
| Artwork opacity | How solid the art is, as a percent, on top of the panel's own opacity. |
| Blend mode | **Normal** paints over the panel and obeys the image's transparency. **Glow** adds the art's light instead: it can only brighten, and reads as a lit emblem over a dark panel. |
| Artwork color / Use class color | Tints the art. The white-on-black pieces get their color from the tint. |
| Desaturate | Drains the art to grayscale before the tint, so tinting full-color art gives a clean version of your color instead of mud. Off by default. |
| Defaults (the page's own button, not the editor's) | On the **Panels** page this means *delete every panel* — your settings are left alone. It asks first, and nothing goes until you say yes. |

**Two opacities, and they do different things.** Each color carries its own opacity, which affects
only what that color paints — so you can have a see-through fill inside a solid border. **Panel
opacity** is on top of that and fades the whole panel at once, and it is the level a mouseover panel
fades *up* to. Every opacity slider on the two pages reads as a percent; the stored value, and what
`/pm` prints and takes, stays 0 to 1.

**What a tooltip says, and when a row is gray** (`options-ui-§21`, `§32`; `docs/settings/2026-12-30/`).
A row's tooltip says what the row changes, then its default, then one closing sentence when it has one:
*"Needs Enable accent bar."*, or *"Multiplied by Master scale on the General page > Master controls."*. A
row that nothing reads right now is gray and keeps its value: the paddings while the panel is not
attached (and the size, anchor and offset rows while it is), **Faded opacity** and the two hover
fade durations while **Fade unless hovered** is off, the Accent bar and Label tabs below their switch, and the Artwork tab below an empty
**Artwork** or, for the scale and the placement, under a fill that ignores them. Both live in
`settings/PanelEditorWords.lua`: `E.RowTooltip` reads the default from `C.PANEL_TEMPLATE`, so a changed
default changes its sentence, and `E.UNREAD` holds the questions the tabs gray by. The composed blocks
say theirs through the composer's `defaults` and `needs`. A swatch is never grayed by its class-color
companion (`options-ui-§17`), only with its whole tab. A color has no default sentence.

## The tab strip

Both of this addon's own pages are **tabbed** (`options-ui-§13`). A tab is pinned in the page's
chrome band, above the scroll, and only the active tab's controls are built — so a page is one
subject at a time rather than a column you scroll.

The two pages get there by different routes, because their content is not the same kind of thing:

- **General** is schema-driven, so `H.RenderTabbedSchema` does the work: it partitions
  `settings/Schema.lua`'s rows by `group`, **in declaration order**, and draws one tab per distinct
  group. The array's order *is* the strip's order, and a group's rows must stay contiguous.
- **Panels** is bespoke — a panel is a registry record, not a row with a path — so there is nothing
  for `RenderTabbedSchema` to partition. `settings/PanelEditor.lua` draws the strip directly with
  `H.TabStrip` over its own ordered `EDITOR_TABS` list, and dispatches on `ctx.activeTab` to one
  section builder per tab.

**Nothing that acts on the panel as a whole is in the scroll, and only one row of it is in the
band.** Creating a panel and choosing which one to edit are the band's two controls, in a single
`H.PageHeader` block; naming it, copying another's look onto it and the four acts — Enable this
panel, Unlock this panel, Reset panel…, Delete panel… — are the strip's **`General` first tab** (`options-ui-§14`). Every one of them
applies to the panel whole rather than to one aspect of it, and a page-wide control drawn under a
*subject* tab reads as belonging to that tab and vanishes the moment the player clicks another —
which is exactly why `General` has to be **first**: the tab the page opens on is where the player
already is. The shape both arrangements replace is the original one, where *Create* and *Edit* were
untabbed sections at the top of the scroll.

A page draws **at most one** such block, so the picker goes **inside** it and no `H.PageBanner` is
drawn separately: `PageHeader` and `PageBanner` release the same ledger and reserve the same band,
and two blocks would push the page down twice. The block is not boxed either — the band already has
its own divider and the content panel's top edge below it.

The block is built **once**, on the page's first `OnShow`, and no rebuild releases it. The create box
is the reason: `Registry:New` broadcasts before it returns, so the rebuild lands while the user's own
callback is still on the stack, and releasing the box would hand the widget they are typing into back
to AceGUI's pool. Everything beside it is refreshed **in place** — `SetList` and `SetValue` on the
widget already there — which is the same scalar path every other control on the page takes.

**The block is the library's (OptionsHeader minor 2, LibKa0s v1.130.0).** The band asks
`H.PageHeader` for `layout = "List"`, and the library hands the builder an AceGUI `SimpleGroup` it
parents to the band frame and anchors to both sides, shows explicitly, gives the band's width,
re-flows on `OnSizeChanged` and lays out after the builder. Each of those used to be this file's,
and each answered a bug: AceGUI's pool hands a released group back **hidden**, and a group parented
by hand is no container's child for a layout to show, so the band once kept its height and divider
and lost the **Panel** picker and the **New panel** box; and AceGUI's `List` layout reads
`content.width`, which a `SimpleGroup` starts at 300, so a band built before the settings canvas had
a width laid its row out at 300 pixels until a size hook passed the real width on. The library's
group hook sets `content.width` and lays out on every size change. It releases the group one render
late, at the page's next `PageHeader`; this band is built once a session, so that release never
comes while the create box's callback is on the stack, which is the condition G-36 set for this
addon's adoption. `tests/test_panels_page.lua` holds the group, its `Show` under a hidden pooled
`Create`, and the re-layout on a size change.

| Page | Tabs | Rows per tab |
|---|---|---|
| General | **Master controls**, **Moving panels**, **New panels**, **Window**, **Skin** | 7, 4, 4, 4, 8 — 27 schema rows; the Window tab's 4 are composed by `O.FadeRows`, and the Skin tab's 8 are `skipRender` and drawn by the library's tab |
| Panels | **General**, **Size and position**, **Background and border**, **Accent bar**, **Artwork**, **Label** | 12, 16, 6, 11, 16, 10 — bespoke controls, not schema rows. `General` carries the six page-wide acts and the **Visibility** controls, and is **first**, which is what `options-ui-§14` requires of the escape it grants (standard v2.40.0); the chrome band keeps the picker and the create box, one row. |
| Profiles | none | AceDBOptions' own page |

A **color** is one control in those counts even though it emits two widgets (the swatch and its
*Use class color* companion), and the accent bar's **Edges** is one control holding four checkboxes.

### The Master controls tab

The General page's **first** tab, named exactly that, and it is **composed** rather than declared
(`options-ui-§15`): `settings/Schema.lua` calls `LibKa0s-Options-1.0`'s `MasterControls` and splices
what it returns at the head of the row array. The set, the order, the labels and the ranges are the
library's, so nine addons cannot drift into nine versions of the same tab.

| | |
|---|---|
| Enable Ka0s Panel Master | General visibility |
| Master scale | Master opacity |
| Lock frame | Debug console |
| Minimap button | |
| *Recover panels* | |
| *Reset position* | *Reset all settings* |

*Recover panels* is the composer's `leadButton`, this addon's one act on the tab: a framed addon's
lead takes a row of its own **above** the reset pair, which the composer never splits. It moved here
from the old *Editing* tab, so both "where did my panel go?" acts sit together on the tab a lost
player opens first, and its tooltip says how it differs from the confirm-free *Reset position*:
*"Unlike Reset position below, panels that are on screen stay where they are."*

The last row is the group's closing **button pair**, drawn by the `afterGroup` hook the composer
returns beside the rows. The group name *is* the hook's key, so `settings/Panel.lua` reads it off
the composed rows rather than writing the literal out again — a key that disagreed would detach the
hook silently and the tab would simply have no buttons.

Four of these are new, and each is honored by drawing code rather than merely declared:

- **General visibility** — `Always` / `Only in combat` / `Only out of combat` / `Never`, honored in
  `Canvas.VisibilityShows` and folded into `spec.shown`. There was no *show only in combat* boolean
  here to migrate: the addon never shipped one, so `always` is both the default and what every
  existing profile already meant.
- **Master scale** and **Master opacity** — addon-wide **multipliers** over each panel's own scale and
  opacity, applied in `Canvas.BuildSpec`. They are deliberately not the same settings as the
  per-panel ones on the Panels page: the editor's sliders keep showing what the player typed for
  that panel, and these two move all of them together. Both ship at 1, the identity.
- **Reset position** — `Registry:ResetPositions`, which puts every panel's anchor back where a new
  one starts and reports how many moved. The **anchor only**: a button labeled *Reset position* that
  also reset an evening's worth of sizing would be doing something its own label did not warn about.

**Lock frame** is the old *Unlock panels* switch, moved here and **un-inverted**. It stays
session-only — unlocking is an editing mode, not a preference, and a player who unlocks, drags a
panel and reloads comes back to a locked UI, which is what this addon has always done. There is no
stored value behind it, so the sense change is not a migration; the negation is pinned in both
directions in `tests/test_schema.lua`.

**There is no Test mode row.** Unlocking already shows every panel, disabled ones included, with
its gold outline and name, so the unlocked view *is* this addon's test mode. `options-ui-§15`
(standard v2.49.0) exempts an addon like that from a second switch: *Lock frame* is the switch, and
`/pm unlock` / `/pm lock` are its verbs. `settings/Schema.lua` therefore hands the composer no
`testModePath`, and passes `lockIsPreview = true` instead, so *Lock frame* carries the library's one
tooltip for that case.

**The words on this tab are the composer's** (`options-ui-§15`, anti-pattern #106). `wire()` binds
each composed row's get, set and onChange and writes no label or tooltip. This addon's own words
reach the tab only as `notes` (one sentence after the canonical tooltip, on *Enable*, *Master scale*,
*Master opacity* and *Lock frame*, where the canonical text leaves out what this addon does) and
`resetPositionTooltip`. *General visibility* and *Debug console* take the canonical words alone.
`tests/test_settings_layout.lua` holds all three. The three sample panels older builds put up went with it; a profile saved
mid-preview is still cleaned at load (`NS:SweepPreviewPanels`).

**Reset all settings** is `options-ui-§12`'s global reset, verbatim and confirm-gated, and it is the
same entry point the header **Defaults** button and `/pm resetall` already share — `Sl:ConfirmResetAll`.
Its tooltip is the library's. The Options descriptor's `resetProfile` and `profilesPage` pick the
wording (LibKa0s-Options minor 18): *"Reset the current profile to its defaults — the same thing
Profiles -> Reset Profile does. Your other profiles are not affected."* The reset itself is still
`Sl:DoResetAll`. The library's other reader of `resetProfile`, `O.RestoreAllDefaults`, is never
called here.

The reset also sweeps the **session-only rows** (`options-ui-§12` restores them row by row). AceDB
never stores **Lock frame** or **Debug console**, so `db:ResetProfile()` alone cannot reach them;
the `OnProfileReset` handler in `core/Database.lua` drives every `sessionOnly` row to its default
through its own `set` (the runtime's `ApplyDefault`), inside a bulk bracket. The sweep lives in the
handler, not in `Sl:DoResetAll`, because the handler is where **both** resets arrive: this button
and **Profiles → Reset Profile**, which calls `db:ResetProfile()` directly. The rule makes them the
same act, so neither sweeps more than the other, and the tooltip's *"the same thing Profiles ->
Reset Profile does"* stays true. The panels relock — per-panel and held unlocks go with them — and
the console closes. The rows are found by their flag, so a session-only row added later is swept
with no change to either reset. Nothing is written to the DB, each reset still logs its one
`[Set] reset profile …` line, and Reset all still publishes exactly one `PanelsChanged` (the
profile reload's). `tests/test_slash.lua`'s *blast radius* case pins Reset all, and
`tests/test_debuglog.lua`'s *Profiles' own Reset Profile sweeps the session rows too* pins the
Profiles page's path.
Deleting every panel stays the separate, separately-confirmed act it was, on the Panels page's own
Defaults button behind `KA0S_PANELMASTER_DELETEALL`.

**A settings confirmation is refused in combat** (`options-ui-§2`, anti-pattern #132, LibKa0s v1.130.0).
Each of the four popups sits at `DIALOG`, above the page's combat cover, so it could be accepted
after a pull starts. Every settings-page opening asks the library's `O.RefuseInCombat` twice, on
the press and at the top of `OnAccept`, through `NS.Slash.RefusedInCombat` (`settings/Slash.lua`):
the editor's **Delete panel…** and **Reset panel…** (`delete panel`, `reset panel`), the Panels page
**Defaults** (`delete panels`), and **Reset all settings** and the header **Defaults** (`reset
profile`). The library prints its one gray notice per combat and writes the `Cfg` line; this addon
adds no sentence. `/pm resetall` and `/pm panel deleteall` open the same two shared popups but keep the
verb's own rule, so those popups refuse on accept only when the opener passed
`NS.Slash.FROM_SETTINGS` as their `data`. `tests/test_confirm_combat.lua` pins all of it.

### Subsection headings

All six of the Panels page's tabs cover more than one subject, and each says where one stops and
the next starts (`options-ui-§7`). Each heading is the library's `O.Section`, drawn into the
editor's own container through its `parent` option (OptionsWidgets minor 48, LibKa0s v1.130.0), so a
rebuild still releases the editor alone: the library's `Heading`, its height and font, its 6 px
spacer under the heading and, above every heading but a tab's first, its 10 px gap
(`tests/test_settings_layout.lua`'s *every editor heading is the library's Section* case):

| Tab | Headings |
|---|---|
| General | **Panel**, **Visibility**, then the acts unheaded |
| Size and position | **Attach to a frame**, **Size**, **Position**, **Layer** |
| Background and border | **Background**, **Border** |
| Accent bar | *Enable accent bar* unheaded, then **Edges**, **Fill**, **Border** |
| Artwork | **Image**, **Layout**, **Orientation**, **Color and blending** |
| Label | *Enable label* unheaded, then **Text**, **Font**, **Position** |

What sits under each, line by line:

- **General.** *Panel*: [Panel name][Copy settings from panel] / [Enable this panel][Unlock this
  panel]. *Visibility*: [Panel visibility][Panel opacity], then [Fade unless hovered][Faded opacity] /
  [Hover fade-in duration (seconds)][Hover fade-out duration (seconds)].
  Then [Reset panel…][Delete panel…] with no heading (`options-ui-§7`, *No heading over an act*),
  set off from *Visibility* by the same gap that sits above a heading, so the acts do not read as
  part of it. *Panel* is the band picker's own noun; the identity block cannot sit unheaded,
  because only a single leading master switch may.
- **Size and position.** *Attach to a frame* (#13) first, because while the panel is attached it
  decides everything below: *Target frame* full width, then [Pick a frame][Detach], a status line
  (attached, waiting for the frame, or not attached), then [Left padding][Right padding] / [Top
  padding][Bottom padding], gray while the panel is not attached. While it is attached, Width, Height,
  the two anchor points and the two offsets are disabled: they are kept, untouched, as what draws the panel once it is detached or
  its target goes missing. *Size*: [Width][Height], then *Panel scale* full width directly below the
  two it is contrasted with. *Position*: [Anchor point][Screen anchor point], then [X
  offset][Y offset] — the two points the panel hangs from first, then the nudge from them. *Layer*: [Frame strata][Frame level] on one
  line, because they are one subject.
- **Accent bar.** *Enable accent bar* leads the tab with no heading: it is the one master switch
  everything below depends on, which `options-ui-§7` lets sit above the first subsection. *Edges*
  comes next, because "is there a bar, and along which edges" is the first decision; then *Fill* (the
  composed bar group, unchanged inside) and *Border* (the composed border group). No heading restates
  the tab's own *Accent bar* stem, which is why the old *Bar* heading went.
- **Artwork.** *Image*: the art picker, then [Custom texture path][Fit to artwork]. *Layout*:
  [Fill][Artwork scale] / [Artwork anchor point][Draw layer] / [Artwork X offset][Artwork Y offset] — the
  sizing pair together, the anchor point directly above the offsets it anchors, and the draw layer (a
  stacking choice) with the placement. *Orientation*: *Rotation* alone, then [Flip horizontal][Flip
  vertical] — the flips apply before the turn. *Color and blending*: [Artwork opacity][Blend mode] /
  [Artwork color][Use class color] / *Desaturate*, under the color it pre-conditions. It was
  *Appearance*, which named nothing on a tab that is all appearance.
- **Label.** *Enable label* leads unheaded, as *Enable accent bar* does. *Text*: *Label text* full
  width. *Font*: the composed font block, [Font][Font size] / [Font color][Use class color] / [Font
  flags][Font shadow], under the library's labels.
  *Position*: *Label anchor point* alone, then [Label X offset][Label Y offset]. Drawn by
  `settings/PanelEditorLabel.lua` with `settings/PanelEditorTabs.lua`'s makers.

The **Edges** one replaces a hand-rolled gold `|cffffd100Edges|r` Label that stood in for a heading,
which is anti-pattern #71. The *Background and border* merge is not undone by the rule — it is
argued for above, and what the rule adds is the pair of headings inside it.

The border and bar blocks are **composed** (`options-ui-§16`): `O.BorderGroup` for the panel's border
and again for the accent bar's own border, `O.BarGroup` for the accent bar, each with `spec.bind`
over the panel record ([#48](https://github.com/tusharsaxena/PanelMaster/issues/48)). So each carries
the canonical row set and order: **Border style**, **Border thickness (px)**, **Border color**, **Use
class color**, and then this addon's own **Border offset (px)** *after* them rather than among them; **Bar
texture**, **Bar opacity**, **Bar color**, **Use class color**, then bar thickness and bar offset.
**Bar opacity** is a stored field of its own (`accentAlpha`) multiplied into the bar color's alpha.
The panel-wide opacity could not stand in for it, because that one fades background, border and bars
together.

The label's **Font** block is composed the same way, by `O.FontGroup` with `fromSkin = false`
([#2](https://github.com/tusharsaxena/PanelMaster/issues/2)): **Font**, **Font size**, **Font
color**, **Use class color**, **Font flags** and **Font shadow**. Its tune swaps the composer's
flags list for the label's own three outline tokens (`C.LABEL_OUTLINES`: `NONE`, `OUTLINE`,
`THICKOUTLINE`), because the composer's list carries Monochrome, which the batch ruled out, and stores
the client's empty string for "none", which nobody can type at the CLI. There is no label opacity row:
the label is a child of the panel, so the color's alpha and the panel's opacity decide it.

The panel **background** is not a bar group and takes no opacity row of its own: a group over a
background takes the swatch and its companion, and the alpha in the swatch plus the panel-wide
opacity are already the two controls that decide how solid the fill is.

**How the page composes blocks it cannot put in a schema.** A panel is a registry record with no
`path`, so these rows are not settings. The composers take a `bind` in place of a path: the
record-backed arm LibKa0s v1.31.0 added for this page (OptionsCompose minor 4, read by OptionsWidgets
minor 15). One bind serves all four blocks (the two borders, the bar and the label's font). It reads the live record by id, writes through
`NS.Registry:Set` like every other control on the page, and converts colors between the record's
`{ r, g, b, a }` arrays and the named keys the library's codec reads. The rows are drawn two to a line
with `O.RenderField` into the editor's own rows and never enter `NS.Schema.Schema`, so the CLI keeps
reaching these fields through `/pm panel <name> set`.

Composed rows are plain tables, and the page retunes them before drawing so a player sees what the
typed-out blocks showed: the media lists from `NS.Compat.MediaList` (with this addon's `None` and
`Solid`, in that order) and the Constants ranges (a border here reaches 32 px, not the composer's 16).
**Bar opacity** reads as the composer's percent, like every opacity on the page. The retune is **structural only**
(`values`, `min`, `max`, `isPercent`); this page's tooltips reach each block through the composer's
`tooltips`, keyed by canonical leaf (`options-ui-§16`), and a case in `tests/test_options_groups.lua`
holds that no tune table carries a `tooltip`. Each block also passes `defaults` from
`C.PANEL_TEMPLATE`, because the library ends a composed row's tooltip with its default (LibKa0s v1.148.0,
LibKa0s#168) and the composer's own are the skin's, not what a new panel opens on. Two things follow the
library rather than the old code, because no row field can express them. A composed swatch keeps its
label while its companion is ticked instead of gaining a gray `(opacity)` suffix; its tooltip already
says the alpha still applies, in `O.CLASS_COLOR_NOTE`'s words. And a live color drag commits through
the library's 50 ms throttle. The two swatches still drawn by hand, **Background color** and
**Artwork color**, follow the composed ones: no swatch on the page carries the suffix (owner's
decision, 2026-09-12), and every swatch's tooltip says the opacity still applies.

**The editor's sliders write once per gesture, and the geometry ones preview live** ([#5](https://github.com/tusharsaxena/PanelMaster/issues/5)). `numberField` in `settings/PanelEditorTabs.lua` never writes from `OnValueChanged`, which fires on every step of a drag. For the five fields in `E.PREVIEW_FIELDS` (**Width**, **Height**, **Panel scale**, **X offset** and **Y offset**) each step paints the panel frame alone through `NS.Canvas:Preview`: a shallow copy of the record with the one field replaced (repaired by `Registry.SanitizeField`), drawn through `Canvas.BuildSpec` like any render, so the border, accent bars and artwork follow the previewed size. Nothing is stored and nothing goes on the bus. The release (`OnMouseUp`, which the edit box's Enter also fires) commits once: one `NS.Registry:Set` and one `MSG.PANEL`. A change with no release, a mouse-wheel nudge, is committed by a debounce `C.EDITOR_COMMIT_DELAY` (0.3 s) after the last change; before #5 a wheel change moved the slider and never reached the record. The debounce re-arms rather than commits while the left button is down, so a drag held still mid-gesture is not split into two writes. While a value is pending, the slider's `MSG.PANEL` refresher leaves it alone, so a repaint from elsewhere cannot snap it back under the cursor. A refused write sends no message, so the commit repaints the frame from the record itself. The other sliders (Frame level, Panel opacity, the artwork's) keep the same one-write rule but show their change on release. AceGUI has no cancel gesture, so a preview has no revert path: the next render of the panel from any path draws the stored record.

The library-less stub in `settings/OptionsSetup.lua` answers `BorderGroup`, `BarGroup` and `FontGroup`
with an empty row list, so a degraded install draws none of the four blocks rather than raising, which is
`options-ui-§1`'s ruling for composed content. `tests/test_options_groups.lua` holds the result: no
hand-written block on the page, the three composer calls in `PanelEditorTabs.lua` bound, no `options-ui-§16` row in
`ARCHITECTURE.md` ▸ *Documented deviations*, and a control-by-control characterization of what the
composed blocks draw and write.
The **General** page has no color, font, border or bar row at all, so `§16` does not engage there.

The class-color intent `options-ui-§17` requires per control is declared in `C.COLOR_CLASS_SOURCE`,
one entry per color. The four composed swatches also carry it on their rows (`classColor = { source =
C.COLOR_CLASS_SOURCE.<field> }`, stamped as `classColorSource`); the two hand-drawn ones have no row, so
the map is their only declaration. All six entries are
`"player"` — a panel is chrome and tracks no unit — and the map is what an audit reads.

Counts come from `settings/Schema.lua` and `settings/PanelEditorTabs.lua`, and are pinned by the
partition cases in `tests/test_schema.lua` — which are written out as the *designed* table rather
than derived from the schema, because an expectation derived from the schema agrees with any
arrangement of rows, including one where a row has drifted into the wrong tab.

Names that changed with the strip, all for the same rule — a tab is named for its subject, not for
its drawer:

- **New Panel Defaults → New panels.** Every row on it already says "Default".
- **Background + Border → Background and border.** Two subsections of two and four controls; the
  fill and the edge are two halves of one question, and a two-control tab is not a subject.
- **Editing → Moving panels** (item 020). Every row on it matters only while panels are unlocked
  and being dragged, and *Editing* also described the whole Panels page, where a player edits a
  panel.
- **Position and size → Size and position** (item 020), size first, the order its three headings
  run in and the name every such tab in the collection uses.
- **Visibility → Opacity and fade.** Its three controls are two opacity sliders and a mouseover
  switch. The old name promised the where/when rules of a visibility engine this addon has not got.
  The tab has since been folded into *General* (next item).
- **Opacity and fade → General › Visibility** (`docs/settings-rework/2026-12-09/`). `options-ui-§21`
  (*Shared family names*) puts per-instance visibility and fade under a *Visibility* subsection on
  the instance's General tab. That name is right as a **subsection** heading, because the
  *Visibility* family is the collection's word for "is this shown, and how strongly", and it sits
  beside *Enable this panel*, which answers the same question. The strip went from six tabs to five.
  The tab state is session-only, so a session left on the old tab heals to *General*, where the
  rows now are. No stored path moved.

  Since 2026-12-31 the switch **leads the row it governs**: [Fade unless hovered][Faded opacity], with
  the slider gray while the switch is off, and *Panel visibility* and *Panel opacity*, which apply
  either way, on the line above (`docs/settings/2026-12-30/`, D-7). Before that the two sliders shared a row with the switch
  alone below them, so the switch came after a row that did nothing until it was ticked.

**Unlock panels** left the Editing (now *Moving panels*) tab in the settings-revamp pass and is `Lock frame` on Master
controls now. The four rows it used to lead still only mean anything while the panels are unlocked,
which was the argument for putting it there — what changed is that the canonical set is not a menu
to take the convenient half of.

Profiles is the **one** place `AceConfigDialog` is used. `anti-patterns` forbids it for content and
carves out Profiles explicitly, and the carve-out earns itself: AceDBOptions returns a complete,
correct table for create / switch / copy / reset / delete plus the per-character, class, realm and
faction scopes, and a hand-rolled AceGUI equivalent would be a large pile of code whose only
distinguishing feature would be its own bugs. It has no Defaults button — the page already carries
its own destructive controls, and a second "reset" meaning something else would be a trap. Both libs
are `OptionalDeps`, so their absence means no Profiles page rather than a broken one.

Switching profile swaps `db.profile` wholesale, so `core/Database.lua` registers AceDB's
`OnProfileChanged` / `OnProfileCopied` / `OnProfileReset` callbacks and delegates to
`Registry:ReloadProfile` — in the registry rather than the database so `PanelsChanged` keeps exactly
one sender. Without it the previous profile's panels would simply stay on screen. The same handler
then calls `NS.Panel:Refresh()`, so an open General page re-reads its values in place
(`options-ui-§11`); only a `/pm profile` switch from chat can reach that page open, and `P:Refresh`
skips a hidden one ([profiles.md](profiles.md)). Each event is
logged once, by its own handler: `[Set] reset profile '<name>' to defaults (N rows)`,
`[Set] copied profile '<src>' → '<dst>'`, or the `[Profile] switched to …` trace
(`debug-logging-§10`; `docs/debug.md` has the table).

The reload does **not** re-run migrations, and `core/Database.lua` says why: the schema stamp lives
in `db.global`, which is account-wide and already written by `InitDB` before any switch can happen,
so a second call could only be a no-op — and the v1 → v2 step already walked every stored profile at
init, the inactive ones included. What a profile arriving later needs is the per-record repair, and
the reload re-sanitizes every record it finds — an imported profile may predate the current build,
or have been copied from one that did.

**It also drops every session table keyed by panel id, before it sanitizes or broadcasts.** Ids are
allocated per profile (`nextID` lives in `db.profile` and a fresh profile starts at 1), so an id held
across a switch is not stale-but-harmless — it is a live reference to a *different* panel. Three
things hold one: `NS.State.unlockedPanels`, `NS.Unlock`'s deferred
`pendingPanels` (via `Unlock:ForgetPending`), and the Panels editor's own selection (via
`PanelEditor:ForgetSelection`). The global unlock flag is deliberately kept: it is a mode the user
put the screen in, not a claim about any particular panel.

The Panels page shows **one** panel's editor at a time, chosen from a dropdown. Stacking every
panel's editor grew past a screen at three panels and past a scrollbar's usefulness at ten, and
rebuilding all of them on every create or delete is exactly the O(N) teardown `options-ui-§11`
exists to prevent.

**The page's five text boxes are save boxes** (`options-ui-§36`, LibKa0s v1.151.0): **New panel**,
**Panel name**, **Target frame**, **Custom texture path** and **Label text**. Each is an AceGUI EditBox
this addon makes and hands to the library's `O.SaveBox`, which stores the text only on Enter or the
**Save** button inside the box's right end and always shows whether it is stored: an orange edge and a
lit **Save** while it is not, a green edge for two seconds after a save, then a check mark and **Saved**.
Escape puts the stored text back.

- **Unsaved text stays with its panel.** The four editor boxes go through `saveBox(ctx, rec, widget,
  field)` in `settings/PanelEditor.lua`, whose draft key names the panel's id and the field. So a tab
  click, another panel picked, a rebuild or the window closing keeps the text, and it never shows on
  another panel. `/reload` ends it, and so does a profile switch, copy or reset (`core/Database.lua`).
- **A write from elsewhere never wipes it.** The box's refresher hands the same opts back to the
  library, which moves only the stored text the box compares with. Nothing here calls `SetText` on one.
- **A refusal stays in the box, not saved.** `pageAction.saveText` and `pageAction.create` print the
  reason and answer false. A refused rename or target used to put the old value back over the text.
- **New panel is an add box** (`add = true`): nothing is stored to compare with, and it is empty again
  once the panel is made.

No schema row of this addon draws a text box, so the library's own text rows do not appear here.
`tests/test_save_boxes.lua` drives all five on the built page.

There is deliberately **no heading naming the selected panel** above the editor: the picker in the
band already shows which panel is selected, so a heading repeating it was a third band of chrome
between choosing a panel and editing it. The picker carries a **label** now (`Panel`), which it did
not when it sat under an *Edit* section heading that said what it was for; in the band there is no
heading above it, and an unlabeled dropdown beside a labeled edit box reads as a control that lost
its caption. The `LABEL_ROW_H` spacer that compensated the unlabeled control went with the heading.

**Zero panels is a state of the page, not a different page.** The strip is drawn first and always,
and the empty state is a line of content underneath it. It used to be the other way round — the band
was released and the strip taken down when the registry was empty — which is the conditional
no-strip state `options-ui-§13` forbids, and which is no longer survivable anyway: the only control
that can make a panel now lives in that band.

### One row of band, and a `General` first tab

The band above the strip is **one row** of two controls, and both stay put on every tab:

| Row | Controls |
|---|---|
| 1 | **Panel** (the picker), **New panel** |

Everything else that acts on the panel whole is the strip's first tab, **General**, with the
panel's **Visibility** block between the toggles and the acts:

| Row | Controls |
|---|---|
| heading | **Panel** |
| 1 | **Panel name**, **Copy settings from panel** |
| 2 | **Enable this panel**, **Unlock this panel** |
| heading | **Visibility** |
| 3 | **Panel visibility**, **Panel opacity** |
| 4 | **Fade unless hovered**, **Faded opacity** |
| 5 | **Hover fade-in duration (seconds)**, **Hover fade-out duration (seconds)** |
| 6 | **Reset panel…**, **Delete panel…** (no heading) |

**That tab existed, was deleted, and is back — and the standard moved first both times.** Under the
v2.38.0 wording of `options-ui-§14`, every control applying to all of a page's tabs had to sit above
the strip, so the six acts went into the band and the tab went with them. The deletion was correct
against the rule; the rule was wrong about a page this size. Six acts stacked into the band made a
second page above the page, pushing the strip and everything under it down for controls a player
touches once a session, and the four bare ones ended up quarter-width — reported from the game as
hard to parse, and it was. Standard v2.40.0 bounds the band at **one row** carrying the identity
controls and lets a page's remaining page-wide acts move to a first tab named `General`, on the
condition that carries the whole argument: a page-wide control under a tab is hidden, and a
page-wide control on the tab the page *opens* on is simply where the player already is.

**A pair per row is the point of the move rather than a detail of it.** Three rows of two is the
shape every other row on this page uses; four acts sharing one band row is what made them
quarter-width. `LibKa0s-Options-1.0` still names this exact set at `O.PageHeader` — *creating the
thing the page edits, choosing which one is being edited, and the acts that apply to it whole
(enable, unlock, copy, reset, delete) are all page-wide* — and the split here is between the first
two, which stay in the band, and the rest, which do not.

**The name box travels with the acts.** Leaving it in the band would put the create box and the
rename box in two different places and leave `General` a five-control tab; it belongs with them on
the merits as well, since a panel's name is its identity and is what the picker in the band
displays. The frame name stays on the name box's **tooltip** rather than becoming a second label: it
is reference information you need once, when wiring something else up to this panel.

**The acts are rebuilt per selection, which is why the band's re-pointing machinery is gone.** While
they lived in the chrome band they were built ONCE for the session, so every callback had to resolve
the record fresh through `currentRecord()`, a `refreshHeaderActs` pass had to push every value back
in place on each rebuild, and the rename box needed a `dressNameBox` guard against being overwritten
while the user was mid-edit — machinery nothing else on this page needed. On the `General` tab they
are built against the `rec` the editor already holds, so acting on the right panel is true by
construction, so `refreshHeaderActs` and the `dressNameBox` guard were deleted rather than moved.
`currentRecord()` survives — in `settings/PanelEditor.lua`, called from `buildPanelsPage` — because the page
rebuilder still needs it; it is the two band-only helpers that went. **Enable this panel** keeps a refresher, and it is
the only one that needs one: `/pm panel <name> enabled false`, a Reset and a CopyFrom all broadcast
`PanelChanged` without rebuilding, so the checkbox has to follow.

With no panel selected the acts are **absent rather than disabled**, which is the opposite of what
the band did and is correct for a tab: there is no record for them to act on, and the empty state is
what the editor draws in their place. The band keeps the picker and the create box in every state,
including an empty registry — releasing them would take the only control that can make a panel off
the screen at the moment the player needs it most. The picker is **disabled rather than removed**
when there is nothing to pick, so it does not take its label with it and leave a hole in the band.

`Registry:CopyFrom` copies every field except `id`, `name`, `frameName`, the four geometry fields
(`point`, `relPoint`, `x`, `y`) and `attachTo`, which is position too: two panels attached to one frame
would land on top of each other. The *Copy settings from panel* tooltip names the name and the position. Position is
excluded because the point of copying is to make a panel *match* another while staying where it is —
copying position too would land the two exactly on top of each other. Size **is** copied: matching
dimensions is usually what was wanted, and unlike position it cannot make a panel disappear. Values
are deep-copied, or the two panels would share a color array and editing one would change the other.

*Reset panel…* and *Delete panel…* are the `General` tab's last row, below the **Visibility** block, because the
two irreversible acts belong together and because "am I done with this panel" is not a question
about how it looks. A Delete parked at the foot of a long scrolling form is one the user only
reaches after scrolling past everything they might have wanted to change instead — and a Delete
under one of the five *subject* tabs is one they have to go looking for.
`Registry:Reset` restores the whole record from the template plus the profile's
New-Panel-Defaults — the same path `Registry:New` takes, so "reset" and "make a new one" cannot
drift — keeping only `id`, `name` and `frameName`, so external anchors stay attached.

The editor emits a sequence of full-width **rows** into a `List`-layout `SimpleGroup` rather than
pouring every widget into one `Flow`. A single Flow reflows controls of differing heights into
whatever gaps it can find, so a checkbox rides up beside a slider's label and two unrelated settings
share a line — which is what made the first version look cluttered. Explicit rows and three named gap
sizes (`EDITOR_TOP_GAP` > `EDITOR_HEADING_GAP` > `EDITOR_ROW_GAP`) mean the spacing itself carries
the structure; `EDITOR_HEADING_GAP` is now the gap above General's unheaded acts line alone, the same
10 px the library's `O.Section` draws above a heading. **The `General` tab is built the same way and for the same reason**: six explicit
`Flow` rows of two, not one Flow with twelve children in it — the bare checkboxes and buttons would
otherwise ride up beside the labels above them. The band's single row sits in a `List` group, the
one `O.PageHeader{ layout = "List" }` hands the builder, which re-lays it out when the canvas width
arrives.

That container was a **titleless `InlineGroup`**, and the box is what changed rather than the layout.
The editor sits under a strip whose content panel already draws a boundary around the whole page, so
a second bounded box inside it was a border stating a boundary the page already states
(`options-ui-§14`, anti-pattern #72). `EDITOR_TOP_GAP` exists because that box contributed an inset of
its own — an empty title bar plus padding, near twenty pixels — and with it gone the gap is stated
rather than inherited from a widget that happened to have one. `EDITOR_SELECT_GAP` went the other
way: it spaced the panel dropdown from the editor, and the picker is in the band now.

#### Two widget workarounds

Both are live-client-only and neither can be caught by the headless suite, which stubs AceGUI out.

**`AceGUI-3.0` ColorPicker (v28) does not reliably fire `OnValueConfirmed`.** Its `ColorCallback` is
invoked twice — once from `swatchFunc` (`isAlpha` nil) and once from `opacityFunc` (`isAlpha` true) —
and both read the *same* `GetColorRGB`/`GetColorAlpha`. The first call applies the color and returns
via the `IsVisible()` branch; the second hits the function's own "no change, skip update" guard and
returns **before** reaching the `OnValueConfirmed` fire. So changing a color without touching the
opacity slider — the overwhelmingly common case — fires `OnValueConfirmed` never. The widget's own
swatch still updates, because it calls `SetColor` on itself first, which is why the symptom was "the
swatch is the color I picked but the panel is unchanged". Both color pickers therefore bind
**`OnValueChanged` as well**, which fires while the picker is open and gives a live preview besides.

Every per-panel media picker is the previewing `Ka0sMedia_*` type for its kind (`options-ui-§23`), the
only media picker in the collection (the owner's ruling of 2026-11-01). `makeMediaDropdown` asks the
library for it, through `NS.CreateMediaPicker(kind)` (`settings/OptionsSetup.lua`, over the library's public
`lib.CreateMediaPicker`, OptionsMedia minor 5, LibKa0s v1.129.0), each time it builds one, because the asking is
what registers the type; the page then paints it with `NS.SkinPaintAce` as it does every widget it acquires. The
answer is nil only for a registry with no stock `Dropdown` to build on,
which is the headless harness, and the page then draws that stock `Dropdown`. A picker is the stock
widget under a type name of its own, so it sets its value before firing `OnValueChanged` and a pick
shows in the closed row with no help from the callback. Its pull-out wears the skin, because the
library aliases the type to `Dropdown` for `NS.SkinPaintAce`. The rows read LibSharedMedia, which is
still vendored; AceGUI-3.0-SharedMediaWidgets is not.

The descriptor also passes `getLSM`, for `O.LSMValues` and the font preload on a panel's show. The
per-panel pickers still replace their composed `values` with `NS.Compat.MediaList`, so the preload is
what the library's Skin tab Font list needs, not what they read.

**An open dropdown does not follow, or close with, a scrolling page.** AceGUI parents a dropdown's
open list to `UIParent` so it can overflow the panel, which means scrolling slides the control away
while its list stays floating where it was — frequently outside the settings window entirely. Nothing
in AceGUI closes it, so the page tracks every dropdown it builds (`trackDropdown`) and closes the
open one on any **user-driven** scroll. Tracking lives on the **render context** (`ctx.dropdowns`),
one registry per page: a single file-level list meant the Panels page's rebuild emptied the General
page's tracking too, after which scrolling General left its open list floating.

Closing dispatches on the widget's **`type`**, never on which fields it happens to carry: a stock
`Dropdown` and each `Ka0sMedia_*` picker close through their AceGUI pull-out, and any other type is
left alone. An earlier field-presence check raised out of `MoveScroll` and killed mouse-wheel
scrolling on the whole page. A unit test pins the dispatch against hand-built widget stand-ins, since
the headless harness builds no real widgets.

The two scroll hooks: the `MoveScroll` override (the wheel path) and the
scrollbar's `OnMouseDown` (the drag path). `OnMouseDown` rather than the slider's `OnValueChanged`,
because that also fires from `FixScroll`'s own `SetValue` during layout — and opening a dropdown
triggers a relayout, so closing there would shut it the instant it opened. The registry is emptied at
the top of each rebuild, since AceGUI offers no per-widget "you were released" callback.

The **category is registered eagerly** at `OnInitialize` so the entry is always in the options list;
each **body is built lazily** on first `OnShow`, because AceGUI lays out against a width that is 0
until then. The header **Defaults button is also built in the first `OnShow`** (`options-ui-§5`,
anti-pattern #42): AceGUI is shared and UI skins restyle it by hooking `RegisterAsWidget`, so a
widget created during load is a race against every other addon's load order and can be left on
Blizzard's stock red art for the session.

The Panels page is the structural one — its content depends on how many panels exist — so it lives
behind `rebuilders` and repaints only on first paint, on an on-screen change, or on the next
`OnShow` after an off-screen one (`options-ui-§11`), never on every `OnShow`.

Three frame-budget measures sit on that page (`performance-§13`, PL-R-PanelMaster):

- **The first fill** (`E:FirstFill`). The first show draws the band and the strip with the
  library's "Loading..." line (`W.LoadingState`, through `NS.Compat.LoadingState`), and the editor is
  built on the next frame by a one-step `LibKa0s-Stepper-1.0` run. Any rebuild that lands first
  fills the page and spends the step. With no Stepper or no `C_Timer.NewTimer` it fills at once.
- **Kept tab bodies** (`E:SelectTab`, the strip's click). The body a click leaves is taken off the
  editor and kept, with its refreshers and the dropdowns it registered; a click back re-shows the
  same widgets and runs its refreshers once, making none. Every other rebuild (`MSG.PANELS`, a
  picker change, a skin change) lets the kept bodies go, so they hold one panel's tabs at most.
- **Timing.** `[TIMING]` lines for `Panels page`, `Panels page fill`, `Panels tab: <name>` (`kept`
  or `built`) and `Panels picker`, and a `timing` section in `/pm diagnostics`.

Its body lives in `settings/PanelEditor.lua`, a sibling in the same folder (`layout-§1`): the editor
was by far the largest thing in `settings/Panel.lua` and shares none of the page chrome around it.
`P:Register` wires the bus (`E:WireBus`) at registration and the page's `OnShow` calls `E:BuildPage`
then `E:Rebuild`, so the lazy-build contract is unchanged. The editor draws with the page's own
helpers — the scroll frame, the tooltip attacher, the paired-button width and the open-dropdown
registry — published once as the internal `NS.Panel.__ui` and bound on first use,
since the TOC loads the editor *before* the page. `section`, `addSpacer` and `ROW_VSPACER` left that
table with the *Create* and *Edit* sections: `O.Section` emits into the page's **scroll**, and the
editor's headings go into its own container so a rebuild can release the editor without taking the
rest of the page with it. `SECTION_HEADING_H` arrived in their place for a hand-built heading, and
left again at LibKa0s v1.130.0, when `O.Section` gained `parent` and the editor's headings became the
library's own.

What each tab holds is one file further out, in `settings/PanelEditorTabs.lua`, peeled on
2026-09-26 along the page / tab-content seam ([#47](https://github.com/tusharsaxena/PanelMaster/issues/47)):
the tab names, the editor's vertical rhythm and `buildPanelEditor`. `settings/PanelEditor.lua` keeps
the page and the control kit the tabs draw with, and publishes that kit as `E.__controls`; the tabs
file publishes `E.__editorTabs` back, and each binds the other's on first use.

It has exactly **two** triggers, both on the bus, and no widget callback rebuilds the page itself:

| Message | Meaning | Response |
|---|---|---|
| `MSG.PANELS` | the SET of panels changed (create, delete, rename, profile switch) | `O.RefreshPanel(ctx, true)` — structural, so one rebuild |
| `MSG.PANEL` | one field of one panel changed (CLI, drag, `Reset`, `CopyFrom`) | `O.RefreshPanel(ctx, false)` — the open editor's per-control `refreshers`, in place; never a rebuild (anti-pattern #39) |

Both go through the **library's** per-page refresh (LibKa0s `Options` minor 8), which owns the
shown/hidden decision: an on-screen page repaints now, a hidden one is flagged and repaints on its
next `OnShow`. This file used to hand-roll that branch and marked `ctx.dirty` — one underscore away
from the `ctx._dirty` the library's `OnShow` gate actually reads, so the flag was written in four
places and read in none. A profile switch happens while the user is on the *Profiles* page, i.e.
with the Panels page hidden, so the deferred repaint never landed and the page kept the widget tree
it had built for the previous profile: its dropdown, its copy-from list and its editor all listed
panels that were no longer in the registry, while the panels themselves had correctly left the
screen. Nothing here writes `_dirty` any more.

`MSG.PANEL` returns early unless the id is the one the editor is showing. A mutating control sets the
selection *before* it mutates, so the single rebuild lands on the right panel; the create box, whose
id does not exist yet, parks the new panel's **name** in `ctx.pendingSelect` and the bus handler
resolves it. A rebuild clears `ctx.refreshers` first, since every closure in it holds a widget the
rebuild is about to release. The color-picker refresher uses `SetColor`, which fires no callback and
therefore cannot re-enter `Registry:Set`.

Defaults actions differ by page, and **both are destructive now**: **General**'s is the shared
profile reset described above (`Sl:ConfirmResetAll`, behind `KA0S_PANELMASTER_RESETALL`), so the
player's panels go with the settings; **Panels**' is "delete every panel" (the genuine stock state of
that page), behind `KA0S_PANELMASTER_DELETEALL`. Blizzard's own un-gated footer control forwards to
the same closure on each page through `O.CreatePanel`'s `OnDefault`, so the footer and the header
button are one implementation and the confirmation cannot be reached round.

**The General page's Defaults tooltip is the library's `O.ResetAllTooltip()`**, the very text
*Reset all settings* carries (`options-ui-§12`): *"Reset the current profile to its defaults — the
same thing Profiles -> Reset Profile does. Your other profiles are not affected."* The host writes no
words of its own around it, and there is no key-binding tail, because there are no bindings. It read
*"Reset this profile to the addon's defaults. Your panels go with it."* until
`docs/settings-rework/2026-12-09/`; the comment above `ctx.panel.defaultsOnClick`
(`settings/Panel.lua`, `P:Register`) still says the panels go with the reset, which is the contract.

## Fixed by design

What a player can see, or the addon decides, that has no setting on purpose (`options-ui-§27`). Edited in
place. A row whose *Re-open when* happens goes to the next settings review for a new ruling.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| How often the cursor is checked for *Fade unless hovered* | `modules/CanvasMouseover.lua`, `MOUSEOVER_INTERVAL` | 0.1 seconds | A cost control with no meaning to a player: the wait cannot be seen, and a shorter one costs a check of every faded panel more often | a player reports a panel reacting late to the cursor | 2026-12-31, settings/2026-12-30 |
| How long a mouse-wheel nudge waits before it is stored | `core/Constants.lua`, `C.EDITOR_COMMIT_DELAY` | 0.3 seconds | It joins a run of wheel clicks into one write. The panel already moves as you scroll, so the wait is never seen | a wheel change is lost, or the client gives sliders a wheel release | 2026-12-31, settings/2026-12-30 |
| When a repaint is spread over frames | `core/Constants.lua`, `C.RENDER_STEP_ABOVE` and `C.RENDER_STEP_MAX` | above 15 panels, 8 a step | It keeps one frame short. Another value could only bring a hitch back | a frame budget fails, or panels are seen arriving one by one | 2026-12-31, settings/2026-12-30 |
| How long after login the first-run skin picker opens | `core/SkinSetup.lua`, `PICKER_DELAY` | 2 seconds | It keeps the window off the login frame, and it opens once per profile, before anyone could have set it | the picker is offered more than once per profile | 2026-12-31, settings/2026-12-30 |
| Offset of the label shadow | `core/Constants.lua`, `C.LABEL_SHADOW_OFFSET` | 1 px right and down | The library Font shadow is an on/off switch in every Ka0s addon; an offset would make this one block differ | the library font block gains a shadow offset | 2026-12-31, settings/2026-12-30 |
| A panel label is one line, cut short with an ellipsis | `modules/PanelLabel.lua`, `SetWordWrap(false)` | no wrap | Ruled with #2 on 2026-12-13. A wrapped label would need a height, a spacing and a vertical alignment to be placed | a player asks for text on more than one line | 2026-12-31, settings/2026-12-30 |
| Longest label text | `core/Constants.lua`, `C.MAX_LABEL_TEXT` | 128 characters | One line that is cut at the panel width never shows more; the cap keeps a pasted page out of the saved file | labels gain a second line | 2026-12-31, settings/2026-12-30 |
| A background texture repeats across the panel | `modules/Canvas.lua`, the background draw (`REPEAT`) | repeated both ways | Shared background textures are made to repeat. Stretching is what Artwork > Fill is for | a player asks to stretch a background texture | 2026-12-31, settings/2026-12-30 |
| The accent bar texture is turned on the left and right edges | `modules/Canvas.lua`, the accent bar draw (`SetTexCoord`) | a quarter turn | Bar textures are drawn lying down, so an upright bar shows the shading the wrong way without the turn | a shared texture made for upright bars turns up | 2026-12-31, settings/2026-12-30 |
| Size and place of the name on an unlocked panel | `modules/Unlock.lua`, the overlay's label | the game font, centered | A dragging aid that exists only while panels are unlocked; Show names while unlocked removes it, and its font follows the skin | a player cannot read the name on a small panel | 2026-12-31, settings/2026-12-30 |
| The unlock outline draws at High or above | `modules/Unlock.lua`, `U.ChromeStrata`; `core/Constants.lua`, `C.LAYERS` | High | A lower layer would bury the outline under other windows, and the panel could not be found to drag it | the outline is seen covering a window the player needs while dragging | 2026-12-31, settings/2026-12-30 |
| An unlocked panel is shown at its full opacity, even when it is off, faded or hidden by a visibility choice | `modules/Unlock.lua`, `U:Decorate` | always | A panel you cannot see cannot be placed | unlocking gains a mode that is not for moving panels | 2026-12-31, settings/2026-12-30 |
| Unlocked panels lock when combat starts and unlock after it | `modules/Unlock.lua`, `U:LockForCombat` | always | An unlocked panel takes the mouse, so clicks meant for the fight would land on it | a player asks to move panels in combat | 2026-12-31, settings/2026-12-30 |
| An attached panel hides while its target is hidden | `modules/PanelAttach.lua`, `A.Visible` | always | The panel is the backdrop of that frame, and a hidden frame can give no size to follow | a player asks to keep a backdrop while its frame is hidden | 2026-12-31, settings/2026-12-30 |
| Starting values of a new panel other than size, strata and opacity | `core/Constants.lua`, `C.PANEL_TEMPLATE` | the shipped template | Copy settings from panel already starts a panel from any look the player has made, border, bar, artwork and label included | a player asks for a default look for new panels | 2026-12-31, settings/2026-12-30 |
| Which chat lines the addon prints | `modules/Unlock.lua`, `settings/Slash.lua` | each answers a command, or says once why panels locked or would not move | The line is the only answer a command or a refused drag gives; silencing it would leave the player with nothing happening | a line is added that prints without the player doing something, or a player calls one spam | 2026-12-31, settings/2026-12-30 |
| Row heights, gaps and column widths on the settings pages | `settings/PanelEditorTabs.lua`, `EDITOR_ROW_GAP` and `EDITOR_HEADING_GAP` | two columns, 6 px between rows | Geometry inside a complex window (options-ui-§25), shared with every Ka0s settings page | the library gains a compact layout | 2026-12-31, settings/2026-12-30 |
