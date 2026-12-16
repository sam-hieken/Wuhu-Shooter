# Plan: Replace the decompiled Plugin DLLs with UPM packages (Unity 6000.6.8f1)

## Goal
Make WuhuIslandExplorer compile and run on Unity 6000.6.8f1 by replacing the 2022.3-built package DLLs in `Assets/Plugins/` with real UPM packages.

## Context
- Project: `C:\Users\samhi\OneDrive\Desktop\Code\WuhuIslandExplorer\WuhuIslandExplorerProject`, an AssetRipper export of a game.
- Git: `origin` = `github.com/sam-hieken/WuhuIslandExplorer` (private). `develop` is the untouched 2022.3.62f3 baseline. The version upgrade is on `chore/upgrade-unity-6000.6.8f1` and was **not merged** when this plan was written; this work depends on it. If it still isn't merged, ask the user whether to merge it first. Otherwise branch off `develop` as CLAUDE.md requires.
- Folder backup of the 2022.3 project: `..\WuhuIslandExplorerProject_backup_2022.3.62f3\`.
- Read `Claude-Plans-Impl/20261216_upgrade-to-unity-6000.6.8f1.md` for the upgrade's full results.

## Research

### What is broken
1. **Compile blocker.** Unity 6.6 has the `Unity.Mathematics` types built into the engine (`UnityEngine.MathematicsModule`), and `Assets/Plugins/Unity.Mathematics.dll` defines them again. `error CS0433` in three generated files under `Assets/Scripts/Assembly-CSharp/Unity/VisualScripting/Generated/PropertyProviders/`: `PropertyProvider_Unity_Mathematics_{bool2,bool2x2,quaternion}.cs`.
2. **`Unity.Timeline.dll` can't load.** It references `UnityEngine.SharedInternalsModule`, which doesn't exist in 6.6. Unity logs `Unloading broken assembly`.
3. **TextMeshPro throws** `MissingMethodException: int UnityEngine.TextCore.FaceInfo.get_pointSize()` from `TMP_FontAsset.ReadFontAssetDefinition` as soon as `Title.unity` loads. The API is different in Unity 6.
4. **URP errors during pipeline creation**: `Local keyword BLIT_DECODE_HDR doesn't exist in the shader` from `UniversalRenderPipelineAsset.CreatePipeline -> Blitter.Initialize`, plus `You must either inherit from RenderPipelineAsset<TRenderPipeline> or override pipelineType property`. The stub shaders may contribute.
5. **Visual Scripting graphs report missing members** on game scripts (`FollowPath.speed`, `RegisterMouse.mousePos`, `ScaleLensFlare.desiredSize`, `ThirdPersonZoomCM.ChangeOrbits`). Probably because `Assembly-CSharp` never compiled; recheck after (1) is fixed before treating it as a separate bug.

Fixing only (1) would get scripts compiling, but (2)-(4) would remain.

