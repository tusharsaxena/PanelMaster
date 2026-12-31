# Slash dispatch

`/pm` (and the `/panelmaster` alias) via AceConsole. Every verb comes from `NS.COMMANDS` in
`settings/Slash.lua`, so the help index and the settings landing page's command list are generated
from one table and cannot drift. This file describes the dispatch, not the list: `/pm help` prints
the list itself.

A bare `/pm` (nothing typed, or only whitespace) runs the `config` row with an empty argument and
opens the settings landing page; `/pm help` prints the index (`slash-commands-§4`). That rule is the
library's dispatcher. The degraded stub in `settings/Slash.lua`, used when LibKa0s is missing, follows
it too, and prints help only if the table has no `config` row.

Schema-driven verbs: `config version get set list reset resetall debug diagnostics enable disable help`.

**The `skin` verb** (LibKa0s v1.82.0, ruling D-16) sits right after `config`, the reserved verb
behind every skinned Ka0s addon's `/xx skin`. Its help is the library's `VERB_HELP`, *Choose a skin:
open the skin picker*. `NS.RunSkinVerb` (`core/SkinSetup.lua`) hands `O.SkinVerb` the spec the
first-run start builds (`NS.SkinPickerSpec()`), so `/pm skin` shows the picker a new profile shows
whatever `skin.pickerSeen` says; only the player's close marks it seen. It takes no arguments. It
is a feature verb, not a live one, so the dispatcher refuses it while the addon is disabled. In
combat the library prints its gray line on every call and shows nothing; queued behind another Ka0s
addon's picker, or with no picker to show, the library says so. Without LibKa0s the Options stub's
`SkinVerb` answers `nil, "absent"` and the verb prints the collection's library-absent line.

**The `profile` verb** lists the profiles or switches to one. The row is this addon's, next to
`resetall`; what it does is `LibKa0s-Slash-1.0`'s `CliProfile` (Slash minor 17), which reads AceDB's
db through the descriptor's `profiles` field, asked at call time. Bare `/pm profile` prints a green
`Profiles` header, one row per profile sorted without regard to case with the current one marked
`(current)`, and the hint `/pm profile <name> switches profile`. `/pm profile <name>` takes the whole
remainder as the name: one pair of surrounding quotes is stripped, case and inner spaces are kept,
because AceDB profile names are case-sensitive. The current profile answers `Already on profile
'<name>'.`; an existing one switches (`Switched to profile '<name>'.`) unless `InCombatLockdown()` is
true (`Can't switch profiles in combat.`); an unknown name answers `No profile named '<name>'.`,
names the one near match if exactly one differs only by case, prints the list and creates nothing.
The switch is AceDB's `SetProfile`, so `core/Database.lua`'s `OnProfileChanged` handler runs exactly
as it does for a Profiles-page switch: the enable latch, the panel rebuild, a refresh of an open
General page, and the one `[Profile]` debug line. The library writes no line for a switch; each
refusal it answers (`unavailable`, `already current`, `in combat`, `unknown profile`) is one library
`[Cmd]` line through the descriptor's `debug` sink (LibKa0s v1.65.0, `docs/debug.md`).

`enable` and `disable` are **aliases, not a second switch** (`slash-commands-§2`). Both write
`NS.Schema.ENABLED_PATH` — `settings.enabled`, the very path the *Enable Ka0s Panel Master*
checkbox writes — through the very seam it writes through, and hold no state of their own. They go
through `Sl:CliSet`, so `/pm enable` is literally `/pm set settings.enabled true`: the same write
and the same canonical `path = value` echo, read back from the store after the write.

**The whole reserved surface survives the disabled state**, and that is the ruling rather than a
convenience. `Sl:Register` and `P:Register` run unconditionally from `OnInitialize`, so while the
addon is off a bare `/pm` **opens the settings panel** and `help`, `config`, `version`, `enable`,
`disable`, `debug`, `perf`, `diagnostics`, `get`, `set`, `list`, `reset`, `resetall` and `profile` all
answer normally — reading and repairing settings included, which is precisely when a player most
needs them, and switching to a profile where the addon is on.

