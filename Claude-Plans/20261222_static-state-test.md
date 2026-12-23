# Plan: static state test + CLAUDE.md rule

## Goal
Stop global static state from building up in new game code, before the shooter work starts. Two parts:

1. An Edit Mode test that fails if any `Wuhu.*` assembly has mutable static state.
2. Short `CLAUDE.md` rules, so agents avoid it up front and run the test.

Background: `Claude-Research/20261222_automated-testing-readiness.md`, sections 3 and 6.

**Not in scope:** the new C# player (decided, gets its own plan), Play Mode tests, CI (later), changing `ExplorerInput` or the old graphs.

**This is about state, not the `static` keyword.** Static utility methods, constants and extension methods are fine and encouraged where they fit. The problem is global data that changes while the game runs.

## User decisions
1. The shooter gets a **new C# player**, because it is easier to test. The user will play-test the feel.
2. The static state test is wanted, along with a concise `CLAUDE.md` rule in the file's existing style.
3. CI (GitHub Actions) comes later. Until then, agents run the tests.
4. Statics are not banned. Small utility methods and constants are good uses; too much static **state** is the problem.

## What the test does
It looks through every type in the loaded `Wuhu.*` assemblies (except `*.Tests`) and compares the mutable static fields it finds with a list of allowed ones.

| Code | Result |
|---|---|
| `public static Weapon Instance;`, `static Weapon Current { get; set; }` | Fails |
| `static event Action Died;` | Fails |
| `static int count;` | Fails |
| `static readonly List<int> list` (or an array) | Fails: the contents can still change. Declare it as `IReadOnlyList<int>` if it's a constant |
| `const float Speed = 2f;` | Allowed |
| `static readonly` number, struct (`Vector3`) or string | Allowed |
| `static readonly IReadOnlyList<int> Table` (or another `IReadOnly...` interface) | Allowed: a constant table |
| Static classes and methods, lambdas, iterators | Allowed: they store nothing |

- **New assemblies** are covered automatically if their name starts with `Wuhu.`.
- **Exceptions** are listed in the test, each group with a reason. The lists must match exactly, so an exception that is no longer needed also fails the test and gets removed.

**Already checked (2026-12-22):** this detection logic was run in the Editor through `script eval`. It caught all seven bad sample fields, flagged none of the good ones, and found only `ExplorerInput.horizontal` and `ExplorerInput.vertical` in the project. The `IReadOnly...` rule was added afterwards and checked the same way with ten sample members. The NUnit test itself hasn't been compiled or run.

**What it can't catch:**
- Subscribing to someone else's static event, as `ExplorerInput` does with `InputSystem.onAfterUpdate`
- Engine globals such as `Time.timeScale`
- A singleton stored somewhere other than a static field, such as a persistent GameObject

## Files

| Path | Change |
|---|---|
| `Assets/Wuhu/Tests/StaticStateTests.cs` (and its `.meta`) | New |
| `CLAUDE.md` | One line and a short section, see step 3 |

```csharp
using System;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using NUnit.Framework;

namespace Wuhu.Tests
{
    // Static state leaks between tests and can't be swapped for a fake, so game code should avoid it.
    // Static methods and constants are fine.
    public class StaticStateTests
    {
        static readonly string[] Allowed =
        {
            // Visual Scripting graphs can only call static methods. Goes away with the last graph.
            "Wuhu.ExplorerInput.horizontal",
            "Wuhu.ExplorerInput.vertical",
        };

        [Test]
        public void NoMutableStaticState()
        {
            const BindingFlags flags = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

            var found = AppDomain.CurrentDomain.GetAssemblies()
                .Where(a => a.GetName().Name.StartsWith("Wuhu.") && !a.GetName().Name.EndsWith(".Tests"))
                .SelectMany(a => a.GetTypes())
                .Where(t => !t.IsDefined(typeof(CompilerGeneratedAttribute), false))
                .SelectMany(t => t.GetFields(flags))
                .Where(IsMutable)
                .Select(f => $"{f.DeclaringType.FullName}.{f.Name}");

            Assert.That(found, Is.EquivalentTo(Allowed),
                "Mutable static state found, or an exception is no longer needed. Use an instance owned by the scene instead.");
        }

        static bool IsMutable(FieldInfo field) =>
            !field.IsLiteral && !(field.IsInitOnly && IsReadOnly(field.FieldType));

        // A readonly List or array can still have its contents changed. Use IReadOnlyList for constant tables.
        static bool IsReadOnly(Type type) =>
            type.IsValueType || type == typeof(string) || (type.IsInterface && type.Name.StartsWith("IReadOnly"));
    }
}
```

## Steps
**Wait for the `20261222_wuhu-mcp-base.md` work to finish first.** It uses the same Editor and also edits `CLAUDE.md`.

1. **Branch:** `chore/static-state-test` off `develop`. `Assets/Wuhu/` only exists on `feature/mcp-base` for now, so if that isn't merged into `develop` yet, branch off `feature/mcp-base` instead. Don't commit unrelated settings files that show as changed.
2. **Test:** add the file above, let Unity create the `.meta`, and run T1-T4.
3. **`CLAUDE.md`:** add exactly these lines. Keep the tabs and CRLF line endings.

	Under `## Implementing Plans`, below "Test what you can":
	```
		- Run the edit mode tests before committing code changes
	```
	New section above `# Other Tooling`:
	```
	# Code Structure
	- **Static state**: Avoid mutable static fields, static events, and singletons in `Assets/Wuhu/` (checked by `StaticStateTests`)
		- Static utility methods and constants are fine
		- Ask the user before adding an exception to the test
	```
4. **Finish:** write `Claude-Plans-Impl/20261222_static-state-test.md` if anything came up, then commit and push.

## Tests
Run with the Unity MCP `test run` (mode `EditMode`) while the Editor is open.

| # | Test | Expect |
|---|---|---|
| T1 | All Edit Mode tests | Pass: the 21 existing cases plus the new one |
| T2 | Temporarily add `public static ExplorerInputProbe Instance;` in a new class in `Assets/Wuhu/Game/` | Fails and names `Wuhu.ExplorerInputProbe.Instance` |
| T3 | Remove the probe, then temporarily add a made-up entry to `Allowed` | Fails and names that entry |
| T4 | Undo both. `git status` and a full test run | No leftovers, all pass |

No play-testing or `wuhu.*` commands are needed.

## Risks
- **False positives:** a harmless static, such as a `static readonly` object that never changes, could fail. Ask the user for an exception.
- **Skipped test run:** without CI, the test only helps if it is run. The `CLAUDE.md` line covers this until CI exists.

No open questions.
