# Plan: Wuhu MCP base (custom Unity commands, disabled) + input and code structure

## Goal
Lay the groundwork for game-specific AI tooling, and make the game-code decisions it depends on while the project is small.

1. **Tooling:** custom commands in this project, exposed as MCP tools by the Unity MCP we already use. One sample command only, switched **off**.
2. **Input:** add the Input System, so simulated input can reach new gameplay code.
3. **Structure:** put new game code in its own assembly, with a clear rule for how commands use it.

**Not in scope:** real game tools, shooter gameplay, converting the existing Visual Scripting graphs, a custom Python server or socket bridge.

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

## Decision 2: Input System now, alongside the old one
**Problem:** the project uses the old Input Manager (`activeInputHandler: 0`). The built-in `runtime simulate_key` and `simulate_pointer` commands only drive the Input System, so nobody but a human can play-test controls. An FPS also needs rebindable keys and gamepad support, which the Input System provides.

**What uses the old input today:** 13 Visual Scripting graphs in `Assets/MonoBehaviour/` (`Player`, both cameras, pause, menus, zoom...), `CinemachineZoom.cs`, `SimpleCameraController.cs`, two Cinemachine axis controllers, and the UI's `StandaloneInputModule` in all three scenes.

| Option | Verdict |
|---|---|
| Stay on the old input, write our own simulation | No: more custom code, on a system Unity is moving away from |
| Convert everything now | No: the shooter will replace the player and camera graphs, so most of that work would be thrown away |
| **Install it, set Active Input Handling to Both. New code uses only the Input System** | **Chosen.** Nothing existing breaks, and old uses disappear as graphs are replaced |

**Limit to know about:** simulated keys will *not* move the current explorer player, because its graphs read the old input. They work for new code only. Set handling to "Input System only" once no old uses remain.

## Decision 3: no separate internal API, but a clear boundary
Should the game expose an internal API for the tools? **The boundary, yes. A dedicated API layer, no.**

- A facade written only for tooling would be a second description of the game that must be kept in step with it, and today it would wrap nothing.
- Instead, game systems get normal public methods, and commands call the same ones the UI and gameplay use. A tool then tests the real code path: `wuhu.weapon fire` calls `Weapon.TryFire()`, just as the player's input does.

**Rules (go in CLAUDE.md):**
1. Commands parse arguments, call the game, and format the result. **No game logic in a command.**
2. If a command needs something the game doesn't expose, add a sensible public method to the game system, not a workaround in the command.
3. Game code never references command code. Assembly references enforce this.
4. New gameplay goes in C# in `Wuhu.Game`, not in Visual Scripting (open question 1).

**Assemblies:**

```
Assets/Wuhu/Game/      Wuhu.Game            new gameplay code        -> Unity.InputSystem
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
| `ProjectSettings/ProjectSettings.asset` | `activeInputHandler: 2` (Both) |
| `Assets/Wuhu/Game/Wuhu.Game.asmdef` | New |
| `Assets/Wuhu/Game/Input/GameControls.inputactions` | New. Map `Player`: `Move`, `Look`, `Jump`, `Sprint`, `Fire`, `Aim`, `Reload`, `Interact`, `Pause`; keyboard/mouse and gamepad bindings |
| `Assets/Wuhu/Game/Input/GameInput.cs` | New. Typed access to those actions, so names aren't repeated as strings. Nothing more |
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
            // Write scene, Application.isPlaying, player position (null if none) and GameInput's Move value.
            return ExitCode.Success;
        }
    }
}
```

It proves the whole chain (command -> game assembly -> input) and stays as the example to copy.

## Steps
Branch: `feature/mcp-base` (this plan is on it). Commit after each step.