Standard v2.56.0 narrowed that to `enable` and `help`; v2.57.0 **reversed it**, on the case that
`/pm` on a disabled addon answered with a refusal instead of the one surface a player uses to switch
it back on by hand. This addon carries the restored set and narrows nothing: the descriptor's
`liveVerbs` is `lib.LIVE_VERBS` (the standard's thirteen reserved verbs at Slash minor 16, read and
never re-typed) plus `profile`, the one host verb added. Slash minor 17 leaves `profile` off the
library's list, so a host that wants it live widens its own. `Sl.ALWAYS_LIVE` is a *read* of that
same array rather than a second source for it.

**A disabled addon refuses its FEATURE verbs**, on one tagged line naming `/pm enable`, and does
nothing else (`slash-commands-§2`; a SHOULD, taken here). Everything else — `new delete rename
panels panel unlock lock recover` — refuses. **The gate is the library's**: the descriptor passes
`isEnabled` (asked at dispatch time, never cached) and `brandName`, and at Slash 13 the dispatcher
gates *after* the `COMMANDS` lookup, so only a verb this addon actually ships is refused and a
**typo still falls through** to `unknown command` and the help index (`slash-commands-§3`). The
degraded stub, which has no library to route to, keeps a host-side wrap of `NS.COMMANDS` and
reproduces the format string byte for byte; `tests/test_libka0s_degraded.lua` compares the two. With
logging on, the library also writes each such refusal to the debug log as one `[Cmd] refused <verb>:
disabled` line, through the `debug` sink `settings/Slash.lua` passes; the host adds none.

The refusal line is **the collection's, not this addon's** — `Ka0s Panel Master is disabled — enable
it with /pm enable`, built by `lib.DISABLED_LINE_FORMAT` from `NS.BRAND`, which is the same string
the LDB object takes as its `label` (`launcher-§1`). It used to be this addon's own wording routed
through `NS.L`; it is not translated now, because the library's contract is that a host locale
override does not reach it (`docs/localization.md`).

`/pm help` while disabled prints the **whole index**, headed by that same line as a state note. That
is an answer with a note above it, not a refusal.

**Library-absent load.** `enable`, `disable`, `lock` and `unlock` write rows the Options composer
declares, so whenever that major is absent — the whole library, or Options alone on a partial load —
the rows do not exist, and each verb takes one of `slash-commands-§1`'s two routes (WS-02) instead
of `CliSet`. `enable` / `disable` take **route (a)** through `Sl:CliEnable`: `settings.enabled` is in
the Schema seam's `writeThrough` list (`settings/Schema.lua`, Schema minor 2), so the write lands raw
without a row on the live instance and on the degradation stub alike; because a written-through
value runs no `onChange`, the verb calls `NS.RefreshEnabled()` itself and then prints the same
`settings.enabled = <value>` echo. `lock` / `unlock` take **route (b)** through `Sl:CliLock`: one line,
`/pm unlock is unavailable: the LibKa0s library did not load.`, through `NS.L`, and nothing written.
With the rows present both handlers are exactly the `CliSet` they always were. The Slash degradation
stub itself follows `LibKa0s-Slash-1.0`'s prescribed shape (Slash 15, "The degradation stub"): a
minimal dispatcher, `Sl.DISABLED_LINE_FORMAT` as the one library string it carries (published on
both arms, and pinned against the library by `tests/test_surface_parity.lua`), and a `/pm help` that
prints the library-absent notice once and then a plain `/pm <cmd>  <desc>` row per verb. It carries
`CliProfile` and `ProfileSwitch` on route (b) (Slash 17): each prints `/pm profile is unavailable:
the LibKa0s library did not load.` and switches nothing.
Panel verbs: `new delete rename panels panel unlock lock recover`.

