# Plan: Modernize the project

## Goal
Finish the modernization while the codebase is small. Five parts, each its own commit on `chore/modernize-project` (off `develop`):

| Part | What | Why |
|---|---|---|
| 1 | `.gitattributes`, incremental garbage collection | Clean diffs and scene merges; fewer frame hitches |
| 2 | Fast Enter Play Mode | Faster Play, and Unity 7 has no other mode |
| 3 | Clean up the old scripts | Tests can't reference `Assembly-CSharp` |
| 4 | Forward+ rendering | About 3x less main-thread time at the reef |
| 5 | Prepare for Unity 7 | It removes Mono and surface shaders |

**Not in scope:** upgrading to Unity 7 (still in beta), rewriting graphs in bulk, UI Toolkit, ECS, CI, Git LFS.

## Open questions
1. **Install the experimental CoreCLR build module?** (352 MB download, 1.35 GB on disk.) It's the only way to run the game on Unity 7's runtime before upgrading. *Recommended: yes. If unanswered, skip step 5.3 and record it as untested.*
	- Answer from user: YES, install it

## Research
Measured on 2026-12-23 in the open 6000.7.1f1 Editor (GTX 1080, D3D11, High Fidelity). All temporary changes were restored.

### Unity 7
- Unity's posts call the release that removes Mono "6.8". It is now shipping as **Unity 7** (`7000.0.0b2`). No release date found.
- Fast Enter Play Mode is the default for new projects since 6.6, and Unity's [upgrade guide](https://discussions.unity.com/t/path-to-coreclr-2026-upgrade-guide/1714279) says it becomes the only option.
- Our C# has none of the APIs searched for: `BinaryFormatter`, `AppDomain`, `Thread.Abort`, `Assembly.Load`, `GetInstanceID`, `FindObjectOfType`, `FindObjectsOfType`.
- Visual Scripting's changelog says it already moved to CoreCLR-compatible APIs. No official deprecation was found.
- Surface shaders: 6.7 is the last version that supports them. Only `TMP_SDF-Surface` and `TMP_SDF-Surface-Mobile` use them, with one material each. Nothing references those materials, and no text uses a `<material=...>` tag.

### Fast Enter Play Mode
| Run | Time | Result |
|---|---|---|
| Domain reload on (today) | 130 s | 14/14 |
| Domain reload off, first run | 113 s | 14/14 |
| Domain reload off, second run | 114 s | 14/14 |

- The tests themselves take about 110 s, so this doesn't make them much faster. The benefit is mostly when pressing Play.
- **Use `DisableDomainReload` only.** Keep the scene reload on; it's what resets scene state.
- **Gotcha:** setting `EditorSettings.enterPlayModeOptions` can also turn `enterPlayModeOptionsEnabled` on. Set the options first, then the flag, and read both back.

### Old scripts
- 27 files in `Assets/Scripts/Assembly-CSharp`. No scene, prefab or asset uses `BoatFloat`, `ChatController`, `DropdownSample`, `EnvMapAnimator`, `Readme`, `TMP_DigitValidator` or `TMP_PhoneNumberValidator`.
- **`BoatFloatSelf` is used 60 times.** Don't confuse it with `BoatFloat`.
- Graphs use four of the types: `FollowPath` (`Carful`, `NiceShip`), `RegisterMouse` (`Menu_Cursor`), `ThirdPersonZoomCM` (`MousewheelZoom`), `ScaleLensFlare` (`Sun`).
- Moving them to an asmdef should be safe: graphs store the type name without an assembly, and Visual Scripting searches every loaded assembly. `ExplorerInput` in `Wuhu.Game` already works this way. Scenes refer to scripts by GUID, and animation events by method name.

### Rendering
Median main-thread time per frame. "Reef" is a camera placed in the densest coral.

| Mode | Spawn | Reef | Reef draw calls |
|---|---|---|---|
| Forward (today) | 9.9 ms | 18.0 ms | 1815 |
| **Forward+** | **4.9 ms** | **5.9 ms** | 1815 |
| Forward+ and GPU Resident Drawer | 5.6 ms | 6.1-6.4 ms | 852 |
| Same, with occlusion culling | 6.2 ms | 6.8 ms | 958 |

- GPU time also fell with Forward+, from about 6-7 ms to 2 ms.
- **Decision: Forward+ yes, GPU Resident Drawer no.** The drawer halves the draw calls but isn't faster, and it needs `BatchRendererGroup Variants: Keep All`, which adds shader variants and build time.
- 97% of the island's material slots use URP `Lit`. The 22 custom shaders already have the `_CLUSTER_LIGHT_LOOP` keyword that Forward+ needs, so none need editing.
- Screenshots of both views matched, apart from moving clouds.
- **Main risk:** Forward+ handles at most 64 visible reflection probes, and the island has 357. A high or distant view could lose reflections. Neither view tested covers this.
- These are Editor numbers. A build hasn't been measured.

