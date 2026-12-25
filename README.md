# Panel Master (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1642836)
<br>
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-1351%2F1351_passing-green)

![Panel Master: Plain backdrop panels behind your UI](https://media.forgecdn.net/attachments/2387/41/panelmaster-showcase-gif.gif)

Panel Master draws plain backdrop panels behind your UI, so separate frames read as deliberate
groups.

A panel is a rectangle with a color, a border and a position. It holds nothing, and it never moves
or touches another addon's frames, so your action bars, chat window and unit frames stay exactly
where their own addons put them, with something deliberate behind them.

If you have used kgPanels, or the panels built into ElvUI, this will feel familiar.

Supports Retail and WoW Forever.

## Screenshots

**_Give your UI a backdrop_**

![Give your UI a backdrop](https://media.forgecdn.net/attachments/2387/42/panelmaster-showcase-01-jpg.jpg)

**_As many panels as you want_**

![As many panels as you want](https://media.forgecdn.net/attachments/2387/43/panelmaster-showcase-02-jpg.jpg)

**_Put a picture in any panel_**

![Put a picture in any panel](https://media.forgecdn.net/attachments/2387/44/panelmaster-showcase-03-jpg.jpg)

**_101 pieces, ready to use_**

![101 pieces, ready to use](https://media.forgecdn.net/attachments/2387/45/panelmaster-showcase-04-jpg.jpg)

**_Your class color, on any panel_**

![Your class color, on any panel](https://media.forgecdn.net/attachments/2387/46/panelmaster-showcase-05-jpg.jpg)

**_Nine skins, your panels untouched_**

![Nine skins, your panels untouched](https://media.forgecdn.net/attachments/2387/47/panelmaster-showcase-06-jpg.jpg)

## Usage

### Getting started

A fresh install draws nothing, because you have no panels yet. Once you make some, they stay
locked: they ignore the mouse, and clicks go straight through to whatever is on top. `/pm unlock`
makes them draggable and `/pm lock` locks them again, as does **Lock frame** on General > Master
controls. Unlocking is the addon's test mode: every panel shows at full opacity with a gold outline
and its name, even one you switched off or one General visibility is hiding, and locking puts each
back the way it was. If you pull while unlocked, the panels lock for the fight and unlock again when
it ends. Panels, and the debug console, fade in when they show and out when they hide; General >
Window sets how long each way takes, or turns the fade off.

Setting up a panel starts with these two steps. Styling it, a target frame and artwork follow under
their own headings below.

- Make it. Type `/pm new ChatBG`, or type a name into **New panel** at the top of the Panels page
   and press Enter. The panel turns up in the middle of the screen as a dark block with a
   class-colored strip along its top. The **Panel** picker beside that box chooses which panel the
   page is editing.
- Move it into place. Unlock and drag each panel where it belongs. Dragging snaps to a four-pixel
   grid, which keeps a row of panels level; General > Moving panels makes the grid finer or turns
   snapping off. To move just one panel, tick **Unlock this panel** on its General tab instead.

### The Panels page

The Panels page edits one panel at a time, under six tabs. Size and position takes exact numbers,
the frame strata and the frame level, while Background and border and Accent bar cover the look. The
Label tab writes a line of text on the panel, such as "Damage Meter", once you tick **Enable
label**, in the font, size, outline and color you choose, pinned to any corner, edge or the middle.
Opacity, and a fade that keeps the panel dim until you hover it, sit on the General tab under
Visibility. Any of the colors can follow your class color. Small changes are quicker from chat: `/pm
panel ChatBG width 420`, or `/pm panel ChatBG labelEnabled true` and then `/pm panel ChatBG
labelText Damage Meter` for a label.

The Artwork tab puts a picture inside the panel: one of the bundled pieces, a Sunn art pack you
already have, or a texture of your own. [Panel artwork](#panel-artwork) below goes through every
setting.

Your second panel doesn't have to start from nothing: **Copy settings from panel**, on the General
tab, copies everything from another panel except its name and position. The same tab switches a
panel off with **Enable this panel**, and deletes or resets it, asking first. From chat, `/pm delete
ChatBG` deletes a panel and `/pm rename ChatBG Chat Backdrop` renames one.

### Target frames

A panel can sit behind a frame if you want it to follow one. On the Size and position tab, type a
frame's name into **Target frame** (or press **Pick a frame** and click it), and the panel takes
that frame's size and place, follows it when it moves or resizes, and hides when it hides. The four
paddings set how far each side reaches past the frame. From chat: `/pm panel ChatBG attachTo
ChatFrame1`. **Detach**, or `attachTo none` from chat, lets go. If the frame doesn't exist yet, the
panel stays where you put it until it does. While unlocked, the panel's name says which frame it
follows, and whether that frame is hidden or hasn't turned up yet.

### The General page and profiles

The General page holds what applies to every panel at once. Master controls has **Enable Ka0s
Panel Master** (`/pm enable` and `/pm disable`), **General visibility** (always, only in combat,
only out of combat, or never), a **Master scale** and **Master opacity** that multiply each panel's
own, **Lock frame**, the minimap button, **Recover panels**, and **Reset position**, which puts every
panel back in the middle of the screen. Moving panels sets the grid, the unlock outline's thickness
and whether names show while unlocked. New panels sets the size, strata and opacity a new panel
starts with: 240 by 120, `LOW` and fully opaque.

Every character shares one set of panels unless you give one its own profile on the Profiles page;
`/pm profile Raid` switches to a profile called Raid, and `/pm profile` on its own lists them. The
minimap button opens the settings on a left-click, and its right-click menu turns the addon on or
off, locks or unlocks your panels, and opens the settings or the skin picker.

### Skins

The first time you log in, a skin picker asks how the addon's own windows should look, and
`/pm skin` opens it again any time. Picking a skin previews it with your panels unlocked, so you see
it on their outlines and names (the eye button beside the list locks and unlocks them). **Apply**
keeps it, and closing without applying puts back the skin and the lock you had. A fresh install
starts on Ka0s Default on Retail and WoW Forever on the Forever client. The **Skin** tab on the
General page changes it too, and can take the look from EllesmereUI, swap the font and texture, set
where text gets an outline, and copy your choice to every other Ka0s addon you have loaded. A skin
colors the unlock outlines and the debug console, and the settings pages too if you untick **Ignore
settings panel**. It never touches your panels.

Everything is on the addon's page under Settings → AddOns, which a bare `/pm` opens, and
`/pm help` (or `/panelmaster help`) lists every command.

## How panels work

WoW draws every frame in one of eight layers, called frame strata, and a frame in a higher layer
always covers one in a lower layer. Strata is what makes a panel a backdrop rather than an
obstruction. New panels start in `LOW`, above the game world and Blizzard's parchment art but under
almost every interface frame. You can move a panel to any of the eight. `BACKGROUND` puts it under
everything, while `DIALOG` and above also cover confirmation popups, the debug console and the
Settings window, which is occasionally what you want and usually not. Within one layer, **Frame
level** on the Size and position tab decides which of two overlapping panels draws in front: the
higher level wins. Two overlapping panels on the same layer and level can show through each other,
so give them different levels.

A locked panel never takes your mouse, whatever its layer, and that holds with **Fade unless
hovered** on too: the panel watches the cursor without claiming the click. While panels are
unlocked, the gold outline and name draw above the action bars even for a panel behind them, and a
panel at `DIALOG` or above stops taking the mouse while one of Panel Master's confirmation popups is
open, so the popup's buttons always get your click.

The **accent bar** is a thin colored strip running the full length of an edge, the look BenikUI's
panels are known for, and it is on out of the box. Tick the edges you want and pick a thickness, or
push the offset positive to detach it into a floating stripe. It draws above the panel's border, can
carry a thin border of its own, and takes any status-bar texture you have installed. Untick **Enable
accent bar** for a plain block.

### Anchoring other things to a panel

*This only matters if you write your own UI code or edit a config that takes frame names.*

Every panel has a frame name built from the name you gave it when you created it:
`PanelMaster_Panel_` followed by that name, with anything that is not a letter or number turned into
an underscore. A panel created as **Chat BG** is `PanelMaster_Panel_Chat_BG`. Letters outside A-Z
are written as hex codes, so a panel created as **Ärger** is `PanelMaster_Panel_C384rger`. Other
addons can anchor to that name:

```lua
myFrame:SetPoint("TOPLEFT", "PanelMaster_Panel_Chat_BG", "TOPLEFT", 4, -4)
```

The frame name never changes. Renaming a panel leaves it alone, so anything anchored keeps following
the panel, but you can no longer work the frame name out from the panel's name. Hover the **Panel
name** box in the settings window to see it.

### Panel artwork

A panel can carry a picture as well as a color: one of the bundled pieces, a Sunn art pack, or a
texture file of your own. The art is clipped to the panel, so art that is offset or scaled up cannot
spill over the rest of your UI. Panels start with no artwork, and everything below is on the panel's
**Artwork** tab.

#### What you can set per panel

| Setting | What it does |
|---|---|
| Artwork | Which piece. **None**, one of the bundled pieces, or **Custom path…** for your own file. |
| Custom texture path | The texture to draw when **Custom path…** is picked. Switching to a bundled piece and back keeps what you typed. |
| Artwork color / Use class color | Tints the art. The white-on-black pieces get their color from the tint. |
| Desaturate | Drains the art to grayscale before the tint, so tinting full-color art gives a clean version of your color instead of mud. Off by default. |
| Blend mode | **Normal** paints over the panel and obeys the image's transparency. **Glow** adds the art's light instead: it can only brighten, and reads as a lit emblem over a dark panel. |
| Artwork opacity | How solid the art is, on top of the panel's own opacity. |
| Fill | **Native size** draws it at its authored pixel size; **Stretch** fills the panel exactly and ignores scale; **Fill (crop)** covers the panel and crops the overflow; **Fit (contain)**, the default, fits the whole image inside the panel; **Tile** repeats it across the panel. |
| Artwork position, Artwork X offset, Artwork Y offset | Where the art sits in the panel. Only **Native size** and **Fit (contain)** use it; the other fills cover the panel, so there is nothing to move. |
| Artwork scale | 0.1 to 4. On **Fill (crop)** it zooms the crop; **Stretch** ignores it. |
| Rotation, Flip horizontal, Flip vertical | Quarter turns and a horizontal and vertical mirror. Flips apply first, then the rotation. |
| Draw layer | **Behind background**, **Above background** (the default), or **Above border and accent**. |
| Fit to artwork | A button beside the custom texture path box that resizes the panel to the art's exact pixel size, taking scale and rotation into account: a bundled piece gives 1024×1024, or 512×512 at scale 0.5, and a three-section Sunn bar turned 90° gives 256×1536. Drag the panel back down afterwards if that is too big. With no artwork, or art that is not installed, it says so and changes nothing. |

#### Bundled artwork

The addon ships with 100+ images from [warcraft.wiki.gg](https://warcraft.wiki.gg/), upscaled and
enhanced by the author. The originals are published under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) and the upscales ship under the same
license. If you reuse them, credit the source and keep them under CC BY-SA 4.0.

![Bundled artwork](https://media.forgecdn.net/attachments/2387/45/panelmaster-showcase-04-jpg.jpg)

#### Sunn - Viewport Art packs

If you have [Sunn - Viewport Art](https://www.curseforge.com/wow/addons/sunn-viewport-art) or any
of its [official art packs](https://www.curseforge.com/members/sunn6/projects) installed, their
themes appear in the artwork dropdown under **Sunn ->**. Panel Master reads them off your disk and
bundles nothing. It lists only the packs you actually have, and one you uninstall drops off at the
next login. Sunn itself doesn't need to be enabled: Panel Master knows what the twelve official packs
contain and draws them from their folders. That matters because the original addon hasn't been
updated for WoW 12.x.x and shows up as incompatible, while its art packs still work here. Panel
Master borrows only the artwork, not the viewport letterboxing; if you want that too, say so on the
issue tracker.

A Sunn theme is several files laid side by side into one wide bar, and each theme is one dropdown
entry. Every setting above treats the bar as one wide image: **Fit (contain)** fits the entire bar,
**Fill (crop)** may leave only the middle section on screen, a 90° rotation stacks the sections
vertically, and a horizontal flip reverses their order. **Fit to artwork** gives you the bar at its
authored size, 1536×256 for a typical three-section theme. Some packs carry a transparent strip
along the top, which Sunn uses to hang the art over the game world. Panel Master trims it so the art
sits flush and **Fit to artwork** measures only what you see. **Tile** repeats the whole bar, not
each section, and is capped so one panel cannot cost hundreds of textures (past the cap you get
fewer, larger repeats). A tiled bar keeps its transparent strip, so it shows its gaps.

#### Using your own artwork

Any picture can become panel artwork, but it has to be a `.tga` or `.blp` inside an addon folder,
addressed the way the game addresses it, e.g. `Interface\AddOns\MyStuff\art\crest.tga`. The game
cannot read `.png` or `.jpg`, and a path it cannot resolve draws nothing and raises no error.

The converter this addon's own art was made with is yours to use, and you do not have to be a
developer to run it. It turns any image into the TGA the client wants, upscaling a source that is too
small, adding transparency if the image has none, and cleaning up the halo an upscaler smears along
every edge:

```bash
python3 tools/artwork/artwork_cleaner.py --single ~/Pictures/crest.png
python3 tools/artwork/artwork_cleaner.py --batch  ~/Pictures/art ~/my-wow-art
```

`--single` writes the `.tga` beside the image; `--batch` converts a whole tree into a folder of your
choosing. It needs Python with [Pillow](https://python-pillow.org/) and numpy, and lives in the
[source repo](https://github.com/tusharsaxena/PanelMaster), not in the addon you downloaded. Put the
result in a folder under `Interface\AddOns\` and point **Custom texture path** at it.

A good file is a 32-bit TGA with an alpha channel, square, with a power of two on both sides, since
WoW cannot wrap any other size and **Tile** needs to. Make the background truly transparent (alpha 0,
not white or black), because the panel's own fill shows through it.

To get a piece added to the bundled set, open an issue. The art has to be redistributable: CC0, MIT
and public domain are fine; non-commercial or no-derivatives licenses are not, and neither is traced
Blizzard art. The full conversion guide, including how to pick good sources, is in
[the artwork guide](https://github.com/tusharsaxena/PanelMaster/blob/master/docs/artwork-spec.md).

## FAQ

| Question | Answer |
|----------|--------|
| Does this move my frames around? | No. It never touches another addon's frames, or Blizzard's. It only draws its own rectangles behind them, so you still move a frame with whatever addon owns it. |
| Can I put a frame *inside* a panel? | No, and that is on purpose. A panel is scenery, and nothing is ever parented into it. |
| Will a panel block my clicks? | Not when locked. Clicks, tooltips and keybinds pass straight through to whatever is on top. It only takes the mouse while unlocked, so you can drag it. |
| Do my panels follow me to my alts? | Yes, by default. Every character starts on the same shared profile. Give a character its own profile on the **Profiles** page to make it differ. |
| How many panels can I have? | As many as you like. They are cheap: a panel is a handful of flat textures and it costs nothing while it sits there. |
| There is so much artwork bundled with this addon. Will it affect my performance? | No. The bundled art costs disk space and nothing else. WoW loads a texture only when something on screen draws it, so the only art in memory is the art your panels actually use. |
| Do I need Sunn - Viewport Art installed? | Only its art packs, and only if you want its themes in the artwork list. Sunn itself does not have to be enabled. |
| Does it work without any other addons? | Yes. It needs neither ElvUI nor any other suite, and runs fine alongside them. |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| I made a panel and cannot see it | It may be behind something opaque: `/pm unlock` outlines and names every panel regardless. It may be switched off: `/pm panels` lists every panel in the debug console, a disabled one in gray. Or the whole addon is off, which `/pm panels` also tells you, naming `/pm enable`. |
| A panel has ended up off the edge of the screen | `/pm recover` brings every stray panel back into view. It never runs by itself, so a panel you deliberately parked half off-screen stays exactly where you put it. |
| I unlocked panels but nothing became draggable | You were in combat, so the unlock was queued rather than applied, and you will have seen a gray notice saying so. It happens by itself the moment you leave combat. |
| My unlocked panels locked when I pulled | That is deliberate, because draggable frames get in the way mid-fight. A gray notice says so, and they unlock again when combat ends unless you `/pm lock` during the fight. |
| `/pm config` says it cannot open during combat | The game won't let an addon switch the settings window in combat. Run it again once you are out. |
| The settings page is covered with "Settings are locked during combat." | Nothing is wrong. Settings cannot change in combat, and the page comes back when combat ends. |
| I picked a texture and the panel went plain | The texture came from another addon that is no longer loaded. Panel Master keeps your choice and draws a flat fill until that addon is back. |
| I picked artwork and nothing appeared | For your own file, check the path: WoW loads a `.tga` or `.blp` only from inside an addon folder, and a path it cannot resolve draws nothing, with no error. Check the file is a power of two on both sides too. For a bundled piece, check the **Draw layer**: **Behind background** hides the art under the panel's fill unless that fill is transparent. |
| The addon will not let me create a panel with a name | Two panels cannot share a frame name, and the frame name ignores punctuation and spacing, so "Chat BG" and "Chat-BG" clash. A name can also look free: a panel *created* as "Alpha" and later renamed still holds `PanelMaster_Panel_Alpha`, and the message names the panel holding it. Only creating is refused for this, never renaming. |
| I renamed a panel and want to know its frame name | It still reflects the name the panel was *created* with. Hover the **Panel name** box in the settings window to see it. |
| I cannot address a panel whose name has spaces | `/pm panel` and `/pm rename` read only the first word as the name. Use the id `/pm panels` prints beside each name instead: `/pm panel 3 alpha 0.5`. |
| I dragged a panel and it jumped somewhere slightly different | Snap to grid is on. Untick **Snap to grid**, or lower **Grid size**, on the General page > Moving panels. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/pm debug on` and reproduce the bug.
- Type `/pm diagnostics`.
- If the debug window isn't open, open it with `/pm debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs and feature requests are tracked at
[github.com/tusharsaxena/PanelMaster/issues](https://github.com/tusharsaxena/PanelMaster/issues).
Please file them there rather than in comments, because that is the one place the project's to-do
list lives. If it looks like a bug, follow [Reporting a bug](#reporting-a-bug) above.

## Version History

| Version | Date | Highlights |
|---------|------|------------|
| 2.1.0 | 2026-12-17 | - Added a label to panels: one line of text such as "Damage Meter", in the font, size, outline and color you choose, pinned to any corner, edge or the middle, from the new **Label** tab or `/pm panel <name> labelText`<br>- A panel can sit behind another frame. Name it in **Target frame** or press **Pick a frame**, and the panel takes that frame's size and place, follows it when it moves or resizes, and hides when it hides, with a padding for each side<br>- The **Fade unless hovered** option now fades over a fraction of a second instead of snapping, and panels fade in when they show and out when they hide, timed (or turned off) on the new General > **Window** tab<br>- Dragging the Width, Height, Panel scale and offset sliders moves the panel as you drag, and a mouse-wheel nudge on them is now saved<br>- Checked with lint, the unit tests and the complexity scan. Panel Master has no offline performance scenarios, so performance was not measured for this release |
| 2.0.0 | 2026-12-13 | - Added support for WoW Forever alongside Retail, and updated for game patch 12.1.7<br>- Added skins: a skin picker on your first login, `/pm skin` to open it again, and a **Skin** tab on the General page. Pick a Ka0s skin or take the look from EllesmereUI. The skin colors the unlock outlines, the debug console and, if you want, the settings pages, but never your panels<br>- Regrouped the settings pages and renamed several options. The Panels page has five tabs, and opacity and fade moved onto its **General** tab under **Visibility**<br>- While unlocked, outlines and names now draw above your action bars. Panels you unlocked before a pull lock for the fight and unlock again when it ends, and Delete, Reset and Defaults won't run in combat<br>- `/pm panels` lists each panel with its id, so `/pm panel 3 alpha 0.5` reaches a panel whose name has spaces<br>- Checked with lint, the unit tests and the complexity scan. Panel Master has no offline performance scenarios, so performance was not measured for this release |
| 1.3.0 | 2026-10-09 | - A Frame level slider (0-100) on the Position and size tab, just under Frame strata<br>- `/pm profile` lists your profiles and `/pm profile Raid` switches to one. It refuses a profile that doesn't exist and won't switch in combat<br>- Delete and Reset in the panel editor now ask first and name the panel. The delete-all prompt names the profile, since every character on it loses those panels<br>- Panels with non-English names (Cyrillic, Chinese, Korean, accented letters) no longer clash, and the duplicate-name check ignores case in accented Latin, Greek and Cyrillic<br>- `/pm recover` repairs a panel whose position became NaN, and panel numbers now refuse `nan` and `inf`<br>- Checked with lint, the unit tests and the complexity scan. Panel Master has no offline performance scenarios, so performance was not measured for this release |
| 1.2.0 | 2026-09-27 | - A minimap button, also in Titan Panel, ElvUI data texts and Bazooka, with a status tooltip. Left-click opens settings; right-click toggles Enabled and Locked<br>- `/pm enable` and `/pm disable` turn the addon fully off and back on without unloading it<br>- `/pm diagnostics` writes a report to attach to bug reports. It replaces the retired `/pm debug dump`<br>- Test mode is gone: unlocking now shows every panel with its outline and name. A bare `/pm` opens settings, and the settings page locks during combat<br>- Fixes: the Panels page picker and create box show again, `/pm set settings.visibility` works, combat visibility switches the moment combat starts, and `/pm recover` handles scaled panels |
| 1.1.1 | 2026-09-11 | - A rebuild of 1.1.0 with no functional changes: the release build was re-triggered |
| 1.1.0 | 2026-09-10 | - Page-wide actions moved onto a **General** first tab, and **Create** and **Edit** now sit above the tab strip<br>- Fixed the page band failing when it was built before the canvas existed<br>- Fixed the landing tagline wrapping onto a second line<br>- The **Defaults** tooltip no longer implies your panels are safe from the reset<br>- Updated for game patch 12.1.0 |
| 1.0.0 | 2026-08-07 | - First release: create, place and style as many backdrop panels as you like<br>- LibSharedMedia background and border textures, with a class-color option for both<br>- Accent bars along any edge, with their own texture, border and class color<br>- Per-panel scale, mouseover-only fade, and all eight frame strata<br>- Per-panel artwork from the bundled catalog, your own texture, or a Sunn - Viewport Art pack you already own, with tint, desaturate, blend mode, fill, position, scale, rotation, flip, draw layer and fit-to-artwork<br>- Fixed frame names so other addons can anchor to a panel, unaffected by renaming<br>- Global and per-panel unlock with snap-to-grid, test mode and copy-settings-between-panels<br>- Full command-line control and AceDB profiles |

## Credits

The bundled panel artwork comes from [warcraft.wiki.gg](https://warcraft.wiki.gg/), AI-upscaled to
the sizes the client wants and redistributed under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), the same license as the originals.

The debug console's copy, clear, minimize, expand and close marks, the skin picker's settings gear and eye, and the small
marks beside skinned controls are from [Open Iconic](https://github.com/iconic/open-iconic) by
Waybury, MIT-licensed. Only the icons the addon draws are shipped, with their license text beside
them.
