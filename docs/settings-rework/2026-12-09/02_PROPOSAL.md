# 02 — Proposal (2026-12-09)

Phase 2a of `/dev-copilot:wow-settings-rework`. It is checked against Ka0s WoW Addon Standard
**v2.128.0** and the vendored LibKa0s **v1.129.0**. The evidence is in
[`01_INVENTORY.md`](01_INVENTORY.md).

**This is a small rework.** PM-LY (2026-10-24) already did the large one, and both pages pass every
structural MUST in `options-ui`. What is left is one tab fold that the standard asks for (a SHOULD)
and four tooltip fixes. Beside them, and reported separately, is one real MUST failure on the words
of composed rows (S1).

**No schema path moves.** Every change below is a `page`, `group`, declaration-order or editor-builder
change, or wording. No stored value is touched, so no migration and no `NS.SCHEMA_VERSION` bump is
needed (`savedvariables`).

---

## 1. What is confusing now

| # | Row(s) | Tab now | What it actually changes | Evidence |
|---|---|---|---|---|
| D1 | *Panel opacity*, *Faded opacity*, *Fade unless hovered* | Panels › **Opacity and fade** (sixth of six tabs) | Whether, and how strongly, this panel is shown: the same question *Enable this panel* answers on Panels › General | `settings/PanelEditorTabs.lua:819-851`; `options-ui-§21` *Shared family names* |
| D2 | *Panel scale*, *Panel opacity* | Panels › Size and position; Panels › Opacity and fade | Multiplied by *Master scale* / *Master opacity* on another page, and the row does not say so | `:451-459`, `:837-840`; `options-ui-§21` *Rows a Master row multiplies* |
| D3 | *Fit to artwork* | Panels › Artwork | Overwrites Width and Height on another tab. Its pointer is "(Size and position tab)" | `:703`; `options-ui-§21` *Location strings* |
| D4 | *Faded opacity* | Panels › Opacity and fade | Read only while *Fade unless hovered* is ticked. Its tail is not in the 'Needs …' form | `:843`; `options-ui-§21` *Dependent rows* |

---

## 2. The proposed layout

### Landing page — unchanged

It is not reorganized (`options-ui-§5`).

### General page — unchanged in layout

| Tab | Rows (two per line) | Status |
|---|---|---|
| Master controls | [Enable Ka0s Panel Master][General visibility] / [Master scale][Master opacity] / [Lock frame][Debug console] / [Minimap button] / Recover panels / [Reset position][Reset all settings] | **Stays.** The composer's order. Only the words change, under S1 |
| Moving panels | [Show names while unlocked][Unlock outline thickness] / [Snap to grid][Grid size] | **Stays** |
| New panels | [Default width][Default height] / [Default frame strata][Default opacity] | **Stays** |
| Skin | the library's `O.AppearanceTab` | **Stays** last (no Keybindings tab) |

### Panels page — six tabs become five

Band: **Panel** picker | **New panel** box. **Stays**, one row (`options-ui-§14`).

Strip, old → new:

| Old | New |
|---|---|
| General · Size and position · Background and border · Accent bar · Artwork · **Opacity and fade** | General · Size and position · Background and border · Accent bar · Artwork |

**General tab (the only tab whose content changes):**

| Line | Old | New |
|---|---|---|
| heading | — | **Panel** *(new editor heading)* |
| 1 | [Panel name][Copy settings from panel] | [Panel name][Copy settings from panel] *(stays)* |
| 2 | [Enable this panel][Unlock this panel] | [Enable this panel][Unlock this panel] *(stays)* |
| heading | — | **Visibility** *(new editor heading)* |
| 3 | [Reset panel…][Delete panel…] | [Panel opacity][Faded opacity] *(**moved** from Opacity and fade)* |
| 4 | — | [Fade unless hovered] *(**moved** from Opacity and fade)* |
| 5 | — | [Reset panel…][Delete panel…] *(stays the last line on the tab, unheaded)* |

