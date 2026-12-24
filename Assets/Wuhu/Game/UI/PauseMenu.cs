using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // Pausing, and what takes effect once the game goes on: the outfit and quick travel.
    public class PauseMenu : MonoBehaviour
    {
        const float PauseAgainAfter = 0.3f;

#pragma warning disable 0649 // Set on the scene object
        [SerializeField] Player player;
        [SerializeField] GameObject menu;
        [SerializeField] MenuPanel mainMenu, quickTravelMenu;
        [SerializeField] GameObject clickBlocker;
        [SerializeField] AudioClip openSound;
#pragma warning restore 0649

        bool changeOutfit;
        Vector3? destination;
        float cooldown;

        public bool Paused { get; private set; }
        // Not while the scene is still fading in.
        public bool CanPause { get; private set; }
        public bool Swimwear { get; private set; }
        public bool Teleporting => destination.HasValue;

        public void AllowPausing() => CanPause = true;

        void Update()
        {
            // Game time, so the wait after closing doesn't run while paused.
            cooldown -= Time.deltaTime;
            if (CanPause && !Paused && cooldown <= 0 && InputSystem.actions.FindAction("Explorer/Cancel", true).WasPressedThisFrame())
                Open();
        }

        void Open()
        {
            Paused = player.Paused = true;
            AudioListener.pause = true;
            Time.timeScale = 0;
            UiSound.Play(openSound);
            mainMenu.MoveOffscreen();
            mainMenu.gameObject.SetActive(true);
            mainMenu.SlideIn();
            quickTravelMenu.MoveOffscreen();
            quickTravelMenu.gameObject.SetActive(false);
            menu.SetActive(true);
            Cursor.lockState = CursorLockMode.None;
            changeOutfit = false;
            destination = null;
        }

        public void Resume() => mainMenu.SlideOutThen(Close);

        public void ToggleOutfit()
        {
            Swimwear = !Swimwear;
            changeOutfit = !changeOutfit;
        }

        public void TravelTo(Vector3 to)
        {
            destination = to;
            quickTravelMenu.SlideOutThen(Close);
        }

        void Close()
        {
            Paused = player.Paused = false;
            AudioListener.pause = false;
            Time.timeScale = 1;
            menu.SetActive(false);
            clickBlocker.SetActive(false);
            Cursor.lockState = CursorLockMode.Locked;
            var character = player.Character;
            var outfit = character ? character.GetComponentInChildren<Outfit>() : null;
            if (outfit) outfit.Wear(Swimwear, changeOutfit);
            if (destination.HasValue) player.Teleport(destination.Value);
            destination = null;
            cooldown = PauseAgainAfter;
        }
    }
}
