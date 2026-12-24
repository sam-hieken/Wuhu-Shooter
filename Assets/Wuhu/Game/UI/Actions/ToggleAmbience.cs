using UnityEngine;

namespace Wuhu
{
    public class ToggleAmbience : SettingAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameObject ambientSound;
#pragma warning restore 0649

        public override void Run()
        {
            bool on = !Settings.Get(Option.Ambience);
            Settings.Set(Option.Ambience, on);
            ambientSound.SetActive(on);
        }

        protected override string Value => Localized.OnOff(Settings.Get(Option.Ambience), Settings.Language);
    }
}
