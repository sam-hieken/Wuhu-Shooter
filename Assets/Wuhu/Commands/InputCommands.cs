using System.Threading.Tasks;
using Unity.Pipeline.Commands;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.Controls;

namespace Wuhu.Commands
{
    // Input that the built-in runtime commands can't simulate: mouse movement and the wheel.
    static class InputCommands
    {
        const string Group = "wuhu.input";
        const double TimeoutSeconds = 10;

        [CliGroupCommand(Group, "Move the mouse by a delta in pixels, once per frame. Play Mode only.", Effect = CommandEffect.Additive)]
        internal static Task<ExitCode> Look(CommandContext cmd,
            [CliArg("x", "Pixels right per frame")] float x = 0,
            [CliArg("y", "Pixels up per frame")] float y = 0,
            [CliArg("frames", "How many frames to repeat for")] int frames = 1)
        {
            return Send(cmd, mouse => mouse.delta, new Vector2(x, y), frames);
        }

        [CliGroupCommand(Group, "Turn the mouse wheel, one step per frame. Play Mode only.", Effect = CommandEffect.Additive)]
        internal static Task<ExitCode> Scroll(CommandContext cmd,
            [CliArg("y", "Notches per frame, positive is away from you")] float y = 1,
            [CliArg("frames", "How many frames to repeat for")] int frames = 1)
        {
            return Send(cmd, mouse => mouse.scroll, new Vector2(0, y), frames);
        }

        static async Task<ExitCode> Send(CommandContext cmd, System.Func<Mouse, Vector2Control> control, Vector2 value, int frames)
        {
            if (!Application.isPlaying || Mouse.current == null)
            {
                cmd.Log.Error("Needs Play Mode and a mouse device.");
                return ExitCode.Failed;
            }

            var start = Time.realtimeSinceStartupAsDouble;
            for (var sent = 0; sent < frames; sent++)
            {
                InputSystem.QueueDeltaStateEvent(control(Mouse.current), value);
                var frame = Time.frameCount;
                while (Time.frameCount == frame)
                {
                    if (Time.realtimeSinceStartupAsDouble - start > TimeoutSeconds)
                    {
                        cmd.Log.Error($"Timed out after {sent} frames: is the game running?");
                        return ExitCode.TimedOut;
                    }
                    await Task.Yield();
                    cmd.CancellationToken.ThrowIfCancellationRequested();
                }
            }

            cmd.Result.Write(new { frames });
            return ExitCode.Success;
        }
    }
}
