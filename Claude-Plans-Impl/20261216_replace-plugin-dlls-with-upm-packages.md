# Impl notes: Replace the decompiled Plugin DLLs with UPM packages

**Outcome:** the project compiles and runs on 6000.6.8f1. Title, Menu, Mii select and Wuhu Island load and render; walking and camera look were tested in Play Mode. The user took over manual testing before the rest of the gameplay checks were run (see Untested cases).

Branch: `chore/replace-plugin-dlls-with-upm`, off `develop` (after the upgrade branch was fast-forwarded into `develop`).

## User decisions (Step 1)
- Approach **B** (swap everything directly on 6.6).
- **Merge the upgrade branch into `develop` first.** Done as a fast-forward to `e23c836`.
- **Migrate to Cinemachine 6.6.0** (the plan had assumed 2.10.7).
- **Restoring shaders is in scope.**

## What was done
1. **Packages.** ugui 2.6.0 (incl. TMP), URP 17.6.0, Timeline 6.6.0, Cinemachine 6.6.0, Visual Scripting 1.9.12, Burst 2.0.0, Mathematics 1.4.0. Only `System.Runtime.CompilerServices.Unsafe.dll` remains in `Assets/Plugins/`.
2. **GUID remap.** DLL fileIDs resolved to type names with `ilspycmd -l c` + Unity's MD4 hash, then matched to package `.cs.meta` GUIDs. 2131 references in 143 files. After the remap: 0 missing scripts in all three scenes and all prefabs.
3. **Deleted:** AssetRipper's generated VS stubs, TMP example scripts (unreferenced, didn't compile), the URP 14 debug UI prefabs and `XRSystemData.asset` (classes no longer exist), `PostProcessData.asset` (renderers now use URP's own).
4. **URP/TMP shaders.** Stubs re-pointed to the same-named real shaders. `ObjectMotionVectors` has no URP 17 equivalent; its references were nulled.
5. **Cinemachine.** Ran `CinemachineUpgradeManager`'s project upgrade steps via reflection (bypassing its dialogs), ported `CinemachineZoom` and `ThirdPersonZoomCM`.
6. **Custom shaders.** All 22 `Shader Graphs/*` stubs replaced with hand-written URP 17 `.shader` files (same GUIDs). Math and render state were read from the D3D11 bytecode in the original v1.2.1 build (UnityPy + `d3dcompiler_47!D3DDisassemble`); property types and HDR flags from the build's shader metadata. They are HLSL, not editable Shader Graph assets.
7. **Sprites.** Rects, pivots, offsets and 9-slice borders restored from the original build's `Sprite` objects.

## Issues that came up
- **Cinemachine's upgrader drops `AxisState.m_InvertInput`.** Both vertical axes (FreeLook `Look Orbit Y`, first-person `Look Y (Tilt)`) came out with positive gain and were set negative by hand. `CinemachineZoom` preserves the sign when it changes the gain.
- The upgrader marked the FreeLook as "not fully upgradable" and left an inactive backup object. Orbits, gains and collider values matched the original; the backup was deleted. Fine-grained camera feel was not compared against the original game.
- **AssetRipper trimmed every sprite's `m_Rect` to its opaque bounds**, which stretched UI images (reported by the user on the Mii select screen), and wrote invalid borders (e.g. `w: -98`).
- In Unity 6 the TMP shaders ship in "TMP Essential Resources". The user clicked the import prompt; only its `Shaders/` folder was kept, since the project already has its own `TMP Settings` and fonts.

## Tooling / workarounds
- Work was done in a separate clone outside OneDrive with its own Editor, because the user's Editor had the main checkout open.
- `manifest.json` was edited by hand for the initial install: the project couldn't compile without the packages, so the Pipeline `package add` command was unreachable.
- Gameplay input was simulated with a temporary harness (graph `UnityEngine.Input` calls and VS `OnButtonInput` redirected to a static fake, `CinemachineCore.GetInputAxis` overridden). Fully reverted; nothing from it is committed.

## Test results

| # | Test | Result |
|---|---|---|
| T1 | Version | **PASS** - 6000.6.8f1 |
| T2 | Compiles, no Safe Mode | **PASS** |
| T3 | Console | **PASS with one known error** - `CursorWin` (below) |
| T4 | Package assemblies load | **PASS** |
| T5 | URP active | **PASS** - `URP-HighFidelity` |
| T6 | Scenes open | **PASS** - 0 missing scripts in Title, Menu, Wuhu Island |
| T7 | Play Mode from Title | **PASS** - frames advance, screenshots checked |
| T8 | Title -> Menu -> Wuhu Island | **PASS** - Free Roam and Mii selected through the UI event system. Menu was also loaded via `SceneManager` in some runs; the Title "press a button" prompt was not tested with scripted input. |
| T9 | Exit Play Mode | **PASS** |
| + | Walk forward with animation, up the ship gangway | **PASS** |
| + | Third-person camera orbit, horizontal and vertical (non-inverted result) | **PASS** |

## Known issues
- `Failed to set the cursor because the specified texture ('CursorWin') was not CPU accessible.` logged once on startup. The texture is already `isReadable: 1`; it is imported compressed with texture type Default, which is the likely cause. Not fixed.
- Two `SSAO*.asset` files report `DefaultAsset` as their main asset type, though the renderer feature object inside loads. SSAO is inactive in the inspected asset. Not investigated further.

## Untested cases
- Jump, run, mouse-wheel zoom, first-person camera and its Fire3 zoom (the test was about to run when the user took over).
- Pause menu, quick travel, outfit toggle, settings menu, quit.
- Swimming, caves, and custom shaders not seen up close (lava, fountain, flags, waterfalls, foam, etc.). They compile; only sky, ocean and the surroundings of the title, menu and dock were checked visually.
- Audio.
- A standalone player build.

## Changes requested by the user during implementation
- "I want a working game when you're done": agent to test in the Editor itself.
- Fix the incorrectly scaled Mii portraits and pill-shaped buttons (the sprite fix).
- Stop once all changes were in, so the user could take over testing.
