# Impl notes: Modernize the project

**Outcome:** all five parts are on `chore/modernize-project`. Forward+ is on **High Fidelity only**. The game does **not** run on CoreCLR yet, because of Visual Scripting. The play-test by the user has not been done.

## Cavern lighting change (kept)
**The volcano cavern looks different on High Fidelity, and the user likes it, so it stays.** The scene has 8 red point lights there. In Forward they have no effect at all (pixels are identical with them on or off); in Forward+ they light the floor and pillars red. Nothing in the scene was changed. Balanced and Performant stay on Forward, so the cavern looks as before on those.

## Timings
Editor, GTX 1080, D3D11.

| What | Before | After |
|---|---|---|
| `editor.playmode start` to playing (3 runs) | 14.4-14.5 s | 1.3-1.6 s |

Frame time in a Windows development build, 1280x720, ms per frame:

| Level and view | Forward | Forward+ | Kept |
|---|---|---|---|
| High Fidelity, spawn | 8.16 | **4.27** | Forward+ |
| High Fidelity, reef | 11.29 | **4.41** | Forward+ |
| Balanced, spawn | **7.93** | 8.10 | Forward |
| Balanced, reef | **10.95** | 11.10 | Forward |
| Performant, spawn | **7.64** | 7.89 | Forward |
| Performant, reef | **10.54** | 11.12 | Forward |

High Fidelity rows are the second of two passes. The others are medians of 9 samples, alternating the two builds. The Balanced differences are about 2% and their ranges overlap; the plan's rule ("keep Forward if Forward+ is slower") was applied anyway.

Editor main-thread time on High Fidelity: spawn 15.2 -> 5.7 ms, reef 21.5 -> 6.4 ms.

## Visual comparison, Forward vs Forward+
Eight fixed views with time stopped, plus Title and Menu, at all three levels.
- **Balanced and Performant:** identical, except the cavern on Balanced. (Both stay on Forward.)
- **High Fidelity cavern:** the point lights, above.
- **High Fidelity elsewhere:** slight shading shifts on buildings, cars, the whale, and the grass on Title, from per-pixel reflection probe blending.
- **64-probe limit:** the high and distant views see about 300 probes and lost no reflections (mean difference under 0.1/255).

## CoreCLR trial (failed)
The module installed on the second try (the first Windows elevation prompt timed out). The development build succeeded. In the player:
- **Menus, pause and quick travel do not work.** Title never advances.
- Cause: `MemberUtility.GetInheritedExtensionMethods` in Visual Scripting 1.9.13 (the newest version) calls `MakeGenericMethod` on every generic extension method. CoreCLR throws `VerificationException` for the package's own constrained `Serialization.CloneViaSerializationInto`, and nothing catches it. Graphs that look up members then fail (`MissingValuePortInputException` follows).
- Loading the island directly, walking and swimming (our C#) work.
- Not fixed: the fault is in the package. **This blocks moving to Unity 7** until Unity fixes it, the package is embedded and patched, or the graphs are replaced.

The backend is back on Mono.

## Project Auditor
The scan needed `com.unity.project-auditor-rules` 3.2.0, added for the scan and removed afterwards. A planted mutable static was reported (UAL0010, UAL0013), so the analyzers do run. **Our code has no domain reload or Unity 7 findings**, so nothing was changed.

547 findings, listed and not fixed:

| Findings | Count |
|---|---|
| Audio import settings (lossy source, Decompress On Load, stereo, streaming, background load) | 194 |
| Texture mipmaps and Read/Write | 80 |
| Meshes without pre-baked collision (a future Unity stops baking them for us), plus the project setting | 88 |
| Assets in `Resources` | 48 |
| TextMesh Pro shaders that use Built-in pipeline code | 33 |
| Allocation, boxing and LINQ notes in code | 84 (includes 3 `nunit` CoreCLR notes) |
| Other project settings | rest |

## Differences from the plan
- **Forward+ on High Fidelity only** (step 4 test).
- **The reef and cave views are my own.** The plan didn't record positions. The reef view draws 1925 calls (the plan's: 1815). The cave is the volcano cavern.
- **`TMPro_Surface.cginc` was kept.** Only the two deleted shaders included it, but the plan didn't list it.
- Screenshots were camera renders, so they leave out overlay UI. UI text was checked with game view captures.

## Issues that came up
- `PlayerTests.IsStoppedByAWall` failed once, in the first Play Mode run after the Editor started (stopped at z = 4.0, expected 4.5-5.5). It passed on rerun and in every later run.
- The first Windows build took 30 minutes (little to reuse in the shader cache, D3D11 and D3D12, low memory). The second took 18, the CoreCLR one 2.
- A new player on this PC started on **Performant**, so it doesn't get Forward+ until High Fidelity is picked in the menu. `QualitySettings` sets the Standalone default to level 5, but there are only 3. Not changed.
- Unity rewrote settings, URP assets and materials during play, builds and Editor restarts. All restored.

## Untested
- The user's play-test: walking, swimming, cameras, pause menu, reflections from high places.
- A Mono build of the final renderer mix (High Fidelity Forward+, others Forward). The two timed builds used one mode for all levels. Only the CoreCLR build used the mix.
- Release (non-development) build, D3D12 rendering, other platforms.
- Merging with `UnityYAMLMerge` in this clone (tried in a scratch repo while planning).

## Tooling gaps
| Needed | Workaround | Proposed fix |
|---|---|---|
| Name of a failing Play Mode test from the commit hook | Ran `test status` by hand | Have the hook read `test status --detail failures` without `--result-only` when the command fails |
| Fixed-camera screenshots and timings | Throwaway `script run` / `script eval` files | A `wuhu.capture views` command with saved viewpoints |
| Screenshots with time stopped | `ScreenCapture` was black because `UI/Fader` stays opaque; hid it and rendered the camera to a texture | Same command |
| Confirm Roslyn analyzers ran | Planted a temporary static and rescanned | None needed once the rules package is known to include them |
| Build right after changing a setting | Retried until Unity stopped compiling | Wait for `isCompiling` to be false first |
| Install an Editor module | Needs a person at the Windows prompt | Install modules ahead of time |

## Changes requested by the user during implementation
None. The user asked why the first build was slow, chose to retry the CoreCLR install, and said they like the new cavern lighting.
