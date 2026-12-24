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

        static readonly IReadOnlyList<string> Swimwear = Array.AsReadOnly(new[] { "Swimwear", "Badebekleidung", "Maillot de bain" });
        static readonly IReadOnlyList<string> Everyday = Array.AsReadOnly(new[] { "Default", "Standard", "Défaut" });

        public static string Outfit(bool swimwear, int language) => (swimwear ? Swimwear : Everyday)[language];

        public static string OnOff(bool on, int language) => (on ? Enabled : Disabled)[language];

        public static string DisplayMode(bool fullscreen, int language) => (fullscreen ? Fullscreen : Windowed)[language];
    }
}