- **Moved:** `alpha` (*Panel opacity*), `mouseoverAlpha` (*Faded opacity*) and `mouseover`
  (*Fade unless hovered*). Their order and pairing are kept exactly (`settings/PanelEditorTabs.lua:822-835`
  argues for that pairing, and it still holds).
- **Rule that fixes it:** `options-ui-§21`, *Shared family names*: "Per-instance visibility and fade
  sit under a *Visibility* subsection on the instance's General tab".
- **Why two headings and not one.** Once *Visibility* arrives, the tab covers two subjects. Then
  `options-ui-§7` requires a heading over each subject. The first block is not a single leading master
  switch, so it cannot sit unheaded. It is named **Panel**, the band picker's own noun. That does not
  restate the tab name *General*.
- **Why the acts stay last and unheaded.** `options-ui-§7`, *No heading over an act*: the act goes
  last on its tab. *Delete panel…* stays the last act on its line (`options-ui-§21`, *Acts on an
  instance*).

**Other Panels tabs:** Size and position (Size / Position / Layer), Background and border
(Background / Border), Accent bar (leading *Enable accent bar*, then Edges / Fill / Border) and Artwork
(Image / Layout / Orientation / Color and blending) all **stay** as they are.

Control counts per tab become **9, 8, 6, 11, 16**. They were 6, 8, 6, 11, 16, 3.

### Words (all on the Panels page; no locale key, per the `localization-§1` register row)

| Row | Change | Rule |
|---|---|---|
| *Panel scale* | Tooltip ends with exactly "Multiplied by Master scale on the General page > Master controls." | `options-ui-§21` *Rows a Master row multiplies* |
| *Panel opacity* | Tooltip ends with exactly "Multiplied by Master opacity on the General page > Master controls." Its "fades up to" sentence moves ahead of that ending | Same |
| *Faded opacity* | "Only used when 'Fade unless hovered' is ticked." → "Needs Fade unless hovered." | `options-ui-§21` *Dependent rows* (same tab, so no location tail) |
| *Fit to artwork* | "(Size and position tab)" → "(Panels > Size and position)" | `options-ui-§21` *Location strings* |

**Defaults tooltips.** The Panels page's *Defaults* deletes every panel. The three moved controls are
fields of a panel, so they were inside that act before and are inside it after. Its tooltip, "Delete
every panel. This cannot be undone.", stays (`options-ui-§13`, *page-wide Defaults*). The General
page's set of rows does not change. Its tooltip wording is side finding S2.

---

## 3. Why it stays inside the standard

| Check | Section | Result |
|---|---|---|
| Landing page | `options-ui-§5` | Not reorganized |
| General page, first tab *Master controls*, canonical set | `options-ui-§15`, anti-pattern #68 | Unchanged and composed. S1 brings its words back to the composer's |
| Keybindings tab | `options-ui-§20`, anti-pattern #98 | Not owed: no `Bindings.xml` (`launcher-§6`) |
| Profiles page | `options-ui-§3` | Unchanged; `skipRestoreAll` posture unchanged |
| Tab strip: one per section, ≤ 8 labels, two-line floor, page-wide Defaults, unpersisted state | `options-ui-§13`, anti-pattern #69 | Panels goes from 6 tabs to 5. Every remaining tab holds ≥ 2 lines. `ctx.activeTab` stays session-only and still heals to `EDITOR_TABS[1]`, so a session left on *Opacity and fade* lands on *General*, where the moved rows now are |
| `General` first tab under the band escape | `options-ui-§14` | Still first. The acts are still only there. The band is still one row |
| Subsection headings | `options-ui-§7`, anti-pattern #71 | Two subjects, two headings, neither restating the tab. Acts last with no heading. Headings use the same `Heading` widget at the library's height and font (`editorHeading`). That it is not literally `O.Section` is a library gap, filed below |
| Load-on-demand threshold | `options-ui-§4` | Three sub-pages, Profiles counted. No page added |
| Labels: case, units, location strings, dependent rows | `options-ui-§21` | The four word changes above close D2 to D4. Labels themselves do not change |
| Hidden sections | `options-ui-§22` | No selector-picked groups on either page. Not engaged |
| Class-color companions | `options-ui-§17` | Unchanged; none of the moved rows is a color |
| Reorder lists | `options-ui-§18`, anti-pattern #75 | None |
| Skin tab | `skinning-§3` | Unchanged, last |
| Test mode | `preview-mode` | Unchanged: the unlocked view is the test mode, so there is no *Test mode* row. S1 adds the `lockIsPreview` declaration that this exemption calls for (`options-ui-§15`) |
| Default keys | `launcher` | None shipped |
| Defaults | `savedvariables` | No path, default or type moves |
| Case inventory and badge | `testing-§5` | The case count moves, so `docs/test-cases.md` and the README badge are regenerated in Phase 2b |
| Doc homes | `documentation-§3` | `docs/settings-panel.md` (page and tab tables), `docs/module-map.md`, `README.md` and `docs/smoke-tests.md` name the old tab and move with it |

