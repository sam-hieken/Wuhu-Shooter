# Plan: Upgrade WuhuIslandExplorer to Unity 6000.6.8f1 and verify it starts

## Goal
Move the project from **Unity 2022.3.62f3** to **Unity 6000.6.8f1**, then use the Unity CLI and MCP, which work on 6000.x, to confirm that the project:
1. opens without entering Safe Mode (no compile errors),
2. loads every build scene without fatal errors, and
3. enters Play Mode from the first build scene (`Title`) and keeps running.

**Scope rule (from the user):** this is a **decompiled project that has never been tested locally**. Write down every unexpected issue (errors, missing scripts, broken rendering, exceptions) in the impl notes, **but do not fix it**. Change only what the version upgrade needs. The one exception: if a blocker stops the remaining test steps, record it and stop. Don't work around it. See Step 6.

---

## Research findings (done during planning)

### Current state
| Item | Value |
|---|---|
| Project path | `C:\Users\samhi\OneDrive\Desktop\Code\WuhuIslandExplorer\WuhuIslandExplorerProject` (inside OneDrive) |
| Sibling folder | `..\AuxiliaryFiles\` (`GameAssemblies\` holds the original game DLLs, plus `path_id_map.json`). This is AssetRipper output. |
| `ProjectSettings/ProjectVersion.txt` | `2022.3.62f3 (96770f904ca7)` |
| Installed editors | `C:\Program Files\Unity\Hub\Editor\2022.3.62f3` and `...\6000.6.8f1` (the target is **already installed**) |
| Unity CLI | `unity` 1.0.0-beta.17 at `%LOCALAPPDATA%\Unity\bin\unity` |
| Unity MCP | `unity-mcp` (relay) is configured in Claude Code |
| Git | **The project is NOT a git repository** (and neither is its parent). CLAUDE.md's branch rule (`chore/` off `develop`) can't be followed until the user decides what to do. See Step 0. |
| Last 2022.3 session | `%LOCALAPPDATA%\Unity\Editor\Editor.log` showed **no compile errors**, only CS0169/CS0649 warnings in `TMPro/Examples`, `PathCreation`, `DropdownSample`. Two UIElements stack traces (`UIRenderDevice:EvaluateChain`) were present; they are probably editor noise. |
| Other running editors | A 6000.6.8f1 Editor is open on a **different** project (`C:\Users\samhi\OneDrive\Desktop\Code\U3-SDK`, PID 37256 at planning time). **Do not touch it.** Always pass `--project-path`. |

### Project composition (what matters for the upgrade)
- **Packages/manifest.json holds only built-in `com.unity.modules.*`.** It has no UPM packages: no URP, TMP, Cinemachine, Timeline or ugui packages.
- Instead, the package code is shipped as **precompiled DLLs in `Assets/Plugins/`** (AssetRipper's DLL export mode). They were built against the 2022.3 engine:
  `Unity.RenderPipelines.Universal.Runtime.dll`, `Unity.RenderPipelines.Core.Runtime.dll`, `Unity.RenderPipelines.Universal.Config.Runtime.dll`, `Unity.RenderPipelines.Universal.Shaders.dll`, `Unity.RenderPipeline.Universal.ShaderLibrary.dll`, `Unity.RenderPipelines.Core.ShaderLibrary.dll`, `Unity.RenderPipelines.ShaderGraph.ShaderGraphLibrary.dll`, `Cinemachine.dll`, `Unity.TextMeshPro.dll`, `UnityEngine.UI.dll`, `Unity.Timeline.dll`, `Unity.Burst*.dll`, `Unity.Mathematics.dll`, `Unity.VisualScripting.*.dll`, `System.Runtime.CompilerServices.Unsafe.dll`.
  Plugin import settings: `Any` platform is enabled and `Editor` is disabled. So there is **no editor-side URP**, and the DLLs load only at runtime and in Play Mode.
- `GraphicsSettings.m_CustomRenderPipeline` points to a URP asset (`Assets/MonoBehaviour/URP-*.asset`), and `m_SRPDefaultSettings` points to `UniversalRenderPipelineGlobalSettings.asset`.
- **Shaders are AssetRipper "DummyShaderTextExporter" stubs** (they output flat white). Wrong-looking or white visuals are **expected** and are **not** an upgrade regression.
- Scripts: 121 decompiled `.cs` files in `Assets/Scripts/Assembly-CSharp/` (game scripts, PathCreation, TMP examples, generated Visual Scripting property providers and AOT stubs). Most game logic is probably in Visual Scripting graph assets under `Assets/MonoBehaviour/`.
- Grep for APIs renamed or removed in Unity 6 (`Rigidbody.velocity/drag/angularDrag`, `FindObjectOfType`, `WWW`, `UnityEngine.Experimental`, `PhysicMaterial` in code): **no hits in game code**. The API Updater is unlikely to be needed for the C# sources.
- Build scenes (`EditorBuildSettings.asset`), in order:
  1. `Assets/WuhuExplore/Maps/Title.unity`
  2. `Assets/WuhuExplore/Maps/Menu.unity`
  3. `Assets/AtomicLugia/Wuhu Island/Wuhu Island.unity`
- Size: `Assets` is about 186 MB and `Library` about 273 MB.

### Will changes be needed? Yes, at minimum:
1. **`ProjectVersion.txt` and serialized asset and setting versions.** The Editor rewrites these during the upgrade. That is unavoidable.
2. **The `Library/` folder is rebuilt** by a full reimport on 6000.x.
3. **Probable risk: the 2022.3-built URP, Core RP, TMP, ugui and Cinemachine DLLs running on the Unity 6 engine.** They aren't compiled by Unity, so they **won't** cause Safe Mode. But they may fail at **load or run time**: `TypeLoadException`, `MissingMethodException`, `MissingFieldException`, or a failure to create the render pipeline. URP 14 calls engine render APIs that changed in Unity 6 (RenderGraph, `IRenderPipelineGraphicsSettings`, RTHandle changes, and so on). Unity 6 may also handle these DLLs differently from the built-in `com.unity.ugui` and TMP. Per the user's instruction, **document** any such failures; don't fix them. See the open questions for the fix options to raise later.
4. `ProjectSettings` may gain new files, such as `MultiplayerManager.asset`, `ShaderGraphSettings`, and new Graphics or Player fields. All expected.

### Possible approaches (for the user to choose later, not in this plan's scope)
| Approach | Pros | Cons |
|---|---|---|
| **A. Straight upgrade, keep the Plugin DLLs** (this plan) | Least invasive; quickly shows what breaks | The URP and Cinemachine DLLs may not work on Unity 6 at runtime |
| B. Replace the Plugin DLLs with real UPM packages (URP 17.x, Cinemachine 2.x, ugui 2.0 with TMP, Timeline, Visual Scripting, Burst, Mathematics) | Real editor support (Scene view, Shader Graph); APIs match Unity 6 | Every serialized script reference (DLL GUID + fileID) must be remapped to the package GUIDs. It is a large, error-prone change, and package versions may not match the 2022 serialized data. |
| C. Upgrade to 2022.3 packages first, then to Unity 6 | Lets Unity's own upgraders migrate URP data | Two-stage; still needs the B-style GUID remap |

### Risks
- **OneDrive sync** of `Library/` during a full reimport can lock files and slow things down or cause import errors. Ask the user to pause OneDrive during the upgrade (Step 0).
- **No version control means no rollback.** A full folder backup is required before upgrading (Step 1).
- An Editor opened on 6000.x **can't safely be reopened on 2022.3** afterwards. The backup is the only way back.
- The Editor may stop on modal dialogs that the agent can't answer: **"Auto Graphics API Notice"** (Windows), the URP material upgrade dialog, the API Updater consent dialog, or a Safe Mode prompt. The user must click these (Step 3).
- `unity projects upgrade` refuses a project that an Editor already has open. The 2022.3 Editor must be closed on this project. It wasn't running at planning time.
- Possibly an IL-post-processing or Burst error from `Unity.Burst.dll` in `Assets/Plugins` conflicting with the Editor's built-in Burst handling. If so, document it.

---

## Steps

### Step 0: Pre-flight questions for the user (ASK, don't assume)
Use `AskUserQuestion` and ask all of these together:
1. **Git remote (DECIDED: set up git; only the remote is still open).** The repo root is this project folder (`WuhuIslandExplorerProject/`, where CLAUDE.md lives). `..\AuxiliaryFiles\` is **not** included. Ask:
   - Where to push: an existing remote URL, or have the agent create a **private** GitHub repo with `gh repo create` (check `gh auth status` first; if it isn't authenticated, ask the user to run `! gh auth login`), or local only for now.
   - Git LFS for binary assets (textures, audio, meshes, DLLs)? Recommended: **yes**. Check `git lfs version` first; if it's missing, ask the user to install it.
2. **OneDrive:** ask the user to **pause OneDrive syncing** for the duration (the agent can't do this reliably), or confirm they accept the risk.
3. **Unity Cloud link:** for an upgrade below 6.7 the CLI needs no cloud choice. Confirm the user wants **no** Cloud link (`--no-cloud`), which is the default assumption.
4. Confirm that **no 2022.3 Editor** has this project open. If one does, ask the user to close it.

Write the answers into the impl notes.

### Step 1: Backup (agent)
- Copy the whole `WuhuIslandExplorerProject` folder **except `Library/`, `Logs/` and `Temp/`** to a sibling folder, `..\WuhuIslandExplorerProject_backup_2022.3.62f3\`. Use `robocopy <src> <dst> /E /XD Library Logs Temp` in PowerShell. robocopy exit codes below 8 mean success.
- **Git setup (user chose git):**
  1. In the project folder, run `git init -b develop`.
  2. Download the github/gitignore `Unity.gitignore` to `.gitignore` (save it to a file; don't pipe it to a shell). Make sure it ignores `Library/`, `Temp/`, `Obj/`, `Logs/`, `UserSettings/` and `Build*/`.
  3. If LFS was chosen: `git lfs install`, then `git lfs track` the binary types present in `Assets` (`*.png *.tga *.psd *.ogg *.wav *.mp3 *.fbx *.dll *.ttf *.otf *.exr *.hdr`; confirm the actual extensions with `find Assets -type f | sed 's/.*\.//' | sort | uniq -c`). Then `git add .gitattributes`.
  4. Commit the **2022.3 baseline** on `develop` ("Baseline: decompiled project on Unity 2022.3.62f3"), including `CLAUDE.md`, `Claude-Plans/` and the other Claude folders.
  5. Push `develop` to the remote chosen in Step 0, if there is one.
  6. Run `git switch -c chore/upgrade-unity-6000.6.8f1`.
  7. Check that `git ls-files | grep -c '^Library/'` prints `0`.
- Keep the robocopy folder backup as well. It's cheap and guards against a bad first commit.
- Record the pre-upgrade hashes of `ProjectSettings/*` (for example `Get-FileHash`) in the scratchpad so the diff can be summarized later.

### Step 2: Run the upgrade (agent)
1. Check the tooling:
   ```bash
   unity self-update --check --format json   # if an update exists, tell the user (needs approval) — don't auto-run
   unity editors --installed --format json   # confirm 6000.6.8f1 present
   unity status --format json                # note: U3-SDK editor is running — must NOT be targeted
   ```
2. Upgrade. This opens the project in a **windowed** 6000.6.8f1 Editor:
   ```bash
   unity projects upgrade "C:/Users/samhi/OneDrive/Desktop/Code/WuhuIslandExplorer/WuhuIslandExplorerProject" --to 6000.6.8f1 --yes --no-cloud --format json
   ```
   - If it exits `6` with "already open", go back to Step 0, item 4.
   - **Don't** use `unity open --accept-upgrades` / `-skipUpgradeDialogs` unless `projects upgrade` fails. If you have to, record that in the impl notes.
3. Wait for the first import. A full reimport of about 186 MB of assets can take many minutes:
   ```bash
   unity status --until-ready --project-path "C:/Users/samhi/OneDrive/Desktop/Code/WuhuIslandExplorer/WuhuIslandExplorerProject" --timeout 1800 --format json
   ```
   The project has no `com.unity.pipeline` package yet, so the status won't reach `ready` for commands. Watch it for **Safe Mode** (`safeMode.compileErrors`) and for **blocking dialogs** (`STATUS_BLOCKED_BY_DIALOG*`). Continue to Step 3.

### Step 3: Handle dialogs (ASK the user)
If `unity status` reports a blocking dialog, or the import seems stalled:
- Use `unity command editor dialog` if the Pipeline package is already present. Otherwise **ask the user** to switch to the Unity window and answer it. Recommended answers:
  - Auto Graphics API Notice: **Confirm**
  - API Updater / Script Updating Consent: **"I Made a Backup. Go Ahead!"** (a backup exists from Step 1)
  - URP material upgrade: dismiss or OK
  - Safe Mode prompt: **Enter Safe Mode**. Then document the compile errors (Step 6) and **stop** testing beyond reading the errors.
- Record every dialog and the answer given in the impl notes.

### Step 4: Install the Pipeline package so the CLI and MCP can drive the Editor (agent; the user may need to focus the window)
`com.unity.pipeline` requires Unity 6.0+, so it can only be added after the upgrade.
```bash
unity pipeline install --project-path "<project>"
unity status --until-ready --project-path "<project>" --timeout 900 --format json
```
- If the status stays at `STATUS_PIPELINE_LOAD_PENDING`, **ask the user** to click into the Unity Editor window so it refreshes, then rerun `--until-ready`.
- Optional: `unity skill install claude-code --local` mirrors the package's `unity-pipeline` skill.
- This adds an entry to `Packages/manifest.json`. That's an intentional tooling change; note it in the impl notes. **Decided: keep it** in the final commit. Future agent work on this project needs it for CLI and MCP control.
- If the CLI can't connect, try the Unity MCP tools (`mcp__unity-mcp__Unity_ReadConsole`, `Unity_GetConsoleLogs`, `Unity_ManageEditor`, `Unity_ManageScene`). If neither works, **tell the user**: what you ran, what failed, and what you tried. Don't loop retries and don't hand-edit YAML.

### Step 5: Verification tests (agent, via CLI and MCP)
Use `--project-path "<project>"` on every call. Discover the exact command names with `unity command --query <term> --project-path "<project>"`; don't guess them.

| # | Test | How | Pass criteria |
|---|---|---|---|
| T1 | Version written | Read `ProjectSettings/ProjectVersion.txt` | `m_EditorVersion: 6000.6.8f1` |
| T2 | Compiles, no Safe Mode | `unity status --format json`; `unity recompile --project-path ...` | No `safeMode`; zero `error CS` |
| T3 | Console after import | Read the console (CLI console command or `Unity_ReadConsole`); also scan `%LOCALAPPDATA%\Unity\Editor\Editor.log` for `error`, `Exception`, `TypeLoadException`, `MissingMethodException`, `Failed to load`, `BadImageFormat`, `The referenced script .* is missing` | Record every error or exception category with counts |
| T4 | Plugin DLLs load | `unity command script eval` (or `Unity_RunCommand`): list `AppDomain.CurrentDomain.GetAssemblies()` names, then check that `Unity.RenderPipelines.Universal.Runtime`, `Cinemachine`, `Unity.TextMeshPro`, `UnityEngine.UI` and `Unity.VisualScripting.Core` are present. Try `System.Type.GetType("UnityEngine.Rendering.Universal.UniversalRenderPipelineAsset, Unity.RenderPipelines.Universal.Runtime")` | All load; type resolves |
| T5 | Render pipeline active | Eval `UnityEngine.Rendering.GraphicsSettings.currentRenderPipeline?.GetType().FullName` | Prints the URP asset type (record `null` or exceptions) |
| T6 | Each build scene opens | Open `Title.unity`, `Menu.unity` and `Wuhu Island.unity` in turn (scene command or `Unity_ManageScene`). After each, read the console and count missing-script components with an eval of `GameObjectUtility.GetMonoBehavioursWithMissingScriptCount` over all scene objects | Opens without an exception. Record the missing-script counts per scene. |
| T7 | Play Mode startup | Open `Title.unity`, then run `unity command editor.playmode start`. Follow the skill reference `references/playmode-verification-loop.md`: confirm frames **advance** (`Time.frameCount` rising across two evals several seconds apart), not just that the state says "playing". Capture a Game view screenshot (CLI screenshot command or `Unity_Camera_Capture`) and save it to the scratchpad. Read the console. | Enters Play Mode; frame count rises; no fatal exception. White or dummy-shader visuals are **expected**. |
| T8 | Scene progression (best effort) | If Title advances to Menu by itself or by eval (`SceneManager.LoadScene(1)`, then `(2)`), confirm each loads in Play Mode and that frames keep advancing | Record the result; failures go in the notes |
| T9 | Exit cleanly | `editor.playmode stop`; final console read | Editor still responsive |

**No standalone build test.** The user declined it. List it under "Untested cases" in the impl notes.

If the Editor isn't focused or the desktop is locked, Play Mode can freeze at frame 1. If the frame count doesn't advance, **ask the user** to bring the Unity window to the foreground and keep the screen unlocked, then retry once.

### Step 6: Issue handling (scope rule)
For **every** unexpected issue found in Steps 2–5:
- **Don't fix it.** Record it in the impl notes, using the template below.
- Continue to the next test if possible. If an issue **blocks** all remaining tests (for example, Safe Mode or an Editor crash on load), record it, run only the tests that still work (reading the console and log), and stop. Then go to Step 7 if the blocker is DLL or URP related; otherwise report to the user.
- Exception: changes the upgrade itself needs and that Unity makes automatically (reserialization, the API Updater, ProjectSettings additions) are fine. Just list them.

### Step 7: Follow-up plan, only if the Plugin DLLs break on Unity 6
Do this if T4 or T5 fails, or if T3, T6 or T7 shows `TypeLoadException`, `MissingMethodException` or `MissingFieldException`, or render-pipeline creation errors that trace to `Assets/Plugins/*.dll` (URP, Core RP, Cinemachine, TMP, UI, Timeline, Visual Scripting, Burst).
- **Don't implement anything.** Write a new plan, `Claude-Plans/<today YYYYMMDD>_replace-plugin-dlls-with-upm-packages.md`, following CLAUDE.md's Planning rules. Include the research in it.
- It should cover:
  - **Package versions:** which UPM packages and versions for 6000.6.8f1 replace each DLL. Verify them with the `unity-package-management` skill and `Unity_PackageManager_GetData`, not from memory.
  - **Script references:** how serialized references (`m_Script: {fileID: <hash>, guid: <dll .meta guid>}`) get remapped to the package script GUIDs. Look at AssetRipper's guidance and a scripted YAML rewrite, and decide whether to dry-run it on the backup copy.
  - **Asset data:** how URP assets, Volume profiles, TMP font assets, Cinemachine and Timeline data and Visual Scripting graphs survive the switch.
  - **Approach comparison:** B vs C from this plan's research section.
  - **Testing:** reuse T1–T9.
  - **Ask the user:** an open-questions section for anything only they can decide.
- Commit it on the same `chore/` branch, or on a new `chore/plan-replace-plugin-dlls` branch off `develop` if the upgrade branch hasn't been merged. Mention it in the final message.

### Step 8: Wrap up
1. Make sure the windowed Editor is left open for the user (don't close it unless asked). If you started any headless Editor, close that one only.
2. Summarize the file changes: `git status`/`git diff --stat` if git exists, or compare against the Step 1 hashes and the backup folder.
3. Commit on `chore/upgrade-unity-6000.6.8f1` with a message describing the upgrade, with the Co-Authored-By trailer. Push the branch if a remote was set up in Step 0; if not, tell the user. Don't merge into `develop`; leave that to the user. **Don't commit `Library/`, `Logs/`, `Temp/` or `UserSettings/`.**
4. Write the impl notes file, `Claude-Plans-Impl/20261216_upgrade-to-unity-6000.6.8f1.md`, and **reread it** to confirm that every tooling gap, workaround, dialog, user action and untested case in your final message is in it.
5. Final message to the user: the pass/fail table for T1–T9, the issue list (pointing to the impl notes), the backup location, and the recommended next step (for example, "URP DLL fails on Unity 6, so consider approach B").

---

## Impl notes template (`Claude-Plans-Impl/20261216_upgrade-to-unity-6000.6.8f1.md`)
```markdown
# Impl notes: Upgrade to Unity 6000.6.8f1
## User decisions (Step 0)
## Backup / VCS
## Upgrade log (commands run, durations, dialogs + answers)
## Test results (T1–T9 table)
## Unexpected issues (NOT fixed, per user instruction)
### Issue N: <title>
- Where/when: (step, scene, play/edit mode)
- Symptom: (exact error text, first lines of stack)
- Count / frequency:
- Likely cause (if obvious):
- Blocking? (y/n)
- Suggested fix (for later):
## Tooling gaps / workarounds
## Untested cases
## Changes requested by the user during implementation
```

---

## Decisions (answered by the user on 2026-12-16)
- **Git:** set it up (Step 0, item 1 and Step 1). The only open question is the remote and LFS, which Step 0 asks.
- **`com.unity.pipeline`:** keep it.
- **Standalone build test:** don't run it.
- **Follow-up for the DLLs:** yes, write a follow-up plan if they break (Step 7).

## Open questions (for the user)
1. **Git remote and LFS:** where to push (existing URL, a new private GitHub repo via `gh`, or local only), and whether to use LFS. These are asked in Step 0.
