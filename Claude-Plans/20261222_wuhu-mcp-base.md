# Plan: Wuhu MCP base (custom Unity commands, disabled) + input and code structure

## Goal
Lay the groundwork for game-specific AI tooling, and make the game-code decisions it depends on while the project is small.

1. **Tooling:** custom commands in this project, exposed as MCP tools by the Unity MCP we already use. One sample command only, switched **off**.
2. **Input:** replace the old Input Manager completely with the Input System.
3. **Structure:** put new game code in its own assembly, with a clear rule for how commands use it.

**Not in scope:** real game tools, shooter gameplay, replacing the Visual Scripting graphs with C# (only their input nodes change), a custom Python server or socket bridge.

**The bar for all of this (set by the user):** the agent can build and test features on its own. The user play-tests, and helps with one-off problems the agent can't fix, such as a crashed Editor. Needing the user for anything else is a tooling gap to close, not a normal step.

## Background
- The game is a singleplayer map explorer. The user wants to turn it into a fast-paced FPS with different objectives. That work hasn't started, so it isn't known yet which tools are worth having.
- The user suggested the custom Unturned MCP (`C:\Users\HamDogz\Desktop\Crap\Code\Unturned`, `Tools/unturned-mcp/` and `Assets/Runtime/Assembly-CSharp/Unturned/Bridge/`) as the reference, then asked for the best long-term approach.

## Decision 1: custom commands, not a custom MCP server
An earlier version of this plan (see git history) proposed our own Python server and C# socket bridge. Prototyping the alternative changed that.

**How it works:** a static C# method with `[CliGroupCommand("wuhu.player", ...)]` is discovered by `com.unity.pipeline` after a compile. `unity mcp --tool-groups` then exposes each *group* as one MCP tool (`wuhu.player` -> `mcp__unity-editor-mcp__wuhu_player`). The same command also runs from a shell: `unity command wuhu.player get`.

**Prototype results** (2026-12-22, `com.unity.pipeline` 1.1.0, CLI 1.1.0; prototype removed afterwards):

| Checked | Result |
|---|---|
| Two methods in one static class, no other code | Appeared as an MCP tool with signatures, enum and descriptions, **in the already running Claude session** |
| Own asmdef referencing only `Unity.Pipeline.Attributes` | Works |
| `defineConstraints` on that asmdef not met | Command is gone. A clean off switch |
| Read the player's state on the island in Play Mode, Editor unfocused | Works through CLI and MCP; 0.67 s per CLI call |
| Command spanning 30 frames (`async Task<ExitCode>`) | Works |
| Misspelled argument | `has no parameter 'frame'. Did you mean 'frames'?` |
| Error text from the command | Reaches the caller |

**Comparison**

| | Custom commands (chosen) | Own server + bridge |
|---|---|---|
| Code we maintain before the first tool | About none | Unturned's server, client, dispatch and bridge core files: about 4,900 lines |
| Upkeep | Unity maintains connection, reloads, jobs, schemas | Ours. 39 Unturned commits since November touched its five transport and lifecycle files, and much of the reliability work was timeouts, reloads and stale compiles |
| Generic tools (play, compile, console, screenshots) | Already in the same MCP | Rebuild, or run two MCPs side by side |
| Reply size | We choose what a command returns, so size is still ours. We lose automatic spill-to-file and rounding | Full control |
| Editing a tool | Recompile | Python side hot reloads; C# side recompiles too |
| Long operations across a domain reload | Not supported for our own commands; the built-in compile, test and build commands handle it | Supported |
| Dependence on Unity | Yes: a package we already depend on | Lower |

The token savings a custom server offers are mostly available here too, by returning only useful fields. What remains doesn't justify the maintenance.

**Why Unturned was different:** it needed host/joiner LAN control, multi-minute map builds and level loads that outlive reloads. This game has none of those.

**Revisit if** two or more of these turn up in impl notes: we need multi-step operations across reloads, reply handling costs real tokens despite careful commands, or a package update breaks our commands. The rule in Decision 3 keeps commands thin, so switching later would replace only the thin layer.

## Decision 2: replace the old input system completely
The user's call: drop it now, while the game is small, rather than keep both. End state: Active Input Handling is **Input System only**, and nothing calls `UnityEngine.Input`.

**Why:** simulated input (`runtime simulate_key`, `simulate_pointer`) only drives the Input System, so today only a human can play-test. It also gives rebinding, gamepads and other platforms later; running both systems at once isn't supported on every platform.

