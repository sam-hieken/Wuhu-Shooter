using System.Threading.Tasks;
using Unity.Pipeline.Commands;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.LowLevel;
using UnityEngine.SceneManagement;

namespace Wuhu.Commands
{
    static class GameCommands
    {
        const string Group = "wuhu.game";
        const double TimeoutSeconds = 2;

        [CliGroupCommand(Group, "Game state: scene, playing, player position, move input", Effect = CommandEffect.ReadOnly)]
        internal static async Task<ExitCode> Status(CommandContext cmd)
        {
            var move = await ReadMove(cmd);
            var player = GameObject.FindWithTag("Player");
            cmd.Result.Write(new
            {
                scene = SceneManager.GetActiveScene().name,
                playing = Application.isPlaying,
                player = player ? Array(player.transform.position) : null,
                move = move.HasValue ? new[] { move.Value.x, move.Value.y } : null,
            });
            return ExitCode.Success;
        }

        // The Input System keeps separate state for the Editor and the game, and commands run on the
        // Editor's side, so read during the game's next input update. Null if the game isn't updating.
        static async Task<Vector2?> ReadMove(CommandContext cmd)
        {
            var action = InputSystem.actions.FindAction("Explorer/Move", true);
            if (!Application.isPlaying) return action.ReadValue<Vector2>();

            Vector2? value = null;
            void Read()
            {
                if (InputState.currentUpdateType == InputUpdateType.Dynamic) value = action.ReadValue<Vector2>();
            }

            var start = Time.realtimeSinceStartupAsDouble;
            InputSystem.onAfterUpdate += Read;
            try
            {
                while (value == null && Time.realtimeSinceStartupAsDouble - start < TimeoutSeconds)
                {
                    await Task.Yield();
                    cmd.CancellationToken.ThrowIfCancellationRequested();
                }
            }
            finally
            {
                InputSystem.onAfterUpdate -= Read;
            }
            return value;
        }

        static float[] Array(Vector3 v) => new[] { v.x, v.y, v.z };
    }
}
