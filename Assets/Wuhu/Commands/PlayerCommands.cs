using Unity.Pipeline.Commands;
using UnityEngine;

namespace Wuhu.Commands
{
    static class PlayerCommands
    {
        const string Group = "wuhu.player";

        [CliGroupCommand(Group, "Player state: mode, position, speed, water level, grounded", Effect = CommandEffect.ReadOnly)]
        internal static ExitCode Status(CommandContext cmd)
        {
            var player = Find(cmd);
            if (!player) return ExitCode.Failed;

            var position = player.transform.position;
            cmd.Result.Write(new
            {
                mode = player.Mode.ToString(),
                position = new[] { position.x, position.y, position.z },
                speed = player.Velocity.magnitude,
                verticalSpeed = player.VerticalSpeed,
                waterLevel = player.WaterLevel,
                grounded = player.Grounded,
            });
            return ExitCode.Success;
        }

        [CliGroupCommand(Group, "Move the player to a position. Play Mode only.", Effect = CommandEffect.Additive)]
        internal static ExitCode Teleport(CommandContext cmd,
            [CliArg("x", "World X")] float x,
            [CliArg("y", "World Y, at the feet")] float y,
            [CliArg("z", "World Z")] float z)
        {
            var player = Find(cmd);
            if (!player) return ExitCode.Failed;

            player.Teleport(new Vector3(x, y, z));
            cmd.Result.Write(new { position = new[] { x, y, z } });
            return ExitCode.Success;
        }

        static Player Find(CommandContext cmd)
        {
            var found = GameObject.FindWithTag("Player");
            var player = found ? found.GetComponent<Player>() : null;
            if (Application.isPlaying && player) return player;
            cmd.Log.Error("Needs Play Mode and a player in the scene.");
            return null;
        }
    }
}