### Everything that uses the old input (scanned 2026-12-22)
| Where | What | Count |
|---|---|---|
| Graphs in `Assets/MonoBehaviour/` | Calls to `UnityEngine.Input`: `GetAxis` Horizontal/Vertical (28), `GetButton` (13), `GetMouseButton(0)` (1), `mouseScrollDelta` (1) | 43 |
| Same | Event nodes: `OnButtonInput` (19), `OnMouseInput` (4), `OnKeyboardInput` Space (1) | 24 |
| `CinemachineZoom.cs` | `GetButton("Fire3")`, and it sets `LegacyGain`, which doesn't exist in Input System only mode (compile error) | 1 |
| `RegisterMouse.cs` | `Input.mousePosition` (Menu and island scenes) | 1 |
| `Wuhu Island.unity` | Two `CinemachineInputAxisController`s: Mouse X, Mouse Y, Mouse ScrollWheel | 5 axes |
| All three scenes | `StandaloneInputModule` | 3 |
| `SimpleCameraController.cs` | Unity template script, not in any scene or prefab | delete |

The 14 graphs: `CrawlParticles`, `FirstPersonCamera`, `JumpFallSound`, `Menu_PressAnyKey`, `Menu_SkipIntro`, `MousewheelZoom`, `Player`, `RunningSmoke`, `SliderZoom`, `Sun`, `ThirdPersonCamera`, `TogglePause`, `UI_Toggler`, `ZoomSound`. No graph embedded in a scene or prefab uses input.

### How the graphs are converted
Keep each graph's structure and swap only its input nodes, with a script that edits the graph JSON:

| Old | New |
|---|---|
| `targetType` / `targetTypeName` `UnityEngine.Input` | `Wuhu.ExplorerInput`, a static class with the same four members and signatures |
| `Unity.VisualScripting.OnButtonInput` | `Wuhu.Graphs.OnGameButton`, a small custom event node with the same ports (`buttonName`, `action`) |
| `OnMouseInput`, `OnKeyboardInput` | `OnGameButton` with `buttonName` `MouseLeft`, `MouseMiddle` or `Space` |

- This redirect is known to work: a temporary version was used to simulate input during the UPM migration (`Claude-Plans-Impl/20261216_replace-plugin-dlls-with-upm-packages.md`, "Tooling / workarounds").
- The package's own `OnInputSystemEvent` nodes were rejected: they need a `PlayerInput` component or an action reference on every node, which means rebuilding 24 nodes by hand.
- `ExplorerInput` and `OnGameButton` exist only for these graphs. Delete them with the last one. New code uses `InputSystem.actions` directly.

### Behaviour that must be kept
The values come from `ProjectSettings/InputManager.asset`.
- **Actions** go in a map named `Explorer`, named after the old buttons so no mapping table is needed:

| Action | Keyboard/mouse | Gamepad (old joystick button) |
|---|---|---|
| `Move` | WASD, arrows | Left stick |
| `Look` | Mouse delta | Right stick |
| `Scroll` | Mouse wheel | none |
| `Run` | Left Shift | West (2) |
| `Jump` | Space | South (0) |
| `Fire1` (crawl) | Left Ctrl | East (1) |
| `Fire2` (camera) | Tab | Right shoulder (5) |
| `Fire3` (zoom) | **Right** mouse | Left shoulder (4) |
| `Submit` | Enter, numpad Enter, Space | South (0) |
| `Cancel` | Escape | East (1) |
| `MouseLeft`, `MouseMiddle`, `Space` | as named | none |

- **`GetAxis` smoothing:** the old keyboard axes ramp at 3 per second and snap to zero on reversal. The Player graph's movement depends on it. `ExplorerInput.GetAxis` must reproduce it, updating once per frame however many nodes call it. The stick is unsmoothed, with a 0.19 dead zone; the larger of the two values wins.
- **Mouse scale:** the old "Mouse X" is not raw pixels. Start with a 0.05 scale on the mouse delta binding and 0.5 on the right stick, copy each `LegacyGain` to `Gain`, then correct from the measurement in step 4. Keep the signs: both vertical axes use a negative gain. Measure the scroll axis the same way.
- Shooter actions (fire, aim, reload...) are **not** designed here. They get their own map with the shooter.

## Decision 3: no separate internal API, but a clear boundary
Should the game expose an internal API for the tools? **The boundary, yes. A dedicated API layer, no.**