No proposed change deviates. Nothing needs a register row.

---

## 4. Trade-offs

| Trade-off | Choice | Why |
|---|---|---|
| Fold the tab or keep it | **Fold** | It is a SHOULD with no recorded ruling against it. It also groups the panel's "is it shown?" controls with *Enable this panel*. Cost: *General* grows from 3 lines to 5 plus two headings. It still fits on one screen |
| Heading name for the first block | **Panel** | It is the band picker's noun, and it does not restate *General*. *Identity* would not cover enable and unlock. Leaving the block unheaded is not allowed (`options-ui-§7`: only a single leading master switch may sit unheaded) |
| Tabs against subsections | Subsections | The Panels strip loses a two-line tab. That is the very kind of tab `options-ui-§13`'s floor discourages |
| Defaults blast radius | Unchanged | The moved rows are panel fields, inside *Delete every panel* both before and after. No cosmetic row lands beside user data it did not sit beside already |
| Cross-addon consistency | Better | The *Visibility* family name is the collection's (`options-ui-§21`) |
| Library-owned words | Not touched by the layout. S1 is the reverse case: host words written over library rows |
| Test churn | Moderate | `tests/test_settings_layout.lua` (the `DESIGN` table, the tab count, and the General and *Opacity and fade* render cases at `:138`, `:191-198`, `:224`, `:291`) and `tests/test_panels_page.lua` (`:76-78`, the layout case at `:241-261`) pin the old tab. `tests/skin_surfaces.lua` and `tests/test_skin_literals.lua` index `E.TABS[1]` and `E.TABS[2]`, which keep their meaning. No case only ever exercised the first tab: the moved rows now *are* on the first tab |
| Smoke records | One layout row rewritten | PANEL-37 (the Panels page layout) is rewritten and owes a new sign-off. LOOK-24, PANEL-1-family rows that list the strip (`docs/smoke-tests.md:548`, `:569-572`, `:631`) get updated step paths and keep their sign-off. No `Result:` is filled |

---

## 5. Side findings (reported; changed only on the owner's word)

