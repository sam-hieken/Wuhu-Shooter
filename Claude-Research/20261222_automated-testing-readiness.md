# Automated testing readiness and static state

How well this project is set up for automated tests, and how to avoid the static-state problem described in the Unturned research (`Unturned/Claude-Research/20261215_AUTOMATED_GAMEPLAY_TESTING.md`).

Based on `feature/mcp-base` at `dccbf90`, while another session was still implementing `Claude-Plans/20261222_wuhu-mcp-base.md`.

## 1. Summary
- **The C# has almost no static state.** One class holds any (`ExplorerInput`), and it only serves the old graphs. There are no singletons.
- **The graphs do have global state.** The existing gameplay is in Visual Scripting, and 26 variables are shared through Application (3), Saved (8) and Scene (15) scope. A few engine globals are changed too, such as `Time.timeScale`.
- **New C# code is in a good position.** `Wuhu.Game` has its own assembly, a test assembly, and simulated input.
- **Existing gameplay has no automated tests.** There are 21 test cases, all Edit Mode and all about input. There are no Play Mode tests and no CI.
- **The main gap is that no rule prevents static state.** The first shooter feature is where it would creep in, partly because `wuhu.*` commands are static methods that need a way to find game objects.
- **Cheapest protection:** a short rule in `CLAUDE.md`, plus a test that fails when `Wuhu.Game` gains a mutable static field (section 6).

## 2. What exists

| Area | State |
|---|---|
| Framework | Unity Test Framework 1.8.0 |
| Tests | 21 cases in `Assets/Wuhu/Tests/ExplorerInputTests.cs`: action bindings (12), axis smoothing (3), stick dead zone (4), unknown names and keys (2) |
| Play Mode tests | None. `Wuhu.Game.Tests` is Editor-only, so they need a second test assembly |
| CI | None (no `.github/`) |
| Assemblies | `Wuhu.Game`, `Wuhu.Graphs`, `Wuhu.Commands`, `Wuhu.Game.Tests`. Older scripts are in `Assembly-CSharp`, which test assemblies can't reference |
| Simulated input | Built-in `simulate_key` and `simulate_pointer`, plus `wuhu.input` (`look`, `scroll`) |
| Reading game state | `wuhu.game status`: scene, playing, player position, move input |
| Running tests | MCP `test run` in the open Editor, or `unity test`, which starts its own Editor |

## 3. Static state in C#

| Where | Mutable static state |
|---|---|
| `Assets/Scripts/Assembly-CSharp` (all older scripts) | None. The only static classes are three path maths helpers |
| `Wuhu.Game` | `ExplorerInput`: two `SmoothedAxis` fields and a subscription to `InputSystem.onAfterUpdate` |
| `Wuhu.Graphs`, `Wuhu.Commands` | None. The commands are static methods, but keep no state |

Unturned has about 10,100 static members. That count includes methods and constants, so it isn't directly comparable, but the difference in scale is clear.

`ExplorerInput` is acceptable: it is documented as graph-only, resets itself when play starts, and its logic is in `SmoothedAxis`, a plain class with tests. That split is a good pattern to copy.

**One catch:** the Input System's test helper, `InputTestFixture`, replaces the input manager for each test. `ExplorerInput` subscribes to the old manager once at startup, so its keyboard axes should stop updating inside such a test. Tests of graph-driven movement would need another way to simulate input, or a way to resubscribe. This comes from reading the package source, not from running it.

## 4. Static state in the graphs
Counted by parsing the 83 graph assets. Every graph component in the three scenes uses one of these assets; none are embedded in a scene.

| Variable scope | Get/set nodes | Graphs using it | Lifetime |
|---|---|---|---|
| Object, Graph | 714 | 67 / 26 | The object. Not global |
| Scene | 69 | 21 | Until the scene unloads |
| Saved | 53 | 20 | **Kept between runs** (PlayerPrefs) |
| Application | 10 | 9 | The whole play session |

About 16% of variable access is shared state (132 of 846 nodes).

### What would affect tests

| State | Examples | Problem | Reset |
|---|---|---|---|
| Application variables | `ChosenMii`, `FadeIn`, `AudioBugBypass` | Set up once per play session, so they carry over between Play Mode tests in one run | Copy the values in `ApplicationVariables.initial` to `.current` |
| Saved variables | `Language`, `DesiredFPS`, `AllowMusic`, `GameVolume` | Tests start with whatever the last player chose, and changes are written back to **your real settings** on exit | Back up and restore the `LudiqSavedVariables` PlayerPrefs key, and set known values at the start |
| Scene variables | `Paused`, `CanPause`, `NextMenu`, `GoingToTeleport` | Graphs affect each other through names. `Paused` is written by one graph and read by 7 | Reload the scene |
| Engine globals | `Time.timeScale`, `AudioListener.pause`, `Cursor.lockState`, `RenderSettings.fog`, quality level | A test that ends while paused leaves time stopped, so later tests can hang | Restore in teardown. A scene reload doesn't reset `timeScale` |
| Lookups | `Camera.main` (13 graphs), the `Player` tag | Needs exactly one correctly tagged object | Set up in the test scene |
| Randomness | `Random.Range` (17 nodes in 4 graphs) | Varying results, mostly in effects and footsteps | `Random.InitState` |

