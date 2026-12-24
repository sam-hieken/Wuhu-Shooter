using UnityEngine;

namespace Wuhu
{
    // Breathes bubbles while the head is under water.
    [RequireComponent(typeof(TouchSensor), typeof(ParticleSystem))]
    public class Bubbles : MonoBehaviour
    {
        void OnEnable()
        {
            var water = GetComponent<TouchSensor>();
            water.Entered += Apply;
            water.Exited += Apply;
        }

        void OnDisable()
        {
            var water = GetComponent<TouchSensor>();
            water.Entered -= Apply;
            water.Exited -= Apply;
        }

        void Apply()
        {
            var bubbles = GetComponent<ParticleSystem>();
            if (GetComponent<TouchSensor>().Touching) bubbles.Play();
            else bubbles.Stop();
        }
    }
}