**S1 — Composed rows carry host words (MUST; `options-ui-§15`, `options-ui-§16`; anti-pattern #106).**
`wire()` (`settings/Schema.lua:640-652`) writes `tooltip` over six rows that `MasterControls` emits:
`settings.enabled` (`:744`), `settings.visibility` (`:765`), `settings.scale` (`:770`),
`settings.alpha` (`:776`), `state.locked` (`:792`) and `state.debugConsole` (`:799`). §15: "A host
**MUST NOT** write the label or tooltip text of a row or button `MasterControls` emits, whether by
patching the returned rows …". In the editor, `retune()` (`settings/PanelEditorTabs.lua:272-277`)
writes `tooltip` over `O.BorderGroup` and `O.BarGroup` rows. Those are the panel border, bar and
bar-border blocks (`:279-284`, `:589-599`). §16 allows only `tooltips = { <leaf> = … }` passed to
the composer. Related omissions:

- No `lockIsPreview = true`, although this addon claims the unlocked-view-is-test-mode exemption
  (`settings/Schema.lua:718-720`). §15 says such an addon passes it.
- No `resetPositionTooltip`. The canonical "Move the frame back to where it started." misdescribes
  what this does: it puts every panel back in the middle of the screen.

**Fix direction.** Drop the six `tooltip` keys from `wire()` and keep its `get`, `set`, `onChange`,
`fmt`, `path` and `sessionOnly`. Then pass the composer these instead:

- `lockIsPreview = true`
- `resetPositionTooltip` (one sentence naming the panels)
- `notes`, one sentence each where the canonical text misdescribes the addon (the stand-down for
  `enabled`, "session-only, locked again after a reload" for `locked`, and so on)

In the editor, pass `tooltips = { … }` to `BorderGroup` and `BarGroup` instead of retuning, and keep
`retune` for `values`, `min`, `max` and `isPercent` only. LibKa0s v1.129.0 expresses all of this, so
there is no gap. The 2026-12-08 audit did not raise it.

**S2 — The General page's Defaults tooltip is hand-written (MUST; `options-ui-§12`).**
`settings/Panel.lua:363` reads "Reset this profile to the addon's defaults. Your panels go with it."
The button is the global reset (`P:RestoreDefaults` → `Sl:ConfirmResetAll`). From LibKa0s v1.77.0
§12 says its `defaultsTooltip` "is the library's `O.ResetAllTooltip()` … The host writes no wording of
its own around it." **Fix:** `defaultsTooltip = O.ResetAllTooltip()`. There is no key-binding tail,
because there are no bindings.

**S3 — The landing page restates the logo size (SHOULD; `options-ui-§5`).** `settings/Panel.lua:59`
and `:263` pass `logoSize = 300`, which is the library's own default. The rule says a host "**SHOULD**
omit `logoSize` rather than restate it". **Fix:** drop the local and the field.

---

## 6. Upstream

| Kind | Gap | Evidence | Filed |
|---|---|---|---|
| Library | `O.Section(ctx, label, opts)` always draws into the page scroll (`O.EnsureScroll(ctx)`). A bespoke editor that emits into its own releasable container cannot use it. So `options-ui-§7`'s "a bespoke editor … draws one `Heading` per subject through the library's `Section`" (U-05e) forces a host copy (`editorHeading`) | `libs/LibKa0s/OptionsWidgets.lua:611-629`; `settings/PanelEditor.lua:260-277`; LibKa0s `docs/api/Options/` *Section(ctx, label, opts)* (W1, W47) | Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/gaps/PanelMaster.md` |

The proposed *Panel* and *Visibility* headings use `editorHeading` until that gap closes. A
`parent` option on `O.Section` (or a sibling maker) would let the editor drop its copy.

---

## 7. Open decisions

Each one is for the owner to answer. The recommendation comes first.

1. **Fold *Opacity and fade* into Panels › General under a *Visibility* heading (with a *Panel*
   heading over the identity block)?** **Recommended: yes.** It is `options-ui-§21`'s family placement,
   the strip goes from 6 tabs to 5, and every "is this panel shown?" control ends up together on the
   tab the page opens on. Alternative: keep the tab and make only the four word fixes.
2. **Fold side findings S1 to S3 into Phase 2b?** **Recommended: yes, as their own commit after the
   layout commit.** S1 and S2 are MUST failures on the same settings surface, and LibKa0s v1.129.0
   already expresses the fix. Leaving them would mean a fresh audit files them against a page this
   rework has just touched. Alternative: file them as issues for the next findings run.

Everything else above is decided: heading names, line order, wording, test and doc scope.

**Phase 2a stops here.** No addon code is edited until the owner approves.
