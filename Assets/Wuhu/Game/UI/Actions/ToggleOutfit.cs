using UnityEngine;

namespace Wuhu
{
    // Picks the outfit that is worn once the game goes on.
    public class ToggleOutfit : SettingAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PauseMenu pauseMenu;
#pragma warning restore 0649

        public override void Run()
        {
            pauseMenu.ToggleOutfit();
            Refresh();
        }

        protected override string Value => Localized.Outfit(pauseMenu.Swimwear, Settings.Language);
    }
}
