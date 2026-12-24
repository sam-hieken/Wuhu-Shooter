using UnityEngine;

namespace Wuhu
{
    public class ChangeLanguage : SettingAction
    {
#pragma warning disable 0649 // Set on the scene object
        [Tooltip("Each language's own name")]
        [SerializeField] string[] names;
#pragma warning restore 0649

        public override void Run() => Settings.Language = (Settings.Language + 1) % GameSettings.LanguageCount;

        protected override string Value => names[Settings.Language];
    }
}
