# PanelMaster review: in-client smoke tests (2026-12-08)

This checklist is for what only the client can verify. The headless suites ran in `01_FINDINGS.md` ▸ Measurement run.

**Pre-flight (shell, once, after the changes land):**

- `lua tests/run.lua`
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`

The gate is 0 failed, and lint 0/0. `docs/test-cases.md` and the README badge must equal the new Total.

**Pre-flight (client):**

- Clients: Retail `120105` **and** WoW Forever `16001`. Run every section on both.
- `/console scriptErrors 1`, then `/reload`.
- Have at least three panels: `Chat`, `Chat BG` and `Bars`, each with *Fade until mouseover* off.
- Have a second AceDB profile `Off` in which *Enable Ka0s Panel Master* is unticked.
- For C-001's notice steps, you need an account where PanelMaster's notice is not yet recorded. Run `/run PanelMasterDB.global.skinNotice = nil`, then `/reload` **with every other Ka0s addon disabled** so none claims the notice first.

## C-001: the skin notice respects the stand-down

**Setup:** pre-flight notice state. Current profile `Off`, so PanelMaster is disabled at login.

**Steps:**

1. Log in on profile `Off`. Wait 5 seconds.
2. Type `/pm profile Off` (expect *Already on profile*), then `/pm profile Default` and `/pm profile Off`.
3. With the addon enabled on `Default`, pull a training dummy. While in combat, type `/pm profile Off`. Leave combat and wait 10 seconds.

**Expected:**

- No skin picker window appears at any point while the active profile is `Off`.
- No panel shows a drag outline.
- `/pm diagnostics` shows `stood down=true` and `unlock queue: global=false`.
- On returning to `Default` out of combat, the notice may show once. That is allowed: it is due and the addon is up.

**Pass:** zero picker windows while stood down, and no Lua error.

## C-002: an unlock does not survive into combat (option (a))

**Setup:** `Default` profile, out of combat.

**Steps:**

1. `/pm unlock`: every panel shows an outline and label.
2. Attack a training dummy.
3. While in combat, try to drag `Bars`, and click the world through it.
4. Leave combat.

**Expected:**

- On the pull, the outlines vanish and the panel cannot be dragged. Clicks pass through to the world.
- On leaving combat, the outlines return and chat shows `panels unlocked`.
- Repeat with a single panel unlocked from Panels ▸ General ▸ *Unlock this panel*: only that panel returns.

**Pass:** no drag is possible during combat, and the exact prior unlock set is restored afterwards.

If option (b) is chosen instead, this section becomes: confirm that the README row describes what you observe.

## C-003: `/pm panels` prints ids

**Steps:**

1. `/pm panels`.
2. Read `Chat BG`'s id in the debug console listing.
3. `/pm rename <that id> Backdrop`.

**Expected:** each row reads `Name (id N) WxH @ POINT x,y`. Step 3 renames `Chat BG`, not `Chat`.

**Pass:** the ids are shown and the rename by id hits the intended panel.

## C-004 … C-006, C-008: documentation only

No client step. Read the diffs.

## C-007: the notice record

**Steps:** after C-001's last step, run `/run print(PanelMasterDB.global.skinNotice)`.

**Expected:** a number once the notice has shown, or once it was recorded as claimed.

**Pass:** the value is a number after the notice has been seen.

## Regression suite

1. `/reload`: no error, and panels draw at their stored positions.
2. Log out and in on a fresh character: defaults populate and the first-run picker shows once, two seconds in.
3. Set `/pm set settings.visibility outOfCombat`, then enter and leave combat. Panels hide on the pull and return after.
4. Profile switch `Default` → `Off` → `Default`: the addon stands down and comes back up, and panels repaint immediately.
5. Open the settings General and Panels pages. Toggle every Master control once, and drag one panel while unlocked.
6. `/pm disable`, then `/pm` (the panel opens), then `/pm enable` (panels return without a zone change).

## Cross-addon (in-client half)

With every roster addon loaded, type each addon's slash root and confirm it reaches its own addon (`/pm` and `/panelmaster` open Ka0s Panel Master). Open Settings → AddOns and confirm Ka0s Panel Master appears once, with its General, Panels and Profiles pages once each.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-001 | | | |
| C-002 | | | |
| C-003 | | | |
| C-004 | | | |
| C-005 | | | |
| C-006 | | | |
| C-007 | | | |
| C-008 | | | |
| Regression | | | |
| Cross-addon | | | |
