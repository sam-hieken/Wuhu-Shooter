# Plan: C# player, remove static state, automated tests and CI

## Goal
1. **New C# player** that replaces the 451-node `Player` graph, built so it can be unit tested.
2. **Remove the C# static state.** `ExplorerInput` holds the only two mutable static fields in the project. Both go, and so does its static event subscription.
3. **Keep it out:** a test that fails on any mutable static state, with **no exceptions**, plus a `CLAUDE.md` rule.
4. **Play Mode tests:** the player in a small test scene, and smoke tests of the real game.
5. **CI:** GitHub Actions runs all tests.

Background: `Claude-Research/20261222_automated-testing-readiness.md`. This replaces the earlier version of this plan, which only added the test and left `ExplorerInput` as an exception.

**Not in scope:**
- **Weapons, enemies and objectives.** Nothing about them is designed yet. This builds the player they attach to.
- **Converting the other graphs** (UI, menus, sounds, cameras). Their shared variables stay, see "What global state is left".

## User decisions
1. The shooter gets a new C# player. The user play-tests the feel.
2. The player, removing the static state, Play Mode tests and CI are **all in this plan**. (An earlier version put CI off until later.)
3. Static methods and constants are fine. Static **state** is the problem.

**Default used here:** the new player first copies the current movement exactly (walk 2, run 6, swimming, both cameras). Shooter speeds are then a matter of changing `PlayerSettings`. Matching first means a test can prove nothing broke.

## How the static state gets removed
`ExplorerInput.horizontal` and `.vertical` smooth the keyboard axes for graphs. `GetAxis` is called from three graphs:

| Graph | Calls | Needs smoothing? |
|---|---|---|
| `Player` | 24 | Yes. Goes away; the new player owns its own `SmoothedAxis` instances |
| `JumpFallSound` | 2 | No, only checks that the total is above 0 |
| `RunningSmoke` | 2 | No, only checks that the total is at least 0.5, and it also needs a speed above 5.5 |

So once the `Player` graph is gone:
- `GetAxis` returns `Larger(Keys().x, Stick().x)` (and `.y`), with no smoothing.
- Delete both fields, `Initialize`, `Tick`, and the `InputSystem.onAfterUpdate` subscription.
- `ExplorerInput` is then only stateless methods. The two sound/smoke graphs don't need editing.

Small effect: the jump sound and running smoke react to a key up to 0.3 s sooner, and stop sooner.

**Checked 2026-12-22:** the detection logic, run in the Editor over `Wuhu.*` **and** `Assembly-CSharp`, finds exactly these two fields.

### What global state is left
All of it is in the remaining graphs, not in C#:

| State | Handling |
|---|---|
| Scene variables (`Paused`, `Gravity`, `Player`...) | The player touches them only in `PlayerGraphBridge` |
| Application (3) and Saved (8) variables | Not used by new C#. Tests save and restore them |
| `Time.timeScale`, `AudioListener.pause`, cursor | Set by the pause graphs. Tests restore them |

These go away as each graph is replaced.

## Design

```
Assets/Wuhu/Game/Player/
  PlayerMotor.cs        Plain class. All movement rules. No scene, input or Time access
  PlayerSettings.cs     [Serializable] speeds, edited on the prefab
  MoveInput.cs          Struct: Move, Run, Jump, Dive
  PlayerInputReader.cs  Plain class. InputSystem.actions -> MoveInput. Owns two SmoothedAxis
  TouchSensor.cs        Counts touching colliders with a given tag
  Player.cs             Component. Sensors + input -> motor -> CharacterController, rotation, Animator
Assets/Wuhu/Graphs/PlayerGraphBridge.cs   The only link between the player and the graphs
Assets/Wuhu/Commands/PlayerCommands.cs    wuhu.player status, teleport
```

- `Player` exposes `Teleport(Vector3)`, `Paused`, read-only state (`Mode`, `WaterLevel`, `NearGround`, `AtLedge`, `VerticalSpeed`) and instance events (`Jumped`, `Teleported`, `Burned`).
- **No `Player.Instance`.** Commands and tests find it in the scene (`FindWithTag("Player")`).
- The camera's transform is a serialized reference, not `Camera.main`.
- Name the struct `MoveInput`, because the Input System already has a `PlayerInput`.

### Graphs replaced
Each is used only by the player, so all five assets are deleted:

