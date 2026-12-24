using System.Linq;
using Unity.Pipeline.Commands;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu.Commands
{
    // Menu buttons, found and pressed without working out where they are on screen.
    static class MenuCommands
    {
        const string Group = "wuhu.menu";

        [CliGroupCommand(Group, "The buttons that can be pressed now. Play Mode only.", Effect = CommandEffect.ReadOnly)]
        internal static ExitCode List(CommandContext cmd)
        {
            if (!Playing(cmd)) return ExitCode.Failed;

            cmd.Result.Write(new { buttons = Buttons().Select(Name).OrderBy(n => n).ToArray() });
            return ExitCode.Success;
        }

        [CliGroupCommand(Group, "Press a button, as a click would. Play Mode only.", Effect = CommandEffect.Additive)]
        internal static ExitCode Press(CommandContext cmd,
            [CliArg("name", "A name from wuhu.menu list, or enough of the end of it to be unique")] string name)
        {
            if (!Playing(cmd)) return ExitCode.Failed;

            var matches = Buttons().Where(b => Name(b) == name || Name(b).EndsWith("/" + name)).ToArray();
            if (matches.Length != 1)
            {
                cmd.Log.Error($"{matches.Length} buttons match '{name}'. See wuhu.menu list.");
                return ExitCode.Failed;
            }

            var pressed = Name(matches[0]);
            matches[0].onClick.Invoke();
            cmd.Result.Write(new { pressed });
            return ExitCode.Success;
        }

        static bool Playing(CommandContext cmd)
        {
            if (Application.isPlaying) return true;
            cmd.Log.Error("Needs Play Mode.");
            return false;
        }

        static Button[] Buttons() =>
            Object.FindObjectsByType<Button>().Where(b => b.isActiveAndEnabled && b.IsInteractable()).ToArray();

        // The clickable part is usually a child called Clicker, so name a button by its parent.
        static string Name(Button button)
        {
            var at = button.name == "Clicker" && button.transform.parent ? button.transform.parent : button.transform;
            var path = at.name;
            while (at.parent)
            {
                at = at.parent;
                path = at.name + "/" + path;
            }
            return path;
        }
    }
}
