using UnityEngine;

namespace Wuhu
{
    public class ChangeQuality : SettingAction
    {
#pragma warning disable 0649 // Set on the scene object
        [Tooltip("The quality levels' names, per language")]
        [SerializeField] string[] english, german, french;
#pragma warning restore 0649

        // Unity saves the level itself.
        public override void Run()
        {
            int level = QualitySettings.GetQualityLevel();
            QualitySettings.SetQualityLevel(level == english.Length - 1 ? 0 : level + 1);
            Refresh();
        }

        protected override string Value
        {
            get
            {
                int language = Settings.Language;
                var names = language == GameSettings.German ? german : language == GameSettings.French ? french : english;
                return names[QualitySettings.GetQualityLevel()];
            }
        }
    }
}
