# Plan: Replace all Visual Scripting with C#, plus two small fixes

## Goal
Remove Visual Scripting from the game completely, on `chore/replace-visual-scripting` (off `develop`).

| Part | What | Commit |
|---|---|---|
| 0 | Record how the game behaves today | none |
| 1 | World and ambient sound | yes |
| 2 | Settings, Title and Menu | yes |
| 3 | Pause menu, cameras, HUD | yes |
| 4 | Player effects | yes |
| 5 | Remove the package, the graphs and the bridges | yes |
| 6 | Fix: default quality level | yes |
| 7 | Fix: pre-baked mesh collision | yes |
| 8 | Test in built players, including CoreCLR | none |

**The bar:** the game looks, sounds and feels the same. This is a port, not a redesign. Every intended difference is listed under "Intended changes".

**Why:** Visual Scripting 1.9.13 (the newest) breaks menus, pause and quick travel on CoreCLR, which blocks Unity 7. See `Claude-Plans-Impl/20261223_modernize-project.md`.

**Not in scope:** Unity 7, UI Toolkit, new features, the known problems listed in earlier impl notes (such as Escape not unpausing), splitting the island scene, `Assets/Scripts/Assembly-CSharp` beyond the files named here.

## Open questions
1. **Keep players' saved settings (volume, language, toggles)?** They are stored in Visual Scripting's own format, so they'd reset once unless we add a small importer. *Recommended: let them reset. If unanswered, do that.*
2. **Should new players start in English?** Today the saved default is French (`Language = 2`), and only a German or French system changes it, so an English system starts in French. It looks like a leftover from the developer's own settings. *Recommended: yes. If unanswered, do that.*

## Reference files
Both were generated for this plan. Delete the folder in Part 5.
- `Claude-Plans/20261224_replace-visual-scripting/graphs.txt`: all 78 graphs as pseudocode. **This is the spec.** Read a graph here before writing its replacement; the tables below are only summaries.
- `Claude-Plans/20261224_replace-visual-scripting/wiring.txt`: which objects use each graph, and every object's variables.

## Research

### Size
78 graph assets in `Assets/MonoBehaviour`, about 2,600 nodes. Graph components: island 455, Menu 134, Title 55, player prefab 43, four small prefabs 5. All use graph assets; none are embedded in a scene.

### Dead parts: delete, don't port
| What | Evidence |
|---|---|
| `UnityPauseMenuBugKiller` (37 components) | All 37 are disabled, and nothing listens to the events it sends |
| `UnderwaterMute` on Title (45) | Only the island has `FogChecker`, the one sender of `Submerge`/`Reemerge` |
| `Play 3D Sound`, `3Dsound`, `3D Sound.prefab` | No graph uses them |
| Events `Defeat` and `Ouch` (in `BlinkingEyesPlayer`, `ThirdPersonCamera`) | Never sent |
| Variables `AudioBugBypass`, `BlockClicks` | Written, never read |
| Variables `Health`, `Air`, `HideHUD`, `AllowNPCs`, `FirstLaunch` | Never used by a graph |
| `Variables` on the buoys, `HeadBumper`, `JumpChecker`, `SurfaceFloater`, `FrontChecker` | Left over from the old `Player` graph |

`WaterWake` on `BigSplash/Waves` has no `Host`, so it probably fails at `Start` and does nothing. It is also the likely cause of the known `InvalidCastException` when first going underwater. Confirm in Part 0. If so, remove it and don't port that use.