- A facade written only for tooling would be a second description of the game that must be kept in step with it, and today it would wrap nothing.
- Instead, game systems get normal public methods, and commands call the same ones the UI and gameplay use. A tool then tests the real code path: `wuhu.weapon fire` calls `Weapon.TryFire()`, just as the player's input does.

**Rules** (short version goes in CLAUDE.md, see step 9):
1. Commands parse arguments, call the game, and format the result. **No game logic in a command.**
2. If a command needs something the game doesn't expose, add a sensible public method to the game system, not a workaround in the command.
3. Game code never references command code. Assembly references enforce this.
4. New gameplay goes in C# in `Wuhu.Game`, not in Visual Scripting.

**Assemblies:**

```
Assets/Wuhu/Game/      Wuhu.Game            new gameplay code        -> Unity.InputSystem
Assets/Wuhu/Graphs/    Wuhu.Graphs          nodes for old graphs     -> Wuhu.Game, Unity.VisualScripting.Core, .Flow
Assets/Wuhu/Commands/  Wuhu.Commands        Editor only, off by default -> Wuhu.Game, Unity.Pipeline.Attributes
Assets/Wuhu/Tests/     Wuhu.Game.Tests      Edit Mode tests          -> Wuhu.Game
```

Why asmdefs now: test assemblies can't reference `Assembly-CSharp`, where all current code lives, so without this the shooter code couldn't be unit tested. It's easy to start this way and painful to split later. **Trade-off:** `Wuhu.Game` can't reference the 9 kinds of old script component in `Assembly-CSharp` (`BoatFloatSelf`, `FollowPath`...). The other direction works. If new code needs one of them, move that script across, keeping its `.meta` file so scene references survive.

## Project facts (checked live)
- Unity 6000.6.8f1, Mono, URP. No asmdefs in the project.
- `SceneManager.LoadScene("Wuhu Island")` straight from `Title` in Play Mode works. The player has the tag `Player` and a `CharacterController`, and is driven by graphs. The island has 506 `ScriptMachine`s.
- `editor.playmode start` turns Run In Background on for the session. Entering Play Mode by hand doesn't, so the game freezes when unfocused.
- With the Editor unfocused in Edit Mode, `Time.frameCount` doesn't advance. Commands that wait for frames need Play Mode and a time limit.
- Attribute types are in namespace `Unity.Pipeline.Commands`; the assembly is `Unity.Pipeline.Attributes`.
- Package docs: `Library/PackageCache/com.unity.pipeline@*/Documentation~/`, starting with `introduction-custom-commands.md`, `write-command-handler.md` and `create-safe-mutating-commands.md`.

## Files
| Path | Change |
|---|---|
| `Packages/manifest.json` | Add `com.unity.inputsystem` 1.20.1 (the version bundled with this Editor). Add `com.unity.test-framework` directly, at the version already in `packages-lock.json` |
| `ProjectSettings/ProjectSettings.asset` | `activeInputHandler`: 0 -> 2 (Both) while converting, then **1 (Input System only)** |
| `Assets/Wuhu/Game/Wuhu.Game.asmdef` | New |
| `Assets/Wuhu/Game/Input/GameControls.inputactions` | New. The `Explorer` map above |
| `Assets/Wuhu/Game/Input/ExplorerInput.cs` | New. `GetAxis`, `GetButton`, `GetMouseButton`, `mouseScrollDelta` on top of those actions |
| `Assets/Wuhu/Graphs/` | New asmdef and `OnGameButton.cs` |
| The 14 graphs, `CinemachineZoom.cs`, `RegisterMouse.cs`, three scenes | Converted as in Decision 2 |
| `Assets/Scripts/Assembly-CSharp/UnityTemplateProjects/SimpleCameraController.cs` | Deleted, after checking nothing references its GUID |
| `Assets/Wuhu/Commands/Wuhu.Commands.asmdef` | New. `includePlatforms: ["Editor"]`, `defineConstraints: ["WUHU_COMMANDS"]` |
| `Assets/Wuhu/Commands/GameCommands.cs` | New. The sample command |
| `Assets/Wuhu/Tests/` | New asmdef and one test file |
| `CLAUDE.md` | See step 6 |

Commit the `.meta` files. Make `GameControls` the project-wide actions asset, so it is enabled automatically and reachable as `InputSystem.actions`.

**Sample command** (same shape as the tested prototype):

