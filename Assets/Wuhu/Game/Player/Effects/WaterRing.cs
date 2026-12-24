using System.Collections;
using UnityEngine;

namespace Wuhu
{
    // Rings on the water around a swimmer, more often while moving.
    [RequireComponent(typeof(ParticleSystem))]
    public class WaterRing : MonoBehaviour
    {
        const float Reach = 1.25f;
        const int WaterLayer = 1 << 4;

#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Player player;
#pragma warning restore 0649

        void OnEnable() => StartCoroutine(Ring());

        IEnumerator Ring()
        {
            // The player's parts are all set up by the first frame.
            yield return null;
            while (true)
            {
                if (player.WaterLevel == 2 && Physics.Raycast(player.transform.position + Vector3.up * Reach, Vector3.down,
                        out var hit, Reach, WaterLayer, QueryTriggerInteraction.Collide))
                {
                    transform.localPosition = new Vector3(0, Reach - hit.distance, 0);
                    GetComponent<ParticleSystem>().Emit(1);
                }
                var velocity = player.Velocity;
                bool moving = Mathf.Abs(velocity.x) + Mathf.Abs(velocity.z) > 2;
                yield return new WaitForSeconds(moving ? Random.Range(0.1f, 0.3f) : Random.Range(0.9f, 1.3f));
            }
        }
    }
}
