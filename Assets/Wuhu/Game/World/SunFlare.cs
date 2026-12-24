using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.Rendering;

namespace Wuhu
{
    // Keeps the sun around the camera, and hides its lens flare behind things.
    public class SunFlare : MonoBehaviour
    {
        const int ViewBlockers = 213;
        const float ZoomedScale = 4;

#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
        [SerializeField] LensFlareComponentSRP flare;
        [Tooltip("Looks towards the sun, as far as the offset object")]
        [SerializeField] Transform checker;
        [SerializeField] Transform offset;
#pragma warning restore 0649

        public bool FirstPerson { get; set; }

        void Start() => flare.gameObject.SetActive(session.Settings.Get(Option.LensFlare));

        void Update()
        {
            if (!session.Settings.Get(Option.LensFlare)) return;
            transform.position = Camera.main.transform.position;
            bool hidden = Physics.Raycast(checker.position, checker.forward,
                Vector3.Distance(checker.position, offset.position), ViewBlockers);
            flare.gameObject.SetActive(!hidden);
            if (Time.timeScale == 0) return;
            bool zoomed = FirstPerson && InputSystem.actions.FindAction("Explorer/Fire3", true).IsPressed();
            flare.scale = zoomed ? ZoomedScale : 1;
        }
    }
}
