# 04 - Technical design (2026-12-31, second run)

## PM-074 - re-pin two ceilings

**Now.** `tests/perf.lua:108` holds `tabAccentbar` at 699600 bytes and `:110` holds `tabLabel` at 865600.

**After.** `tabAccentbar` at 488300 and `tabLabel` at 738100: the measured 478676 and 723596, plus 2%. One dated comment
above the table gives both measured figures and the cause (the settings review, `d9186c9` and `037a909`). Measure again
first, because another fix may move them. `panelsScalar` stays at 200, as the owner ruled.

## PM-075 - say "outline", not "gold outline"

**Now.** "How thick the gold outline around an unlocked panel is, in pixels."

**After.** "How thick the outline around an unlocked panel is, in pixels." The rest of the tooltip stays. Drop the word in
the README's two sentences and in the four docs lines too. No setting, key or stored value changes. `docs/data-flow.md:106`
tells an old bug, so there "the outline" is enough.

## PM-044 - three stale figures

- `docs/midnight-quirks.md`: name `PanelMaster.toc` as the source of the two numbers and quote today's line, `120107, 16001`,
  with 12.1.7 in the sentence below it. The vendored catalog above is not touched.
- `docs/testing.md:23`: 102 files, dated. The paragraph already tells the reader to read the count from the tool.
- `docs/testing.md:511` and `:514`: 64, or a loop that counts the entries itself. The second cannot go stale again.