| Graph | Replaced by |
|---|---|
| `Player` | `PlayerMotor` + `Player` |
| `BuoyCheck` (on `Buoy1`-`3` and `SurfaceFloater`) | `TouchSensor`, tag `Water`, trigger |
| `CoastJump` (on `FrontChecker`) | `TouchSensor`, tag `Solid`, collision |
| `HeadBumper` | Collision enter with tag `Solid` -> `motor.HitCeiling()` |
| `JumpChecker` | Raycast in `Player`: from the feet, down 0.1, layer `Solid` (mask 64) |

### Contract with the graphs that stay
`PlayerGraphBridge` must keep all of this working:

| Direction | What | Used by |
|---|---|---|
| Out | Object variables `WaterLevel` (int), `CanJump`, `CanCoastJump` on the player | `JumpFallSound`, `RunningSmoke`, `CrawlParticles`, `CrawlSlosh`, `FirstPersonCamera`, `Footsteps`, `WaterFlow`, `WaterWake` |
| Out | Custom event `Jump` on the player | `JumpFallSound` |
| Out | Scene variable `Player` = this object, set at start | `TogglePause` |
| In | Custom event `Teleport` (Vector3) | `TogglePause` (quick travel) |
| In | Scene variables `Paused`, `Gravity` (-20) | |
| In | Object variable `Character`, set by `CharacterChooser` at start | Which `Animator` to drive |

- Receive with `EventBus.Register<CustomEventArgs>(new EventHook(EventHooks.Custom, gameObject), ...)`, unregister in `OnDisable`. Send with `CustomEvent.Trigger`.
- Keep the `Player` tag, the `CharacterController`, and all child object names.
- `WindZone`, `WaterFlow` and `CollisionHelper` call `CharacterController.Move` on the player directly. They keep working unchanged, but affect `isGrounded` and `velocity`.

### Movement rules
Read from the graph node by node. This is the complete motor. A copy of it was run in the Editor on 2026-12-22 and gave walk 2.0 m/s, run 6.0, surface swim 6.0, dive 2.5, jump peak 1.68 m with 0.82 s in the air. The walk, run and surface swim speeds match those measured in the old game.

```csharp
using UnityEngine;

public enum MoveMode { Land, Swim, Dive }

public class PlayerSettings
{
    public float WalkSpeed = 2, RunSpeed = 6, JumpSpeed = 8, DiveSpeed = 2.5f, Gravity = -20;
}

public struct MoveInput { public Vector2 Move; public bool Run, Jump, Dive; }

public struct Surroundings { public bool NearGround, AtSurface, AtLedge; public int WaterLevel; }

public class PlayerMotor
{
    readonly PlayerSettings settings;
    float run, pitch, sinking;

    public PlayerMotor(PlayerSettings settings) { this.settings = settings; MaxSpeed = settings.WalkSpeed; }

    public MoveMode Mode { get; private set; }
    public float VerticalSpeed { get; private set; }
    public float MaxSpeed { get; private set; }
    public float Run => run;
    public bool Diving { get; private set; }
    public bool Jumped { get; private set; }
    public Quaternion Look { get; private set; } = Quaternion.identity;

    static float Amount(Vector2 move) => Mathf.Abs(move.x) + Mathf.Abs(move.y);

    public Vector3 BeforeMove(MoveInput input, Surroundings around, Quaternion camera, float dt)
    {
        pitch = Mathf.Clamp01(pitch + (Diving ? 6 : -6) * dt) * Mathf.Clamp01(Amount(input.Move));
        Look = Quaternion.Normalize(new Quaternion(camera.x * pitch, camera.y, camera.z * pitch, camera.w));

        if (around.WaterLevel < 2) Diving = false;
        else
        {
            if (!around.NearGround && input.Dive) Diving = true;
            if (around.WaterLevel < 3 && (!input.Dive || around.NearGround)) Diving = false;
        }
        Mode = around.WaterLevel < 2 ? MoveMode.Land : Diving ? MoveMode.Dive : MoveMode.Swim;
        if (Mode != MoveMode.Dive) sinking = 0;

        float speed = Mode == MoveMode.Dive ? settings.DiveSpeed : MaxSpeed;
        var flat = Vector3.ClampMagnitude(new Vector3(input.Move.x, 0, input.Move.y) * speed, speed);
        var up = Vector3.up * (Mode == MoveMode.Dive ? sinking : VerticalSpeed);
        return (Mode == MoveMode.Dive ? Look * flat + up : Look * (flat + up)) * dt;
    }

    public void AfterMove(MoveInput input, Surroundings around, Vector3 motion, bool grounded, float dt)
    {
        Jumped = false;
        float amount = Amount(input.Move);
        switch (Mode)
        {
            case MoveMode.Land:
                VerticalSpeed = Mathf.Clamp(grounded ? (around.NearGround && input.Jump ? settings.JumpSpeed : -3)
                    : VerticalSpeed + settings.Gravity * dt, -40, 40);
                Jumped = input.Jump && VerticalSpeed > settings.JumpSpeed - 0.1f;
                run = Mathf.Clamp01(run + (input.Run && around.WaterLevel == 0 ? 4 : -4) * dt);
                break;
            case MoveMode.Swim:
                VerticalSpeed = VerticalSpeed < 0 || around.AtSurface ? Mathf.Clamp(VerticalSpeed + 9 * dt, -4, 4)
                    : input.Jump && amount > 0 && around.AtLedge ? settings.JumpSpeed : 0;
                run = Mathf.Clamp01(run + (input.Run ? 3 : -3) * dt);
                break;
            case MoveMode.Dive:
                VerticalSpeed = motion.y;
                run = Mathf.Clamp01(run - 3 * dt);
                sinking = Mathf.Clamp(sinking + (amount > 0.5f ? 3 : -1) * dt, -0.25f, 0);
                return;
        }
        MaxSpeed = Mathf.Lerp(settings.WalkSpeed, settings.RunSpeed, run);
    }

    public void Stop() => VerticalSpeed = 0;
    public void Launch(float speed) => VerticalSpeed = speed;
    public void HitCeiling() { if (VerticalSpeed > 0 && Mode == MoveMode.Land) VerticalSpeed = 0; }
}
```