This is much milder than Unturned: there are few variables, and most reset with the scene. It isn't worth refactoring graphs that C# will replace.

## 5. Other blockers

| Blocker | Effect |
|---|---|
| **The player isn't a prefab.** The project's only four prefabs are three sounds and a splash | A test can't spawn the player in a small scene. It has to load a full game scene |
| **The island scene is heavy** (25 MB of YAML, 506 graph components) | Fine for a few smoke tests, too slow to reload for every test |
| **Graph logic can't be unit tested on its own.** The `Player` graph alone has 451 nodes | It can only be tested in Play Mode, through input and results |
| **Older scripts are in `Assembly-CSharp`** | Tests can't reference them until they move to an asmdef. Most are small visual scripts, so this matters little |
| **`unity test` needs its own Editor** | With this project already open, use MCP `test run`. CI would be unaffected |

## 6. How static state could creep in, and options to prevent it

**Likely entry points**
1. **Commands.** `wuhu.weapon fire` is a static method that needs the current weapon. `Weapon.Instance` is the tempting answer.
2. **Managers** for objectives, enemies, score and spawning. This is how Unturned's `ZombieManager.instance` pattern starts.
3. **Input.** The base plan tells new code to use `InputSystem.actions`, which is itself global. Read deep inside gameplay code, it makes that code depend on real devices.
4. **Static events** such as `static event Action EnemyDied`. Subscribers outlive the scene and leak between tests.

### Structure options for new code

| Option | How it works | Pros | Cons |
|---|---|---|---|
| A. Plain classes with thin components | Rules live in ordinary C# classes. MonoBehaviours pass in input and time, then apply the result (as with `SmoothedAxis`) | Fast Edit Mode tests, no scene needed | Slightly more code per feature. Doesn't cover physics or animation |
| B. One root object per scene | A `GameSession` component owns the systems and passes them to whatever needs them. Commands look it up in the scene | One clear owner, and everything resets with the scene. No library | References must be passed along. It can grow into a "god object" |
| C. ScriptableObject variables and events | Shared state lives in assets that components reference | Easy to wire in the Inspector | Still shared state: values persist in the Editor and must be reset |
| D. Dependency injection library (VContainer, Zenject) | A container creates and supplies objects | Strong support for test fakes | New dependency and more to learn. Too much for this size |
| E. Singletons, reset at startup | `Instance` plus a reset method | Least code at first | The Unturned problem. Also allows only one of each system |

### Enforcement options

| Option | Pros | Cons |
|---|---|---|
| Rule in `CLAUDE.md` | Free, and seen by every agent session | Can be missed |
| Edit Mode test that scans `Wuhu.Game` with reflection and fails on any static field or event that isn't `const` or `readonly`, with `ExplorerInput` as the only exception | Small, catches it automatically, and exceptions are visible in review | Only works when tests run. Misses `static readonly` collections unless it also checks for those |
| Roslyn analyzer | Flags it at compile time | More setup than this project needs |

## 7. Suggestions
For planning to confirm, in this order:

1. **Before the first shooter feature:** use A with B, and add the `CLAUDE.md` rule and the reflection test. Possible wording:
	```
	- No mutable static state or singletons in `Wuhu.Game` (`ExplorerInput` is the only exception)
		- Put game rules in plain C# classes, and pass in what they need (input, time, random)
		- Commands find game objects through the scene, not a static `Instance`
	```
2. **With the first shooter feature:** make the new player a prefab, add a small test scene, and add a Play Mode test assembly.
3. **For existing gameplay:** add two or three smoke tests only, such as Title to island, walking, and pause/resume. Use one shared setup and teardown that handles the resets in section 4.
4. **CI:** worth adding once there are tests that protect gameplay. Until then, run tests before each commit.
5. **Leave the graphs alone.** Their global state goes away as C# replaces them. New C# shouldn't read or write their Application or Saved variables.

## 8. Risks
- **Mixed period:** while graphs and C# coexist, C# may need graph state such as `Paused`. Keep that in one small adapter so it doesn't spread.
- **Your saved settings:** Play Mode tests can overwrite them unless the backup in section 4 is in place first.
- **Flaky tests:** physics and frame timing vary. Prefer A for rules, and wait on conditions with a time limit in Play Mode tests.
- **Over-engineering:** interfaces for everything would slow a small project down. Add one only when a test needs a fake.

## 9. Open questions for planning
1. Should the reflection test block all mutable static state, or allow listed exceptions with a reason?
2. Will the shooter get a new C# player, or extend the graph-driven one? A new one is much easier to test, but movement has to be rebuilt.
3. Is CI wanted while this is a solo project, or are local test runs enough?

## 10. Method and limits
- C# was read in full, except the path library, which was only searched for static state. Graph numbers come from a script that parsed the graph JSON in `Assets/`.
- **The tests were not run**, because the other session was using the Editor. They were only listed.
- **No Play Mode test was tried.** The points about state carrying over between tests and `InputTestFixture` come from the Visual Scripting 1.9.12 and Input System 1.20.1 source.
