using UnityEngine;

namespace Wuhu
{
    // Changes a vehicle between its two speeds, and its engine's pitch with it.
    public class SpeedRamp
    {
        public const float SlowPitch = 0.7f, FastPitch = 1f;

        readonly float slow, fast, duration;
        float remaining;
        bool speedingUp, running;

        public SpeedRamp(float slow, float fast, float duration)
        {
            this.slow = slow;
            this.fast = fast;
            this.duration = duration;
        }

        public float Speed { get; private set; }
        public float Pitch { get; private set; }

        // Asking again while already changing that way does nothing.
        public void Start(bool faster)
        {
            if (running && speedingUp == faster) return;
            speedingUp = faster;
            running = true;
            remaining = duration;
        }

        // False if there is nothing to apply.
        public bool Tick(float deltaTime)
        {
            if (!running) return false;
            remaining = Mathf.Max(remaining - deltaTime, 0);
            float left = remaining / duration;
            Speed = speedingUp ? Mathf.Lerp(fast, slow, left) : Mathf.Lerp(slow, fast, left);
            Pitch = speedingUp ? Mathf.Lerp(FastPitch, SlowPitch, left) : Mathf.Lerp(SlowPitch, FastPitch, left);
            running = remaining > 0;
            return true;
        }
    }
}
