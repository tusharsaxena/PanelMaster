# 02 Candidates

Sources, in order: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (01_DELTA.md 3a), the CHANGELOG block
v1.131.0 (`git -C ../LibKa0s show v1.131.0:CHANGELOG.md`, the `## v1.131.0 — 2026-12-10` block), and the API
documents of the majors whose minor moved: `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`,
`docs/api/Perf/version-18.1.1.14-docs.md` and `docs/api/TooltipBlock/version-3-docs.md`. None adds a `Since` member;
each states "No member moves" (CHANGELOG v1.131.0, PF-LK-01, PF-LK-02, PF-LK-04).

## Class A: delivered on the re-vendor alone

| Item | Evidence | Reaches this addon |
|---|---|---|
| OptionsSkinPicker 13 / OptionsSkinPickerQueue 3: a close with no choice settles a store holding no skin on `Skin:DefaultSkin()` (PF-LK-04) | CHANGELOG v1.131.0, *A skin picker closed with no choice leaves the client's default skin*; *What a consumer owes*: "nothing in code" | Delivered and inert: `NS.SkinChoice` (`core/SkinSetup.lua:175-179`) always answers a skin (the stored one, else `NS.DEFAULT_SKIN`), so the settle finds a stored skin and writes nothing. The profile default already reads the client default, which is the ruling's outcome. |
| Perf 18: `P.FormatReport` prints `(no bucket fired)` under an empty bucket table (PF-LK-01) | CHANGELOG v1.131.0, *An empty bucket table says so* | Not reached: `Perf` is declined (ratified, `CLAUDE.md:46`), there is no `tests/perf.lua`, and no suite pins an empty report's line count. |
| TooltipBlock 3: `Guard` passes `perfParent` (default `false`) to `perf.Note` (PF-LK-02) | CHANGELOG v1.131.0, *The tooltip block's bracket states where it ran* | Not reached: `TooltipBlock` is vendored but not consumed (`CLAUDE.md:46`). The CHANGELOG names Item Search, Loot History and Trade Craft as the hosts concerned; this addon is not among them. |

## Class B: host change required

None. No member, descriptor field or row type is new. The CHANGELOG names no adopter here, no MUST lands on a surface
this addon uses, and the one "what a consumer owes" obligation (re-pin `MODULES.OptionsSkinPicker` 12,
`MODULES.OptionsSkinPickerQueue` 2, `MODULES.TooltipBlock` 2) has nothing to act on: no suite here pins those
(01_DELTA.md 3g). The OptionsFlow minor 4 probe found no row to fix (01_DELTA.md, Step 4).

## Class C: whole-module adoption

None new. No major is new in this range. The ratified `Perf` decline and the eighteen vendored-but-unconsumed majors
at `CLAUDE.md:46` (`TooltipBlock` among them) are settled; v1.131.0 changes no premise of any of them. The preset
half of PF-LK-04's ruling ("a preset picker closed with no choice applies the addon's simplest preset") is each host's,
and this addon has no preset picker.

**Candidates: none.**