### Package versions
Read from `C:\Program Files\Unity\Hub\Editor\6000.6.8f1\Editor\Data\Resources\PackageManager\` (the Editor's `BuiltInPackages/*/package.json` and `Editor/manifest.json`). Cinemachine 2.x availability was checked against `https://packages.unity.com/com.unity.cinemachine`. None has been install-tested in this project yet.

| DLL(s) | Package | Version for 6000.6.8f1 | Serialized reference lines* |
|---|---|---|---|
| `Unity.Mathematics.dll` | `com.unity.mathematics` | 1.4.0 (verify it doesn't duplicate the engine module; it may only need the DLL removed) | 0 |
| `Unity.Burst*.dll` | `com.unity.burst` | 2.0.0 | 0 |
| `Unity.Timeline.dll` | `com.unity.timeline` | 6.6.0 (may not be needed at all) | 0 |
| `UnityEngine.UI.dll` + `Unity.TextMeshPro.dll` | `com.unity.ugui` (includes TMP) | 2.6.0 | 760 + 96 |
| `Unity.RenderPipelines.Core.*` | `com.unity.render-pipelines.core` | 17.6.0 | 155 |
| `Unity.RenderPipelines.Universal.*`, `Unity.RenderPipeline.Universal.ShaderLibrary.dll` | `com.unity.render-pipelines.universal` (+ `-config`) | 17.6.0 | 37 |
| `Unity.RenderPipelines.ShaderGraph.ShaderGraphLibrary.dll` | `com.unity.shadergraph` | 17.6.0 | 0 |
| `Unity.VisualScripting.*.dll` | `com.unity.visualscripting` | 1.9.12 | Core 586, Flow 783, State 0 |
| `Cinemachine.dll` | `com.unity.cinemachine` | **2.10.7** keeps the 2.x API and data. The Editor's default is 6.6.0, which is a major API and component change. | 84 |
| `System.Runtime.CompilerServices.Unsafe.dll` | none | keep unless it conflicts | 0 |

\* Lines containing the DLL's `.meta` GUID in `.unity`, `.prefab` and `.asset` files. Indicates remap size only.

### Approaches
| Approach | Pros | Cons |
|---|---|---|
| **B. Replace DLLs with UPM packages directly on 6000.6** | One stage; end state is a normal Unity 6 project | URP 14 -> 17 data migration and the GUID remap happen at once, so failures are harder to attribute |
| **C. Replace DLLs on 2022.3 first (matching 2022 package versions), verify, then upgrade to 6** | The remap can be validated against a working game before any engine change; Unity's own upgraders migrate URP data | Two stages. Restart from `develop` / the backup; the current upgrade branch is mostly discarded |
| **D. Minimal unblock first** (remove `Unity.Mathematics.dll` or the 3 generated files), then do B one package at a time | Cheapest way to get a compiling Editor with CLI control, which makes everything after it testable | Intermediate states are half-broken; still needs all of B |

## Steps
1. Ask the user the open questions below. Confirm the approach.
2. Create a `chore/` or `fix/` branch. Set `git config core.longpaths true` on any new clone (some generated filenames exceed Windows' path limit).
3. **Get a compiling Editor.** Remove the Mathematics conflict (for C, skip to installing 2022 packages on 2022.3). Verify with `unity status --until-ready --project-path <project>`; `com.unity.pipeline` 1.1.0 is already in the manifest and can't start until scripts compile.
4. **Build the remap table.** For each DLL, script references look like `m_Script: {fileID: <hash of namespace+class>, guid: <dll guid>, type: 3}`; package scripts are `{fileID: 11500000, guid: <script .cs.meta guid>, type: 3}`. Generate `(dll guid, fileID) -> package script guid` by computing Unity's fileID hash (MD4 of `"s\0\0\0" + namespace + classname`, first 4 bytes as little-endian int32) for each type in the package sources. Report any reference that doesn't map; don't drop it.
5. **Check non-`m_Script` references**: shaders, `[SerializeReference]` type strings (`asm:` fields), Visual Scripting graph JSON type names, and any asset shipped inside a package that AssetRipper duplicated into `Assets/`.
6. **Dry-run the rewrite on a copy** of the project outside OneDrive. Compare missing-script counts per scene before accepting it.
7. **Swap one package group at a time**, committing after each: Mathematics + Burst, Timeline, ugui + TMP, Core RP + URP + Shader Graph, Visual Scripting, Cinemachine. Install with `unity command package add` once the Editor is reachable; see the `unity-package-management` skill.
8. **Asset data:** open and check URP assets and global settings, Volume profiles (`GameVolume.asset`), TMP font assets, Cinemachine rigs, Visual Scripting graphs (run its node library regeneration). Decide whether the AssetRipper-generated `PropertyProviders` / AOT stubs should be deleted and regenerated by the package.
9. **Test** (T1-T9 from the upgrade plan):
   - T1 `ProjectVersion.txt` is the target version
   - T2 compiles, no Safe Mode
   - T3 console / `Logs/Editor.log` scanned (6.6 logs into the project folder; the log contains an access token, never commit or paste it raw)
   - T4 package assemblies load
   - T5 `GraphicsSettings.currentRenderPipeline` is URP
   - T6 `Title`, `Menu`, `Wuhu Island` open; record missing-script counts
   - T7 Play Mode from `Title`; `Time.frameCount` rises; screenshot (stub shaders render white, which is expected)
   - T8 Title -> Menu -> Wuhu Island in Play Mode
   - T9 exit Play Mode cleanly
10. Write `Claude-Plans-Impl/20261216_replace-plugin-dlls-with-upm-packages.md`, commit, push.

## Open questions
1. **Approach:** B, C, or D-then-B? (C is the safest; D gets something compiling fastest.)
2. **Is Unity 6.6 a hard requirement?** If 2022.3 would do, stage one of C alone gives a normal, editable project.
3. **Cinemachine:** stay on 2.10.7 (assumed) or migrate to 6.6.0?
4. **Shaders:** every shader is a flat-white AssetRipper stub. Is restoring real visuals in scope, or is "runs, looks white" enough for this task?