### Git
- `core.autocrlf` comes from each machine's Git install, so line endings vary per clone. 26 files are committed with CRLF, the rest with LF.
- `UnityYAMLMerge` was tried in a scratch repo: two branches changed different fields of the same object in `PlayerTest.unity`, and it merged them with no conflict.
- The three `LightingData.asset` files are binary, so `*.asset` must not be forced to text.

## Before starting
1. Use the `unity-pipeline` skill, and pass `--project-path` or run from the project folder.
2. Confirm the working tree is clean and the open scene has no unsaved changes.
3. Expect Unity to rewrite unrelated files (`EditorSettings` fields, `ProjectSettings`, URP assets, `Assets/Material`, `SceneTemplateSettings.json`), especially after builds. **Commit only the changes this plan lists, and restore the rest.**
4. The commit hook runs both test suites and takes 2-3 minutes. Give `git commit` a 10-minute timeout.

## Part 1: Git and garbage collection
1. Add `.gitattributes`:
	```
	* text=auto

	*.cs text diff=csharp
	*.unity text=auto eol=lf merge=unityyamlmerge
	*.prefab text=auto eol=lf merge=unityyamlmerge
	*.asset text=auto eol=lf merge=unityyamlmerge
	*.mat text=auto eol=lf merge=unityyamlmerge
	*.anim text=auto eol=lf merge=unityyamlmerge
	*.controller text=auto eol=lf merge=unityyamlmerge
	*.playable text=auto eol=lf merge=unityyamlmerge
	*.physicMaterial text=auto eol=lf merge=unityyamlmerge
	*.meta text=auto eol=lf

	LightingData.asset binary
	*.png binary
	*.ogg binary
	*.otf binary
	*.ttf binary
	*.dll binary
	```
2. Run `git add --renormalize .`. Expect about 26 files (25 `.cs` and `CLAUDE.md`), line endings only: `git diff --cached --ignore-space-at-eol --stat` should list only `.gitattributes`. Commit it separately.
3. Don't rewrite the working copy to force LF. It would make Unity reimport thousands of files, and Git handles them as they change.
4. Set up the merge tool in this clone. Git doesn't share this setting; clones without it fall back to a normal text merge.
	```
	git config merge.unityyamlmerge.driver '"C:/Program Files/Unity/Hub/Editor/6000.7.1f1/Editor/Data/Tools/UnityYAMLMerge.exe" merge -h -p --force %O %B %A %A'
	```
	Never run the tool with `--help`: it hangs.
5. Add to `CLAUDE.md` under "Other Tooling", with the command above:
	```
	- **Scene merges**: `.gitattributes` uses Unity's merge tool. Set it up once per clone (update the path after a Unity upgrade):
	```
6. Set `PlayerSettings.gcIncremental = true` and save. Only `gcIncremental` should change in `ProjectSettings.asset`. Unity 7 uses .NET's own garbage collector, so this mainly helps until then.

**Test:** `git status` is clean after a fresh `git clone` to a temporary folder, and the three `LightingData.asset` files there have the same hash as here.

## Part 2: Fast Enter Play Mode
1. Set `EditorSettings.enterPlayModeOptions = DisableDomainReload`, then `enterPlayModeOptionsEnabled = true`. Save and read both back.
2. In `EditorSettings.asset`, commit `m_EnterPlayModeOptionsEnabled: 1` and `m_EnterPlayModeOptions: 1`. Unity also upgrades that file's format when it saves; keep that.

**Test:**
- Play Mode tests twice in a row without recompiling. The second run is the one that shows leaked state.
- Title to island by hand (through commands), stop, and repeat. Compare the console errors of both runs. Known: `CursorWin`, `InvalidCastException`.
- Time from `editor.playmode start` to playing, before and after, three times each.

## Part 3: Old scripts
1. Search again for uses of the seven unused scripts (by GUID and by type name, including graphs). Delete those still unused with their `.meta` files, plus `Properties/AssemblyInfo.cs`.
2. Add `Assets/Scripts/Assembly-CSharp/Wuhu.Legacy.asmdef`: references `Unity.Cinemachine`, `Unity.InputSystem`, `Unity.RenderPipelines.Core.Runtime`; `autoReferenced: true`. Don't add a root namespace, since graphs look the types up by their current names.
3. Leave the files where they are and don't rename any type.
4. `StaticStateTests` already covers it through the `Wuhu.` prefix. Confirm it scans `Wuhu.Legacy`, and keep `Assembly-CSharp` in the check for scripts added there later.
5. Add an Edit Mode test, `GraphTypeTests`, that resolves `FollowPath`, `RegisterMouse`, `ThirdPersonZoomCM` and `ScaleLensFlare` with `RuntimeCodebase.TryDeserializeType`. Reference `Unity.VisualScripting.Core` from `Wuhu.Game.Tests`.