1. **Start state.** `git status`. Three settings files may show changes from the Editor's first run on this PC (`Assets/UniversalRenderPipelineGlobalSettings.asset`, `ProjectSettings/ProjectAuditorSettings.asset`, `ProjectSettings/ShaderGraphSettings.asset`). They aren't part of this work: don't commit or revert them. Record the current console errors and warnings from a Title -> Wuhu Island run, as the baseline for T3.
2. **Packages and input setting.** Install through the Pipeline package commands. Changing Active Input Handling needs an **Editor restart: ask the user first**, and check there are no unsaved scenes. Run T1-T3 before continuing.
3. **Game assembly.** Asmdef, actions asset, `GameInput`, tests. T4.
4. **Command assembly.** Asmdef and `status`. Turn `WUHU_COMMANDS` on (Player Settings > Scripting Define Symbols, Standalone). T5-T8.
5. **Turn it off.** Remove the define. T9-T10. Commit with it off.
6. **CLAUDE.md** (the user approved the tooling-gap line; the rest is part of this plan):
   - "Implementing Plans", in the list of what impl notes record: `Tooling gaps: what you needed to do or see, the workaround, and roughly how many calls it cost. These decide which Wuhu commands get built`
   - A "Game code" section with the four rules from Decision 3, plus: `New code reads input through GameInput, never UnityEngine.Input`
   - A "Wuhu commands" section: where they live, that `WUHU_COMMANDS` switches them on, one group per domain (`wuhu.player`, `wuhu.weapon`, `wuhu.objective`), return only useful fields, set `Effect`, put a time limit on anything that waits, and use built-in Unity commands before writing a new one
7. **Finish.** Write `Claude-Plans-Impl/20261222_wuhu-mcp-base.md`, commit, push.

## Tests
| # | Test | Expect |
|---|---|---|
| T1 | Recompile after the package install and restart | No errors; the CLI reconnects |
| T2 | Title and Menu: click through to the island | Buttons still work (old `StandaloneInputModule`) |
| T3 | Existing controls: walk, run, jump, camera, zoom, pause. **Needs the user**, since the old input can't be simulated | Same as before; no new console errors compared with step 1 |
| T4 | Edit Mode test: every action exists and has a keyboard/mouse and a gamepad binding | Pass with `unity test` |
| T5 | Define on: `unity command wuhu.game`, and the MCP tool list | Command listed; tool `wuhu_game` present |
| T6 | `status` in Edit Mode, on Title, and on the island | Valid reply each time; player is null without one |
| T7 | Island, Play Mode, Editor unfocused: `runtime simulate_key --key W --action down`, `status`, then `--action up`, `status` | Move is (0,1), then (0,0). **This is the test that justifies Decision 2** |
| T8 | Same for `Fire` using `runtime simulate_pointer --action down` and a read through `script eval` | Pressed, then released |
| T9 | Define off, recompile | `No command named 'wuhu.game'`; tool gone from the MCP |
| T10 | Windows development build into `Builds/`, define on and off | Builds succeed. No `Wuhu.Commands` assembly in the player in either case |

If T7 fails, stop and report: don't build a custom input simulator as a workaround.

## Risks
- **"Both" input mode** is meant as a transition, and Unity may warn about it. It's supported on Windows, but not on every platform (Android, for example). Revisit before targeting others.
- **Double handling:** during the transition the same key can trigger an old graph and new code. When a new system replaces a graph, disable that graph in the same change.
- **Package updates:** Unity says its shipped commands stay stable until the next major version. Our commands use only the attribute, `CommandContext` and `ExitCode`. Don't upgrade the package mid-feature.
- **Editor only:** commands don't run in built players. The package supports that; change the asmdef's platforms and turn on the runtime Pipeline when a player-only bug needs it.

## When to turn it on and what to build first
When impl notes show the **same gap at least twice**, or one gap that blocks testing: add the `WUHU_COMMANDS` define and write a short plan for that one command group.

Guesses to check against real notes: player state and teleport, weapon state, spawning targets, objective state. Pressing keys and clicking is already covered by Unity's commands once Decision 2 is in.

## Open questions
1. **Shooter code in C# rather than Visual Scripting?** The plan assumes yes: it can be reviewed in diffs, unit tested, and called directly from commands. Existing graphs stay until they're replaced.
2. **Which platforms do you want to ship on?** The plan assumes Windows. It only affects how soon the old input has to go.
