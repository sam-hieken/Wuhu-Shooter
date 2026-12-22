# Plan: Wuhu MCP base (no tools yet, disabled)

## Goal
Set up the skeleton of a custom MCP server for this game, modelled on the Unturned MCP: a Python stdio server, a C# bridge inside the Unity Editor, tests, and docs. When this is done:
- It advertises **zero tools**. Tools get added later, when real feature work shows what is missing.
- It is **off by default on both sides**: Claude Code does not start the server, and the Editor opens no socket.
- Adding the first tool means one table row, one C# handler, one help page and one test, with no plumbing work.

**Not in scope:** game tools, gameplay or FPS work, dev-build (player) support, Unity CLI upgrade.

## Background
- The game is currently a singleplayer map explorer. The user wants to turn it into a fast-paced first person shooter with different objectives. That work hasn't started, so nobody knows yet which tools are worth having.
- Reference implementation: `C:\Users\HamDogz\Desktop\Crap\Code\Unturned` (read only, don't change it). Start with `Tools/unturned-mcp/README.md`, then the files in "What to port". Its plans and impl notes hold the history; the lessons that matter here are summarised below.

## Research

### This project (checked live in the Editor, 2026-12-22)
| Fact | Consequence |
|---|---|
| Unity 6000.6.8f1, same as Unturned. Mono, URP | Unturned's bridge lifecycle code applies as is |
| No asmdefs. All game C# is in `Assembly-CSharp`; there is no `Assets/Editor/` | Bridge goes in `Assets/Editor/`, compiles to `Assembly-CSharp-Editor`, and can see all public game types |
| `Newtonsoft.Json` 13 is loaded and referenced by `Assembly-CSharp`, but only transitively through `com.unity.pipeline` | Declare `com.unity.nuget.newtonsoft-json` directly |
| Scenes: `Title` -> `Menu` -> `Wuhu Island`. `SceneManager.LoadScene("Wuhu Island")` straight from `Title` in Play Mode works | No menu automation needed to reach the island |
| The player is a `CharacterController` driven by **Visual Scripting graphs** (`Player`, `CharacterChooser`). The island has 506 `ScriptMachine`s and only 9 kinds of game C# component | Unlike Unturned, there is almost no C# game API for tools to call. Tools will mostly target the new shooter code |
| Legacy Input Manager (`activeInputHandler: 0`), no Input System package | The Pipeline's `runtime simulate_key` / `simulate_pointer` don't work here. Input simulation is a **likely first real tooling gap** |
| `runInBackground` is off. `editor.playmode start` overrides it for the session | Start Play Mode through the CLI/Unity MCP, not the menu, or the game freezes when unfocused |
| Editor unfocused: about 10 ticks/s in Edit Mode; 44 fps on the island in Play Mode (one 8 s sample) | A main-thread bridge call can take ~100 ms in Edit Mode. Answer pings off the main thread |
| Domain reload on entering Play Mode is on | The bridge restarts on every Play Mode entry and must survive that |
| Python is **3.9.13**, without the `mcp` package | Standard library only; no `match`, no `X \| Y` type hints |

### What already exists
The Unity MCP / CLI (`com.unity.pipeline` 1.1.0) already covers play/stop, recompile, console, screenshots, scene and component edits, tests, and arbitrary C# through `script_eval`. **Don't rebuild these.** Several of Unturned's early tools (`ut_session`, `ut_logs`, parts of `ut_shot`) overlap with them.

### Approaches
| Approach | Pros | Cons |
|---|---|---|
| **A. Own Python server + own C# bridge (Unturned's design). Chosen** | What the user asked for. Full control of reply size, tool wording, call logging. Python side hot reloads. Multi-step operations survive domain reloads because they run outside the Editor | More code to own: socket, discovery, reload handling |
| **B. `[CliGroupCommand]` methods in this project, exposed by the existing Unity MCP** | Almost no plumbing; can also run in dev builds | Unity controls schemas, output and grouping. Pipeline jobs don't survive a domain reload. Can't be switched off separately from the Unity MCP |

B is a fair fallback for a one-off command. See open question 1.

### Lessons from Unturned to build in from the start
| Lesson | Source (`Unturned/Claude-Plans-Impl/`) | Rule here |
|---|---|---|
| The client silently resent a "read-only" call after a timeout, and the copy queued behind the first | `20261126_MCP_TOOLING_FIXES_PLAN.md` (B) | Never resend once bytes were sent. Return `ran:"unknown"` |
| Calls over ~100 s broke: Claude Code backgrounds a call at 120 s | same (A) | One call waits 100 s at most, then returns `{job}` |
| Waiting on a job went through the main-thread queue and got `main_thread_busy` or a new job id | same (C) | Answer ping and job waits on the socket thread |
| Keeping dispatch in `server.py` meant an MCP restart for every edit | `20261123_MCP_TOOLING_RELIABILITY_PLAN.md` (#1) | `server.py` holds only the JSON-RPC loop, reload and call log |
| Tools are deferred: only names and server instructions are in every turn. Overly terse definitions caused guessed arguments and requests for tools that already existed | `20261204_MCP_REDUNDANCY_AND_TOKEN_BUDGET_PLAN.md` | Caps: instructions 800 B, tool definition 3,000 B, help page 4,000 B, reply 4,096 B then spill to a file |
| Names decide whether tool search finds a tool | `20261204_MCP_TOOL_SEARCH_OPTIMIZATION_PLAN.md` | Name tools after the domain (`wuhu_weapon`), not the mechanism (`wuhu_query`) |
| Hidden arguments and alias-only ops caused confusion | same | Tests require every accepted argument and op to be in the schema |
| A leaked `LockReloadAssemblies` blocks compiles | `20261123_...` (#2/#4) | No reload lock in the base |

Unturned's own suite has 3 failing tests today (346 run). All three concern the `ut_raider` definition, not the code ported here.

## Design

```
Claude Code --stdio JSON-RPC--> Tools/wuhu-mcp/server.py
                                    | 127.0.0.1 TCP, one JSON object per line,
                                    | port + token from Temp/wuhu-bridge.json
                                    v
                          Assets/Editor/WuhuBridge/ (Editor process)
```

**Names:** MCP server `wuhu`, tool prefix `wuhu_`, C# namespace `WuhuBridge`, project override env var `WUHU_PROJECT`.

### Off switches
| Side | Mechanism | Default |
|---|---|---|
| Claude Code | `.mcp.json` registers `wuhu`; the committed `.claude/settings.json` has `"disabledMcpjsonServers": ["wuhu"]` | Off: never spawned |
| Editor | Menu **Tools > Wuhu Bridge > Enabled**, stored in `EditorPrefs` under a key that includes the project path | Off: no socket, thread, file or per-tick work |

Tested with Claude Code 2.1.356 in a scratch folder: `claude mcp get wuhu` reports `Rejected (see disabledMcpjsonServers in settings)` and the process never starts. The committed disable **also beats** `enabledMcpjsonServers` in `settings.local.json`, so enabling means removing the entry from `.claude/settings.json`.

### Wire protocol
- Request: `{"token","tool","args","timeout_s"}`. Reply: one JSON object plus `"session"` (new id per domain load). A wrong token gets the connection closed with no reply.
- Errors: `{"err":"<code>","hint":"<=200 chars"}`. Codes: `bridge_offline`, `reloading`, `connection_lost` (with `ran: false | "unknown"`), `main_thread_busy` (`ran:false`), `unknown_tool`, `bad_args`, `exception`, `no_such_job`.
- Internal requests, **never advertised as tools**, used by diagnostics and tests:

| Name | Runs on | Purpose |
|---|---|---|
| `_ping` | socket thread | session, play state, compiling, ms since last tick (from a snapshot published each tick) |
| `_echo` | main thread | proves the queue works |
| `_sleep` | main thread, as a job | proves multi-frame jobs work |
| `_wait` | socket thread | waits for a job id |

## Files

### New
| Path | Contents |
|---|---|
| `Tools/wuhu-mcp/server.py` | JSON-RPC loop, hot reload, call log |
| `Tools/wuhu-mcp/bridge_client.py` | Discovery, socket, error classification |
| `Tools/wuhu-mcp/tools.py` | `TOOLS = {}`, schema builder, argument checks, reply shaping, `INSTRUCTIONS` |
| `Tools/wuhu-mcp/dispatch.py` | Check arguments, call the bridge, follow jobs, shape the reply |
| `Tools/wuhu-mcp/diag/probe.py` | Sends `_ping` / `_echo` / `_sleep` / `_wait` from the command line |
| `Tools/wuhu-mcp/help/.gitkeep` | One page per tool, later |
| `Tools/wuhu-mcp/tests/` | `fake_bridge.py`, `test_protocol.py`, `test_client.py`, `test_tools.py`, `test_budget.py` |
| `Tools/wuhu-mcp/README.md` | Architecture, switches, how to enable, how to add a tool, tests |
| `Assets/Editor/WuhuBridge/BridgeHost.cs` | Listener, token, queue, jobs, discovery file |
| `Assets/Editor/WuhuBridge/BridgeLifecycle.cs` | `[InitializeOnLoadMethod]`, menu toggle, reload and quit hooks |
| `Assets/Editor/WuhuBridge/BridgeTools.cs` | Name -> handler dictionary; only the internal requests for now |
| `.mcp.json`, `.claude/settings.json` | Registration, and the disable entry |

Commit the `.meta` files Unity generates for `Assets/Editor/`.

### Changed
| Path | Change |
|---|---|
| `Packages/manifest.json` | Add `"com.unity.nuget.newtonsoft-json": "3.2.2"` (the version already resolved) |
| `.gitignore` | Add `__pycache__/` and `.claude/settings.local.json` if missing. `Temp/` and `Builds/` are already ignored |
| `CLAUDE.md` | The two additions in step 6 |

### What to port from Unturned
| Source | Take | Leave out |
|---|---|---|
| `Tools/unturned-mcp/server.py` | JSON-RPC loop, `_maybe_reload` (compile all modules before reloading any), `_log`, log rotation | LAN/survey imports, targets, scenario fields |
| `bridge_client.py` | `_read_info`, `pid_alive`, `_once`, `_classify_drop`, `wait_for_bridge` | host/joiner targets, the read-only **resend** in `_call` |
| `tools.py` | `_schema_for`, `sig_args`, `describe`, `check_args` (unknown or missing argument returns the op signature), `shape` with spill to `Builds/Bridge/out/` | Every `ut_*` entry, aliases, forwards, routes, profiles |
| `dispatch.py` | `call`, `reply`, `follow` | Everything tool-specific |
| `BridgeHost.cs` | `Start/Stop`, `AcceptLoop`, `Serve`, `Tick`, `Execute`, jobs, `PruneJobs`, `ExceptionHint` | Player role, `start_at`, level-job guard, Unturned types |
| `BridgeHostEditor.cs` | Toggle, `OnBeforeReload` writing `{"reloading":true,"pid"}`, skipping import workers and batch mode, re-attaching `Tick` on Play Mode changes | Reload lock, unhealthy flag, script staleness watcher |
| `tests/test_server.py`, `tests/test_budget.py` | `FakeBridge`, completeness and budget tests | Tool-specific tests |

### Deliberately left out
Add each of these only when the trigger happens.

| Feature | Trigger |
|---|---|
| Dev-build bridge | A bug or measurement that only shows in a built player |
| Reload lock during Play Mode | Script edits wiping a play session more than once |
| Scenario runner (many steps per call) | Repeated fixed call sequences in the call log |
| Usage report script | The server has enough logged calls to be worth analysing |
| Session/compile/log/screenshot tools | The Unity MCP version proves inadequate, with an example written down |

## Steps
Branch: continue on `feature/mcp-base` (this plan is on it). Commit after each step.

1. **Check the start state.** Run `git status`. The Editor's first run on this PC modified `Assets/UniversalRenderPipelineGlobalSettings.asset`, `ProjectSettings/ProjectAuditorSettings.asset` and `ProjectSettings/ShaderGraphSettings.asset`. They are not part of this work: don't commit or revert them. Confirm the Editor with `unity status`.
2. **Python side.** Write `bridge_client.py`, `tools.py`, `dispatch.py`, `server.py` and the tests. Because `TOOLS` is empty, tests that need a tool patch in a sample one (`mock.patch.dict(tools.TOOLS, ...)`). Tests P1-P10.
3. **C# side.** Add the Newtonsoft line to the manifest, then the three C# files. Recompile with `unity recompile`, and check the console for errors. Notes:
   - Bind `IPAddress.Loopback`, port 0. New random token on every start.
   - Unity APIs only on the main thread; socket threads read a published snapshot.
   - Step jobs (`IEnumerator`) once per `EditorApplication.update`. Keep the last 20 finished jobs for 10 minutes. Jobs are lost on a domain reload, and `_wait` then returns `no_such_job`.
   - Delete the discovery file on disable and on `EditorApplication.quitting`, but only if it holds this session's id.
4. **`diag/probe.py`,** then live tests L1-L8.
5. **Registration.** Add `.mcp.json` (`python Tools/wuhu-mcp/server.py`) and `.claude/settings.json` **in the same commit**, so the server is never registered without being disabled. Tests R1-R3.
6. **Docs.** Write the README, and add to `CLAUDE.md`:
   - Under "Implementing Plans", in the list of what impl notes record: `Tooling gaps: what you needed to do or see, the workaround you used, and roughly how many calls it cost. These decide which Wuhu MCP tools get built`
   - Under "Other Tooling": `**Wuhu MCP**: Tools/wuhu-mcp/ (base only, no tools, disabled). See its README before adding a tool`
7. **Finish.** Turn the Editor toggle back off, rerun all Python tests, write `Claude-Plans-Impl/20261222_wuhu-mcp-base.md`, commit and push.

## Tests

### Python (no Unity)
`python -m unittest discover -s Tools/wuhu-mcp/tests`. Uses a fake bridge on a real socket and a temporary project folder.

| # | Test | Expect |
|---|---|---|
| P1 | `initialize`, `ping`, unknown method, malformed JSON, a notification | Correct result; error -32601; error -32700; no reply |
| P2 | `tools/list` | Exactly `[]` |
| P3 | `tools/call` with an unknown name | `unknown_tool`, and the server keeps running |
| P4 | No discovery file, dead pid, closed port | `bridge_offline` with the menu path as hint, in under 1 s |
| P5 | Discovery file says `reloading`, then the bridge returns | Call waits, then succeeds. It fails with `reloading` after the limit |
| P6 | Connection drops after the request was sent | `connection_lost`, `ran:"unknown"`, and the fake bridge received **one** request |
| P7 | Sample tool: missing, unknown and mistyped arguments | `bad_args` with the op signature |
| P8 | Reply over 4,096 bytes | Full reply in `Builds/Bridge/out/`; short reply names the file |
| P9 | Edit a module while running; then introduce a syntax error | Change is picked up and `list_changed` sent if the schema differs; with the syntax error, the old code keeps serving and the reply carries `reload_failed` |
| P10 | Budget and completeness | Pass with zero tools, and fail for a deliberately oversized or undocumented sample tool |

### Live, in the Editor (`probe.py`)
| # | Test | Expect |
|---|---|---|
| L1 | Fresh compile, toggle never touched | No `Temp/wuhu-bridge.json`; probe says `bridge_offline` |
| L2 | Enable, `_ping`, `_echo`, with the Editor unfocused | Both reply. Record the latencies |
| L3 | Wrong token | Connection closed, nothing executed |
| L4 | `_sleep` for longer than `timeout_s`, then `_wait` | Job id first, then the result under the same id |
| L5 | Enter Play Mode, `LoadScene("Wuhu Island")`, `_echo`, exit | Works in each state, and the session id changes after the reload |
| L6 | Recompile while pinging in a loop | Only `reloading` or `connection_lost` during the reload, then recovery without help |
| L7 | Block the main thread for 5 s with `script_eval`, call `_ping` and `_echo timeout_s=1` meanwhile | `_ping` answers at once with the stall time; `_echo` returns `main_thread_busy, ran:false` |
| L8 | Disable | File gone, port closed, and it stays off after a recompile |

Start Play Mode with `unity command editor.playmode start` so it runs unfocused. For L2-L7, set the toggle with `unity command editor invoke_menu --path "Tools/Wuhu Bridge/Enabled"`.

### Registration
| # | Test | Expect |
|---|---|---|
| R1 | `claude mcp get wuhu` in the repo | `Rejected (see disabledMcpjsonServers in settings)` |
| R2 | Start `server.py` with the exact command from `.mcp.json` and send `initialize` + `tools/list` over stdin | Valid replies, empty tool list |
| R3 | Game unaffected: Title -> island in Play Mode with the bridge disabled | No new console errors compared with before the change |

A standalone build isn't needed: everything C# is in an `Editor/` folder, so it can't end up in a player. The manifest change only makes an already resolved package explicit.

## Risks
- **Something else depends on `disabledMcpjsonServers` behaving this way.** It was tested on one Claude Code version. If it changes, the worst case is an approval prompt for a server with zero tools.
- **Editor assembly only.** The bridge can call game code, but game code can't call the bridge. If a tool needs a hook inside the game, expose a public static in the game code, or move the bridge to a runtime folder behind `#if UNITY_EDITOR || DEVELOPMENT_BUILD`, as Unturned does.
- **Unused code goes stale.** Kept small on purpose; the unit tests don't need Unity.

## Later: when to enable it and what to build first
Enable it when impl notes from shooter work show the **same gap at least twice**, or one gap that blocked testing. Then:
1. Remove `wuhu` from `disabledMcpjsonServers`, approve the server in Claude Code, and tick the Editor toggle.
2. Write a short plan for that one tool, following the README's "Add a tool" recipe.

Guesses to check against real notes, not commitments: holding movement/look/fire input (legacy Input Manager, see Research), player state and teleport, weapon and enemy state, objective state.

## Open questions
1. **Own bridge (A) or Unity Pipeline commands (B)?** The plan assumes A, because you asked for an Unturned-style MCP. B is much less code, but you give up control over reply size, hot reload and the separate off switch.
2. **Is the `CLAUDE.md` tooling-gap line OK?** It is how we would find out which tools are worth building. The plan assumes yes.
