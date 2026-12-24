using UnityEngine;

namespace Wuhu
{
    // Tells vehicles that pass to speed up or slow down.
    [RequireComponent(typeof(Collider))]
    public class SpeedZone : MonoBehaviour
    {
        [SerializeField] bool faster;

        void OnTriggerEnter(Collider other)
        {
            if (other.CompareTag("Car") && other.TryGetComponent(out PathVehicle vehicle)) vehicle.ChangeSpeed(faster);
        }
    }
}
