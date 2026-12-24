using UnityEngine;

namespace Wuhu
{
    public class ToggleMusic : SettingAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] AudioSource music;
#pragma warning restore 0649

        public override void Run()
        {
            bool on = !Settings.Get(Option.Music);
            Settings.Set(Option.Music, on);
            if (on) music.Play();
            else music.Stop();
        }

        protected override string Value => Localized.OnOff(Settings.Get(Option.Music), Settings.Language);
    }
}
