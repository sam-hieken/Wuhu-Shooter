using Unity.Cinemachine;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // The mouse wheel moves the third person camera closer and further away.
    [RequireComponent(typeof(CinemachineOrbitalFollow))]
    public class OrbitZoom : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PauseMenu pauseMenu;
#pragma warning restore 0649
        [SerializeField] float distance = 2, nearest = 1, furthest = 3, step = 0.25f;

        void LateUpdate()
        {
            if (pauseMenu.Paused) return;
            float scroll = InputSystem.actions.FindAction("Explorer/Scroll", true).ReadValue<float>();
            if (scroll == 0) return;
            distance = Mathf.Clamp(distance + (scroll > 0 ? -step : step), nearest, furthest);
            var orbits = GetComponent<CinemachineOrbitalFollow>();
            orbits.Orbits.Top.Height = distance;
            orbits.Orbits.Center.Radius = distance;
            orbits.Orbits.Bottom.Height = -distance;
        }
    }
}