**Test:**
- No missing scripts in the three scenes and all prefabs.
- Reimport the five graphs listed in the research: no `MissingMemberException` in the console.
- In Play Mode on the island: a boat rocks, a car and the ship follow their paths, the wheel zooms the camera, the sun flare scales. On the menu: the cursor follows the pointer.
- A Windows development build starts and reaches the island (combine it with the Part 4 build).

## Part 4: Forward+
1. **Before changing anything**, take screenshots and timings with a throwaway script outside `Assets/`:
	- On the island in Play Mode, disable the `CinemachineBrain`, turn off vsync and the frame cap, and move the camera between fixed views.
	- Views: spawn, reef, **high above the island looking down**, a distant view across the island, inside a cave, by the fountain, and near a car.
	- Set `Time.timeScale = 0` once loaded, so clouds and water should match between shots.
	- Record the median `CPU Main Thread Frame Time` and `GPU Frame Time` with `ProfilerRecorder`. Use one short call per mode; one long call timed out during planning. Ignore the first run of a mode, which compiles shaders.
	- Count the visible reflection probes in each view.
2. Set `renderingMode` to `ForwardPlus` on `URP-HighFidelity-Renderer`, `URP-Balanced-Renderer` and `URP-Performant-Renderer`. Commit only that field. Leave the GPU Resident Drawer off.
3. Repeat step 1 at all three quality levels and compare.
4. If reflections disappear in views with more than 64 probes, stop and show the user the image pairs. Don't delete probes to work around it.
5. Take the same screenshots of Title and Menu.

**Test:** no visible differences, no pink, no new console errors. Then make a Windows development build and measure spawn and reef in Forward and Forward+. Close other Editors first; an earlier build ran out of memory. Forward+ should not be slower in the build at any quality level. If it is, keep Forward for that level.

## Part 5: Prepare for Unity 7
1. **Surface shaders.** Check again that nothing uses them, then delete `TMP_SDF-Surface.shader`, `TMP_SDF-Surface-Mobile.shader`, `Bangers SDF Logo.mat` and `Roboto-Bold SDF - Surface.mat` with their `.meta` files. Leave shared `.cginc` files that other shaders include.
2. **Project Auditor.** Use the `project-auditor-fixes` skill to scan with Roslyn analyzers on. Fix Domain Reload and Unity 7 issues in our own code. List everything else in the implementation notes instead of fixing it.
3. **CoreCLR trial** (if open question 1 is yes):
	- Install `windows-coreclr` for 6000.7.1f1, and restart the Editor if needed.
	- Set the Standalone scripting backend to CoreCLR, build, and play Title to island, walk, swim, pause and quick travel.
	- **Set it back to Mono.** CoreCLR is experimental in 6.7 and must not be committed.
	- Record failures. Fix only small ones in our own code.
4. **Graphs.** There are 78 graphs on 644 components in the three scenes and 43 on the player. Convert them gradually, with this rule in `CLAUDE.md` under "Code Structure":
	```
	- **Replacing graphs**: When a task changes what a graph does, replace that graph with C# instead of editing it
	```

	Suggested order when there's time, by how much each removes:

	| Graph | Uses | Notes |
	|---|---|---|
	| `UnderwaterMute` | 144 | About 8 nodes |
	| `AudioSourceAutoEnabler` | 87 | About 12 nodes |
	| `CollisionHelper` | 60 | About 4 nodes |
	| `UnityPauseMenuBugKiller`, `Pause_ButtonTrail`, `Pause_QuickTravelV2` | 105 | Run every frame; do together as the pause menu |
	| `UI_Button`, `UI_ButtonTrail` | 46 | Run every frame; do together as the main menu |

	Converting them is **not** part of this plan.

**Test:** all text still renders on Title, Menu and island. Both test suites pass.

## Commands
No new `wuhu.*` commands are needed. `script eval`, `capture`, `test`, `build`, `wuhu.game`, `wuhu.input` and `wuhu.player` cover the tests above.

## Finish
1. Run the full Edit Mode and Play Mode tests once more on the final commit, and check the console.
2. Write `Claude-Plans-Impl/20261223_modernize-project.md`, including the before/after timings.
3. Push the branch, and ask the user to play-test: walking, swimming, cameras, pause menu, reflections from high places.

## Risks
| Risk | Handling |
|---|---|
| Forward+ loses reflections in wide views | Part 4 high and distant views, before and after |
| A graph loses a script type | `GraphTypeTests` and the smoke tests |
| Static state leaks between plays | Two test runs in a row; `StaticStateTests` |
| Builds and tests rewrite settings files | Review every diff; commit only the listed changes |
| `.gitattributes` damages a binary file | Hash check in a fresh clone |
