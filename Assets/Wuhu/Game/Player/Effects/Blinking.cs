using System.Collections;
using UnityEngine;

namespace Wuhu
{
    // Closes the eyes now and then by swapping the face's material.
    [RequireComponent(typeof(SkinnedMeshRenderer))]
    public class Blinking : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Material openEyes, closedEyes;
        [Tooltip("Shortest and longest, in seconds")]
        [SerializeField] Vector2 openTimes, closedTimes;
#pragma warning restore 0649

        void OnEnable() => StartCoroutine(Blink());

        IEnumerator Blink()
        {
            var face = GetComponent<SkinnedMeshRenderer>();
            while (true)
            {
                yield return new WaitForSeconds(Random.Range(openTimes.x, openTimes.y));
                face.sharedMaterial = closedEyes;
                yield return new WaitForSeconds(Random.Range(closedTimes.x, closedTimes.y));
                face.sharedMaterial = openEyes;
            }
        }
    }
}
