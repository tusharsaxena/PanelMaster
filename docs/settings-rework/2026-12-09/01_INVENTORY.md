# 01 — Inventory and diagnosis (2026-12-09)

Phase 1 of `/dev-copilot:wow-settings-rework` (dev-copilot 2.13.1) over the whole PanelMaster
settings panel. Read-only on addon code.

**Standard.** Ka0s WoW Addon Standard **v2.128.0 (2026-12-08)**, read from the sibling checkout
`../WowAddonStandards` at `913f5eb`, clean and equal to `git ls-remote origin master`. Sections read
whole: `options-ui`, `skinning`, `preview-mode`, `launcher`, `savedvariables`, `localization`,
`testing`, `documentation`, `anti-patterns`.

**Library.** The vendored LibKa0s **v1.129.0** (`CLAUDE.md` provenance line). Renderer rules below
are read from `libs/LibKa0s/`, not from memory.

**Prior work this builds on.** There is no earlier `docs/settings-rework/` bundle. The last layout
pass was **PM-LY** (Ka0sAddonsCommonTasks `docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/`, item 020;
commits `87b524c`, `19a493a`, `a9196ed`). It renamed *Editing* to *Moving panels*, built the
*Size and position* tab with its three headings, moved *Recover panels* onto the composer's
`leadButton`, and reworded most tooltips. That pass is taken as settled. This bundle does not
re-argue it. It covers only what the standard has added since, and what PM-LY left alone.

**Deviation register.** `docs/ARCHITECTURE.md` → `## Documented deviations` holds four rows
(`performance-§1`, `events-frames-taint-§8`, `frame-layering-§1`, `localization-§1`). None of them
touches settings layout or words. The `frame-layering-§1` row permits all eight strata on both
strata rows, and the `localization-§1` row is why no settings string goes through `NS.L`, so this
rework touches no locale key.

**Fresh audit.** `docs/audits/2026-12-08/` (standard v2.127.0) raised no `options-ui` finding. Side
findings S1 to S3 in `02_PROPOSAL.md` are therefore new.

---

## 1.1 The row inventory

### Pages

| Page key | Title | Built by | Strip | Defaults button |
|---|---|---|---|---|
| (parent) | Ka0s Panel Master | `O.BuildLandingPage` via `NS.SetBuildMain` (`settings/Panel.lua:260-273`) | none (options-ui-§13 exemption) | none |
| `general` | General | `O.RenderTabbedSchema(c, "general", afterGroup, nil, { tabs = { skinTab() }, untabbedSkipRender = true })` (`settings/Panel.lua:359-392`) | 4 tabs, library-drawn | The global reset (`P:RestoreDefaults` → `Sl:ConfirmResetAll`). Tooltip is hand-written, `settings/Panel.lua:363` |
| `panels` | Panels | `NS.PanelEditor:BuildPage` and `:Rebuild` (`settings/Panel.lua:416-455`). The editor draws its own strip with `H.TabStrip` over `EDITOR_TABS` (`settings/PanelEditor.lua:471-490`) | 6 tabs, host-drawn | *Delete every panel* (`KA0S_PANELMASTER_DELETEALL` popup). Tooltip `settings/Panel.lua:420` |
| `profiles` | Profiles | AceDBOptions through AceConfigDialog (`settings/Panel.lua:467-506`) | none (options-ui-§13 exemption) | none |

Three sub-pages, Profiles included. That is under the five-page line in `options-ui-§4`.

The Profiles page registers only when AceDBOptions, AceConfig and AceConfigDialog are all present
(the `if not (AceDBOptions and AceConfig and AceConfigDialog and NS.db)` guard in that builder). It holds no host rows, so that guard costs nothing.

### General page: schema rows (`settings/Schema.lua`, plus the composed block)

`rowsForPage("general")` returns the whole `S.Schema` (`settings/OptionsSetup.lua:251-254`). Tab order
is declaration order. `S:InstallMaster` splices the composed Master controls block at the head
(`settings/Schema.lua:681-858`, `R.AddRows(rows, 1)`).

