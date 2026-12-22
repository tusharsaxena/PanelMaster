Delta: LibKa0s v1.139.0 -> v1.139.1

Item FU-RV2-PanelMaster of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`: the re-vendor that carries
FU-LK-SBLOOP (the search box's re-fire loop, from the owner's Forever debug log of 2026-12-22). A
non-interactive run: no interview, no GitHub issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.0/01_DELTA.md` line 1 states `v1.138.0 -> v1.139.0`; the provenance
line at the parent of the v1.139.0 re-vendor (`d293373`) named v1.138.0. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 62: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.0 (MIT).

The last payload commit is `d293373` (FU-RV-PanelMaster: re-vendor LibKa0s v1.139.0), and its CLAUDE.md names
v1.139.0. Before the copy `diff -rq --strip-trailing-cr` against `git archive v1.139.0 LibKa0s testkit`
was clean apart from the pruned files (the seven Forever files, the undeclared icons and `media/sounds`).
Base: **v1.139.0**.

    git -C ../LibKa0s log --oneline v1.139.0..v1.139.1
    -> b3686ebf FU-LK-REL2: v1.139.1's release record (...)
       a8a57746 FU-LK-REL2: v1.139.1
       e6dda225 FU-LK-SBLOOP: the search box never re-fires itself (WidgetsSearchBox 2)
    diff -rq <v1.139.0 extract> <v1.139.1 extract>   # LibKa0s and testkit
    -> LibKa0s/WidgetsSearchBox.lua differ          (nothing else)

The tag is local only (`v1.139.1`, commit `b3686ebf`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.139.0's (WidgetsSearchBox 1). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `WidgetsSearchBox.lua` | `SEARCH_MINOR = 1` | `SEARCH_MINOR = 2` |

Every other file is byte-identical. No cross-major skew. The Widgets key moves to
35.4.9.19.3.8.9.9.8.2.3.1.1.2.1.1.2.2.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` of both payloads against the extract:
empty. The prune (`lua tools/prune-icons.lua` from the tag) removed the seven Forever files again
(`LibKa0s forever: no.`); the icons and sounds were already out.

## 3e. Consumption

No host code builds a `W.SearchBox`, and the only library caller (`IconBrowser`) is not consumed here.


## 3f. Kit revision

81 at both tags; the payloads move together.

## 3g. Contract delta

`docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.2.1.1.2.2-docs.md`, *What changed at this
version*: a change that is not typed and carries the text the box already held is inert. No host
`searchBox:SetText` site exists in this addon, so nothing depends on the old re-fire. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

The `LibKa0s icons:` line (14 Open Iconic names) and `LibKa0s forever: no.` kept. No suite pins
`WidgetsSearchBox` or the Widgets API key (`grep -rn 'WidgetsSearchBox\|35\.4\.9' tests` outside `_kit`:
nothing that pins a minor).