### Things that are easy to get wrong
- **Two animation speeds.** Main menu graphs step in `FixedUpdate` (50 per second). Pause graphs step in `Update`, scaled by `60 / targetFrameRate`, so 60 per second. Same amounts per step, so the pause menu is 1.2x faster. Keep both rates.
- **The game is paused with `timeScale = 0`.** All pause menu timing must be unscaled.
- **`Cooldown` nodes** ignore being triggered again while running, tick every frame, and only run while the object is active. A coroutine also stops when its object is deactivated, so check who deactivates what.
- **Sounds during pause.** The graphs set `AudioListener.pause`. Button sounds use `System Sound.prefab`, which ignores it. `2D Sound.prefab` (outfit change, slider hover) does not.
- **Pointer events come from the `Clicker` child**, not from the button object. Handlers on the parent would also react to its other children.
- **Animation events** in the walk, run, swim and whale clips call `TriggerAnimationEvent` with a string. A component with a public `TriggerAnimationEvent(AnimationEvent e)` on the same object receives them, so the `.anim` files don't change.
- **The player is a prefab instance with overrides** on the graph variables of `CamCenter` (`ThirdPerson` = `FreeLook Camera`, `FirstPerson` = `Virtual Camera`, `Crosshair`) and on the player's `Camera`. They are lost when those components are removed. Read them from the scene **before** changing the prefab.
- **Object paths must not change.** The smoke tests find buttons by path.
- **`Language` index:** 0 English, 1 German, 2 French.

### Default quality
- `QualitySettings.asset` has `Standalone: 5`, but only levels 0-2 exist (Performant, Balanced, High Fidelity). A new player on this PC started on 0.
- Unity saves the player's choice itself (`UnityGraphicsQuality` in PlayerPrefs), so the fix only affects new players.

### Mesh collision
- 2,793 enabled `MeshCollider`s use 94 meshes, in 97 mesh/convex combinations. All 159 meshes in `Assets` have pre-baking off, and so does `PlayerSettings.bakeCollisionMeshes`.
- The API is `PhysicsEditorMeshExtensions.SetPreBakeCollisionMesh(mesh, isConvex, preBake)` and `HasPreBakeCollisionMesh`. Convex and triangle data are separate flags, and three meshes need both.

## Design
Follow the existing rules: no mutable static state, rules in plain classes, thin components.

### Shared state
- **`GameSession`** (component, one per scene, early execution order): owns the `GameSettings`, and what the previous scene passed on (chosen character, whether to fade in). Components that need it get a serialized reference.
- **`GameSettings`** (plain class): `Language`, `DesiredFps`, `GameVolume`, and an `Option` enum for the on/off settings (`Music`, `Ambience`, `LocalMusic`, `Bloom`, `LensFlare`, `HeatHaze`, `Vehicles`, `Wildlife`). Has a `Changed` event. Saves to PlayerPrefs as soon as a value changes. The constructor takes a key prefix, so tests never touch real settings.
	- Defaults: 60 FPS, volume 1, every option on, language from the system (German, French, otherwise English).
- **Passing data between scenes:** the code that loads a scene subscribes a local handler to `SceneManager.sceneLoaded`, which finds the new scene's `GameSession`, sets the values, and unsubscribes. That runs after `Awake` and before `Start`, so readers must use `Start`. No statics and no `DontDestroyOnLoad`.
- **`PauseMenu`** (component on `UI`): owns `Paused`, `CanPause`, the chosen teleport destination and the outfit choice. Sets `Player.Paused` directly.

### New files
```
Assets/Wuhu/Game/
  Session/   GameSession, GameSettings
  Audio/     UiSound, AmbientSound, AudibleRange, AudibleRangeListener, LoopingMusic
  World/     PushZone, WaterView, PathVehicle, SpeedZone, CarHorn, WhaleSounds, SunFlare, OptionObjects, BloomSwitch
  Cameras/   CameraSwitch, FirstPersonBob, OrbitZoom, ZoomSound
  UI/        MenuPanel, MenuButton, PointerArea, ButtonTrail, TravelPoint, MenuCursor, LocalizedText,
             PagedInfo, ScreenFade, VolumeSlider, SliderHandle, TitlePrompt, IntroSkip, HudToggle, PauseMenu
  UI/Actions/ MenuAction (abstract, Run()) and one small class per button action
  Player/Effects/ CharacterModel, CharacterAnimationEvents, Outfit, Blinking, Bubbles, Footsteps, LandingSounds,
             RunParticles, SwimParticles, WaterRing, SplashSpawner
```
Names may change if something simpler turns up. Merge classes that end up nearly identical.

