# C# player and static state test: implementation notes

Plan: `Claude-Plans/20261222_static-state-test.md`. Branch: `feature/csharp-player`.

## Issues and differences from the plan
- **Ground ray:** the bool-only `Physics.Raycast` overload reported ground up to about 1.1 m above the scaled island mesh. The overload with `out _` matches the old graph. Don't "simplify" it.
- **Facing after a teleport:** it has to be applied before the turn toward the input, as the old graph did.
- **Player sounds:** `Player` makes a temporary `AudioSource` for the swoosh and sizzle instead of using sound prefabs.
- **Player prefab:** all graph variables and camera references survived the reload, so the island uses the prefab (no fallback needed). The graphs on the prefab are disabled in the test scene, which lacks the cameras, UI and variables they need.
- **`StaticStateTests`:** uses `CurrentAssemblies.GetLoadedAssemblies()` instead of `AppDomain.CurrentDomain.GetAssemblies()`, which raised analyzer warning UAC0005.

## Behaviour checks
- Old and new movement recordings differ by at most 0.09 m, the same as two old runs.
- Holding Jump jumps again on landing. The old graph did this too (`GetButton`).
- Windows development build: walk, run, jump (1.68 m), swim, pause and resume work.

## Seen but not changed (also happens with the old player, or isn't from this work)
- `InvalidCastException` from a graph on first going underwater.
- `CursorWin` "not CPU accessible" error.
- TextMesh Pro `MissingReferenceException` (`m_AtlasTextures`) logged by the build, which still succeeds.
- Running the game or tests can make Unity re-save materials under `Assets/Material`. Restored, not committed.
- A development build rewrites URP assets and project settings. Restored, not committed.

## Untested
- A physical gamepad.
- Play-test by the user (T10).
- Running smoke (`MoveParticles`), `WetMoveParticles`, `WaterWake`, `LandSplash` and wind pushing: neither the old nor the new player triggered them in the effects check.

## Tooling gaps
| Needed | Workaround | Proposed fix |
|---|---|---|
| Record and compare player movement and effects | Temporary `[Explicit]` Play Mode tests and Python scripts, not committed | A `wuhu.player record` command that writes per-step state to CSV |
| Play Mode and eval keep running with the Editor unfocused | `editor set_auto_tick`; `unity recompile .` for compiles | Turn auto tick on as part of the test setup |
| Find a UI object by path | `GameObject.Find` can return a child of a hidden parent, so the smoke tests check visibility | Keep the `Visible()` helper; a `wuhu.ui` command if more menus get tested |
| Time input in a built player | Each `runtime simulate_key` is a separate CLI call, so keys stay down longer than intended | A command that presses a key for a set duration |
| Command server in a development build | It needs the `enable-in-development-builds` setting and a recompile before building; turned off again afterwards | A build script that sets and restores it |
