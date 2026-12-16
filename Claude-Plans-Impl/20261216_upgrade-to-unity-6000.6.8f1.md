# Impl notes: Upgrade to Unity 6000.6.8f1

**Outcome:** the project is upgraded and opens in 6000.6.8f1, but it **does not compile** (Issue 1). Play Mode and all Editor-driven tests are blocked. Follow-up plan: `Claude-Plans/20261216_replace-plugin-dlls-with-upm-packages.md`.

## User decisions (Step 0)
- Remote: new private GitHub repo, `sam-hieken/WuhuIslandExplorer`.
- LFS: no. Plain git (~180 MB, largest file 24 MB).
- OneDrive: user paused syncing.
- A 2022.3 Editor had the project open at the start; the user closed it.
- Unity Cloud: no link (`--no-cloud`).

## Backup / VCS
- Folder backup: `..\WuhuIslandExplorerProject_backup_2022.3.62f3\` (without Library/Logs/Temp, 3627 files).
- Baseline commit on `develop`, pushed. Upgrade work on `chore/upgrade-unity-6000.6.8f1`.
- `.gitignore` is github/gitignore's `Unity.gitignore`.

## Upgrade log
1. 17:17 `unity projects upgrade <project> --to 6000.6.8f1 --yes --no-cloud` succeeded and launched the Editor.
2. Dialog "Auto Graphics API" notice (DX12 is the default from 6.1). Advised the user to confirm and not re-enable Auto Graphics API. Editor runs on DX11.
3. Dialog "API Updater" consent. Advised the user to accept. It rewrote `Cinemachine.dll` and `Unity.RenderPipelines.Core.Runtime.dll`.
4. Safe Mode: the log shows `Requested script compilation because: Exiting safe mode`. The Editor ended up open outside Safe Mode, with compile errors. The agent did not observe which button was used.
5. `unity pipeline install` added `com.unity.pipeline` 1.1.0. The user focused the Editor once; a transient "Package Manager" dialog showed while it resolved. The package compiled, but its server never started (Issue 1 prevents the domain reload).

### Changes made by the upgrade / tooling
- `ProjectVersion.txt` -> 6000.6.8f1.
- `ProjectSettings.asset`, `PackageManagerSettings.asset` reserialized; new `MultiplayerManager.asset`, `PhysicsCoreProjectSettings2D.asset`, `ProjectAuditorSettings.asset`.
- Texture `.meta` files reserialized.
- `manifest.json`: Unity added `com.unity.multiplayer.center` 2.1.0 and new built-in modules (accessibility, adaptiveperformance, physicscore2d, tetgen, timelinefoundation, vectorgraphics), removed `com.unity.modules.vr`. `com.unity.pipeline` 1.1.0 added by the agent (intended, kept).
- Two plugin DLLs rewritten by the API Updater (above).
- No hand edits to Assets, scripts or settings.

## Test results

| # | Test | Result |
|---|---|---|
| T1 | Version written | **PASS** - `6000.6.8f1` |
| T2 | Compiles, no Safe Mode | **FAIL** - not in Safe Mode, but `CS0433` in 3 files (Issue 1) |
| T3 | Console after import | **DONE (from log)** - errors found, Issues 1-6 |
| T4 | Plugin DLLs load | **FAIL (from log)** - `Unity.Timeline.dll` unloaded as broken (Issue 2). The eval check of the other assemblies was blocked. |
| T5 | Render pipeline active | **BLOCKED** - no eval. Log shows errors during URP pipeline creation (Issue 4). |
| T6 | Each build scene opens | **BLOCKED** - `Title` was restored automatically on launch and threw Issue 3. `Menu` and `Wuhu Island` never opened. No missing-script counts. |
| T7 | Play Mode startup | **BLOCKED** by Issue 1 |
| T8 | Scene progression | **BLOCKED** by Issue 1 |
| T9 | Exit cleanly | **BLOCKED** by Issue 1 |

## Unexpected issues (NOT fixed, per user instruction)
Counts are from `Logs/Editor.log` up to the Pipeline install. Unity repeats messages, so counts are log lines, not distinct faults.

### Issue 1: Unity.Mathematics types defined twice
- Where/when: script compilation, first open and every recompile.
- Symptom: `error CS0433: The type 'bool2' exists in both 'Unity.Mathematics, Version=1.0.0.0, ...' and 'UnityEngine.MathematicsModule, Version=0.0.0.0, ...'` (also `bool2x2`, `quaternion`).
- Count / frequency: 3 files (`PropertyProvider_Unity_Mathematics_{bool2,bool2x2,quaternion}.cs`), 6 distinct locations, 54 log lines.
- Likely cause: Unity 6.6 has these types in the engine; `Assets/Plugins/Unity.Mathematics.dll` defines them again.
- Blocking? **Yes.** No domain reload, so no Play Mode, no Pipeline server, no CLI control.
- Suggested fix: remove/replace `Unity.Mathematics.dll` (see follow-up plan).

### Issue 2: Unity.Timeline.dll is broken on 6.6
- Where/when: assembly load, edit mode.
- Symptom: `Unloading broken assembly Assets/Plugins/Unity.Timeline.dll, this assembly can cause crashes in the runtime`; `Could not load file or assembly 'UnityEngine.SharedInternalsModule, Version=0.0.0.0'`.
- Count / frequency: 1 unload; 418 log lines mention the missing assembly.
- Likely cause: the DLL references an engine module that no longer exists.
- Blocking? Not by itself (no serialized references to it were found).
- Suggested fix: remove it or replace with `com.unity.timeline`.

### Issue 3: TextMeshPro MissingMethodException
- Where/when: edit mode, while restoring `Title.unity`.
- Symptom: `MissingMethodException: Method not found: int UnityEngine.TextCore.FaceInfo.get_pointSize()` at `TMPro.TMP_FontAsset.ReadFontAssetDefinition` <- `TextMeshProUGUI.Awake`.
- Count / frequency: 4 log lines.
- Likely cause: 2022.3-built TMP against the Unity 6 TextCore API.
- Blocking? Would likely break text in every scene.
- Suggested fix: replace TMP + UI DLLs with `com.unity.ugui` 2.6.0.

### Issue 4: URP errors during render pipeline creation
- Where/when: edit mode, Game view repaint.
- Symptom: `Local keyword BLIT_DECODE_HDR doesn't exist in the shader.` from `UniversalRenderPipelineAsset:CreatePipeline` -> `Blitter:Initialize`; warning `You must either inherit from RenderPipelineAsset<TRenderPipeline> or override pipelineType property.`
- Count / frequency: 2 of each.
- Likely cause: URP 14 DLLs on Unity 6 and/or AssetRipper stub shaders.
- Blocking? Unknown (rendering untested).
- Suggested fix: replace with URP 17.6.0.
- Note: the `UIRenderDevice:EvaluateChain` stack traces that the plan guessed were editor noise appear as outer frames of these Game view errors.

