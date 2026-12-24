using UnityEngine;

namespace Wuhu
{
    // Goes with the camera: fog and muffled sound while it is under water.
    [RequireComponent(typeof(Collider))]
    public class WaterView : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [Tooltip("Heard only above water")]
        [SerializeField] AudioSource[] aboveWater;
        [Tooltip("Heard only under water")]
        [SerializeField] AudioSource[] underWater;
#pragma warning restore 0649

        int water;

        public bool Submerged => water > 0;

        void Start() => RenderSettings.fog = false;

        void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag("Water")) return;
            water++;
            Apply();
        }

        void OnTriggerExit(Collider other)
        {
            if (!other.CompareTag("Water")) return;
            water--;
            Apply();
        }

        void Apply()
        {
            RenderSettings.fog = Submerged;
            foreach (var source in aboveWater) source.mute = Submerged;
            foreach (var source in underWater) source.mute = !Submerged;
        }
    }
}
