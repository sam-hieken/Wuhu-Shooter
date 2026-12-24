using UnityEngine;

namespace Wuhu
{
    // Switches the sound source off while the listener is too far away to hear it.
    [RequireComponent(typeof(AudioSource), typeof(SphereCollider))]
    public class AudibleRange : MonoBehaviour
    {
        [Tooltip("Leave the source on until the listener has come and gone")]
        [SerializeField] bool playAnyway;

        void Start()
        {
            var source = GetComponent<AudioSource>();
            GetComponent<SphereCollider>().radius = source.maxDistance + 1;
            if (!playAnyway) source.enabled = false;
        }

        public void SetAudible(bool audible) => GetComponent<AudioSource>().enabled = audible;
    }
}
