using UnityEngine;

namespace Wuhu
{
    // A keyboard axis as the old Input Manager computed it: ramps towards the keys at
    // RatePerSecond, and jumps to zero first when the direction is reversed.
    class SmoothedAxis
    {
        public const float RatePerSecond = 3f;
        const float Dead = 0.001f;

        int lastFrame = -1;

        public float Value { get; private set; }

        // target is -1, 0 or 1. Only the first call in a frame counts.
        public void Update(int frame, float target, float deltaTime)
        {
            if (frame == lastFrame) return;
            lastFrame = frame;

            float value = Value;
            if (target * value < 0) value = 0;
            value = Mathf.MoveTowards(value, target, RatePerSecond * deltaTime);
            Value = target == 0 && Mathf.Abs(value) < Dead ? 0 : value;
        }
    }
}
