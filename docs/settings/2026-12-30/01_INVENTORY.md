# 01 - Inventory (2026-12-30)

- **Addon:** Ka0s Panel Master 2.2.0, `18f5a4c`
- **Vendored LibKa0s:** v1.150.0
- **Standard:** v2.153.1
- **Clients:** retail and forever. Every row, element and knob below exists on both. One value differs: *Skin* starts
  on Ka0s Default on Retail and on the library's WoW Forever skin on Forever (`core/SkinSetup.lua:104`). The table
  was read under the Retail profile.
- **Follows:** `docs/settings-rework/2026-12-09/` (closed; no ruled item left open). There is no earlier
  `docs/settings/`, `docs/settings-coverage/` or `docs/settings-review/` bundle, so this is the first run that
  covers coverage and words.

Read from the code. The rows were drawn headless from the real builders and read back, so every label, tooltip and
range below is what the addon hands the client. A dash in a tooltip is written as ` - ` here.

## Settings rows

104 rows, 27 on General and 77 on Panels (acts and one status line included). The Panels page draws registry records, not schema
rows: `panel.<field>` rows exist for the slash command and are hidden from the page.

| Page | Tab (`group`) | Section | Path | Type | Label | Label chars | Tooltip (as read) | Default | min / max / step | solo / skipRender / disabledIf / shownWhen | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | Master controls | (none) | `settings.enabled` | bool | Enable Ka0s Panel Master | 24 | Turn the addon off without unloading it. Off stands the addon down: every panel is hidden and its events, messages and mouseover ticker stop, but no panel is deleted and the slash commands keep working. Default: on. | on | n/a | none | `O.MasterControls` | modules/Canvas.lua | whether every panel draws |
| General | Master controls | (none) | `settings.visibility` | string | General visibility | 18 | When this addon's display is shown at all. Default: Always. | always | n/a | none | `O.MasterControls` | modules/Canvas.lua | when every panel draws |
| General | Master controls | (none) | `settings.scale` | number | Master scale | 12 | Scales the whole addon's display. It multiplies each panel's own Panel scale. Default: 1. | 1 | 0.5 / 2 / 0.05 | none | `O.MasterControls` | core/Util.lua | every panel, scale |
| General | Master controls | (none) | `settings.alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. It multiplies each panel's own Panel opacity. Default: 100%. | 1 | 0 / 1 / 0.05 | none | `O.MasterControls` | modules/Canvas.lua | every panel, opacity |
| General | Master controls | (none) | `state.locked` | bool | Lock frame | 10 | Stop the frame being dragged. While it is unlocked the display shows placeholder content, or your own content, so it can be seen and placed; this is the addon's test mode. Session-only, so a reload locks every panel again; combat locks them for the fight and unlocks them when it ends. Default: on. | on | n/a | none | `O.MasterControls` | modules/Unlock.lua | the unlock overlay |
| General | Master controls | (none) | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. Default: off. | off | n/a | none | `O.MasterControls` | core/DebugLogSetup.lua | the debug console |
| General | Master controls | (none) | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Default: on. | on | n/a | none | `O.MasterControls` | core/LauncherSetup.lua | the minimap button |
| General | Moving panels | (none) | `settings.showLabels` | bool | Show names while unlocked | 25 | Print each panel's name across the middle of it while panels are unlocked. These only matter while panels are unlocked: untick Lock frame on the General page > Master controls, or tick Unlock this panel on Panels > General. | on | n/a | none | host row | modules/Unlock.lua | the unlock overlay |
| General | Moving panels | (none) | `settings.unlockOutlineSize` | number | Unlock outline thickness | 24 | How thick the gold outline around an unlocked panel is, in UI units. Raise it if you are hunting for a small panel on a busy screen. These only matter while panels are unlocked: untick Lock frame on the General page > Master controls, or tick Unlock this panel on Panels > General. | 2 | 1 / 12 / 1 | none | host row | modules/Unlock.lua | the unlock overlay |
| General | Moving panels | (none) | `settings.snapToGrid` | bool | Snap to grid | 12 | Round a dragged panel's position to the grid size beside this. These only matter while panels are unlocked: untick Lock frame on the General page > Master controls, or tick Unlock this panel on Panels > General. | on | n/a | none | host row | modules/Unlock.lua | a dragged panel |
| General | Moving panels | (none) | `settings.gridSize` | number | Grid size | 9 | The grid a dragged panel snaps to, in UI units. Ignored when snapping is off. These only matter while panels are unlocked: untick Lock frame on the General page > Master controls, or tick Unlock this panel on Panels > General. | 4 | 1 / 64 / 1 | none | host row | modules/Unlock.lua | a dragged panel |
| General | New panels | (none) | `settings.defaultWidth` | number | Default width | 13 | How wide a newly created panel starts. Existing panels are not touched. Panels are made on the Panels page. | 240 | 8 / 4096 / 1 | none | host row | modules/Registry.lua | a new panel |
| General | New panels | (none) | `settings.defaultHeight` | number | Default height | 14 | How tall a newly created panel starts. Existing panels are not touched. Panels are made on the Panels page. | 120 | 8 / 4096 / 1 | none | host row | modules/Registry.lua | a new panel |
| General | New panels | (none) | `settings.defaultStrata` | string | Default frame strata | 20 | A newly created panel starts in this layer; existing panels are not touched. Panels are made on the Panels page. The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can hide them. Fullscreen Dialog and Tooltip can also cover dropdown menus and tooltips. | LOW | n/a | none | host row | modules/Registry.lua | a new panel |
| General | New panels | (none) | `settings.defaultAlpha` | number | Default opacity | 15 | The opacity a newly created panel starts at. Panels are made on the Panels page. | 1 | 0 / 1 / 0.05 | none | host row | modules/Registry.lua | a new panel |
| General | Window | (none) | `settings.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. Default: on. | on | n/a | none | `O.FadeRows` | core/Compat.lua | panels and tool windows |
| General | Window | (none) | `settings.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | disabledIf | `O.FadeRows` | core/Compat.lua | panels and tool windows |
| General | Window | (none) | `settings.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | disabledIf | `O.FadeRows` | core/Compat.lua | panels and tool windows |
| General | Window | (none) | `settings.toolScale` | number | Tool window scale | 17 | Scales this addon's tool windows (the library names the ones the addon opens). Default: 1. | 1 | 0.5 / 2 / 0.05 | none | `O.FadeRows` | core/Compat.lua | tool windows |
| General | Skin | (none) | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s | n/a | skipRender | library host tab (`O.AppearanceTab`) | core/SkinSetup.lua | the skin of its windows and settings pages |
| General | Skin | (none) | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes its settings pages and debug console right away. | ka0s | n/a | skipRender | library host tab (`O.AppearanceTab`) | core/SkinSetup.lua | the skin of its windows and settings pages |
| General | Skin | (none) | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. Its other windows still wear the skin. | on | n/a | skipRender | library host tab (`O.AppearanceTab`) | core/SkinSetup.lua | the skin of its windows and settings pages |
| General | Skin | (none) | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | off | n/a | skipRender | library host tab (`O.AppearanceTab`) | core/SkinSetup.lua | the skin of its windows and settings pages |
| General | Skin | (none) | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's default. Empty keeps the skin's. | (empty) | n/a | skipRender | library host tab (`O.AppearanceTab`) | core/SkinSetup.lua | the skin of its windows and settings pages |
| General | Skin | (none) | `skin.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's default. Empty keeps the skin's. | (empty) | n/a | skipRender | library host tab (`O.AppearanceTab`) | core/SkinSetup.lua | the skin of its windows and settings pages |
| General | Skin | (none) | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | hud | n/a | skipRender | library host tab (`O.AppearanceTab`) | core/SkinSetup.lua | the skin of its windows and settings pages |
| General | Skin | (none) | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | off | n/a | skipRender | library host tab (`O.AppearanceTab`) | core/SkinSetup.lua | the skin of its windows and settings pages |
| Panels | General | Panel | `panel.name` | EditBox | Panel name | 10 | Rename this panel. Frame name: PanelMaster_Panel_Sample /  / Other addons and WeakAuras can anchor to this frame by name. It is fixed when the panel is created and does not change when you rename the panel, so anything anchored to it keeps working. | the name typed in *New panel* | n/a | none | host widget | modules/Registry.lua | the panel name |
| Panels | General | Panel | act | Dropdown | Copy settings from panel | 24 | Make another panel first, then you can copy its settings onto this one. | n/a | n/a | grayed with one panel | host widget | modules/Canvas.lua | the panel |
| Panels | General | Panel | `panel.enabled` | CheckBox | Enable this panel | 17 | Draw this panel. Unticking hides it without deleting it. | on | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | General | Panel | session state | CheckBox | Unlock this panel | 17 | Give just this panel a drag handle and a name label, so it can be moved. Session-only - always locked again after a reload. Grayed out while Lock frame is unticked - every panel is already unlocked. | n/a | n/a | grayed while *Lock frame* is off | host widget | modules/Canvas.lua | the panel |
| Panels | General | Visibility | `panel.alpha` | Slider | Panel opacity | 13 | How visible the whole panel is: background, border, accent bars and artwork together. Multiplies with the opacity set in each color. This is also the opacity a mouseover panel fades up to. Multiplied by Master opacity on the General page > Master controls. | 1 | 0 / 1 / 0.05 | none | host widget | modules/Canvas.lua | the panel |
| Panels | General | Visibility | `panel.mouseoverAlpha` | Slider | Faded opacity | 13 | How visible the panel is while the cursor is elsewhere. 0 hides it completely. Needs Fade unless hovered. | 0 | 0 / 1 / 0.05 | none | host widget | modules/Canvas.lua | the panel |
| Panels | General | Visibility | `panel.mouseover` | CheckBox | Fade unless hovered | 19 | Keep the panel faded until the cursor is over it. The panel still never takes your clicks. | off | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | General | (unheaded acts) | act | Button | Reset panel… | 12 | Put this panel back to how a new one starts - size, position, textures, colors and all. Its name is kept, so anything anchored to it stays anchored. Asks first. New panels start at the size, layer and opacity set on the General page > New panels. | n/a | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | General | (unheaded acts) | act | Button | Delete panel… | 13 | Remove this panel. Asks first; this cannot be undone. | n/a | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Attach to a frame | `panel.attachTo` | EditBox | Target frame | 12 | The name of a frame for this panel to sit behind, such as ChatFrame1 or another panel's frame name. While that frame exists, the panel is sized and placed by it, follows it when it moves or resizes, and hides while it is hidden. Press Enter to apply; clear the box to detach. /  / Until the frame exists (its addon not loaded yet, or a mistyped name) the panel uses its own size and position, and it looks again whenever an addon loads. | empty | n/a | none | host widget | modules/PanelAttach.lua | the panel, placed by its target |
| Panels | Size and position | Attach to a frame | act | Button | Pick a frame | 12 | Point at a frame on screen and left-click it to attach this panel to it. Right-click or Escape cancels. A frame is picked by its name, so an unnamed one offers the nearest named frame that holds it. Another panel can only be picked while it is unlocked, since a locked panel never takes the mouse; its frame name works in Target frame either way. | n/a | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Attach to a frame | act | Button | Detach | 6 | Stop following the target frame. The panel goes back to its own size and position below, which attaching never changed. | n/a | n/a | grayed while not attached | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Attach to a frame | readout | Label | Not attached: the panel uses the size and position below. | 57 | n/a | n/a | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Attach to a frame | `panel.padLeft` | Slider | Left padding | 12 | How far this side of the panel reaches past the same side of the target frame. Positive makes a margin around the frame; negative pulls the side in. Applies only while the panel is attached. | 0 | -256 / 256 / 1 | none | host widget | modules/PanelAttach.lua | the panel, placed by its target |
| Panels | Size and position | Attach to a frame | `panel.padRight` | Slider | Right padding | 13 | How far this side of the panel reaches past the same side of the target frame. Positive makes a margin around the frame; negative pulls the side in. Applies only while the panel is attached. | 0 | -256 / 256 / 1 | none | host widget | modules/PanelAttach.lua | the panel, placed by its target |
| Panels | Size and position | Attach to a frame | `panel.padTop` | Slider | Top padding | 11 | How far this side of the panel reaches past the same side of the target frame. Positive makes a margin around the frame; negative pulls the side in. Applies only while the panel is attached. | 0 | -256 / 256 / 1 | none | host widget | modules/PanelAttach.lua | the panel, placed by its target |
| Panels | Size and position | Attach to a frame | `panel.padBottom` | Slider | Bottom padding | 14 | How far this side of the panel reaches past the same side of the target frame. Positive makes a margin around the frame; negative pulls the side in. Applies only while the panel is attached. | 0 | -256 / 256 / 1 | none | host widget | modules/PanelAttach.lua | the panel, placed by its target |
| Panels | Size and position | Size | `panel.width` | Slider | Width | 5 | **none** | 240 | 8 / 4096 / 1 | grayed while attached | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Size | `panel.height` | Slider | Height | 6 | **none** | 120 | 8 / 4096 / 1 | grayed while attached | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Size | `panel.scale` | Slider | Panel scale | 11 | Scales the whole panel - its size, its border, its accent bars and its artwork - as one piece. /  / This is not the same as changing Width and Height: those resize the panel and leave the border and bars at the thickness you set, while this magnifies all of it together, the way the game's own UI scale does. /  / Width and Height keep reading the numbers you typed; what changes is how big those turn out on screen. The panel is anchored in its own scaled units, so a scaled panel also moves relative to its anchor - nudge the offsets afterwards if it matters. /  / Multiplied by Master scale on the General page > Master controls. | 1 | 0.25 / 4 / 0.05 | none | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Position | `panel.point` | Dropdown | Screen anchor point | 19 | Which corner or edge of the screen the offsets are measured from. | CENTER | n/a | grayed while attached | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Position | `panel.x` | Slider | X offset | 8 | **none** | 0 | -2000 / 2000 / 1 | grayed while attached | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Position | `panel.y` | Slider | Y offset | 8 | **none** | 0 | -2000 / 2000 / 1 | grayed while attached | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Layer | `panel.strata` | Dropdown | Frame strata | 12 | The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can hide them. Fullscreen Dialog and Tooltip can also cover dropdown menus and tooltips. | LOW | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | Size and position | Layer | `panel.level` | Slider | Frame level | 11 | Orders panels that share a frame strata: a higher level draws entirely in front of a lower one. Panels on the same strata and level can interleave: parts of one may show through the other. Give overlapping panels different levels. Strata decides first; level only orders panels within one strata. | 0 | 0 / 100 / 1 | none | host widget | modules/Canvas.lua | the panel |
| Panels | Background and border | Background | `panel.bgTexture` | Ka0sMedia_Background | Background texture | 18 | The texture the panel is filled with. 'Solid' is a flat color; 'None' draws no fill. | Solid | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | Background and border | Background | `panel.bgColor` | ColorPicker | Background color | 16 | Sets the color and its opacity. Not read while Use class color is on, except for its opacity, which always applies. | 0.05, 0.05, 0.07, 0.85 | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | Background and border | Background | `panel.bgClassColor` | CheckBox | Use class color | 15 | Use your class color for background color. The opacity from the color picker still applies - a class color at low opacity looks just as washed out as any other. | off | n/a | none | host widget | modules/Canvas.lua | the panel |
| Panels | Background and border | Border | `panel.borderTexture` | Ka0sMedia_Border | Border style | 12 | The edge style drawn around the panel. 'Solid' is a plain outline; 'None' removes it. Default: Solid. | Solid | n/a | none | `O.BorderGroup` | modules/Canvas.lua | the panel |
| Panels | Background and border | Border | `panel.borderSize` | Slider | Border thickness (px) | 21 | Border thickness. 0 removes the border entirely. Default: 0 px. | 0 | 0 / 32 / 1 | none | `O.BorderGroup` | modules/Canvas.lua | the panel |
| Panels | Background and border | Border | `panel.borderColor` | ColorPicker | Border color | 12 | Sets the color and its opacity. Not read while Use class color is on, except for its opacity, which always applies. | 0.35, 0.35, 0.40, 1 | n/a | none | `O.BorderGroup` | modules/Canvas.lua | the panel |
| Panels | Background and border | Border | `panel.borderClassColor` | CheckBox | Use class color | 15 | Use your class color for border color. The opacity from the color picker still applies - a class color at low opacity looks just as washed out as any other. Default: off. | off | n/a | none | `O.BorderGroup` | modules/Canvas.lua | the panel |
| Panels | Background and border | Border | `panel.borderOffset` | Slider | Border offset | 13 | How far the border sits from the panel's edge. Positive pushes it outward, negative pulls it inward. | 0 | -32 / 32 / 1 | none | host widget | modules/Canvas.lua | the panel |
| Panels | Accent bar | (none) | `panel.accentEnabled` | CheckBox | Enable accent bar | 17 | Draw a thin colored strip along the panel's edges, in the style of BenikUI's panels. Everything below on this tab applies only while this is ticked. | on | n/a | none | host widget | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Edges | `panel.accentEdges.TOP` | CheckBox | Top | 3 | Draw an accent bar along the top edge. | on | n/a | none | host widget | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Edges | `panel.accentEdges.BOTTOM` | CheckBox | Bottom | 6 | Draw an accent bar along the bottom edge. | off | n/a | none | host widget | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Edges | `panel.accentEdges.LEFT` | CheckBox | Left | 4 | Draw an accent bar along the left edge. | off | n/a | none | host widget | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Edges | `panel.accentEdges.RIGHT` | CheckBox | Right | 5 | Draw an accent bar along the right edge. | off | n/a | none | host widget | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Fill | `panel.accentTexture` | Ka0sMedia_Statusbar | Bar texture | 11 | The texture the accent bar is drawn with, from your LibSharedMedia status-bar textures. 'Solid' is a flat color. Default: Blizzard. | Blizzard | n/a | none | `O.BarGroup` | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Fill | `panel.accentAlpha` | Slider | Bar opacity | 11 | How solid the accent bar's fill is. Multiplies with the opacity in the bar color below and with the panel's own opacity, so a faded panel fades its bars with it. Default: 1. | 1 | 0 / 1 / 0.05 | none | `O.BarGroup` | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Fill | `panel.accentColor` | ColorPicker | Bar color | 9 | Sets the color and its opacity. Not read while Use class color is on, except for its opacity, which always applies. | white | n/a | none | `O.BarGroup` | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Fill | `panel.accentClassColor` | CheckBox | Use class color | 15 | Use your class color for bar color. The opacity from the color picker still applies - a class color at low opacity looks just as washed out as any other. Default: on. | on | n/a | none | `O.BarGroup` | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Fill | `panel.accentThickness` | Slider | Bar thickness | 13 | How thick the accent bar is, in UI units. | 5 | 1 / 32 / 1 | none | host widget | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Fill | `panel.accentOffset` | Slider | Bar offset | 10 | How far the bar sits from the panel's edge. Positive detaches it from the panel, which is the look this is modeled on; 0 sits flush; negative overlaps the panel. | 0 | -32 / 32 / 1 | none | host widget | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Border | `panel.accentBorderTexture` | Ka0sMedia_Border | Border style | 12 | The edge style drawn around the accent bar. 'None' removes it, as does a thickness of 0. Default: Solid. | Solid | n/a | none | `O.BorderGroup` | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Border | `panel.accentBorderSize` | Slider | Border thickness (px) | 21 | Thickness of the accent bar's own border. 0 removes it entirely. Default: 1 px. | 1 | 0 / 32 / 1 | none | `O.BorderGroup` | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Border | `panel.accentBorderColor` | ColorPicker | Border color | 12 | Sets the color and its opacity. Not read while Use class color is on, except for its opacity, which always applies. | black | n/a | none | `O.BorderGroup` | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Border | `panel.accentBorderClassColor` | CheckBox | Use class color | 15 | Use your class color for border color. The opacity from the color picker still applies - a class color at low opacity looks just as washed out as any other. Default: off. | off | n/a | none | `O.BorderGroup` | modules/Canvas.lua | the accent bar |
| Panels | Accent bar | Border | `panel.accentBorderOffset` | Slider | Border offset | 13 | How far the bar's border sits from the bar. Positive pushes it outward, negative inward. | 0 | -32 / 32 / 1 | none | host widget | modules/Canvas.lua | the accent bar |
| Panels | Artwork | Image | `panel.artTexture` | Dropdown | Artwork | 7 | The image drawn inside this panel. 'None' draws nothing at all, which is what every panel starts as. 'Custom path…' uses the file you name below instead of a bundled piece. | None | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Image | `panel.artCustomPath` | EditBox | Custom texture path | 19 | A texture file of your own, given as a full path - either one of the game's own, like Interface\DialogFrame\UI-DialogBox-Gold-Dragon, or your own, like Interface\AddOns\MyAddon\art\logo.tga. Only used while Artwork is set to 'Custom path…'. /  / WoW loads TGA and BLP files whose width and height are both powers of two. Anything else draws as a green square or as nothing, with no error. | empty | n/a | grayed unless *Custom path…* | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Image | act | Button | Fit to artwork | 14 | Overwrites this panel's Width and Height (Panels > Size and position) with the artwork's exact pixel size. /  / A bundled piece is 1024x1024 and gives a square panel that big; a three-section Sunn bar is 1536x256 and gives a long thin one. A composed bar uses the size of the WHOLE bar, not one section. /  / Only when you press this - nothing resizes on its own. Very large art gives a very large panel, so drag it back to a size you want afterwards; press this again any time to return to the artwork's own size. | n/a | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Layout | `panel.artFill` | Dropdown | Fill | 4 | How the image is sized inside the panel. /  / Native size draws it at its authored pixel size, aspect intact. / Stretch matches the panel exactly and distorts the aspect to do it. / Fill (crop) covers the panel with the aspect intact, cropping whatever overflows. / Fit (contain) shows the whole image with the aspect intact, leaving space on two sides. / Tile repeats it at native size across the panel. /  / Stretch ignores Scale - a scaled stretch is really Fill or Native size. | FIT | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Layout | `panel.artScale` | Slider | Artwork scale | 13 | Size multiplier for the artwork. /  / Ignored entirely by Stretch, which always matches the panel exactly. Under Fill and Tile the art still covers the panel, so this changes what you SEE rather than how big the art is drawn: above 1 Fill crops tighter (it zooms in) and Tile lays down fewer, larger copies. | 1 | 0.1 / 4 / 0.05 | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Layout | `panel.artPoint` | Dropdown | Artwork position | 16 | Which part of the panel the artwork is anchored to, and what the offsets below are measured from. /  / Ignored by Stretch, Fill and Tile: those three cover the panel exactly, so there is nowhere for the art to move to. | CENTER | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Layout | `panel.artLayer` | Dropdown | Draw layer | 10 | Where the artwork sits in the panel's stack. /  / Behind background puts it under the fill, so it only shows through a background that is transparent or partly so - with a solid background it is invisible. / Above background is the default: over the fill, under the border and accent bar. / Above border and accent draws it over everything, which is what a logo wants. | ABOVE_BG | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Layout | `panel.artX` | Slider | Artwork X offset | 16 | Nudge the art horizontally from its position anchor. Ignored by Stretch, Fill and Tile, which have no room to move in. | 0 | -2000 / 2000 / 1 | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Layout | `panel.artY` | Slider | Artwork Y offset | 16 | Nudge the art vertically from its position anchor. Ignored by Stretch, Fill and Tile, which have no room to move in. | 0 | -2000 / 2000 / 1 | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Orientation | `panel.artRotation` | Dropdown | Rotation | 8 | Turn the artwork. Quarter turns only: those are an exact swap of the texture's corners, with no blurring and no smeared edges. An arbitrary angle cannot be drawn that cleanly on a cropped image, so it is not offered. | 0 | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Orientation | `panel.artFlipH` | CheckBox | Flip horizontal | 15 | Mirror the artwork left to right. Applied BEFORE the rotation, so flipping and then turning is not the same result as turning and then flipping. | off | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Orientation | `panel.artFlipV` | CheckBox | Flip vertical | 13 | Mirror the artwork top to bottom. Applied before the rotation, like the horizontal flip. | off | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Color and blending | `panel.artAlpha` | Slider | Artwork opacity | 15 | How visible the artwork is. Multiplies with the opacity in the artwork color AND with the panel's own opacity, so a faded panel fades its art with it. | 1 | 0 / 1 / 0.05 | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Color and blending | `panel.artBlend` | Dropdown | Blend mode | 10 | How the artwork's pixels combine with what is behind them. /  / Normal paints over the panel, obeying the image's transparency. / Glow ADDS the artwork's light to the panel instead: it can only brighten, never darken, and reads as a lit emblem. Strongest over a dark panel. | BLEND | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Color and blending | `panel.artColor` | ColorPicker | Artwork color | 13 | Sets the color and its opacity. Not read while Use class color is on, except for its opacity, which always applies. | white | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Color and blending | `panel.artClassColor` | CheckBox | Use class color | 15 | Use your class color for artwork color. The opacity from the color picker still applies - a class color at low opacity looks just as washed out as any other. | off | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Artwork | Color and blending | `panel.artDesaturate` | CheckBox | Desaturate | 10 | Drains the color out of the artwork before the tint is applied. /  / This is what makes Artwork color work properly on full-color art: tinting a gold-and-crimson crest blue only drags every hue toward blue and muddies it, but draining it to grayscale first means the tint comes back as a clean blue. | off | n/a | none | host widget | modules/Canvas.lua (geometry from the artwork module) | the panel artwork |
| Panels | Label | (none) | `panel.labelEnabled` | CheckBox | Enable label | 12 | Draw a line of text inside this panel, styled and placed on its own. Everything below on this tab applies only while this is ticked, and only once the text is not empty. | off | n/a | none | host widget | modules/PanelLabel.lua | the panel label |
| Panels | Label | Text | `panel.labelText` | EditBox | Label text | 10 | The words drawn on the panel. One line: text wider than the panel is cut short with an ellipsis rather than wrapped. Press Enter to apply. /  / From chat, everything after the field name is the text, so /pm panel <name> labelText Damage Meter needs no quotes. | empty | n/a | none | host widget | modules/PanelLabel.lua | the panel label |
| Panels | Label | Font | `panel.labelFont` | Ka0sMedia_Font | Font | 4 | The face the label is drawn in, from your LibSharedMedia fonts. A font that is no longer installed draws in the game's standard face. Default: Friz Quadrata TT. | Friz Quadrata TT | n/a | none | `O.FontGroup` | modules/PanelLabel.lua | the panel label |
| Panels | Label | Font | `panel.labelFontSize` | Slider | Font size | 9 | How tall the label's text is. Default: 14. | 14 | 6 / 48 / 1 | none | `O.FontGroup` | modules/PanelLabel.lua | the panel label |
| Panels | Label | Font | `panel.labelColor` | ColorPicker | Font color | 10 | Sets the color and its opacity. Not read while Use class color is on, except for its opacity, which always applies. | white | n/a | none | `O.FontGroup` | modules/PanelLabel.lua | the panel label |
| Panels | Label | Font | `panel.labelClassColor` | CheckBox | Use class color | 15 | Use your class color for label color. The opacity from the color picker still applies - a class color at low opacity looks just as washed out as any other. Default: off. | off | n/a | none | `O.FontGroup` | modules/PanelLabel.lua | the panel label |
| Panels | Label | Font | `panel.labelOutline` | Dropdown | Font outline | 12 | An outline around each letter, which keeps the label readable over a busy background or artwork. Default: Outline. | OUTLINE | n/a | none | `O.FontGroup` | modules/PanelLabel.lua | the panel label |
| Panels | Label | Font | `panel.labelShadow` | CheckBox | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. Default: off. | off | n/a | none | `O.FontGroup` | modules/PanelLabel.lua | the panel label |
| Panels | Label | Position | `panel.labelPoint` | Dropdown | Label position | 14 | Which part of the panel the label is pinned to, and what the offsets below are measured from. The label's own matching point goes there, so Top left puts the label's top-left corner on the panel's and reads its text from the left edge. | CENTER | n/a | none | host widget | modules/PanelLabel.lua | the panel label |
| Panels | Label | Position | `panel.labelX` | Slider | Label X offset | 14 | Nudge the label horizontally from its position. Positive moves it right. | 0 | -512 / 512 / 1 | none | host widget | modules/PanelLabel.lua | the panel label |
| Panels | Label | Position | `panel.labelY` | Slider | Label Y offset | 14 | Nudge the label vertically from its position. Positive moves it up. | 0 | -512 / 512 / 1 | none | host widget | modules/PanelLabel.lua | the panel label |

Drawn beside the rows:

| Where | What | Kind |
|---|---|---|
| General > Master controls | *Recover panels*, *Reset position*, *Reset all settings* | *Recover panels* is the host's button; the reset pair is the library's |
| Panels, the band above the tabs | *Panel* picker, *New panel* box | host widgets |
| Panels header | Defaults: "Delete every panel. This cannot be undone." | host act behind a confirmation |
| General header | Defaults: the library's reset text | the shared profile reset |
| Profiles | AceDBOptions' own page | skipped when AceDBOptions or AceConfig is missing |
| Landing page | the library's | not reorganized |

No control is drawn twice. The addon ships no key bindings, so there is no Keybindings tab.

Longest label: *Show names while unlocked*, 25 characters, against a budget of 40.

## Elements

Marks: `R` a settings row, `T` a skin token, `L` a library field or composed row, `K` a `Kit.skinValues` row,
`/:` a slash option only, `—` nothing yet, `n/a` cannot apply.

| Element | Where | Value today | Kind | Reached by |
|---|---|---|---|---|
| Panel frame: size, scale, position, layer | modules/Canvas.lua:589-596 | per panel | size and position | `R:panel.width`, `height`, `scale`, `x`, `y`, `strata`, `level`; `R:settings.scale` |
| Panel frame: its own anchor point | modules/Canvas.lua:592 | CENTER | size and position | `R:panel.point`, under the label of the other point (SC-1) |
| Panel frame: the point of the screen it hangs from | modules/Canvas.lua:592, core/Constants.lua:395 | CENTER | size and position | `/:panel relPoint` |
| Panel background | modules/Canvas.lua:457-466 | Solid, 0.05 0.05 0.07 0.85 | look | `R:panel.bgTexture`, `bgColor`, `bgClassColor`; default color `K` |
| Background texture wrap | modules/Canvas.lua:464 | repeat, both ways | look | — |
| Panel border | modules/Canvas.lua:476-500 | Solid, 0 px | look | `R:panel.borderTexture`, `borderSize`, `borderColor`, `borderClassColor`, `borderOffset`; default color `K` |
| Accent bar, per edge | modules/Canvas.lua:396-452 | top edge, Blizzard, 5 px, class color | look and size | `R:panel.accent*` (13 fields); default colors `K` |
| Accent bar texture turned on the side edges | modules/Canvas.lua:444-447 | a quarter turn on Left and Right | look | — |
| Artwork | modules/Canvas.lua:505-575 | None | look and size | `R:panel.art*` (16 fields); default color `K` |
| Panel label: text, font, color, outline, shadow, place | modules/PanelLabel.lua:109-147 | off | look, what shows | `R:panel.label*` (11 fields); default color `K` |
| Panel label: shadow offset | core/Constants.lua:280 | 1 px | look | — (its color is `K`) |
| Panel label: one line, cut short | modules/PanelLabel.lua:97 | no wrap | what shows | — (ruled 2026-12-13, never written down as a register row) |
| Panel label: longest text | core/Constants.lua:113 | 128 characters | what shows | — |
| Panel opacity and faded opacity | modules/Canvas.lua:118-148 | 100%, 0% | look | `R:panel.alpha`, `mouseoverAlpha`, `mouseover`, `settings.alpha`; `hot`, read from the painted spec |
| When one panel shows | modules/Canvas.lua:201-203 | only its on/off switch | what shows | `R:panel.enabled`; in or out of combat: — per panel, `R:settings.visibility` for all |
| Attached panel hidden with its target | modules/PanelAttach.lua:193 | hides | what shows | — |
| Unlock outline | modules/Unlock.lua:144-190 | 2 px, the skin accent | look and size | `R:settings.unlockOutlineSize`, `T:list.dropLine` |
| Unlock name label: shown, color | modules/Unlock.lua:132-137, 270-272 | on, the skin accent | look, what shows | `R:settings.showLabels`, `T:text.accent` |
| Unlock name label: size and place | modules/Unlock.lua:133-134 | GameFontNormal, centered | size and position | — |
| Unlock overlay strata floor | core/Constants.lua:326, modules/Unlock.lua:72 | High | size and position | — |
| Unlocked panel shown at full opacity | modules/Unlock.lua:281-282 | always | what shows | — |
| Settings pages, header, tab strip | settings/Panel.lua, settings/PanelEditor.lua | library chrome | window | `L:Options`, `T:` skin tokens; geometry of the editor rows — |
| Debug console, skin picker, copy window | core/DebugLogSetup.lua, core/SkinSetup.lua | library windows | window | `L:DebugLog`, `L:Options.SkinPicker`, `R:settings.toolScale` |
| Minimap button and its tooltip | core/LauncherSetup.lua | shown | launcher | `R:global.minimap.shown`, `L:Launcher` |
| Confirmation popups | settings/Slash.lua:112-170 | the client popup | window | `n/a`: Blizzard draws it |
| Chat lines | modules/Unlock.lua:209, 389, 461, 562, 577; settings/Slash.lua | printed as they happen | chat | — |

## Knobs

| Knob | Where | Value today | Unit | Used by | Reached by |
|---|---|---|---|---|---|
| Hover fade-in time | core/Constants.lua:163, used at modules/Canvas.lua:711 | 0.15 | seconds | the hover fade, every frame while it runs | — `hot` |
| Hover fade-out time | core/Constants.lua:164, used at modules/Canvas.lua:713 | 0.3 | seconds | the hover fade, every frame while it runs | — `hot` |
| Hover check interval | modules/Canvas.lua:674 | 0.1 | seconds | the settled hover poll | — `hot` |
| Window fade in and out | core/Compat.lua | 0.2, 0.2 | seconds | panels and windows opening and closing | `R:settings.fadeIn`, `R:settings.fadeOut` |
| Grid size and snapping | settings/Schema.lua:102-115 | 4, on | px | a drag stop | `R:settings.gridSize`, `R:settings.snapToGrid` |
| Editor commit delay | core/Constants.lua:151 | 0.3 | seconds | a mouse-wheel nudge of an editor slider | — |
| Stepped repaint: starts above, panels a step | core/Constants.lua:157-158 | 15, 8 | panels | a repaint the player caused | — |
| Panels lock when combat starts | modules/Unlock.lua:547 | always | n/a | PLAYER_REGEN_DISABLED | — |
| First-run skin picker delay | core/SkinSetup.lua:280 | 2 | seconds | PLAYER_ENTERING_WORLD, once | — |
| New panel size, strata, opacity | settings/Schema.lua:125-155 | 240, 120, LOW, 1 | px, strata, ratio | creating a panel | `R:settings.defaultWidth`, `defaultHeight`, `defaultStrata`, `defaultAlpha` |
| Every other starting value of a new panel | core/Constants.lua:385-600 | the template | n/a | creating a panel | — |
| Sound | none in the addon | n/a | n/a | n/a | `n/a`: the addon plays no sound |

## Density

Ceilings: 12 rows a section, 6 sections a tab (`options-ui-§34`); at least two lines a tab (`options-ui-§13`).

| Page | Tab | Rows | Sections | Rows per section |
|---|---|---|---|---|
| General | Master controls | 7 | 1 | no heading 7 |
| General | Moving panels | 4 | 1 | no heading 4 |
| General | New panels | 4 | 1 | no heading 4 |
| General | Window | 4 | 1 | no heading 4 |
| General | Skin | 8 | 1 | no heading 8 |
| Panels | General | 9 | 2 | Panel 4, Visibility 3, acts, no heading 2 |
| Panels | Size and position | 15 | 4 | Attach to a frame 7, Size 3, Position 3, Layer 2 |
| Panels | Background and border | 8 | 2 | Background 3, Border 5 |
| Panels | Accent bar | 16 | 3 | no heading 1, Edges 4, Fill 6, Border 5 |
| Panels | Artwork | 17 | 4 | Image 3, Layout 6, Orientation 3, Color and blending 5 |
| Panels | Label | 11 | 3 | no heading 1, Text 1, Font 6, Position 3 |

No tab or section is over a ceiling and none is under the floor. The Skin tab's rows are drawn by the library.

## The renderer's rules, as read

- General is one page of schema rows. Tabs come from `group`, in declaration order: Master controls, Moving
  panels, New panels, Window. The Skin tab is a host tab and lands last.
- A section heading is drawn once per run of one `subgroup`. No General row has one, so those tabs have no headings.
- `afterGroup` fires after a group's last row; General uses it for the reset pair.
- The Panels page builds each tab with its own functions in `settings/PanelEditorTabs.lua`,
  `settings/PanelEditorLabel.lua` and `settings/PanelEditorAttach.lua`. A master switch leads its tab with no
  heading. The acts on Panels > General sit last, with no heading.
- The library adds "Default: ..." to the rows it composes. It adds none to a row the host wrote.

## Baseline

| Check | Result |
|---|---|
| `luacheck .` | 0 warnings, 0 errors in 98 files |
| `lua tests/run.lua`, Retail | 1358 passed, 0 failed, 1 skipped |
| `lua tests/run.lua`, Forever | the same counts |
| `lua tests/perf.lua` | 39 budget checks, 0 over |
