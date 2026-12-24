using System.Collections;
using UnityEngine;

namespace Wuhu
{
    // Plays a random clip, again after each random wait.
    [RequireComponent(typeof(AudioSource))]
    public class AmbientSound : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] AudioClip[] sounds;
        [Tooltip("The shortest and longest wait, in seconds")]
        [SerializeField] Vector2 times;
#pragma warning restore 0649

        void OnEnable() => StartCoroutine(Play());

        IEnumerator Play()
        {
            var source = GetComponent<AudioSource>();
            while (true)
            {
                yield return new WaitForSeconds(Random.Range(times.x, times.y));
                source.clip = sounds[Random.Range(0, sounds.Length)];
                if (source.isActiveAndEnabled) source.Play(); // Off while out of range
            }
        }
    }
}
