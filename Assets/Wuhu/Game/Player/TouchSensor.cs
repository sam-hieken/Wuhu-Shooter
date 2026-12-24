using System;
using UnityEngine;

namespace Wuhu
{
    // Counts the colliders with a tag that are touching this one: overlaps if it is a trigger,
    // collisions if it isn't.
    [RequireComponent(typeof(Collider))]
    public class TouchSensor : MonoBehaviour
    {
        [SerializeField] string targetTag = "Water";

        Collider own;
        int count;

        public bool Touching => count > 0;
        public event Action Entered, Exited;

        void Awake() => own = GetComponent<Collider>();

        void OnTriggerEnter(Collider other)
        {
            if (own.isTrigger) Enter(other);
        }

        void OnTriggerExit(Collider other)
        {
            if (own.isTrigger) Exit(other);
        }

        void OnCollisionEnter(Collision collision) => Enter(collision.collider);

        void OnCollisionExit(Collision collision) => Exit(collision.collider);

        void Enter(Collider other)
        {
            if (!other.CompareTag(targetTag)) return;
            count++;
            Entered?.Invoke();
        }

        void Exit(Collider other)
        {
            if (!other.CompareTag(targetTag)) return;
            count--;
            Exited?.Invoke();
        }
    }
}