`Wuhu.Game.asmdef` gains references to `UnityEngine.UI`, `Unity.TextMeshPro`, `Unity.Cinemachine`, `Unity.RenderPipelines.Core.Runtime` and `Wuhu.Legacy` (for `FollowPath`).

### Migration script
Hand-editing 700 components isn't practical. For each part, write a throwaway Editor script outside `Assets/` and run it with `script run`:
1. For each `ScriptMachine` using the part's graphs, including on inactive objects, read its `Variables`.
2. Add the new component and fill its serialized fields.
3. Remove the `ScriptMachine`, and the `Variables` too once no remaining graph uses it.
4. Count what was converted per graph and compare with `wiring.txt`. Fail on any missing reference.

Edit the player through `PrefabUtility.LoadPrefabContents`, not the instance in the scene. Save scenes through the Editor, and review the diff: only the expected objects should change.

## Before starting
1. Use the `unity-pipeline` skill, and pass `--project-path`.
2. The working tree may have an uncommitted change to `ProjectSettings/ProjectAuditorSettings.asset`. It's the user's; leave it alone and don't commit it.
3. Unity rewrites unrelated files during play, builds and restarts. **Commit only what this plan changes, and restore only files you know Unity rewrote.**
4. Never change scene files on disk while that scene is open: it opens a dialog that blocks the Editor.
5. The commit hook runs both test suites (a few minutes). Give `git commit` a 10-minute timeout.
6. **Fix the flaky player tests first**, in their own commit, since every commit here depends on them. `PlayerTests.Runs` measured a speed of 0 instead of 6 while committing this plan, then passed twice in a row with nothing changed. `IsStoppedByAWall` did something similar during the last plan. Both hold keys for a fixed time, so a likely cause (not confirmed) is a slow first run, where the key press arrives late or is lost. Find the cause; don't just widen the limits. Confirm with several runs, including the first one after an Editor restart.
7. The Editor can only do one thing at a time, so don't run tests, builds or play sessions in parallel in the same Editor.

## Part 0: Record today's behaviour
Save results in the scratchpad, for comparison after each part. Use throwaway scripts. Each should finish in about a minute.
- **Timelines** (value per frame): main menu and pause panel slides, button hover and click scale, trail, title prompt, scene fades, car and ship speed through a zone, first-person bob and crouch.
- **Sounds:** log the clip and volume of every `AudioSource` that starts while walking on each surface, jumping, landing, swimming, hovering and clicking.
- **State:** fog and muted sources above and below water, enabled audio sources at three positions, active objects with each option on and off.
- **Screenshots:** Title, all Menu pages in all three languages, pause menu, quick travel, both cameras. Use game view captures, since camera renders leave out the UI.
- **Console:** every error and warning from Title to island to diving, so new ones stand out.

## Part 1: World and ambient sound
| Graphs | Replacement |
|---|---|
| `CollisionHelper` (60), `WindZone` (1), `WaterFlow` (13) | `PushZone`: while the player is inside, `CharacterController.Move(force)` each physics step. `CollisionHelper` uses `(0, 0.1, 0)`. `WaterFlow` only applies at `Player.WaterLevel >= 2` |
| `FogChecker` (1), `UnderwaterMute` (99 on the island) | One `WaterView` on `FogChecker`: counts `Water` triggers, switches fog, and mutes a list of sources. The `Underwater` source is reversed |
| `AudioSourceAutoEnabler` (87), `AudioChecker` (1) | `AudibleRange`: sphere radius = `maxDistance + 1`, source off at start unless `PlayAnyway`. `AudibleRangeListener` on the camera switches it |
| `Ambience` (34 on the island, 1 in Menu) | `AmbientSound`: a random clip after each random wait |
| `Carful` (3), `NiceShip` (1), `CarController` (6) | `PathVehicle` with slow and fast speed, engine pitch 0.7-1 and duration; `SpeedZone` triggers it |
| `CarHonk` (3), `WhaleSounds` (8) | `CarHorn` (5 s between honks), `WhaleSounds` (clip and pitch per animation event) |

