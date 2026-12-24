using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // Hides and shows the HUD.
    public class HudToggle : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PauseMenu pauseMenu;
        [SerializeField] GameObject hud;
        [SerializeField] AudioClip sound;
#pragma warning restore 0649
        [SerializeField] Key key = Key.F1;

        void Update()
        {
            if (pauseMenu.Paused || Keyboard.current == null || !Keyboard.current[key].wasPressedThisFrame) return;
            hud.SetActive(!hud.activeSelf);
            UiSound.Play(sound);
        }
    }
}
