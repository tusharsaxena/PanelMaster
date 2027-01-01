# 03 - Proposal (2026-12-30)

The panel keeps its pages, tabs and order. Four rows are new, all on the Panels page. Nothing moves, and no stored
path moves. Everything else is wording, or graying a row that does nothing right now.

## The target panel

`+` new, `~` reworded or newly grayed. A row with neither is unchanged.

### General

| Tab | Rows, in order |
|---|---|
| Master controls | unchanged; the library writes these words (D-13) |
| Moving panels | ~ Show names while unlocked, ~ Unlock outline thickness (px), ~ Snap to grid, ~ Grid size (px) |
| New panels | ~ Default width (px), ~ Default height (px), ~ Default frame strata, ~ Default opacity |
| Window, Skin | unchanged; the library's |

### Panels

| Tab | Section | Rows, in order |
|---|---|---|
| General | Panel | Panel name, Copy settings from panel, ~ Enable this panel, ~ Unlock this panel |
| General | Visibility | + Panel visibility, ~ Panel opacity, ~ Fade unless hovered, ~ Faded opacity, + Hover fade-in duration (seconds), + Hover fade-out duration (seconds) |
| General | acts | Reset panel…, Delete panel… |
| Size and position | Attach to a frame | Target frame, Pick a frame, Detach, the status line, ~ Left, Right, Top and Bottom padding (px) |
| Size and position | Size | ~ Width (px), ~ Height (px), ~ Panel scale |
| Size and position | Position | ~ Anchor point, + Screen anchor point, ~ X offset, ~ Y offset |
| Size and position | Layer | ~ Frame strata, ~ Frame level |
| Background and border | Background | ~ Background texture, Background color, ~ Use class color |
| Background and border | Border | Border style, Border thickness (px), Border color, Use class color, ~ Border offset (px) |
| Accent bar | (no heading) | ~ Enable accent bar |
| Accent bar | Edges, Fill, Border | same rows; ~ Bar thickness (px), ~ Bar offset (px), ~ Border offset (px); all grayed while the bar is off |
| Artwork | Image, Layout, Orientation, Color and blending | same rows; ~ Artwork anchor point, ~ Artwork X offset (px), ~ Artwork Y offset (px); grayed where they do nothing |
| Label | (no heading), Text, Font, Position | same rows; ~ Font flags, ~ Label anchor point, ~ Label X offset (px), ~ Label Y offset (px); grayed while the label is off |

Panels > General > Visibility goes from 3 rows to 6, and Size and position > Position from 3 to 4. The ceiling is 12.

### Mockups

Panels > General, if D-2 and D-3 are both built:

```
Visibility
[ + Panel visibility: Always      v ] [ ~ Panel opacity      100% ]
[ ~ x Fade unless hovered           ] [ ~ Faded opacity        0% ]
[ + Hover fade-in duration    0.15  ] [ + Hover fade-out     0.30 ]

[ Reset panel...                    ] [ Delete panel...           ]
```

Without D-2, Panel opacity stands alone on the first line. Without D-3, the last line goes. The toggle now leads the
rows it governs.

Panels > Size and position > Position, if D-1 is built:

```
Position
[ ~ Anchor point: TOPLEFT         v ] [ + Screen anchor point: TOPLEFT v ]
[ ~ X offset                    20  ] [ ~ Y offset                -20    ]
```

Hover fade at its ends: 0 seconds shows or hides the panel at once; 1 second is a slow dissolve. At the defaults it
looks as it does today.

## Decisions

### D-1 Two anchor points instead of one mislabeled one

`SETTINGS:gap:settings/PanelEditorTabs.lua:relPoint`. Settles SC-1. **Recommended: build.**

| Field | |
|---|---|
| Element | the point of the screen a panel hangs from, `modules/Canvas.lua:592` |
| Kind | row |
| Control | a second dropdown of the nine points |
| Label and tooltip | The row there today becomes *Anchor point*: "The point of the panel pinned to the screen. Not read while the panel is attached to a frame. Default: CENTER." The new row is *Screen anchor point*: "The point of the screen the panel is pinned to, and what the offsets below are measured from. Not read while the panel is attached to a frame. Default: CENTER." |
| Default | CENTER, today's value (`core/Constants.lua:395`) |
| Range and units | the nine points of `C.POINTS` |
| Scope | profile, in the panel's record |
| Placement | Panels > Size and position > Position, side by side |
| Hot path | no |
| Apply | live |
| Stored key | none new: `relPoint` is stored already. The existing dropdown keeps writing `point`, so no panel moves |
| Test | the new row writes `relPoint` and the frame is anchored to it; the old row still writes `point` alone; both gray while attached |
| Smoke | set both to TOPLEFT with offsets 20 and -20: the panel sits just inside the top left corner of the screen |
| Clients | both |
| Follow-ups | the *Screen anchor point* lines in `docs/settings-panel.md` |

