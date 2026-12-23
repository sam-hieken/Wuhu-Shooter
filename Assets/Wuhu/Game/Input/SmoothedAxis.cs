using UnityEngine;

namespace Wuhu
{
    // A keyboard axis as the old Input Manager computed it: ramps towards the keys at
    // RatePerSecond, and jumps to zero first when the direction is reversed.
    class SmoothedAxis
    {
        public const float RatePerSecond = 3f;
        const float Dead = 0.001f;

        public float Value { get; private set; }

        // target is -1, 0 or 1. Call once per step.
        public void Update(float target, float deltaTime)
        {
            float value = Value;
            if (target * value < 0) value = 0;
            value = Mathf.MoveTowards(value, target, RatePerSecond * deltaTime);
            Value = target == 0 && Mathf.Abs(value) < Dead ? 0 : value;
        }
    }
}