```csharp
using Unity.Pipeline.Commands;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Wuhu.Commands
{
    static class GameCommands
    {
        const string Group = "wuhu.game";

        [CliGroupCommand(Group, "Game state: scene, playing, player position, move input", Effect = CommandEffect.ReadOnly)]
        internal static ExitCode Status(CommandContext cmd)
        {
            var player = GameObject.FindWithTag("Player");
            // Write scene, Application.isPlaying, player position (null if none) and the Move action's value.
            return ExitCode.Success;
        }
    }
}
```

It proves the whole chain (command -> game assembly -> input) and stays as the example to copy.

## Steps
Branch: `feature/mcp-base` (this plan is on it). Commit after each step.

1. **Start state.** `git status`. Three settings files may show changes from the Editor's first run on this PC (`Assets/UniversalRenderPipelineGlobalSettings.asset`, `ProjectSettings/ProjectAuditorSettings.asset`, `ProjectSettings/ShaderGraphSettings.asset`). They aren't part of this work: don't commit or revert them. Record the console errors and warnings from a Title -> island run as the baseline.
2. **Packages, input handling "Both".** Install through the Pipeline package commands. The input setting needs an Editor restart. **Do it yourself:** `unity close <project> --if-saved`, then `unity open <project> --until-ready`. `--if-saved` refuses if a scene has unsaved work; only then ask the user. Tell them before restarting, and don't do it while they're in Play Mode. "Both" is only for this conversion, so old and new values can be compared. T1.
3. **Input code.** Assemblies, actions asset, `ExplorerInput`, `OnGameButton`, unit tests. T2.
4. **Compare old and new values.** With a temporary script, log `Input.GetAxis` next to the new value each frame for Horizontal, Vertical, Mouse X, Mouse Y and the scroll wheel, while a script sends real Windows input (`SendInput` through Python `ctypes`: key holds and reversals, known mouse movements, wheel steps). Both input systems see those events, unlike `simulate_key`. Run `unity command editor focus` first, warn the user that their mouse and keyboard are taken over for about 30 seconds, and stop if the Editor loses focus, so nothing is typed into another window. This method hasn't been tried here yet. Fallback, for this one-off only: the user provides the input. Correct the scales and smoothing, then delete the script. T3.
5. **Convert.**
   - Graphs: script the JSON edit, then reopen each graph and check for missing nodes or types. Keep line endings and YAML wrapping intact so diffs show only the swapped nodes. T4.
   - Both C# scripts and the Cinemachine axes (clear `LegacyInput`, set `InputAction` and `Gain`).
   - `StandaloneInputModule` -> `InputSystemUIInputModule` with its default actions, in all three scenes. **Check the scene diffs:** the island scene has over 930,000 lines, so revert and edit the YAML directly if Unity rewrites unrelated parts.