| Path | Page | Tab (`group`) | Subsection | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `settings.enabled` | general | Master controls | — | bool (composed) | — | `modules/Canvas.lua:201`; latch via `NS.RefreshEnabled` | The whole addon (stand-down) |
| `settings.visibility` | general | Master controls | — | string (composed) | — | `modules/Canvas.lua:202, :910` | Every panel (when drawn) |
| `settings.scale` | general | Master controls | — | number (composed) | — | `core/Util.lua:342` | Every panel's effective scale |
| `settings.alpha` | general | Master controls | — | number (composed) | — | `modules/Canvas.lua:89` | Every panel's opacity |
| `state.locked` | general | Master controls | — | bool (composed, sessionOnly) | — | `NS.State.unlocked`; `modules/Unlock.lua` | Every panel's drag handle and unlock overlay |
| `state.debugConsole` | general | Master controls | — | bool (composed, sessionOnly) | — | `NS.DebugLog` | The debug console window |
| `global.minimap.shown` | general | Master controls | — | bool (composed; store `global.minimap.hide`) | — | `NS.Launcher:SetShown` | The minimap button |
| *(leadButton)* Recover panels | general | Master controls | — | act | — | `Sl:CliRecover` | Off-screen panels' positions |
| *(pair)* Reset position / Reset all settings | general | Master controls | — | acts | — | `Registry:ResetPositions`; `Sl:ConfirmResetAll` | Every panel's position; the profile |
| `settings.showLabels` | general | Moving panels | — | bool | — | `modules/Unlock.lua:246` | The unlock overlay (name label) |
| `settings.unlockOutlineSize` | general | Moving panels | — | number | — | `modules/Unlock.lua:159` | The unlock overlay (outline) |
| `settings.snapToGrid` | general | Moving panels | — | bool | — | `modules/Unlock.lua:54` | A decision: drag-stop position rounding |
| `settings.gridSize` | general | Moving panels | — | number | — | `modules/Unlock.lua:57` | A decision: drag-stop grid |
| `settings.defaultWidth` | general | New panels | — | number | — | `modules/Registry.lua:423` | A data source: the new-panel template |
| `settings.defaultHeight` | general | New panels | — | number | — | `modules/Registry.lua:424` | Same |
| `settings.defaultStrata` | general | New panels | — | string | — | `modules/Registry.lua:425` | Same |
| `settings.defaultAlpha` | general | New panels | — | number | — | `modules/Registry.lua:426` | Same |
| `skin.source` … `skin.pickerSeen` (8 rows) | general | Appearance (drawn as *Skin*) | — | mixed | all `skipRender` | `core/SkinSetup.lua` | Settings pages, debug console, unlock overlay. Never the panels |
| `panel.<field>` (50 rows, `settings/PanelSchema.lua:182-185`) | general (via `rowsForPage`) | Panel | — | mixed | all `hidden` and `skipRender` | `modules/Registry.lua` | One panel. Never drawn: `untabbedSkipRender` keeps the group off the strip |

The 50 `panel.<field>` rows are reachable only through `/pm panel <name> <field>` and the Panels page.
The Panels page draws its own widgets against the registry record, not against these rows. The
General page's Defaults button is rebound to the global reset, so a library page walk never reaches
these rows.

### Panels page: bespoke controls (`settings/PanelEditor.lua`, `settings/PanelEditorTabs.lua`)

The editor draws no schema rows. Each control reads and writes one panel record field through
`NS.Registry:Set` or the composer `bind` seam. The band (`drawPageHeader`, `settings/PanelEditor.lua:508-633`)
holds the **Panel** picker and the **New panel** box on one row.

| Control | Field | Tab | Subsection (editor heading) | Line | Surface it changes |
|---|---|---|---|---|---|
| Panel name | `name` | General | — | `PanelEditorTabs.lua:328` | Identity |
| Copy settings from panel | (act) | General | — | `:359` | Every field but identity and position |
| Enable this panel | `enabled` | General | — | `:379` | This panel (drawn or not) |
| Unlock this panel | (session) | General | — | `:397` | This panel's drag handle |
| Reset panel… / Delete panel… | (acts) | General | — | `:419-432` | This panel |
| Width, Height | `width`, `height` | Size and position | Size | `:441-442` | This panel's frame |
| Panel scale | `scale` | Size and position | Size | `:451` | This panel's frame (whole) |
| Screen anchor point | `point` | Size and position | Position | `:468` | Frame position |
| X offset, Y offset | `x`, `y` | Size and position | Position | `:473-474` | Frame position |
| Frame strata, Frame level | `strata`, `level` | Size and position | Layer | `:483-484` | Frame layer |
| Background texture, Background color / Use class color | `bgTexture`, `bgColor`, `bgClassColor` | Background and border | Background | `:501-505` | Fill |
| Border style, thickness, color / class, offset | `borderTexture`, `borderSize`, `borderColor`, `borderClassColor`, `borderOffset` | Background and border | Border | `:510-525` (`O.BorderGroup`) | Edge |
| Enable accent bar | `accentEnabled` | Accent bar | — (leading master switch) | `:552` | Accent bars |
| Edges (Top, Bottom, Left, Right) | `accentEdges` | Accent bar | Edges | `:557-560` | Accent bars |
| Bar texture, opacity, color / class, thickness, offset | `accent*` | Accent bar | Fill | `:573-599` (`O.BarGroup`) | Accent bars |
| Border style, thickness, color / class, offset | `accentBorder*` | Accent bar | Border | `:602-618` (`O.BorderGroup`) | Accent bars' outline |
| Artwork, Custom texture path, Fit to artwork | `artTexture`, `artCustomPath` (act) | Artwork | Image | `:632-710` | Artwork; *Fit* overwrites `width`, `height` |
| Fill, Artwork scale, Artwork position, Draw layer, Artwork X/Y offset | `artFill`, `artScale`, `artPoint`, `artLayer`, `artX`, `artY` | Artwork | Layout | `:713-760` | Artwork |
| Rotation, Flip horizontal, Flip vertical | `artRotation`, `artFlipH`, `artFlipV` | Artwork | Orientation | `:764-781` | Artwork |
| Artwork opacity, Blend mode, Artwork color / class, Desaturate | `artAlpha`, `artBlend`, `artColor`, `artClassColor`, `artDesaturate` | Artwork | Color and blending | `:783-812` | Artwork |
| Panel opacity, Faded opacity | `alpha`, `mouseoverAlpha` | **Opacity and fade** | — | `:837-843` | The whole panel's visibility |
| Fade unless hovered | `mouseover` | **Opacity and fade** | — | `:847` | The whole panel's visibility (10 Hz `mouseoverTick`) |

