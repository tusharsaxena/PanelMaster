# 04 Execution plan

Order: live defect first (B1), then the recorded gaps by blast radius (B2 tests only, B3 docs only, B4, B5). One
commit each, subject prefixed `LG:`. Gate before every commit: `ka0s-bounded luacheck .` 0/0,
`ka0s-bounded lua tests/run.lua` green under the retail and `KA0S_KIT_CLIENT=forever` profiles, no addon Lua file
over 1500 lines, `docs/test-cases.md` and the README badge regenerated when the count moves, CRLF per
`git check-attr eol`. A new smoke row is added with its `Result:` left empty.

## B1: `O.RefuseInCombat` on the four confirmations

- Files: `settings/PanelEditor.lua` (`confirmThen` asks on the press), `settings/Slash.lua` (the four dialogs ask at
  the top of `OnAccept`; `ConfirmResetAll` takes the settings source), `settings/Panel.lua` (the Panels page
  Defaults, the header Defaults), `settings/Schema.lua` (`onResetAll`).
- Slash verbs keep the addon's own rule (options-ui-§2): `/pm resetall` and `/pm deleteall` open the same two
  shared popups, so those popups carry a `data` marker naming a settings opening, and only that opening is refused
  in combat. `_DELETE` and `_RESET` open only from the editor, so their accept always asks.
- Characterization first: with the lock on (`T.mocks.InCombatLockdown` answering true), the editor's Delete and
  Reset presses change nothing and show nothing; each popup's `OnAccept` from a settings opening changes nothing; the
  slash-opened `_RESETALL` and `_DELETEALL` accepts still act in combat. Each refusal is asserted through a spy on
  `NS.Helpers.RefuseInCombat` recording the exact `(kind, subject)` pair, so a refusal through anything else
  (`InCombatLockdown()` in the host's own words) fails the case. Red under: dropping either check.
- Smoke: one row, its `Result:` empty.

## B2: kit 73's secret installers

- Files: `tests/test_layers.lua` (`withSecretStrata` uses `T.installSecretValue(M)` and `T.installSecretType(M)`;
  the hand-written `clientType` shadow goes), `tests/run.lua` (the `Kit = Kit` pass-through and its comment go).
- Proof: the four strata cases stay green, and the mutation they name (the `NS.Compat.IsSecret` guard removed from
  `U.PanelStrata`) still turns them red, checked by hand before the commit.

## B3: the Documentation map names `docs/settings-rework/`

- File: `docs/ARCHITECTURE.md:291-294`. Proof: `tests/test_docs.lua` green.

## B4: `O.Section{ parent }`

- Files: `settings/PanelEditor.lua` (`editorHeading` deleted, its export dropped), `settings/PanelEditorTabs.lua`
  (fourteen headings through `NS.Helpers.Section(ctx, text, { parent = group, gapAbove = ... })`; each
  `EDITOR_HEADING_GAP` spacer that sat directly above a heading goes, since `gapAbove` draws the same 10 px;
  the one above General's unheaded acts line stays), `settings/Panel.lua` (`SECTION_HEADING_H` leaves `P.__ui`).
- Characterization first: `tests/test_settings_layout.lua` already reads every tab's headings and lines in order;
  a new case asserts that each heading is the library's (`Heading`, height `SECTION_HEADING_H`, followed by the
  library's bottom spacer) and that the page scroll gained no heading. Red under: reverting a site to a hand-built
  Heading.

## B5: `O.PageHeader{ layout = "List" }`

- Files: `settings/PanelEditor.lua` (the builder takes the library's group as its block; the hand parenting, the
  explicit `Show`, the width and the header frame's size hook go), `tests/test_panels_page.lua` (the three band
  cases re-aimed at the library's group: shown when the pool hands it back hidden, laid out at the band's width,
  the picker and the create box inside it).
- Proof: the band still holds the picker and the create box, the block is shown under a hidden-pool `Create`, a
  size change lays it out at the band's width, and `PageHeader` is called with `layout = "List"`. Red under:
  dropping `layout`.