**Test:** Edit Mode tests for the vehicle speed curve. Play Mode tests: diving turns on fog and mutes sources, surfacing reverses it; a sound switches on when the player gets near; a car slows down in a zone; a push zone moves the player.

## Part 2: Settings, Title and Menu
1. Add `GameSettings` and `GameSession`, one session per scene.
2. Convert every graph on Title and Menu, and the settings readers and character choice on the island and player:

| Graphs | Replacement |
|---|---|
| `LanguageCheck` | `GameSettings` first-run default |
| `LanguageTMP` (49) | `LocalizedText`: three strings, optional width and scale per language |
| `ToggleObjects` (7), `ToggleBloom` (3), `FPSlimiter` (3), `Sun` (2) | `OptionObjects`, `BloomSwitch`, `GameSession` (frame rate, and unpausing the listener), `SunFlare` |
| `Menu_MenuScroller` (4) | `MenuPanel`: slides in or out, 1/10 of the screen per step, 50 steps per second |
| `UI_Button` (31), `UI_ButtonTrail` (15) | `MenuButton`, `ButtonTrail`, `PointerArea` on each `Clicker` |
| `Menu_ToggleMenu` (8), `Menu_PageScroll`, `Menu_Toggle*`, `Menu_Set*`, `Menu_Change*`, `Menu_QualitySettings`, `Menu_QuitGame`, `SelectMiiAndGo` | One `MenuAction` each, on the object that has the graph now |
| `Menu_InfoBox` (2), `Menu_DisplayName`, `GameVolume`, `SliderZoom`, `Menu_Cursor` (2) | `PagedInfo`, a small label component, `VolumeSlider`, `SliderHandle`, `MenuCursor` |
| `PlayMusicWithLoop` (2), `UI_FadeIn2`, `Menu_PressAnyKey`, `Menu_SkipIntro` | `LoopingMusic`, `ScreenFade`, `TitlePrompt`, `IntroSkip` |
| `CharacterChooser` | `CharacterModel` on the player, reading the character from `GameSession` in `Start`. Sets `Player.Character` directly |

3. The sound helpers (`Play System Sound`/`SystemSound` and `Play 2D Sound`/`2Dsound`) become `UiSound.Play(clip, volume, ignorePause)`, creating a temporary source like `Player.PlaySound` does. Match the prefabs' settings. The `FPS Value` helper isn't needed: `MenuPanel` and the others use unscaled time.

**Until Part 3 is committed:** the outfit label ignores language changes, and Menu doesn't fade in after quitting the island. The two pause buttons that use `Menu_ToggleMenu` keep their graph until Part 3.

**Test:** Edit Mode tests for `GameSettings` (defaults, saving, languages), panel and button motion, and music looping. Play Mode tests: a language change updates visible text; settings survive a scene reload; the chosen character appears on the island. Compare all screenshots and timelines with Part 0.

## Part 3: Pause menu, cameras, HUD
| Graphs | Replacement |
|---|---|
| `TogglePause`, `Pause_Unpause`, `Pause_QuitGame`, `UI_FadeIn` (2) | `PauseMenu`, two `MenuAction`s, `ScreenFade`. Pausing is allowed once the fade ends. 0.3 s before pausing again |
| `Pause_MenuScroller` (2), `Pause_ButtonV2` (5), `Pause_ButtonTrail` (36) | Reuse `MenuPanel`, `MenuButton`, `ButtonTrail` at 60 steps per second, unscaled |
| `Pause_QuickTravelV2` (32) | `TravelPoint`: pulsing dot. Closes the menu after 0.6 s, then teleports |
| `Pause_ToggleOutfit`, `Dresser` (8) | A `MenuAction` and `Outfit`. The change is applied, with its sound, when the menu closes |
| `ThirdPersonCamera`, `FirstPersonCamera`, `MousewheelZoom`, `ZoomSound` | `CameraSwitch` (culling mask 119 in first person, everything in third), `FirstPersonBob`, `OrbitZoom` (absorbs `ThirdPersonZoomCM`), `ZoomSound` |
| `UI_Toggler` | `HudToggle` (F1) |