Control counts per tab, as `docs/settings-panel.md` counts them (a color and its companion are one;
Edges is one): 6, 8, 6, 11, 16, 3.

### Library drop-ins

| Drop-in | Where its page, group and words come from |
|---|---|
| Master controls (`H.MasterControls`) | `page = "general"`, group from the composer, words from the composer, then **overwritten by the host** through `wire()` (`settings/Schema.lua:744-819`). See side finding S1 |
| Skin tab (`O.AppearanceTab`) | Host tab keyed `Appearance`, taking that group's place, last (no Keybindings tab: no `Bindings.xml`). Words are the library's |
| Border and bar blocks (`O.BorderGroup`, `O.BarGroup`) | Drawn into the editor through `renderBlock`. Labels canonical. Tooltips **overwritten by the host** through `retune()` (`settings/PanelEditorTabs.lua:272-284, :589-599`). See S1 |
| Strata tooltip (`O.StrataTooltip`) | Appended to *Default frame strata* (`S:InstallStrataTooltip`) and used whole on *Frame strata* |
| Media pickers (`NS.CreateMediaPicker`, `Ka0sMedia_*`) | Editor's background, border and bar texture rows |

### Host tabs and hooks

- **General.** `opts.tabs = { skinTab() }`. `afterGroup[S.MasterGroup] = S.MasterAfterGroup` (the
  composer's closing pair, with *Recover panels* as `leadButton`). No `afterSubgroup`, no
  `beforeClear`. Defaults tooltip hand-written (`settings/Panel.lua:363`).
- **Panels.** No schema hooks. The editor dispatches on `ctx.activeTab` to one builder per tab
  (`settings/PanelEditorTabs.lua:863`). The active tab is session state and heals to `EDITOR_TABS[1]`.
- **No page registration depends on an optional library** except Profiles, which has no host rows.

### Duplicates

None. No Keybindings tab exists (no `Bindings.xml`). *Unlock this panel* and *Lock frame* are not
duplicates: one is per panel, the other addon-wide (options-ui-§15). Each tooltip says how they
relate.

### Location strings

`locales/enUS.lua` holds two seam strings only. No settings string routes through `NS.L` (the
`localization-§1` register row). Location strings live in Lua literals:

| Where | Text | Form |
|---|---|---|
| `settings/Schema.lua:42-43` (`MOVING_NOTE`) | "untick Lock frame on the General page > Master controls, or tick Unlock this panel on Panels > General." | Correct `<Page> > <Tab>` |
| `settings/Schema.lua:47` (`MADE_NOTE`) | "Panels are made on the Panels page." | Page only. Correct |
| `settings/PanelEditor.lua:572-573`, `PanelEditorTabs.lua:427` | "… set on the General page > New panels." | Correct |
| `settings/PanelEditorTabs.lua:703` (*Fit to artwork*) | "Overwrites this panel's Width and Height (**Size and position tab**) …" | **Not** the `<Page> > <Tab>` form (options-ui-§21, *Location strings*) |
| `settings/PanelEditorTabs.lua:843` (*Faded opacity*) | "Only used when 'Fade unless hovered' is ticked." | A dependent-row tail, not the 'Needs <label>.' form (options-ui-§21, *Dependent rows*) |

---

## 1.2 The renderer's rules (read from `libs/LibKa0s/`)

| Rule | Where it is | What it means here |
|---|---|---|
| Tab order | `OptionsTabbed.lua:45` (`partition`), `:93` (`collectTabs`), called from `:227-245` | Tabs are one per distinct `group`, in declaration order over every row `rowsForPage` returns. Master controls is first only because `R.AddRows(rows, 1)` splices it at the head |
| Host tabs | `OptionsTabbed.lua:200-203` (doc comment on `opts.tabs`) | A host tab keyed by a group takes that group's place. Otherwise it goes before `before`, or last. The Skin tab is keyed `Appearance`, the last declared group, so it is last |
| All-`skipRender` groups | `untabbedSkipRender` (OptionsTabbed minor 8) | The `Panel` group draws no tab |
| Subsection headings | `OptionsFlow.lua:107-112` (`startSubgroup`) | One heading per contiguous run of one `subgroup`. A subgroup that comes back after another draws its heading again. Not suppressed on a tabbed page |
| Rows with no `subgroup` | Same | Draw no heading. That is how a leading master switch sits unheaded |
| `afterSubgroup` | `OptionsFlow.lua:180-191` (`endSubgroup`) | Fires on the last row of a contiguous subgroup run, keyed by group and name |
| `afterGroup` | `OptionsFlow.lua:165` (`endGroup`), called at `:385` | Fires after the group's last row, `skipRender` rows included, because the end-of-group check runs whether or not the row drew |
| Headings in a bespoke editor | `OptionsWidgets.lua:611-629` (`O.Section(ctx, label, opts)`) | `O.Section` always adds to the page's scroll (`O.EnsureScroll(ctx)`). It cannot draw into a host container, so the editor's `editorHeading` (`settings/PanelEditor.lua:267-277`) re-creates it: same widget, same height, same font through `O.LabelFont`. Recorded as a library gap (see `02_PROPOSAL.md`, *Upstream*) |
| The Panels strip | `settings/PanelEditor.lua:471-490` (`H.TabStrip`) | Host-drawn, so the host's own suite pins its order (options-ui-§13, *Testing*) |

---

## 1.3 Diagnosis

Where a player gets lost today, with evidence.

**D1. The panel's visibility controls have their own tab, away from the switch that hides the panel.**
*Panel opacity*, *Faded opacity* and *Fade unless hovered* are the whole of the *Opacity and fade* tab
(`settings/PanelEditorTabs.lua:819-851`). That is three controls on two lines, the smallest tab on
the page, and the last of six. A player asking "how do I make this panel fade until I hover it?"
first has to find the sixth tab. *Enable this panel*, the other per-panel "is it shown?" control,
sits on *General*. `options-ui-§21` (*Shared family names*, SHOULD) places per-instance visibility
and fade under a **Visibility** subsection on the instance's **General** tab, with exactly the labels
this addon already uses (*Fade unless hovered*, *Faded opacity*). Nothing records a ruling that keeps
the separate tab: `git log -S'Opacity and fade'` shows only the tab's creation (`77d354a`, the
options-ui-§13 adoption), the move of Create and Edit (`081ee2c`) and the file peel (`5119ae1`).

