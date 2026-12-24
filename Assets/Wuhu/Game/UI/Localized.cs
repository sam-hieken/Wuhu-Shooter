using System;
using System.Collections.Generic;

namespace Wuhu
{
    // The few texts that code puts together, in the order of GameSettings' languages.
    public static class Localized
    {
        static readonly IReadOnlyList<string> Enabled = Array.AsReadOnly(new[] { "Enabled", "Aktiviert", "Activé" });
        static readonly IReadOnlyList<string> Disabled = Array.AsReadOnly(new[] { "Disabled", "Deaktiviert", "Désactivé" });
        static readonly IReadOnlyList<string> Fullscreen = Array.AsReadOnly(new[] { "Fullscreen", "Vollbild", "Plein écran" });
        static readonly IReadOnlyList<string> Windowed = Array.AsReadOnly(new[] { "Windowed", "Fenstermodus", "Fenêtré" });

        public static string OnOff(bool on, int language) => (on ? Enabled : Disabled)[language];

        public static string DisplayMode(bool fullscreen, int language) => (fullscreen ? Fullscreen : Windowed)[language];
    }
}