If it is not built, D-8 still corrects the words on the one row, because they describe the other point.

### D-2 Show one panel only in or out of combat

`SETTINGS:gap:modules/Canvas.lua:panel-visibility`. Settles SC-2. **Recommended: build.**

| Field | |
|---|---|
| Element | when one panel shows, `modules/Canvas.lua:202` |
| Kind | row |
| Control | dropdown |
| Label and tooltip | *Panel visibility*: "When this panel is shown. General visibility on the General page > Master controls still applies to every panel. Default: Always." |
| Default | Always, today's behavior |
| Range and units | Always, Only in combat, Only out of combat. No *Never*: *Enable this panel* answers that (`options-ui-§21`) |
| Scope | profile, in the panel's record |
| Placement | Panels > General > Visibility, first |
| Hot path | no. The combat edges already repaint for *General visibility*; they would also repaint when a drawn panel has a choice of its own, and only those panels |
| Apply | live |
| Stored key | new, additive |
| Test | the default draws as today; each choice at both combat edges; it combines with *General visibility*; an unlocked panel still shows; no repaint at a combat edge when no panel uses it |
| Smoke | set one panel to *Only in combat*: it appears when a fight starts and goes when it ends, and the others stay |
| Clients | both |
| Follow-ups | *Copy settings from panel* copies it; the `/pm panel` field list; `tests/perf.lua` has no combat-edge scenario, so the change adds one |

### D-3 How fast a panel fades under the cursor

`SETTINGS:gap:modules/Canvas.lua:hover-fade-durations`. Settles SC-3. **Recommended: build.**

| Field | |
|---|---|
| Element | the hover fade, `core/Constants.lua:163` |
| Kind | two rows |
| Control | two sliders |
| Label and tooltip | *Hover fade-in duration (seconds)*: "How long the panel takes to fade in once the cursor is over it. 0 shows it at once. Default: 0.15 seconds. Needs Fade unless hovered." *Hover fade-out duration (seconds)*: "How long the panel takes to fade out once the cursor leaves. 0 fades it at once. Default: 0.3 seconds. Needs Fade unless hovered." |
| Default | 0.15 and 0.3 seconds, today's values |
| Range and units | 0 to 1, step 0.05, seconds, the range of the Window tab's fades |
| Scope | profile, in the panel's record |
| Placement | Panels > General > Visibility, last line, grayed while *Fade unless hovered* is off |
| Hot path | hot. The two values join the painted spec the fade already reads, so the per-frame code reads two fields and nothing more; every write repaints the spec |
| Apply | live |
| Stored key | new, additive |
| Test | the defaults fade as today; 0 settles in one step with no division by zero; bounds hold on `/pm panel` |
| Smoke | set the fade-out to 1 second and move the cursor off: the panel dissolves slowly |
| Clients | both |
| Follow-ups | `docs/performance.md` argues the hover fade is cheap because it runs for 0.3 seconds at most. A player could now make it 1 second, so that text, and the deviation row that leans on it, are corrected in the same change. `tests/perf.lua` has no hover fade scenario; the change adds one |

The other choice is one pair for all panels under General. Per panel is recommended because the switch and the faded
opacity these two belong to are already per panel.

### D-4 Write down what stays fixed

`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. Settles SC-4. **Recommended: fixed**, all seventeen rows of the draft
below, as a new `## Fixed by design` section at the end of `docs/settings-panel.md`. No code changes. Any row can be
taken out and built as a setting instead.

### D-5 to D-12 Words, one decision per tab

Each is **recommended: fix**. The wording follows one pattern: the unit goes in the label, "Default: ..." follows what
the row does, and "Needs <row>." comes last. A row that does nothing is grayed. No label change touches a stored value,
and `/pm` keeps its field names.

