using UnityEngine;

namespace Wuhu
{
    // The side of the screen a menu panel slides off to, and back in from.
    public enum PanelSide { Left, Right, Bottom, Top }

    // A tenth of the screen per step.
    public static class PanelMotion
    {
        const float Width = 1920, Height = 1080;

        public static Vector2 Offscreen(PanelSide side)
        {
            switch (side)
            {
                case PanelSide.Left: return new Vector2(-Width, 0);
                case PanelSide.Right: return new Vector2(Width, 0);
                case PanelSide.Bottom: return new Vector2(0, -Height);
                default: return new Vector2(0, Height);
            }
        }

        // One step from position towards the screen (in) or away from it. True when it has arrived.
        public static bool Step(ref Vector3 position, PanelSide side, bool movingIn)
        {
            var away = Offscreen(side);
            var target = movingIn ? Vector2.zero : away;
            bool horizontal = away.x != 0;
            float from = horizontal ? position.x : position.y;
            float to = horizontal ? target.x : target.y;
            float next = Mathf.MoveTowards(from, to, (horizontal ? Width : Height) / 10);
            position = horizontal ? new Vector3(next, 0, 0) : new Vector3(0, next, 0);
            return next == to;
        }
    }
}
