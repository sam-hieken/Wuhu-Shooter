# Impl notes: Wuhu MCP base (custom commands, Input System, code structure)

**Outcome:** done on `feature/mcp-base`. The old Input Manager is gone (Active Input Handling is Input System only), new code lives in `Assets/Wuhu/`, and the `wuhu.*` commands are in and switched **off**. T1-T7 and T9-T12 pass. T8 (the user's play-test) has not been done.

## Test results
| # | Result |
|---|---|
| T1 | **PASS** |
| T2 | **PASS** - 21 Edit Mode tests |
| T3 | **PASS** - keyboard axes within 0.049, mouse totals identical, wheel 1 per notch vs old axis 0.1 |
| T4 | **PASS** - 43 calls, 24 event nodes, 5 axes, 3 UI modules converted |
| T5 | **PASS** - Title -> Menu -> Mii -> island, Editor unfocused |
| T6 | **PASS** - walk 2.0, run 6.0, jump, swim 2.0/6.0, dive/surface, both cameras, first-person zoom, pause/Continue, HUD toggle |
| T7 | **PASS** - mouse look (needed `wuhu.input`), wheel zoom, scrollbar drag, slider hover zoom |
| T8 | **NOT DONE** - needs the user |
| T9-T11 | **PASS** |
| T12 | **PASS** after a fix, define on and off; no `Wuhu.Commands.dll` in either |

Gamepad (not in the plan) was checked with a virtual device in the Editor: dead zone, walk, camera, jump.

## Differences from the plan
- **`UI_Toggler` uses F1, not Space.** Its key comes from a per-object `Key` variable wired into the node's `key` port. Added a second node, `Wuhu.Graphs.OnGameKey` (same ports as `OnKeyboardInput`), so no scene data changed. The `Space` action had no users and was left out.
- **`Scroll` is a float (wheel Y), not a Vector2.** `mouseScrollDelta.x` is now always 0; only `.y` was read.
- **Scroll gain is -10, not -100** (a tenth, from T3). That Cinemachine axis has range 1-1, so it does nothing, before and after; wheel zoom is the `MousewheelZoom` graph.
- **`TMP_TextEventHandler.cs` also used `UnityEngine.Input`** (missed by the plan's scan). Unused TMP sample, deleted, as was `SimpleCameraController.cs`.
- **The UI modules reference the package's `DefaultInputActions` asset explicitly.** `AssignDefaultActions()` from a script embeds an in-memory copy (~800 lines) in each scene.
- **`wuhu.game status` is async.** The Input System keeps separate Editor and game state, so a command that reads an action directly sees (0,0) while a key is held. It reads during the next game input update.
- "Crawl" in the plan is the swimming dive: `Fire1` does nothing on land.

## Issues that came up
- **Input did nothing in built players** (found by T12; all Editor tests passed). `ExplorerInput` subscribed to `InputSystem.onAfterUpdate` at `SubsystemRegistration`. In a player, the first access to `InputSystem` initializes it, and before the preloaded actions asset exists, so the project-wide actions stayed disabled. Fixed by subscribing at `AfterSceneLoad`. **No Edit Mode test can catch this; test input changes in a player.**
- A modal "scene modified externally" dialog blocked the Editor after the agent restored a scene file that was open. Dismissed with a window message to its Reload button. Open another scene before changing scene files on disk.
- Builds rewrite tracked files (URP assets, `DefaultVolumeProfile`, `GraphicsSettings`, preloaded assets in `ProjectSettings`) and don't restore all of them. They were restored with git after each build. Restoring them also drops the runtime Pipeline setting.
- The user's three pre-existing settings changes are not committed. They differ from the repo only in line endings. Builds added content to `UniversalRenderPipelineGlobalSettings.asset`; that was reverted.

## Behaviour changes to know about
- **Space no longer presses a focused UI button.** The old UI module used the `Submit` axis (Enter and Space); the new module's default `Submit` is Enter or gamepad South.
- Loading the `Menu` scene directly from the island (test shortcut) keeps the cursor locked, so the UI ignores the pointer.

## Existing problems seen, not fixed
- `CursorWin` cursor texture error on startup (already known).
- `InvalidCastException` in a graph `Start` chain when first going underwater (`GetVariable` -> comparison -> `And` -> `If`). Matches `Footsteps` or `WaterWake`, which have no input nodes and weren't changed. Not reproduced on the old code.
- TextMesh Pro's pre-build step logs `MissingReferenceException` for a font asset's `m_AtlasTextures`. The build still succeeds.
- "Can not play a disabled audio source" warnings during island play.
- Pause can only be left with the Continue button; the graph never unpauses on Escape.

## Tooling gaps
| Needed | Workaround | Proposed fix |
|---|---|---|
| Mouse look and wheel (`simulate_pointer` only sets a position) | Added `wuhu.input look` / `scroll` | Done |
| Teleport and player state (swimming, camera tests) | `script eval` | `wuhu.player` with the first shooter feature |
| Test input in a built player | Temporarily enabled the runtime Pipeline (`settings.runtime_pipeline`) and Run In Background, then `unity command --runtime-path <build folder>` | Worked well; use this, not OS-level input. Wait for the server before the first command, and re-check the setting before each build |
| Load a scene during Play Mode, hold a key for a time | `script eval`; separate down/up calls | A `wuhu.*` helper if it keeps coming up |
| Compare old and new input values | One-off `SendInput` script that took over mouse and keyboard | Not needed again |

## Untested
- T8: whether movement and camera feel the same; a physical gamepad.
- Gamepad in a built player; `OnGameKey` (F1) in a built player.
- Release (non-development) build.
- Fast travel, outfit toggle, quit, information screen, sliders other than Game Volume.
- Adding the new nodes by hand in the Visual Scripting editor (node library not regenerated).

## Changes requested by the user during implementation
None.
