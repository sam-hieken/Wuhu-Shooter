using UnityEngine;

namespace Wuhu
{
    // Which set of step sounds fits the ground, and how loud.
    public class StepSurface
    {
        int land;

        // hit is the surface's place in the list of sets, or -1 for a surface without its own.
        // Those sound like the last surface on land that had one.
        public int Pick(int hit, int water)
        {
            if (hit == water) return water;
            if (hit >= 0) land = hit;
            return land;
        }

        public static float Volume(Vector3 velocity) =>
            Mathf.Clamp(0.15f * (Mathf.Abs(velocity.x) + Mathf.Abs(velocity.z)), 0.2f, 1);
    }
}
