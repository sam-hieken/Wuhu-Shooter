# Branching
- ALWAYS make your changes on a branch off of `develop` with one of the following prefixes (use your best judgement):
	- `feature/`: For new functionality / features
	- `fix/`: For fixing bugs / unintended functionality
	- `chore/`: All other maintenance / housekeeping tasks
- ALWAYS commit and push your changes on said branch.

# Development Phases

## Research
- **Unless explicitly asked to do research *(e.g. "research issue #...")*, all steps in this phase should be completed as part of Planning**
	- Otherwise, ALWAYS write your research as a markdown file under the `Claude-Research/` directory with the exact same file name / subdirectory structure as the plan file. 
- Involves the following:
	- Researching / analyzing existing code, architectural decisions, previous plans, implementation notes, and research 
	- Identifying potential implementation approaches for planning (not choosing), and their pros / cons
	- Identifying potential risks (potential bugs, new dependencies, backwards compatibility issues with older versions of this fork, etc.)
	- Identifying potential open questions to ask during planning
- For bugs, reproduce the bug described unless the cause is obvious (in which case you should still ask the user if they want you to reproduce it)
	- ... And of course, figure out the root cause of the bug

## Planning
- When asked to create a plan, ALWAYS write it as a markdown file under the `Claude-Plans/` directory.
- Details steps an agent needs to take to implement (AND test) a feature, bug, etc. (should be written so an agent in a fresh session needs no additional context besides the plan).
- File name of plan should be prefixed with the current date in YYYYMMDD format plus an underscore 
- Includes research if it wasn't done in a separate phase (see above)
- Include open questions section in plan if something is not clarified
	- Don't ask what you can find out yourself: check code or test it while planning, or make it a plan step. Open questions should generally be for the user's preferences, scope and priorities.

## Implementing Plans
- When asked to implement a plan...
	- ALWAYS test what you can - you have access to the unity MCP + CLI
- Create a markdown file under `Claude-Plans-Impl/` with the exact same file name / subdirectory structure documenting the following (if any):
	- Issues that come up during implementation
	- Changes the user requests during implementation of a plan
- Re-read impl notes before finishing to confirm every tooling gap, workaround, and untested case mentioned in your final message is in it.

# Other Tooling
- **Decompiling**: `ilspycmd` available for C# decompiling