| Decision | Id | Findings | Consequences |
|---|---|---|---|
| D-5 | `SETTINGS:words:General/Moving panels` | SR-1 to SR-3 | *Grid size (px)* grays while *Snap to grid* is off |
| D-6 | `SETTINGS:words:General/New panels` | SR-4 to SR-6 | *Default opacity* reads 100% where it read 1 |
| D-7 | `SETTINGS:words:Panels/General` | SR-7 to SR-9 | both opacities read as a percent; *Fade unless hovered* moves ahead of *Faded opacity*, which grays while it is off |
| D-8 | `SETTINGS:words:Panels/Size and position` | SR-10 to SR-15 | the paddings gray while the panel is not attached |
| D-9 | `SETTINGS:words:Panels/Background and border` | SR-16, SR-17 | wording only |
| D-10 | `SETTINGS:words:Panels/Accent bar` | SR-18 to SR-21 | the tab grays below its switch while the bar is off; *Bar opacity* reads as a percent |
| D-11 | `SETTINGS:words:Panels/Artwork` | SR-22 to SR-27 | with no artwork, everything below *Artwork* grays; under Stretch, Fill or Tile the rows that fill ignores gray |
| D-12 | `SETTINGS:words:Panels/Label` | SR-28 to SR-33 | the tab grays below its switch while the label is off; *Font outline* becomes *Font flags*, as in every other Ka0s addon |

Words that are not just a unit or a default sentence:

| Row | New words |
|---|---|
| Grid size (px) | "The grid a dragged panel snaps to, in pixels. Default: 4 px. Needs Snap to grid." |
| The four Moving panels rows | the note about unlocking stays, before the default sentence |
| Width (px) | "Width of the panel, in pixels. Not read while the panel is attached to a frame. Default: 240 px." |
| Height (px) | "Height of the panel, in pixels. Not read while the panel is attached to a frame. Default: 120 px." |
| X offset | "Horizontal offset from the anchor, in pixels. Not read while the panel is attached to a frame. Default: 0 px." |
| Y offset | "Vertical offset from the anchor, in pixels. Not read while the panel is attached to a frame. Default: 0 px." |
| The four paddings (px) | "How far this side of the panel reaches past the same side of the target frame. Positive makes a margin around the frame; negative pulls the side in. Default: 0 px. Needs Target frame." |
| Fill | "Stretch ignores Artwork scale" in place of "Stretch ignores Scale" |
| Artwork anchor point | "The point of the artwork pinned to the same point of the panel, and what the offsets below are measured from." |
| Label anchor point | "The point of the label pinned to the same point of the panel, and what the offsets below are measured from." |
| Font flags | keeps the addon's tooltip, because the list offers no Monochrome (#2) |
| Font size | the library's own tooltip |
| The chat line on dragging an attached panel | "Panels > Size and position > Attach to a frame" |

The default sentences on *Width (px)*, *Height (px)*, *Frame strata* and *Panel opacity* name the shipped values. General >
New panels can change what a new panel starts with, and the *Reset panel…* tooltip already says so. Composed rows take "Needs ..." through the composer's `needs` field, never by editing its text.

### D-13 The account-wide opening on Minimap button

`SETTINGS:words:General/Master controls`. Settles SR-34. A library finding: nothing changes here. **Recommended:**
report it on LibKa0s, so every addon gets the opening sentence at its next re-vendor.

## Standards check

