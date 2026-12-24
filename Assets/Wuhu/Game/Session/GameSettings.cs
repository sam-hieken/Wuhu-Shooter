using System;
using UnityEngine;

namespace Wuhu
{
    public enum Option { Music, Ambience, LocalMusic, Bloom, LensFlare, HeatHaze, Vehicles, Wildlife }

    // The player's choices, saved in PlayerPrefs as soon as they change.
    public class GameSettings
    {
        public const int English = 0, German = 1, French = 2, LanguageCount = 3;

        readonly string prefix;
        readonly SystemLanguage system;

        public event Action Changed;

        // Tests pass their own prefix, so they never touch the real settings.
        public GameSettings(string prefix = "", SystemLanguage system = SystemLanguage.English)
        {
            this.prefix = prefix;
            this.system = system;
            // Where Visual Scripting kept the settings, before they moved to their own keys.
            PlayerPrefs.DeleteKey(prefix + "LudiqSavedVariables");
        }

        public static string LanguageKey => "Language";
        public static string DesiredFpsKey => "DesiredFPS";
        public static string GameVolumeKey => "GameVolume";
        public static string Key(Option option) => "Allow" + option;

        public static int LanguageFor(SystemLanguage system) =>
            system == SystemLanguage.German ? German : system == SystemLanguage.French ? French : English;

        public int Language
        {
            get => PlayerPrefs.GetInt(prefix + LanguageKey, LanguageFor(system));
            set => SetInt(LanguageKey, value);
        }

        public int DesiredFps
        {
            get => PlayerPrefs.GetInt(prefix + DesiredFpsKey, 60);
            set => SetInt(DesiredFpsKey, value);
        }

        public float GameVolume
        {
            get => PlayerPrefs.GetFloat(prefix + GameVolumeKey, 1);
            set
            {
                if (value == GameVolume) return;
                PlayerPrefs.SetFloat(prefix + GameVolumeKey, value);
                Save();
            }
        }

        public bool Get(Option option) => PlayerPrefs.GetInt(prefix + Key(option), 1) != 0;

        public void Set(Option option, bool value) => SetInt(Key(option), value ? 1 : 0);

        void SetInt(string key, int value)
        {
            PlayerPrefs.SetInt(prefix + key, value);
            Save();
        }

        void Save()
        {
            PlayerPrefs.Save();
            Changed?.Invoke();
        }
    }
}
