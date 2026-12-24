using UnityEngine;

namespace Wuhu
{
    public class ToggleOption : SettingAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] Option option;
#pragma warning restore 0649

        public override void Run() => Settings.Set(option, !Settings.Get(option));

        protected override string Value => Localized.OnOff(Settings.Get(option), Settings.Language);
    }
}