6. **Switch to Input System only.** Second Editor restart, same way. T5-T8. In this mode every leftover old call throws `InvalidOperationException`, so anything missed shows up in the console.
7. **Command assembly.** Asmdef and `status`. Turn `WUHU_COMMANDS` on (Player Settings > Scripting Define Symbols, Standalone). T9-T10.
8. **Turn it off.** Remove the define, T11-T12, commit with it off.
9. **CLAUDE.md.** Add exactly the lines below and nothing else (the user wants it concise and in the file's existing style: tab-indented bullets, short sentences). Details belong in the package docs or code comments.

	Under `## Planning`:
	```
	- Include how you'll test it without the user, and any `wuhu.*` commands that need to be added for that
	```
	Under `## Implementing Plans`, below "Test what you can":
	```
		- Only ask the user for play testing, or one-off issues you can't fix (e.g. the editor crashing)
	```
	Same section, in the list of what to document:
	```
		- Tooling gaps (what you needed, the workaround, and a proposed fix)
	```
	New section above `# Other Tooling`:
	```
	# Game Code
	- Write new gameplay in C# under `Assets/Wuhu/Game/`, not Visual Scripting
	- Use the Input System (`InputSystem.actions`), not `UnityEngine.Input`. `ExplorerInput` is only for the old graphs
	```
	Under `# Other Tooling`:
	```
	- **Wuhu commands**: Custom Unity CLI / MCP commands in `Assets/Wuhu/Commands/` (enabled by the `WUHU_COMMANDS` define)
		- Check for a built-in Unity command before adding one
		- No game logic in commands: call the game's public methods, and add one if it's missing
		- Return only the fields you need
	```
10. **Finish.** Write `Claude-Plans-Impl/20261222_wuhu-mcp-base.md`, commit, push.

## Tests
| # | Test | Expect |
|---|---|---|
| T1 | Recompile after install and restart | No errors; the CLI reconnects; the game still plays |
| T2 | Edit Mode tests: every action in the table exists with its bindings; `GetAxis` ramp, snap and once-per-frame update; stick dead zone; unknown button name | Pass with `unity test` |
| T3 | Side-by-side log from step 4 | Keyboard axes within 0.05 of the old values; mouse and scroll totals within 5% |
| T4 | Search `Assets/` for `UnityEngine.Input"`, `OnButtonInput`, `OnMouseInput`, `OnKeyboardInput`, `LegacyInput: <name>`, the `StandaloneInputModule` GUID, and `Input.` in C# | No old uses left. Counts converted match: 43 calls, 24 nodes, 5 axes, 3 modules |
| T5 | Input System only: Title -> Menu -> island with simulated input, Editor unfocused | Works throughout, with no `InvalidOperationException` and no new console errors |
| T6 | On the island, simulated: walk, run, jump, crawl, both cameras, zoom (right mouse), pause and resume, `UI_Toggler` (Space) | Player position, camera and `Time.timeScale` change as expected. **This is what the conversion buys: tests like this were impossible before** |
| T7 | Mouse wheel zoom, slider dragging, mouse look | All pass without the user. The built-in commands have no scroll and only absolute pointer positions. If mouse look or scroll can't be driven with them, **add a small `wuhu.input` group** (`look`, `scroll`) that queues Input System events. An FPS can't be tested without aiming |
| T8 | **User play-test** (the only step that needs them): five minutes of normal play, plus a gamepad if they have one | Movement and camera feel the same as before |
| T9 | Define on: `unity command wuhu.game`, and the MCP tool list | Command listed; tool `wuhu_game` present |
| T10 | `status` in Edit Mode, on Title, and on the island; again with W held by `simulate_key` | Valid each time; player null without one; Move is (0,1) with W, then (0,0) |
| T11 | Define off, recompile | `No command named 'wuhu.game'`; tool gone from the MCP |
| T12 | Windows development build into `Builds/`, define on and off | Builds and starts, input works in the built player, no `Wuhu.Commands` assembly in either |

If simulated input doesn't reach the game in T5, stop and report: don't work around it. (Adding the missing look and scroll events in T7 is fine; replacing Unity's simulation is not.)

## Risks
- **Movement or camera feel changes slightly.** The most likely regression, because of the smoothing and mouse scale. Steps 4 and T8 exist for this.
- **A swapped node fails to load and its connections are lost.** Convert one small graph first (`UI_Toggler`), check it in Play Mode, then run the rest. Everything is in git.
- **Graph node search** may not list the new types until Visual Scripting's node library is regenerated. This only affects adding nodes by hand.
- **Package updates:** Unity says its shipped commands stay stable until the next major version. Our commands use only the attribute, `CommandContext` and `ExitCode`. Don't upgrade the package mid-feature.
- **Editor only:** commands don't run in built players. The package supports that; change the asmdef's platforms and turn on the runtime Pipeline when a player-only bug needs it.

## When to turn it on and what to build first
**With the first shooter feature.** Commands ship with the feature that needs them, in the same plan, instead of waiting for gaps to pile up. Each feature needs the agent to be able to:

| Need | Example for a weapon | Covered by |
|---|---|---|
| Get into the right state | On the island, holding the weapon, enemy 20 m ahead | `wuhu.*` commands |
| Act as a player would | Aim, fire, reload | Simulated input |
| See the result as data | Ammo, hits, enemy health | `wuhu.*` commands |
| See the result on screen | Muzzle flash, HUD | Unity's capture commands |
| Repeat it later | Regression test | Unit and Play Mode tests in `Assets/Wuhu/Tests/` |

Add the `WUHU_COMMANDS` define when the first of these lands. Tooling gaps noted in impl notes still decide what to improve after that. Expected early groups: `wuhu.player` (state, teleport), `wuhu.input`, `wuhu.weapon`, spawning targets, `wuhu.objective`. Don't build them before their feature exists.

What stays with the user: whether it's *fun*, and whether movement, aiming and sound feel right.

## User decisions
1. **Shooter code is written in C#**, not Visual Scripting. Existing graphs stay until they're replaced.
2. **Windows only for now**, but don't build on anything that makes other platforms harder later. The old input system is therefore **removed completely**, not kept alongside.
3. **Tooling-gap line in `CLAUDE.md`:** approved.
4. **The agent works independently.** The user is only needed for play-testing and one-off problems the agent can't fix.

No open questions.