**Order in `Player.FixedUpdate`** (skip everything while paused):
1. Raycast for `NearGround`. `WaterLevel` = how many of `Buoy1`-`3` touch water. `AtSurface` = `SurfaceFloater`, `AtLedge` = `FrontChecker`.
2. `motion = motor.BeforeMove(...)`, set `Looker` rotation to `motor.Look`, `controller.Move(motion)`.
3. `motor.AfterMove(...)` with `controller.isGrounded` read **after** the move. Raise `Jumped` if set.
4. If there is any move input, turn `Characters` towards `Look * (x, 0, y)` with `Slerp(current, target, rate * dt)`: rate 7.5 on land, 6 swimming, 5.5 diving.
5. Animator, if there is a character. `amount` is `|x| + |y|`:

| Parameter | Land | Swim | Dive |
|---|---|---|---|
| `Swim` / `Dive` | false / false | true / false | true / true |
| `Grounded` | `isGrounded` | not set | not set |
| `ForwardBackward` | `Clamp(amount, 0, 0.5 + Run / 2)` in all three | | |
| `YSpeed` | `Clamp(VerticalSpeed / 4, -1, 1)` in all three | | |
| `RawYSpeed` | `Abs(VerticalSpeed)` | not set | not set |

**Other behaviour**
- **Start:** lock and hide the cursor.
- **Teleport:** disable the controller, set the position, `motor.Stop()`, enable it, play `Swoosh.ogg` (2D, volume 0.75). For 0.2 s, keep `Characters` facing the same way as `Looker`.
- **Lava** (trigger enter, tag `Lava`): `motor.Launch(20)`, play `Sizzle.ogg` at the player (3D, distance 1-25, no Doppler), play the `BurnSmoke` particles.
- **`AirControl`** is always true in the scene, so it isn't carried over. `iFrames` and `XZSpeed` are never used.
- **Input:** `Move` smoothed at 3 per second, stick unsmoothed with the 0.19 dead zone, the larger wins. Share the key, stick and dead zone code with `ExplorerInput` as static methods. Advance the smoothing in `FixedUpdate`, and drop `SmoothedAxis`'s frame argument (it was only for several graph nodes calling in one frame). `Dive` is the `Fire1` action.

## Steps
Branch: `feature/csharp-player` (this plan is on it). Commit after each step. Three settings files already show as modified: don't commit them.

**Before changing scene files on disk, open another scene in the Editor.** Otherwise a "modified externally" dialog blocks it.

