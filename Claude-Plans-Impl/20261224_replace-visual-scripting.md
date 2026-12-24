# Impl notes: replace Visual Scripting

**Outcome:** all eight parts are done on `chore/replace-visual-scripting`. Visual Scripting is gone, and the CoreCLR build now gets through menus, pause and quick travel. Your play-test is what's left.

## Test results
- Edit Mode and Play Mode tests pass (the commit hook runs both).
- Built players, Windows, 1280x720 windowed, as a new player with the product name `Wuhu Island Explorer Test` (its registry key was deleted afterwards):

| Build | Route | Result |
|---|---|---|
| Mono development | Title, information, every setting, island, walk, swim, pause, outfit, quick travel, F1, first person, quit to menu, restart | **PASS**, no errors. New player: High Fidelity, English (system language), all options on. Settings persisted. |
| CoreCLR development (.NET 10) | Same, without the restart | **PASS**, no errors |
| Mono release | Title, Menu, character choice, island | **PASS** |

- Renderers in the built player: High Fidelity is Forward+, the other two Forward.
- Settings were changed by running each button's action, and buttons by `onClick`, not by clicking with a pointer (the release build was clicked with a simulated pointer).

## Pre-baked collision (Part 7)
| | Before | After |
|---|---|---|
| Meshes the build warns about | 94 | 0 |
| Build size (development) | 296,287,976 bytes | 296,104,552 bytes |
| Island load, 4 loads from Menu | 3.6-4.0 s | 3.4-3.6 s |

- 97 mesh and convex combinations baked. In the built player the player stands on terrain, a temple door, a tugboat, cruisers and yachts. Whales use sphere colliders, so they were never affected; the Liner and Airship teleports didn't find a standing spot.
- Project Auditor still reported `PAS0007`, the project-wide **Prebake Collision Meshes** setting, so it is on too, as the plan says. With it on, the development build is 299,777,856 bytes (3.7 MB more than with per-mesh baking alone) and the island loads in 3.3-3.5 s. The full Mono route and the standing checks passed again with it on. To get the size back, turn the setting off: every mesh in use is already baked.

## Differences from the plan
- **Footstep surface table was wrong in the plan.** The pseudocode paired materials with step numbers by listing order. Read from the graph's connections (and confirmed against the recording), it is: Normal `Step_C`, Dirt `Step_A`, Grass `Step_B`, Sand `Step_D`, Wood `Step_F`, Roof `Step_M`, Metal `Step_L`, Girder `Step_J`, Water `Step_E`. Unknown ground starts as Normal. The game now matches the original.
- **The pause menu's background also had a `UI_FadeIn` graph** (not listed). It waits in game time on an object that is only active while paused, so it never ran. Removed, not ported.
- **One `UnderwaterMute` graph (`Waterfall`) was disabled**, so that source isn't muted underwater.
- `PlayerSettings.Gravity` was already -20.
- Extra pieces the plan didn't name: `StepClock`, `PanelMotion`, `ButtonMotion`, `Localized`, `DisplayModeLabel`, `MenuFadeIn`, `IslandFadeIn`, `CrawlSplash`, `StepSurface`, `MissingScriptTests`.

## Behaviour changes to know about
- Besides the intended ones (settings reset once, new players' language, settings saved when changed, menu animations keeping their speed):
- The language button shows the current language as soon as the settings open. Before, it could show another until clicked.
- The `InvalidCastException` seen on a big splash is gone (the graph on `BigSplash/Waves` had no player to read).
- The 56 "Can not play a disabled audio source" warnings on the island are gone: ambient sounds now only play on enabled sources.
- A car or ship told to slow down and speed up at once now follows the latest order. The graphs could run both ramps together.
- Ambient sounds restart their wait when re-enabled.
- The underwater mute also sets switched-off sources.

## Issues that came up
- **Flaky player tests: cause found.** When the Editor becomes the active window, the Input System hard-resets devices it can't sync, including the tests' virtual keyboard, which releases held keys. `GameTest` now re-sends the held keys each update. (commit 62f6913)
- The Editor was restarted once (gracefully) to check the flaky test on a first run.
- Scene diffs include Unity reserializing unrelated fields (`serializedVersion`, `m_ExposureValue`, TMP fields).
- Unity rewrote materials under `Assets/Material` during migrations and Play Mode; restored each time.
- After deleting `Assets/Wuhu/Graphs`, the player prefab still had the bridge component (a missing script, only a run-time warning). Removed, and `MissingScriptTests` now catches this.
- Reverting a prefab on disk with git while the Editor is open needs `AssetDatabase.Refresh()` before the next script, or the old copy is used.
- The first "before" build had no runtime Pipeline: `settings.runtime_pipeline set` isn't on disk until the project is saved.
- I left a release test player running. It answered commands meant for a newer one until I closed it. Every test player is closed now.
- A menu scene has two `PagedInfo` menus; my route script read an arbitrary one. Rechecked the information screen by name.
- Builds rewrote URP assets and project settings, and the runtime Pipeline added `Assets/Settings/` and a scripting define. All restored or deleted.
- Your Editor's saved settings were backed up and restored around the command test.
- `ProjectSettings/ProjectAuditorSettings.asset` (your change), `ProjectSettings/Packages/` and `ProjectSettings/SceneTemplateSettings.json` were left uncommitted.

## Tooling gaps
| Needed | Workaround | Proposed fix |
|---|---|---|
| Compare behaviour before and after a port | Throwaway `script run` recorder: scripted route, timelines, sounds played, screenshots, plus Python to diff | A `wuhu.capture route` command if ports keep coming |
| Simulated keyboard and mouse for that route | Virtual keyboard re-sent every update; `ExecuteEvents` for pointer events | `wuhu.menu press` (added, see below) |
| Name of a failing Play Mode test from the commit hook | `unity command test status --detail failures --format json` without `--result-only` | Have the hook do that when the command fails |
| Press menu buttons and change settings from the CLI | Read positions from a development build, or `script eval` | Added `wuhu.menu list` / `press`, `wuhu.game settings`, and more in `wuhu.game status` (Editor only) |
| Drive a release player (no `script eval`) | `runtime simulate_key` / `simulate_pointer` (`click`), screenshot of its window through `PrintWindow` | None: rarely needed |
| Know which player a command reached | Listed `Wuhu` processes and their paths | Give each launch its own build folder, or close the old one first |
| Migrate graph variables into component fields | Throwaway editor scripts with a shared helper class | None needed: one-off |

## Untested
- Your play-test: menus and pause feel, footsteps per surface, swimming, cameras and zoom, sound near water and underwater, cars and whales. Nobody has listened to it.
- Mouse hover and slider dragging in a built player; a gamepad.
- Quit button (ends the process) in a built player.
- CoreCLR release build, and settings surviving a restart on CoreCLR.
- D3D12 rendering choice, other platforms.

## Changes requested by the user during implementation
- Asked not to be asked for input: all decisions above were made without you.