There is no `test` verb. Unlocking is this addon's test mode (`options-ui-§15`): it shows every
panel with its outline and name, so `/pm unlock` and `/pm lock` are the switch. On a profile with
no panels an unlock has nothing to draw, so `NS.Unlock:SetUnlocked` adds one chat line after the
echo, `Sl.NO_PANELS_LINE` — the words `/pm panels` answers with — on every applied global unlock
from the verb, the *Lock frame* row, the launcher's *Locked* entry or the skin picker's eye. Not on
a combat-held unlock, not while stood down, and not when the skin picker opens by itself (it
unlocks inside `U:Quietly`, as it already skips the echo). TS-1 of `docs/test-sim/2026-12-09/`.

`lock` and `unlock` are **reserved** and the pair is a **MAY** this addon takes (`slash-commands-§8`,
the canonical full-pair shape). Like `enable` / `disable` they are aliases and hold no state of
their own: both write `state.locked` through `NS.Schema:Set` — the same path and the same seam the
Master-controls *Lock frame* checkbox writes through, and the minimap button's options menu calls
these very handlers for its *Locked* entry (and `enable` / `disable`'s for *Enabled*) — so
`/pm unlock` is literally `/pm set state.locked false` and confirms in the shared `path = value`
shape. The echo is read back **after** the write, which matters here: `NS.Unlock:SetUnlocked`
defers an unlock requested in combat, so the line reports `state.locked = true` rather than claiming
something that did not happen. They are **feature verbs**, so a disabled addon refuses them —
unlocking a frame that is not drawn is not a coherent request.

`/pm panel <name> [field] [value]` inspects and edits a single panel from the command line, using the
same `Registry:Set` seam the settings widgets use (the drag handler takes `Registry:SetPosition`).

Two words in that grammar are **actions rather than fields**, and they are ordered oppositely.
`fitart` and `pickframe` are checked *before* the field table; `deleteall` is checked *after* the panel registry. `/pm panel <name> fitart` is the CLI half of the editor's **Fit to artwork**
button; nothing is ambiguous about it because no panel field is called `fitart` and none can be.
`/pm panel <name> pickframe` is the CLI half of the editor's **Pick a frame** button (#13): it starts
the LibKa0s frame picker, and the picked frame's name is written to `attachTo` through `R:Set`.
`/pm panel deleteall` is the confirm-gated wipe of every panel, and it is the verb **only when no
panel answers to that name** — a panel someone called "deleteall" still wins, so it can be inspected
and edited from the CLI rather than being unreachable.

**Two verbs are reports** (LibKa0s#79, the owner's report-routing ruling of 2026-11-08): `/pm panels`
and the field dump `/pm panel <name>` are multi-line read-outs asked for to inspect or share, so they
write through the console's `D:Report` instead of chat. The report is a `/pm panels` (or
`/pm panel <name>`) header and the builder's lines under the `[Report]` tag, written whether or not
trace logging is on; a hidden console opens, and chat gets exactly one line,
`<title>: N lines written to the debug console. Use Copy to share it.` An empty registry is a
one-line answer, `No panels yet`, and stays in chat; so does every refusal and usage line of
`/pm panel` (no such panel, an unknown field), which writes nothing to the console. A single-field
read or write echo is one line and stays in chat. `/pm list` is the reserved list verb and stays in
chat. On an install with no library the DebugLog stub prints the same report body in chat with no
header and no pointer.

Output follows `slash-commands-§4/§5`: the cyan `[PM]` tag on every line, green headers, azure
`[group]` headers, gold keys, white values, no trailing colons. `Slash:BuildListLines`,
`BuildPanelLines` and `BuildPanelShowLines` return arrays rather than printing, so the output shape
is asserted in tests without capturing chat.

## The `/pm panel` fields

The fields `/pm panel` accepts are `name`, `enabled`, `visibility`, `width`, `height`, `point`, `relPoint`,
`x`, `y`, `attachTo`, `padLeft`, `padRight`, `padTop`, `padBottom`, `strata`, `level`, `scale`, `alpha`, `bgTexture`, `bgColor`, `bgClassColor`, `borderTexture`,
`borderSize`, `borderOffset`, `borderColor`, `borderClassColor`, `mouseover`, `mouseoverAlpha`,
`mouseoverFadeIn`, `mouseoverFadeOut`,
`accentEnabled`, `accentEdges`, `accentTexture`, `accentAlpha`, `accentThickness`, `accentOffset`,
`accentColor`, `accentClassColor`, `accentBorderTexture`, `accentBorderSize`, `accentBorderOffset`,
`accentBorderColor`, `accentBorderClassColor`, `artTexture`, `artCustomPath`, `artColor`,
`artClassColor`, `artAlpha`, `artFill`, `artPoint`, `artX`, `artY`, `artScale`, `artRotation`,
`artFlipH`, `artFlipV`, `artDesaturate`, `artBlend`, `artLayer`, `labelEnabled`, `labelText`,
`labelFont`, `labelFontSize`, `labelColor`, `labelClassColor`, `labelOutline`, `labelShadow`,
`labelPoint`, `labelX` and `labelY`. So:

```
/pm panel ChatBG width 420
/pm panel ChatBG bgColor 0.1,0.1,0.12,0.8
/pm panel ChatBG bgTexture blizzard marble
/pm panel ChatBG borderClassColor on
/pm panel ChatBG strata LOW
/pm panel ChatBG accentEnabled on
/pm panel ChatBG accentEdges top,left
/pm panel ChatBG artTexture class-death-knight
/pm panel ChatBG artFill FILL
/pm panel ChatBG labelEnabled on
/pm panel ChatBG labelText Damage Meter
```

Colors take either `r,g,b` or `r,g,b,a`, in 0–1 or 0–255 — `1,0,0,0.5` and `255,0,0,128` both mean
half-transparent red. Which of the two scales you meant is decided by R, G and B alone; an alpha of
1 or less is read as a fraction under either, so `255,0,0,1` is opaque red rather than a red you
cannot see. Texture names are whatever LibSharedMedia has, and are matched however you type the
capitals. `accentEdges` takes a comma list of `top`, `bottom`, `left`, `right`, or `none` for no bars
at all. `artTexture` takes the id of a bundled artwork (matched however you type the capitals),
`None`, or `Custom`; `labelText` takes everything after the field name, spaces included, so a
label needs no quoting (an empty label is set from the editor, or by turning `labelEnabled` off);
`labelFont` takes a LibSharedMedia font name, matched however you type the capitals, and
`labelOutline` one of `none`, `outline`, `thickoutline`. `visibility` takes `always`, `inCombat` or
`outOfCombat`, and `mouseoverFadeIn` / `mouseoverFadeOut` a number of seconds from 0 to 1.
`visibility`, `artFill`, `artRotation`, `artLayer`, `artBlend` and `labelOutline` refuse anything that is not in their list, `artTexture` refuses an
unknown artwork id and `artPoint` an unknown point, and each prints the real list back at you.

## What the library owns, and what stays here

`settings/Slash.lua` is the `LibKa0s-Slash-1.0` seam. The dispatcher, the generated help index, the
landing-page row formatter, the schema CLI (`list`/`get`/`set`/`reset`/`resetall`/`version`) and the
type-aware value parser are the **library's**.

**`NS.COMMANDS` stays this addon's** — positional `{ name, description, handler }` triples, passed in
rather than owned. Two reasons, and the second is structural: the settings landing page renders the
same rows, and a library that owned the table would force the options major to resolve the slash
major to read it.

Every **panel** verb stays here too — they act on registry records, not schema rows, so there is
nothing for the schema CLI to do with them.

Two descriptor adapters bridge the difference:

- **`groupKey`** — this schema groups by `row.group`; the library defaults to `row.page`.
- **`parse`** — the library matches an enum case-sensitively. This adapter matches the typed value
  against the row's own `values` without regard to case and hands the library the spelling the row
  stores, so `/pm set settings.defaultStrata low` stores `LOW` and
  `/pm set settings.visibility incombat` stores `inCombat`. The whole value must match (LibKa0s
  Slash minor 10), so `low junk` is refused rather than stored as `LOW`.
