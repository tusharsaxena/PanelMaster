# 02 - Deviations (2026-12-31, second run)

Measured against **Ka0s WoW Addon Standard v2.154.0**, tree `139226e`.

**Verdict: minor deviations.** Nothing here breaks anything for a player. `releasing-§2.B17` blocks on an open MUST
graded Medium or higher, and there is none.

| | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| Headline: roots only | 0 | 0 | 3 | 0 | **3** | **3** |
| Including `derived from` dependents | 0 | 0 | 3 | 0 | **3** | **3** |

No finding depends on another. The four ratified gaps in `docs/ARCHITECTURE.md` ▸ *Documented deviations* are not counted.

## PM-074 - `performance-§13` (a ceiling is the measured figure plus about 2%) - Low - new

**MUST** (a check's ceilings are what make it a check). Two ceilings in `tests/perf.lua` sit far above what the code
allocates now:

| Check | Measured | Ceiling | Slack |
|---|---|---|---|
| `tabAccentbar` | 478676 bytes | 699600 | 46% |
| `tabLabel` | 723596 bytes | 865600 | 20% |

The settings review made both tabs cheaper (`d9186c9`, `037a909`) and the ceilings stayed. The first visit to the
Accent bar tab could now allocate 220 KB more and still pass.

**Why Low.** Nothing is slow today. The widget and call counts on the same rows are still held, so a large regression
would probably show there first. No other row over 100 KB has more than 3% of slack. Three small rows have 8 to 10% (`unlockFirst40`, `unlockAgain40`,
`reportPanels120`), at most 3.3 KB each, and are not part of this finding.

## PM-075 - `options-ui-§32` (a tooltip says what the row changes) - Low - new

**MUST.** *Unlock outline thickness (px)* calls the outline "gold" (`settings/Schema.lua:99`). It is gold only on the
Ka0s Default skin. The outline reads the skin's `list.dropLine`, and every other skin draws its own accent there. On WoW
Forever the default skin is WoW Forever, whose accent is tan, so the word is wrong for a new player there.

The README says the same twice (`README.md:57`, `:149`), and so do `docs/settings-panel.md:50` and `:283`,
`docs/data-flow.md:106` and `docs/rendering.md:129`.

**Why Low.** One word. The row does what it says.

## PM-044 - `documentation-§5` (docs in sync with the code) - Low - recurring, new places

**MUST.** The places filed on 2026-12-30 are fixed. Three others are stale:

- `docs/midnight-quirks.md:344` quotes the TOC line as `120105, 16001`, and `:347` says Midnight 12.1.5. The TOC says
  `120107`, which is 12.1.7.
- `docs/testing.md:23` says `luacheck` opens 104 files. It opens 102.
- `docs/testing.md:511` and `:514` say `SUITES` has 65 entries. It has 64 since `2d99d24` removed a suite, so the loop's last turn
  runs nothing and still passes.

**Why Low.** Documents only.

## Closed since the last run

| ID | What closed it |
|---|---|
| PM-073 | `panelsScalar` measures 192 bytes against 200; the ceiling was not raised |
| PM-069 | The three repaints start a frame later through `NS.NextFrame`, canceled by the stand-down |
| PM-070 | Two files were peeled; every file in the size band has a tracked or recent disposition |
| PM-071 | The documentation map names the store |
| PM-072 | Step 6 of `tests/test_disabled.lua` fires every event in the baseline |
| PM-059 | `docs/ARCHITECTURE.md` cites the function name |

## Looked at and not filed

- `modules/Canvas.lua` is at 1138 lines, 12 under the trigger its own watch-list row sets (1150).
- `tests/test_lintconfig.lua:274` cites `settings/OptionsSetup.lua:231`; the directive is at `:274`. It is a line number
  in code, which `documentation-§6` leaves out of scope. Worth fixing when the file is next open.
- The complexity suite passes with no warning. Its newest committed bundle is 63 commits old, which is normal between releases.
