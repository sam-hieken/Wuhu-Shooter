using UnityEngine;

namespace Wuhu
{
    // Goes with the camera, and tells the sources around it when they come into range.
    [RequireComponent(typeof(Collider))]
    public class AudibleRangeListener : MonoBehaviour
    {
        void OnTriggerEnter(Collider other) => Set(other, true);

        void OnTriggerExit(Collider other) => Set(other, false);

        static void Set(Collider other, bool audible)
        {
            if (other.CompareTag("Audio") && other.TryGetComponent(out AudibleRange range)) range.SetAudible(audible);
        }
    }
}
