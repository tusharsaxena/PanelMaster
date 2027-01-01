# PanelMaster: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in f578131c. The owner confirmed it on 2027-01-02.
- Set by:
  - 3e65bbc3bb630e755560ae3af96be13dd3456293 RV-PM: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - dea827b6e09992b98efc5e7c641eebf013f0c2d0 SETTINGS D-2: a panel can be shown only in combat, or only out of it
  - 736cac160bfb21df342a4156c3fc4ebccd8bb13a SETTINGS D-3: the hover fade's two durations are the player's to set, per panel
  - d9186c97c79fa60d74d0009b5dcc5d4072fcb0ab SETTINGS D-1, D-7 to D-12: the Panels page says its units, defaults and needs, and grays what does nothing

The whole proposal is in the ready record: `git show f578131c^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added **Panel visibility** on Panels > General: show a panel always, only in combat or only out of combat
- With **Fade unless hovered** on, you can now set how long each panel takes to fade in and to fade out, up to 1 second each way
- Added a second anchor dropdown on Panels > Size and position, so you pick both the point of the panel and the point of the screen it is pinned to. The old **Screen anchor point** dropdown really changed the panel's own point
- Tooltips on the General and Panels pages now tell you each setting's default, and settings that would do nothing are grayed out
- Added **Tool window scale** on General > **Window**. It makes the debug console, its copy window and the skin picker larger or smaller, and leaves your panels alone
