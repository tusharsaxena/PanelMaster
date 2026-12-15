# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the CHANGELOG v1.134.0 block and the run's host brief.

## Class A: delivered on the re-vendor alone

| Item | Reaches this addon |
|---|---|
| Library windows fade (LK-FADE): the debug console, copy window, skin picker (in only) | Delivered: `/pm debug`'s console and the skin picker fade with the library defaults until FF-2 registers this addon's config. |

## Class B: host change required

| Item | Decision |
|---|---|
| The Window tab, `O.FadeRows`, `W.RegisterFade` (LibKa0s#98, calls C1, C2) | Adopted in FF-2. |
| Routing the addon's own HUD displays through the fader (C8) | Adopted in FF-2: the panels. |
| The fold's mode marker, `W.Fold` `spec.marker` (C6) | Not applicable: this addon builds no folded window and no mode word (no test mode; `lockIsPreview`). |