### Issue 5: Visual Scripting graphs can't find members on game scripts
- Where/when: asset import / deserialization.
- Symptom: `System.MissingMemberException: Member 'FollowPath.speed' not found.` Also `RegisterMouse.mousePos`, `ScaleLensFlare.desiredSize`, `ThirdPersonZoomCM.ChangeOrbits`.
- Count / frequency: 15 log lines, 4 distinct members.
- Likely cause: probably a consequence of Issue 1 (`Assembly-CSharp` never compiled). Not verified.
- Blocking? Unknown.
- Suggested fix: recheck after Issue 1 is fixed.

### Issue 6: API Updater dependency graph from the old version
- Where/when: first open.
- Symptom: `[API Updater] Failed to read assembly dependency graph (...). Invalid signature`; Unity suggests deleting `Library/` if there are inexplicable errors.
- Count / frequency: once.
- Likely cause: `Library/` left over from 2022.3.
- Blocking? No.
- Suggested fix: none unless odd errors persist; then delete `Library/`.

## Tooling gaps / workarounds
- `git add` failed with `Filename too long` on generated PropertyProvider files. Set `core.longpaths=true` in the repo's local config (needed on new Windows clones). Also set `core.autocrlf=false` locally so the baseline is byte-exact.
- Unity 6.6 writes its log to `<project>/Logs/Editor.log`, not `%LOCALAPPDATA%\Unity\Editor\Editor.log` as the plan assumed. The log contains a Unity access token; don't share it raw.
- `unity` CLI could not drive the Editor: `STATUS_PIPELINE_LOAD_PENDING` even after install and focus, because of Issue 1.
- Unity MCP fallback: `Unity_ManageEditor` (GetProjectRoot) hung for over 120 s and was cancelled. This project has no MCP bridge.
- All test results beyond T1 come from reading the log, not from live Editor queries.
- Unity CLI update available (1.0.0-beta.17 -> 1.3.0). Not installed; needs user approval.

## Untested cases
- T5 live check, T6 for `Menu` and `Wuhu Island`, missing-script counts, T7, T8, T9 (all blocked by Issue 1).
- Screenshots / any visual check.
- Standalone build (declined by the user during planning).
- Suggested package versions in the follow-up plan have not been install-tested.

## Changes requested by the user during implementation
- Asked why binary assets need committing; after an explanation chose plain git over LFS (the plan had recommended LFS).
- Asked how to let the agent use the Editor without keeping it focused. Advised: Preferences > General > Interaction Mode > No Throttling, and Player > Run In Background for Play Mode. Neither setting was changed by the agent.
