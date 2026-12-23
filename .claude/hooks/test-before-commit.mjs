// Claude Code PreToolUse hook: runs the Edit Mode and Play Mode tests before `git commit`.
// Exit code 2 blocks the commit. Any other failure code would let it through, so every error path uses 2.
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

const COMMIT = /\bgit(\.exe)?["']?\s+(?:(?:-[cC]\s+(?:"[^"]*"|'[^']*'|\S+)|--?[\w-]+(?:=\S+)?)\s+)*commit(?![\w-])/;
const MODES = ["EditMode", "PlayMode"];
// Must stay under the hook timeout in settings.json: a hook that times out does not block.
const DEADLINE = Date.now() + 540_000;

function unity(...args) {
    const timeout = DEADLINE - Date.now();
    if (timeout <= 0) throw new Error("Timed out waiting for the tests.");
    return execFileSync("unity", args, { encoding: "utf8", timeout, stdio: ["ignore", "pipe", "pipe"] });
}

const json = (...args) => JSON.parse(unity(...args, "--format", "json"));

const samePath = (a, b) => resolve(a).toLowerCase() === resolve(b).toLowerCase();

async function testInOpenEditor(project, mode) {
    const command = (...args) =>
        json("command", ...args, "--project-path", project, "--result-only");

    // A synchronous run names the tests that failed. Play Mode can only run asynchronously.
    if (mode === "EditMode") {
        const tests = command("test", "run", "--mode", "editor");
        if (!tests.length || tests.some(t => t.status !== "Passed" && t.status !== "Skipped"))
            throw new Error(`${mode} tests did not pass: ${JSON.stringify(tests)}`);
        return `${mode} ${tests.length} run`;
    }

    const started = command("test", "run", "--mode", "playmode", "--async-tests", "true");
    const id = started.operation?.id;
    if (!id) throw new Error(`${mode} tests did not start: ${JSON.stringify(started)}`);

    let run;
    do {
        await new Promise(done => setTimeout(done, 5000));
        try {
            run = command("test", "status", "--id", id, "--detail", "failures");
        } catch (error) {
            // The Pipeline package reports a run with failures as a failed command, without naming the tests.
            error.message = `${mode} tests failed or their status could not be read. ` +
                `Run them in the Test Runner window to see which.\n${error.message}`;
            throw error;
        }
    } while (run.status === "running");

    const { total, passed, failed, inconclusive } = run.summary ?? {};
    if (run.status !== "completed" || !total || failed || inconclusive)
        throw new Error(`${mode} tests did not pass: ${JSON.stringify(run, null, 2)}`);
    return `${mode} ${passed}/${total}`;
}

function testInNewEditor(project, mode) {
    const report = join(tmpdir(), `wuhu-${mode}-results.xml`);
    unity("test", project, "--mode", mode, "--output", report);
    return `${mode} passed`;
}

async function main() {
    const input = JSON.parse(readFileSync(0, "utf8"));
    if (!COMMIT.test(input.tool_input?.command ?? "")) return;

    const project = process.env.CLAUDE_PROJECT_DIR ?? input.cwd;
    const open = json("status").data.instances.some(i => samePath(i.projectPath, project));
    const results = [];

    if (open) {
        // Without this the Editor may test assemblies built before the latest edits.
        const compile = json("recompile", project).data;
        if (compile.failed || compile.compilationFailed)
            throw new Error(`Compile errors: ${JSON.stringify(compile.errors, null, 2)}`);
    }

    for (const mode of MODES)
        results.push(open ? await testInOpenEditor(project, mode) : testInNewEditor(project, mode));

    console.log(JSON.stringify({ systemMessage: `Tests passed before commit: ${results.join(", ")}` }));
}

main().catch(error => {
    const details = [error.message, error.stdout, error.stderr].filter(Boolean).join("\n");
    console.error(`Commit blocked by .claude/hooks/test-before-commit.mjs.\n${details.slice(0, 6000)}`);
    process.exit(2);
});
