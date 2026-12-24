using UnityEngine;

namespace Wuhu
{
    // The sounds a whale's animations ask for.
    [RequireComponent(typeof(AudioSource))]
    public class WhaleSounds : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] AudioClip gush, splash, flippers, surface, dive;
#pragma warning restore 0649

        // The animation clips call this by name.
        public void TriggerAnimationEvent(AnimationEvent animationEvent) => Play(animationEvent.stringParameter);

        public void Play(string name)
        {
            switch (name)
            {
                case "Gush": Play(gush, 0.5f); break;
                case "Splash": Play(splash, 0.75f); break;
                case "Dive": Play(dive, 0.75f); break;
                case "Flippers": Play(flippers, 0.4f); break;
                case "Surface": Play(surface, 0.75f); break;
            }
        }

        void Play(AudioClip clip, float pitch)
        {
            var source = GetComponent<AudioSource>();
            source.pitch = pitch;
            source.clip = clip;
            source.Play();
        }
    }
}
