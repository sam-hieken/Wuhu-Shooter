using UnityEngine;

namespace Wuhu
{
    // Turns frame times into whole animation steps at a fixed rate.
    public class StepClock
    {
        const float LongestFrame = 1 / 3f;

        readonly float rate;
        float pending;

        public StepClock(float stepsPerSecond) => rate = stepsPerSecond;

        public int Advance(float deltaTime)
        {
            pending += Mathf.Min(deltaTime, LongestFrame) * rate;
            int steps = (int)pending;
            pending -= steps;
            return steps;
        }
    }
}
