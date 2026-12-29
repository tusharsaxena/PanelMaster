# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| Verdict `debugEnabled` | Not used here: no verdict host |
| Charts `valueW` | Not used here: no charts |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:142` builds it, `settings/Slash.lua:550` toggles it (`/pm debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`) |
| `export` | no | No lookup of `LibKa0s-Export-1.0` in `core`, `modules` or `settings` |
| `simulator` | no | No lookup of `LibKa0s-Sim-1.0` in `core`, `modules` or `settings` |
| `performance` | no | No lookup of `LibKa0s-Perf-1.0` in `core`, `modules` or `settings` (declined) |
| `icon` | no | No lookup of `LibKa0s-IconBrowser-1.0` in `core`, `modules` or `settings` |
| `skinPicker` | yes | `core/SkinSetup.lua:487` (`/pm skin`), and the first run |

`masterScale = true`: Master controls compose a row labelled "Master scale" (path `settings.scale`), read from the running schema.
