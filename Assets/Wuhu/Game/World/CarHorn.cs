using UnityEngine;

namespace Wuhu
{
    // Honks at the player, but not too often.
    [RequireComponent(typeof(AudioSource), typeof(Collider))]
    public class CarHorn : MonoBehaviour
    {
        const float Pause = 5;

        float next;

        void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag("Player") || Time.time < next) return;
            next = Time.time + Pause;
            GetComponent<AudioSource>().Play();
        }
    }
}