**D2. Two per-panel rows that a Master row multiplies do not say so in the canonical words.**
*Panel scale* (`:451-459`) and *Panel opacity* (`:837-840`) are multiplied by *Master scale* and
*Master opacity*. Their tooltips explain the per-panel effect but do not end with
"Multiplied by Master scale on the General page > Master controls." (or *opacity*), as
`options-ui-§21` (*Rows a Master row multiplies*, SHOULD) asks. A player who has set Master opacity
to 0.5 and then wonders why Panel opacity 1.0 looks half-faded has nothing on the row to send them to
the other page.

**D3. One location string is not in the location form.** *Fit to artwork* says "(Size and position
tab)" (`:703`). `options-ui-§21` (*Location strings*, MUST) asks for `<Page> > <Tab>`, so this reads
"(Panels > Size and position)".

**D4. One dependent row's tail is not in the 'Needs …' form.** *Faded opacity* ends "Only used when
'Fade unless hovered' is ticked." (`:843`). The parent is on the same tab, so the form is
"Needs Fade unless hovered." with no location tail (`options-ui-§21`, *Dependent rows*, SHOULD).

**Checked and clean.** No tab is named for a surface while holding rows that change another. No
decision's inputs are split across pages: the drag behavior is all on *Moving panels*, and the
new-panel template is all on *New panels*, with pointers both ways (PM-LY's PAN-L18 and L19). No name
collides. No control appears twice. No tab is overloaded: *Artwork* has 16 controls under four
headings. No page is named for a code module. The *Moving panels* rows depend on *Lock frame* on
another tab, and every one of their tooltips names both of their parents' locations (`MOVING_NOTE`).
That two-parent dependency (Lock frame **or** Unlock this panel) is one the 'Needs <label>.' form
cannot express, so it stays.

**Not a layout problem, but on the settings surface: the composed rows' words.** The six
Master controls tooltips, and the border and bar block tooltips in the editor, are host text written
over composed rows. That is side finding S1 in `02_PROPOSAL.md`, and it is the largest change on
the table.
