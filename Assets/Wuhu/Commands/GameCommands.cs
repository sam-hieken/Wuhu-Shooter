using System.Globalization;
using System.Linq;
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

        [CliGroupCommand(Group, "Game state: scene, playing, player position, move input, paused, first person, character, language", Effect = CommandEffect.ReadOnly)]
        internal static async Task<ExitCode> Status(CommandContext cmd)
        {
            var move = await ReadMove(cmd);
            var player = GameObject.FindWithTag("Player");
            var pause = Object.FindAnyObjectByType<PauseMenu>();
            var cameras = Object.FindAnyObjectByType<CameraSwitch>();
            var character = player && player.TryGetComponent(out Player component) ? component.Character : null;
            var session = Object.FindAnyObjectByType<GameSession>();
            cmd.Result.Write(new
            {
                scene = SceneManager.GetActiveScene().name,
                playing = Application.isPlaying,
                player = player ? Array(player.transform.position) : null,
                move = move.HasValue ? new[] { move.Value.x, move.Value.y } : null,
                paused = pause ? pause.Paused : (bool?)null,
                firstPerson = cameras ? cameras.FirstPerson : (bool?)null,
                character = character ? character.name : null,
                language = session ? session.Settings.Language : (int?)null,
            });
            return ExitCode.Success;
        }

        [CliGroupCommand(Group, "Settings: all of them, or change one by name and value. Some take effect on the next scene load.", Effect = CommandEffect.Additive)]
        internal static ExitCode Settings(CommandContext cmd,
            [CliArg("name", "Language, DesiredFPS, GameVolume or an option such as Bloom or Vehicles")] string name = "",
            [CliArg("value", "Language: 0 English, 1 German, 2 French. Options: true or false")] string value = "")
        {
            var session = Object.FindAnyObjectByType<GameSession>();
            if (!session)
            {
                cmd.Log.Error("Needs a scene with a GameSession.");
                return ExitCode.Failed;
            }

            var settings = session.Settings;
            if (!string.IsNullOrEmpty(name))
            {
                var invariant = CultureInfo.InvariantCulture;
                if (name == GameSettings.LanguageKey && int.TryParse(value, out var language) && language >= 0 && language < GameSettings.LanguageCount)
                    settings.Language = language;
                else if (name == GameSettings.DesiredFpsKey && int.TryParse(value, out var fps) && fps > 0)
                    settings.DesiredFps = fps;
                else if (name == GameSettings.GameVolumeKey && float.TryParse(value, NumberStyles.Float, invariant, out var volume) && volume >= 0 && volume <= 1)
                    settings.GameVolume = volume;
                else if (System.Enum.TryParse(name, out Option option) && System.Enum.IsDefined(typeof(Option), option) && bool.TryParse(value, out var on))
                    settings.Set(option, on);
                else
                {
                    cmd.Log.Error($"Can't set {name} to '{value}'.");
                    return ExitCode.Failed;
                }
                if (Application.isPlaying) session.Apply();
            }

            cmd.Result.Write(new
            {
                language = settings.Language,
                desiredFps = settings.DesiredFps,
                gameVolume = settings.GameVolume,
                options = System.Enum.GetValues(typeof(Option)).Cast<Option>().ToDictionary(o => o.ToString(), settings.Get),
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
