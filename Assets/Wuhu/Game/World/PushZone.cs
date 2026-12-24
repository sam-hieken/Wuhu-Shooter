using UnityEngine;

namespace Wuhu
{
    // Pushes the player every physics step while they are inside: wind, currents, and the tops of
    // moving things.
    [RequireComponent(typeof(Collider))]
    public class PushZone : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [Tooltip("How far to move each physics step")]
        [SerializeField] Vector3 force;
        [Tooltip("Only push a player who is deep enough to swim")]
        [SerializeField] bool onlyInWater;
#pragma warning restore 0649

        void OnTriggerStay(Collider other)
        {
            if (!other.CompareTag("Player")) return;
            if (onlyInWater && other.GetComponent<Player>().WaterLevel < 2) return;
            other.GetComponent<CharacterController>().Move(force);
        }
    }
}
