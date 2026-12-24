using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // Switches between the third and first person cameras.
    [RequireComponent(typeof(AudioSource))]
    public class CameraSwitch : MonoBehaviour
    {
        const int Everything = -1, FirstPersonLayers = 119;

#pragma warning disable 0649 // Set on the player in the scene
        [SerializeField] GameObject thirdPersonCamera, firstPersonCamera, crosshair;
        [SerializeField] AudioClip firstPersonSound, thirdPersonSound;
        [SerializeField] PauseMenu pauseMenu;
        [SerializeField] SunFlare sun;
#pragma warning restore 0649

        public bool FirstPerson { get; private set; }

        void Update()
        {
            // A scene without the cameras has nothing to switch.
            if (!firstPersonCamera || pauseMenu && pauseMenu.Paused) return;
            if (InputSystem.actions.FindAction("Explorer/Fire2", true).WasPressedThisFrame()) Switch(!FirstPerson);
        }

        void Switch(bool firstPerson)
        {
            FirstPerson = firstPerson;
            firstPersonCamera.SetActive(firstPerson);
            thirdPersonCamera.SetActive(!firstPerson);
            crosshair.SetActive(firstPerson);
            Camera.main.cullingMask = firstPerson ? FirstPersonLayers : Everything;
            if (sun) sun.FirstPerson = firstPerson;
            var source = GetComponent<AudioSource>();
            source.clip = firstPerson ? firstPersonSound : thirdPersonSound;
            source.Play();
        }
    }
}