- Reduce `PlayerGraphBridge` to what the Part 4 graphs still read (`WaterLevel`, `CanJump`, `CanCoastJump`) and the `Jump` event.
- Set gravity on the player's `PlayerSettings` (-20, the current scene value).

**Test:** rewrite the pause and quick travel smoke tests to use `PauseMenu` instead of scene variables. Add tests: outfit change, quit to menu with fade, first person on and off. Check that `timeScale`, `AudioListener.pause` and the cursor are right after each.

## Part 4: Player effects
| Graphs | Replacement |
|---|---|
| `AnimationReceiver` (8) | `CharacterAnimationEvents`: passes `Step`, `Swim` and `Crawl` on as C# events |
| `Footsteps` (1) | `Footsteps`: a table of physics material to clips, below |
| `JumpFallSound` | `LandingSounds`: jump sound, landing smoke or splash, forced footstep on landing |
| `RunningSmoke` (2), `CrawlParticles`, `CrawlSlosh` | `RunParticles` (dry and wet), `SwimParticles` |
| `WaterWake` | `WaterRing` on the player only |
| `Splasher`, `AutoDelete` | `SplashSpawner`; destroy the splash after 4.5 s |
| `Bubbler` (8), `BlinkingEyesPlayer` (8) | `Bubbles`, `Blinking` (no `Ouch` or `Defeat`) |

Footstep table (a random clip from the set):

| Surface | Clips | Surface | Clips |
|---|---|---|---|
| Metal | `Step_C1`-`C8` | Sand | `Step_F1`-`F8` |
| Normal | `Step_A1`-`A8` | Dirt | `Step_M1`-`M4` |
| Grass | `Step_B1`-`B8` | Wood | `Step_L1`-`L6` |
| Roof | `Step_D1`-`D8` | Girder | `Step_J1`-`J3` |
| Water | `Step_E1`-`E6` | Any other | Same set as the last step (starts as Metal) |

- The surface comes from a 1.25 m ray down on layers `Water` and `Solid`. Volume is `clamp(0.15 * (abs(vx) + abs(vz)), 0.2, 1)`, or 1 for a forced step.
- Swimming (water level 2, speed over 1.75): the `Crawl` event plays `SwimFast1`-`2` at 0.7, `Swim` plays `Swim4`-`6` at 0.5.
- Use `TouchSensor` for the water counts where the object's collider allows it, adding an `Exited` event if needed.

**Test:** Edit Mode tests for the surface table and volume. In `PlayerTest.unity`: a step on each material plays the right set, a hard landing plays the effect, a jump plays the sound. Compare the sound log with Part 0.

## Part 5: Remove Visual Scripting
1. Confirm that no scene or prefab has a component from the package, and that no script is missing.
2. Delete:
	- the 78 graph assets, `ApplicationVariables.asset` and `SavedVariables.asset`
	- the `VisualScripting SceneVariables` objects and leftover `Variables` components
	- `2D Sound.prefab`, `3D Sound.prefab`, `System Sound.prefab`
	- `Assets/Wuhu/Graphs/`, `GraphTypeTests`, `ExplorerInput`
	- the legacy scripts only graphs used: `RegisterMouse`, `ThirdPersonZoomCM`, `ScaleLensFlare`
	- this plan's `20261224_replace-visual-scripting/` folder