1. **Play Mode test assembly and smoke tests, against the old player.** `Assets/Wuhu/Tests/PlayMode/`, see "Tests". They must pass before anything is replaced.
2. **Record the old movement.** On the island, drive the old player with a fixed input script (walk, turn, run, jump, run-jump, wade, swim, dive, surface, ledge jump) and log position, `VerticalSpeed` (graph variable `YSpeed`) and `WaterLevel` every fixed step. Record it twice first, to learn how much two identical runs differ. Keep the recording in the scratchpad, and put the summary in the impl notes.
3. **Motor, input reader, sensors** with Edit Mode tests.
4. **`Player`, `PlayerGraphBridge`, and swap them in on the island.** On the player object: remove the `Player` graph component, keep `CharacterChooser` and the variables. Replace the sensor graphs on the children. Check the scene diff only touches player objects.
5. **Compare** with step 2 using the same input script. Fix differences before going on.
6. **Remove the static state** from `ExplorerInput` as described above, and delete the five graphs after checking that nothing references their GUIDs. Update `ExplorerInputTests`: remove the once-per-frame test, change the smoothing tests to the new signature.
7. **`StaticStateTests`** (below).
8. **Make the player a prefab:** `Assets/Wuhu/Game/Player/Player.prefab`, connected to the island. Few references cross the boundary: out to `Main Camera`, `FreeLook Camera`, `Virtual Camera` and `Crosshair`; in from the two Cinemachine cameras to `CamCenter` and `Eyes`. The first group become scene overrides. Visual Scripting variables are the risk: check every variable on `Player` and `CamCenter` still has its value after reloading the scene. **If they don't survive,** leave the island's player as a plain object, make the prefab without the character models and graphs for the test scene only, and note it in the impl notes.
9. **Test scene and player Play Mode tests.** `Assets/Wuhu/Tests/PlayMode/PlayerTest.unity`: floor, wall, low ceiling, ledge, water volume, lava, camera, player prefab. Not in the build's scene list; load it with `EditorSceneManager.LoadSceneAsyncInPlayMode`.
10. **`wuhu.player` commands:** `status` (mode, position, speed, water level, grounded) and `teleport`. Turn on the `WUHU_COMMANDS` define and leave it on: the base plan says to do so with the first shooter feature. It is Editor-only, so builds don't change.
11. **CI**, see below.
12. **`CLAUDE.md`**, see below.
13. **Built player check** (T10). Input changes can work in the Editor and still fail in a build: that happened in the last plan.
14. **Finish:** write `Claude-Plans-Impl/20261222_static-state-test.md`, commit, push, ask the user to play-test.

### `StaticStateTests`
In `Assets/Wuhu/Tests/`. It covers `Assembly-CSharp` too, which is clean today.

```csharp
using System;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using NUnit.Framework;

namespace Wuhu.Tests
{
    // Static state leaks between tests and can't be swapped for a fake. Static methods and constants are fine.
    public class StaticStateTests
    {
        [Test]
        public void NoMutableStaticState()
        {
            const BindingFlags flags = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

            var found = AppDomain.CurrentDomain.GetAssemblies()
                .Where(a => IsOurs(a.GetName().Name))
                .SelectMany(a => a.GetTypes())
                .Where(t => !t.IsDefined(typeof(CompilerGeneratedAttribute), false))
                .SelectMany(t => t.GetFields(flags))
                .Where(IsMutable)
                .Select(f => $"{f.DeclaringType.FullName}.{f.Name}");

            Assert.That(found, Is.Empty, "Mutable static state found. Use an instance owned by the scene instead.");
        }

        static bool IsOurs(string name) =>
            name == "Assembly-CSharp" || (name.StartsWith("Wuhu.") && !name.EndsWith(".Tests"));

        static bool IsMutable(FieldInfo field) =>
            !field.IsLiteral && !(field.IsInitOnly && IsReadOnly(field.FieldType));

        // A readonly List or array can still have its contents changed. Use IReadOnlyList for constant tables.
        static bool IsReadOnly(Type type) =>
            type.IsValueType || type == typeof(string) || (type.IsInterface && type.Name.StartsWith("IReadOnly"));
    }
}
```

It also catches static events and static auto-properties. It can't catch subscriptions to someone else's static event, engine globals, or singletons kept on a persistent GameObject.

### `CLAUDE.md`
Add exactly these lines. Keep the tabs and CRLF line endings.

Under `## Implementing Plans`, below "Test what you can":
```
	- Run the edit mode and play mode tests before committing code changes
```
New section above `# Other Tooling`:
```
# Code Structure
- **Static state**: No mutable static fields, static events, or singletons (checked by `StaticStateTests`)
	- Static utility methods and constants are fine
- **Game rules**: Put them in plain C# classes, and pass in what they need (input, time, etc.), like `PlayerMotor`
- **Graphs**: New C# code only talks to Visual Scripting through a bridge in `Assets/Wuhu/Graphs/`
```

