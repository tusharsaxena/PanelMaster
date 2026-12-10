# 02 Candidates

Sources, in order: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (four commits, 01_DELTA.md 3a), the CHANGELOG
block v1.130.1 (`git -C ../LibKa0s show v1.130.1:CHANGELOG.md`, the `## v1.130.1 — 2026-12-10` block), and the
`Since` markers of every major whose minor moved. No major moved a minor (01_DELTA.md 3c), so no library API document
is in range; the only versioned document that moved is `docs/api/testkit/version-74-docs.md`.

## Class A: delivered on the re-vendor alone

| Item | Evidence | Reaches this addon |
|---|---|---|
| Kit revision 74: the automated-test runner counts and tables perf rows wider than five columns | CHANGELOG v1.130.1, *The runner reads perf rows wider than five columns*; `docs/api/testkit/version-74-docs.md`, *What changed* and *What a consumer owes* ("The whole-folder copy of `tests/_kit/` ... No `NEEDS_*` floor rises.") | Delivered and inert. This addon has no `tests/perf.lua` (the `Perf` decline is ratified), so its runner skips the perf suite at both revisions; the five-column path is byte for byte unchanged in any case. |

## Class B: host change required

None. Revision 74 adds no public member, no runner flag and no descriptor field ("no public member moves",
version-74 document), and no suite here pins `KIT_VERSION` 73, so nothing re-pins.

## Class C: whole-module adoption

None new. No major is new in this range. The eighteen vendored-but-unconsumed majors and the ratified `Perf` decline
listed at `CLAUDE.md:46` and in `docs/module-map.md` *Declined adoptions* are settled; v1.130.1 changes no premise of
any of them, because no library file changed.

**Candidates: none.**
