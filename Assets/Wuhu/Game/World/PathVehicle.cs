using UnityEngine;

namespace Wuhu
{
    // A car or ship on a path, which slows down and speeds up in SpeedZones.
    [RequireComponent(typeof(FollowPath))]
    public class PathVehicle : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] float slowSpeed;
        [SerializeField] float fastSpeed;
        [Tooltip("Seconds to change between the speeds")]
        [SerializeField] float duration = 1;
        [SerializeField] AudioSource engine;
#pragma warning restore 0649

        FollowPath path;
        SpeedRamp ramp;

        void Awake()
        {
            path = GetComponent<FollowPath>();
            ramp = new SpeedRamp(slowSpeed, fastSpeed, duration);
        }

        public void ChangeSpeed(bool faster) => ramp.Start(faster);

        void Update()
        {
            if (!ramp.Tick(Time.deltaTime)) return;
            path.speed = ramp.Speed;
            engine.pitch = ramp.Pitch;
        }
    }
}
