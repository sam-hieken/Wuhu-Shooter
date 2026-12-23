# Impl notes: Upgrade to Unity 6000.7.1f1 (pink materials)

No plan file: the user upgraded the Editor directly and asked for the pink materials to be fixed. Branch: `fix/unity-6.7-pink-shaders`, from local `develop`.

**Outcome:** the pink materials are fixed and the game works in the 6000.7.1f1 Editor. A full Windows build and a before/after comparison of particles were **not** completed (see Untested).

## Root cause
- 15 of the 22 hand-written shaders in `Assets/Shader/` failed to compile with `unrecognized identifier 'VertexPositionInputs'`, so Unity drew them pink.
- They included only URP's `Lighting.hlsl` and relied on it to pull in `Core.hlsl` first. In URP 17.7, `Lighting.hlsl` includes the new `DistanceFog.hlsl`, which reaches `ShaderVariablesFunctions.hlsl` before `Core.hlsl` has defined that struct.
- The other 7 shaders include `Core.hlsl` directly and were never affected.

## Fix
- `Core.hlsl` is now included before every `Lighting.hlsl` (46 places, 15 files). URP's own `Lit` shader uses the same order. No shader math changed.
- **New shaders should include `Core.hlsl` first.**

## Upgrade changes committed
- URP 17.6 -> 17.7, Input System 1.20.1 -> 6.7.0, Cinemachine and Timeline 6.7.0, uGUI 2.7.0, Visual Scripting 1.9.13, Test Framework 1.9.0, Multiplayer Center 3.0.0, plus new built-in modules.
- URP assets, global settings, default volume profile and project settings, as migrated by Unity.

## Left uncommitted in the working tree
- `ProjectSettings.asset`: `cloudProjectId`, `organizationId` and `projectName`. The project is now linked to Unity Cloud; the 6000.6.8f1 upgrade chose no link, so this is the user's call.
- `ProjectSettings/PackageManager.policy`: new, one opaque encoded string. Purpose not established.

## Test results
| Test | Result |
|---|---|
| Compile all 22 custom shaders, 4 keyword sets per pass (464 vertex/fragment variants, D3D11) | **PASS** - no errors or warnings |
| Edit Mode tests | **PASS** - 42/42 |
| Play Mode tests | **PASS** - 14/14 |
| Every material on an active mesh in Title, Menu and Wuhu Island, wide and close-up (940 images) | **PASS** - no pink |
| Same 940 views in 6000.6.8f1 (pre-upgrade `develop`) | **PASS** - close-ups differ by a median of 0.07/255. The largest differences were viewed: moving water, shore waves and the pulsing crater glow at a different moment, and one black first frame on the 6000.6.8f1 side |
| Menu and island in Play Mode | **PASS** - looks right; the only error is the known `CursorWin` one |

## Issues that came up
- The Windows build and the 6000.6.8f1 particle capture were stopped because the PC ran low on memory (16 GB, with the user's Editor also open). Not restarted.
- `origin/develop` is 33 commits behind local `develop`, so this branch's history includes commits that aren't on `origin/develop`.

## Untested
- **Windows build.** It was stopped while compiling shaders. 15 custom shaders had started compiling by then, with no errors logged. No player was produced or run.
- **Particles against 6000.6.8f1.** URP 17.7 rewrote parts of the particle shader. In 6000.7.1f1 the effects show no pink and have normal soft edges, but the whale splash is a very solid white up close, and whether it looked like that before is unknown.
- Materials used only on inactive objects (they compile, but weren't viewed).
- The Balanced and Performant quality levels (only High Fidelity was viewed).
- D3D12, Vulkan and other platforms.

## Seen but not changed
- `CursorWin` "not CPU accessible" error at startup. Already present in 6000.6.8f1.
- Unity warns that surface shaders are deprecated and 6.7 is the last version to support them. Two TextMesh Pro shaders use them (`TMP_SDF-Surface`, `TMP_SDF-Surface-Mobile`); each has one material in the project.

## Tooling gaps
| Needed | Workaround | Proposed fix |
|---|---|---|
| Find shader errors across the project | `script eval` with `ShaderUtil` and `CompileVariant` | An Edit Mode test that compiles every shader in `Assets/Shader`; it would have caught this |
| See every material, and compare Unity versions | Temporary capture scripts, plus a copy of `develop` opened in 6000.6.8f1; not committed | A `wuhu.capture materials` command that writes one image per material |
| Animated shaders differ between captures | Judged by eye | Let the capture command fix the shader time |
| Second Unity instance for builds or comparisons | None; ran out of memory | Close the main Editor first |
| Start Play Mode tests through MCP | The call returned 401 while the domain reloaded, but the run had started; polled `test status` | Check `test status` before retrying |