3. Move the parts of `ExplorerInput` that `PlayerInputReader` uses (`Keys`, `Stick`, `Larger`, dead zone) into it, and keep their tests.
4. Remove `com.unity.visualscripting` from `manifest.json`, and its references from the test asmdefs. In `GameTest`, save and restore the new settings keys, and drop `InvalidCastException` from the known errors if it's gone.
5. Delete the unused PlayerPrefs key `LudiqSavedVariables` when `GameSettings` loads. *If open question 1 is "keep them", import it first.*
6. In `CLAUDE.md`, replace the **Graphs** and **Replacing graphs** rules with: `**No Visual Scripting**: all game logic is C#`.

**Test:** a search for `VisualScripting` finds nothing in `Assets`, `Packages` or `ProjectSettings`. Compare everything with Part 0 once more.

## Part 6: Default quality
Set `Standalone` to `2` (High Fidelity) in `QualitySettings`. Change only that line.

**Test:** in Part 8. The Editor can't show it, because it has its own saved choice.

## Part 7: Pre-baked mesh collision
1. With a throwaway script, collect every mesh used by a `MeshCollider` in the three scenes and all prefabs, with its `Convex` setting.
2. Call `SetPreBakeCollisionMesh` for exactly those combinations (expect about 97), and save.
3. Scan again with Project Auditor. It needs `com.unity.project-auditor-rules`, which is added for the scan and removed afterwards. Turn on `PlayerSettings.bakeCollisionMeshes` as well only if findings remain.

**Test:** `HasPreBakeCollisionMesh` is true for all of them. Record build size and island load time before and after. In the build, the player stands on terrain, buildings, boats and a whale.

## Part 8: Built players
Set the product name to `Wuhu Island Explorer Test` for these builds, so they start as a new player and never touch the user's saved settings. Restore it afterwards, and delete the test copy's registry key.

1. **Mono, development build:** Title to island, walk, swim, pause, quick travel, outfit, F1, change every setting, quit to menu, restart. Check:
	- first start: High Fidelity, and the right language
	- settings are still there after a restart
	- the renderer mix (High Fidelity on Forward+, others on Forward), which the last plan left untested
2. **CoreCLR, development build:** the same route. **This is the point of the whole plan**, so menus, pause and quick travel must work. Set the backend back to Mono and don't commit it.
3. **Mono, release build:** starts and reaches the island.

Test through the runtime Pipeline (see the tooling notes in `Claude-Plans-Impl/20261222_wuhu-mcp-base.md`), and restore everything the builds rewrite.

## Commands
Check for a built-in command first. These only call public methods of the game:

| Command | Why |
|---|---|
| `wuhu.menu list` / `wuhu.menu press --name` | Menus slide and ignore early clicks, which makes simulated pointers unreliable |
| `wuhu.game settings`, with options to change one | Test every option without clicking through pages |
| `wuhu.game status`: add `paused`, `firstPerson`, `character`, `language` | Replaces reading scene variables |

`wuhu.*` commands only work in the Editor. In built players, use `script eval` or simulated input.

## Intended changes
- Saved settings reset once (open question 1).
- New players start in English unless their system is German or French (open question 2), and on High Fidelity.
- Settings are saved when changed, not only on exit.
- Menu animations no longer slow down when the frame rate is below the target.

## Finish
1. Run both test suites, and check the console from Title to island.
2. Write `Claude-Plans-Impl/20261224_replace-visual-scripting.md`.
3. Push, and ask the user to play-test: menus and pause menu feel, footsteps on different surfaces, swimming, both cameras and zoom, sound near water and underwater, cars and whales.

## Risks
| Risk | Handling |
|---|---|
| Timing or feel changes slightly | Part 0 timelines, compared after each part |
| A reference is lost in the migration | The script fails on missing references and checks counts |
| Player prefab overrides are lost | Read them before editing the prefab |
| Tests overwrite the user's settings | Key prefix in tests; save and restore in `GameTest` |
| The game breaks between parts | Tests on every commit. The only known gaps are the two listed in Part 2 |
| Something else also fails on CoreCLR | Record it. Fix it here only if it's small and in our own code |
