using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // Plays when the first person view starts zooming in.
    [RequireComponent(typeof(AudioSource))]
    public class ZoomSound : MonoBehaviour
    {
        bool zooming;

        void OnDisable() => zooming = false;

        void Update()
        {
            bool held = InputSystem.actions.FindAction("Explorer/Fire3", true).IsPressed();
            if (!held) zooming = false;
            else if (!zooming && Time.timeScale > 0)
            {
                zooming = true;
                GetComponent<AudioSource>().Play();
            }
        }
    }
}