| Rule | Result |
|---|---|
| Landing page, Profiles page (`options-ui-§5`, §3) | untouched |
| *Master controls* first, with its canonical set (§15, anti-pattern #68) | holds |
| Tabs: five on General, six on Panels, at least two lines each (§13, #69) | holds |
| Headings: a lone switch leads its tab with no heading (§7, #71) | holds |
| Load-on-demand options (§5) | three pages; not reached |
| Class-color companion beside every swatch, never grayed for it (§17) | holds. Graying a swatch under a tab's own switch is a different parent and is allowed |
| *Advanced* (§30) | not used: the two fade rows belong beside the switch that needs them |
| Skin tab, test mode through *Lock frame* (skinning, preview-mode) | untouched |
| New stored fields are additive (`savedvariables-§1`) | no migration step |
| Density (§34) | highest section after the change: 6 rows of 12 |

No change deviates from the standard.

## Trade-offs

- **Graying costs nothing at rest.** A grayed row keeps its value. It does mean a panel's label cannot be styled before
  the label is turned on.
- **Test churn.** The cases that pin labels and tab contents (`tests/test_options_groups.lua`,
  `tests/test_panels_page.lua`, `tests/test_settings_layout.lua`) move with D-5 to D-12.
- **File size.** `settings/PanelEditorTabs.lua` is at 1015 lines and `modules/Canvas.lua` at 1197, both under the 1500 cap.
  PM-070, still open under the audit, covers splitting them. If both are approved, split first.
- **Smoke records.** Signed-off rows keep their sign-off. New rows get a blank Result.

## Fixed by design, draft

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| How often the cursor is checked for *Fade unless hovered* | `modules/Canvas.lua:674` | 0.1 seconds | A cost control with no meaning to a player: the wait cannot be seen, and a shorter one costs a check of every faded panel more often | a player reports a panel reacting late to the cursor | pending |
| How long a mouse-wheel nudge waits before it is stored | `core/Constants.lua:151` | 0.3 seconds | It joins a run of wheel clicks into one write. The panel already moves as you scroll, so the wait is never seen | a wheel change is lost, or the client gives sliders a wheel release | pending |
| When a repaint is spread over frames | `core/Constants.lua:157` | above 15 panels, 8 a step | It keeps one frame short. Another value could only bring a hitch back | a frame budget fails, or panels are seen arriving one by one | pending |
| How long after login the first-run skin picker opens | `core/SkinSetup.lua:280` | 2 seconds | It keeps the window off the login frame, and it opens once per profile, before anyone could have set it | the picker is offered more than once per profile | pending |
| Offset of the label shadow | `core/Constants.lua:280` | 1 px right and down | The library Font shadow is an on/off switch in every Ka0s addon; an offset would make this one block differ | the library font block gains a shadow offset | pending |
| A panel label is one line, cut short with an ellipsis | `modules/PanelLabel.lua:97` | no wrap | Ruled with #2 on 2026-12-13. A wrapped label would need a height, a spacing and a vertical alignment to be placed | a player asks for text on more than one line | pending |
| Longest label text | `core/Constants.lua:113` | 128 characters | One line that is cut at the panel width never shows more; the cap keeps a pasted page out of the saved file | labels gain a second line | pending |
| A background texture repeats across the panel | `modules/Canvas.lua:464` | repeated both ways | Shared background textures are made to repeat. Stretching is what Artwork > Fill is for | a player asks to stretch a background texture | pending |
| The accent bar texture is turned on the left and right edges | `modules/Canvas.lua:444` | a quarter turn | Bar textures are drawn lying down, so an upright bar shows the shading the wrong way without the turn | a shared texture made for upright bars turns up | pending |
| Size and place of the name on an unlocked panel | `modules/Unlock.lua:133` | the game font, centered | A dragging aid that exists only while panels are unlocked; Show names while unlocked removes it, and its font follows the skin | a player cannot read the name on a small panel | pending |
| The unlock outline draws at High or above | `core/Constants.lua:326` | High | A lower layer would bury the outline under other windows, and the panel could not be found to drag it | the outline is seen covering a window the player needs while dragging | pending |
| An unlocked panel is shown at its full opacity, even when it is off or faded | `modules/Unlock.lua:281` | always | A panel you cannot see cannot be placed | unlocking gains a mode that is not for moving panels | pending |
| Unlocked panels lock when combat starts and unlock after it | `modules/Unlock.lua:547` | always | An unlocked panel takes the mouse, so clicks meant for the fight would land on it | a player asks to move panels in combat | pending |
| An attached panel hides while its target is hidden | `modules/PanelAttach.lua:193` | always | The panel is the backdrop of that frame, and a hidden frame can give no size to follow | a player asks to keep a backdrop while its frame is hidden | pending |
| Starting values of a new panel other than size, strata and opacity | `core/Constants.lua:385` | the shipped template | Copy settings from panel already starts a panel from any look the player has made, border, bar, artwork and label included | a player asks for a default look for new panels | pending |
| Which chat lines the addon prints | `modules/Unlock.lua:209`, `modules/Unlock.lua:562`, `settings/Slash.lua` | each answers a command, or says once why panels locked or would not move | The line is the only answer a command or a refused drag gives; silencing it would leave the player with nothing happening | a line is added that prints without the player doing something, or a player calls one spam | pending |
| Row heights, gaps and column widths on the settings pages | `settings/PanelEditorTabs.lua:139` | two columns, 6 px between rows | Geometry inside a complex window (options-ui-§25), shared with every Ka0s settings page | the library gains a compact layout | pending |
