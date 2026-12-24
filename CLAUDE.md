# Branching
- Make your changes on a branch off of `develop` with one of the following prefixes (use your best judgement):
	- `feature/`: For new functionality / features
	- `fix/`: For fixing bugs / unintended functionality
	- `chore/`: All other maintenance / housekeeping tasks
- Commit and push your changes on said branch.

# Development Phases

## Research
- **Unless explicitly asked to do research *(e.g. "research issue #...")*, all steps in this phase should be completed as part of Planning**
	- Otherwise, write your research as a markdown file under the `Claude-Research/` directory with the exact same file name / subdirectory structure as the plan file. 
- Involves the following:
	- Researching / analyzing existing code, architectural decisions, previous plans, implementation notes, and research 
	- Identifying potential implementation approaches for planning (not choosing), and their pros / cons
	- Identifying potential risks (potential bugs, new dependencies, backwards compatibility issues with older versions of this fork, etc.)
	- Identifying potential open questions to ask during planning
- For bugs, reproduce the bug described. If the cause is obvious from the code, you can skip this, but say in the research or plan file that you didn't reproduce it
	- ... And of course, figure out the root cause of the bug

## Planning
- When asked to create a plan, write it as a markdown file under the `Claude-Plans/` directory.
- Details steps an agent needs to take to implement (AND test) a feature, bug, etc. (should be written so an agent in a fresh session needs no additional context besides the plan).
- File name of plan should be prefixed with the current date in YYYYMMDD format plus an underscore 
- Includes research if it wasn't done in a separate phase (see above)
- Include open questions section in plan if something is not clarified
	- Don't ask what you can find out yourself: check code or test it while planning, or make it a plan step. Open questions should generally be for the user's preferences, scope and priorities.
- Include how you'll test it without the user, and any `wuhu.*` commands that need to be added for that

## Implementing Plans
- When asked to implement a plan...
	- Test what you can - you have access to the unity MCP + CLI
	- Run the edit mode and play mode tests before committing code changes
	- Only ask the user for play testing, or one-off issues you can't fix (e.g. the editor crashing)
- Create a markdown file under `Claude-Plans-Impl/` with the exact same file name / subdirectory structure documenting the following (if any):
	- Issues that come up during implementation
	- Changes the user requests during implementation of a plan
	- Tooling gaps (what you needed, the workaround, and a proposed fix)
- Re-read impl notes before finishing to confirm every tooling gap, workaround, and untested case mentioned in your final message is in it.

# Code Structure
- **Static state**: No mutable static fields, static events, or singletons (checked by `StaticStateTests`)
	- Static utility methods and constants are fine
- **Game rules**: Put them in plain C# classes, and pass in what they need (input, time, etc.), like `PlayerMotor`
- **Graphs**: New C# code only talks to Visual Scripting through a bridge in `Assets/Wuhu/Graphs/`
- **Replacing graphs**: When a task changes what a graph does, replace that graph with C# instead of editing it

# Other Tooling
- **Test hook**: `.claude/hooks/test-before-commit.mjs` runs the Edit Mode and Play Mode tests before every `git commit`, and blocks the commit if they fail (takes a few minutes)
- **Scene merges**: `.gitattributes` uses Unity's merge tool. Set it up once per clone (update the path after a Unity upgrade):
	```
	git config merge.unityyamlmerge.driver '"C:/Program Files/Unity/Hub/Editor/6000.7.1f1/Editor/Data/Tools/UnityYAMLMerge.exe" merge -h -p --force %O %B %A %A'
	```
- **Decompiling**: `ilspycmd` available for C# decompiling
- **Wuhu commands**: Custom Unity CLI / MCP commands in `Assets/Wuhu/Commands/` (enabled by the `WUHU_COMMANDS` define)
	- Check for a built-in Unity command before adding one
	- No game logic in commands: call the game's public methods, and add one if it's missing