### CI
`.github/workflows/tests.yml`: on pull requests and pushes to `develop` and `main`. Two parallel jobs, Edit Mode and Play Mode, using `game-ci/unity-test-runner@v4` with a cached `Library/`, uploading the results.

- GameCI has published editor images for 6000.6.8f1. The repo is public, so standard GitHub runners cost nothing, and pull requests from forks don't get the secrets.
- **The user has to add three repository secrets** (Settings > Secrets and variables > Actions): `UNITY_EMAIL`, `UNITY_PASSWORD`, and `UNITY_LICENSE` with the contents of `C:\ProgramData\Unity\Unity_lic.ulf`. Agents must not read, print or commit these.
- **Uncertain:** Unity has restricted Personal licenses in CI before, so activation may fail. Check GameCI's current activation docs first. If it can't work, the fallback is a self-hosted runner on the user's PC. **Ask before setting that up:** on a public repo, a pull request could run code on that PC.
- `gh` isn't installed here. Check runs through GitHub's public REST API (`/repos/.../actions/runs`).
- If the island smoke tests are too slow or can't render in CI, put them in a `Smoke` category that only runs locally, and say so in the impl notes.

## Tests
Run through the Unity MCP `test run` with the Editor open. The Editor can only run one test mode at a time.

### Automated
| Where | Covers |
|---|---|
| Edit Mode: `PlayerMotorTests` | Walk and run speed; run build-up; jump height and only near the ground; gravity and the 40 limit; ceiling stops a jump; no running in shallow water; swim surface, float and ledge jump; dive start, end and steering; sinking when idle; diagonal isn't faster; teleport stops falling |
| Edit Mode: `SmoothedAxis`, `ExplorerInput`, `StaticStateTests` | As above |
| Play Mode: `PlayerTests` (test scene) | With a virtual keyboard: walks, runs, jumps, is stopped by the wall and ceiling, swims, dives, bounces off lava, teleports |
| Play Mode: `SmokeTests` (real game) | Title to island loads without new errors; walking moves the player; pause and resume; quick travel moves the player |

**Rules for Play Mode tests**
- **Protect the user's real settings.** The graphs write Saved variables back when Play Mode ends. In setup, copy the values in `SavedVariables.merged`; in teardown, set them back. A teardown that only restores PlayerPrefs is too early and gets overwritten. Before the first run, also back up the `LudiqSavedVariables` PlayerPrefs value to the scratchpad.
- Teardown also restores Application variables, `Time.timeScale`, `AudioListener.pause` and the cursor.
- Use an added virtual `Keyboard`, not `InputTestFixture`, which replaces the project's input setup.
- Wait for a condition with a time limit, not a fixed number of frames.

### Checks during the work
| # | Check | Expect |
|---|---|---|
| T1 | Smoke tests on the **old** player | Pass |
| T2 | Saved settings before and after a Play Mode run | Same values |
| T3 | Old and new movement with the same input script | Speeds, jump height and water transitions within the difference between two old runs, or 2% if that is larger |
| T4 | Everything in the graph contract on the island: jump and landing sounds, footsteps, running smoke, splashes, wake, swim particles, both cameras, water current, wind, quick travel, lava | Works, no new console errors |
| T5 | All 8 characters (`ChosenMii` 0-7) | Shown and animated |
| T6 | Search `Assets/` for the five deleted graphs' GUIDs, and for `onAfterUpdate` in `Assets/Wuhu/Game/` | None |
| T7 | Temporarily add `public static ExplorerInputProbe Instance;` | `StaticStateTests` fails and names it. Remove it again |
| T8 | All tests, both modes | Pass, and `git status` shows no leftovers |
| T9 | CI on the pushed branch's pull request | Both jobs pass. Blocked until the secrets exist |
| T10 | Windows development build: walk, run, jump, swim, pause | Works in the built player. Restore the files builds rewrite |
| T11 | **User play-test**, with a gamepad if they have one | Movement feels the same |

**Needs the user:** T11 and the CI secrets. Everything else is done by the agent.

## Risks
- **Movement feels different.** Steps 2 and 5 and T3 exist for this.
- **A graph silently loses what it read from the player.** The contract table and T4 cover it.
- **The prefab step breaks graph variables or rewrites unrelated parts of the island scene** (over 930,000 lines). It's a separate commit after the swap, with a fallback.
- **Quirks copied on purpose,** such as vertical speed being almost zero after a dive. Change them later, on purpose, not during the swap.
- **Play Mode tests are flaky** because of physics timing. Movement rules are tested in Edit Mode, so Play Mode tests can stay few and simple.

No open questions.
