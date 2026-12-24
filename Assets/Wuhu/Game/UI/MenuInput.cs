using System.Collections.Generic;
using System;
using UnityEngine.InputSystem;

namespace Wuhu
{
    static class MenuInput
    {
        // Everything that gets past the title screen.
        static readonly IReadOnlyList<string> Actions = Array.AsReadOnly(new[]
            { "Run", "Cancel", "Jump", "MouseLeft", "MouseMiddle", "Fire1", "Fire2", "Fire3", "Submit" });

        public static bool AnyPressed()
        {
            foreach (var action in Actions)
                if (InputSystem.actions.FindAction("Explorer/" + action, true).WasPressedThisFrame()) return true;
            return false;
        }
    }
}
