using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.Controls;

namespace Wuhu
{
    public class PlayerInputReader
    {
        const float StickDeadZone = 0.19f;

        readonly SmoothedAxis horizontal = new SmoothedAxis();
        readonly SmoothedAxis vertical = new SmoothedAxis();

        // deltaTime advances the keyboard smoothing.
        public MoveInput Read(float deltaTime)
        {
            var keys = Keys();
            var stick = Stick();
            horizontal.Update(keys.x, deltaTime);
            vertical.Update(keys.y, deltaTime);
            return new MoveInput
            {
                Move = new Vector2(Larger(horizontal.Value, stick.x), Larger(vertical.Value, stick.y)),
                Run = IsPressed("Run"),
                Jump = IsPressed("Jump"),
                Dive = IsPressed("Fire1"),
            };
        }

        // The held direction without the keyboard smoothing.
        public static Vector2 RawDirection()
        {
            var keys = Keys();
            var stick = Stick();
            return new Vector2(Larger(keys.x, stick.x), Larger(keys.y, stick.y));
        }

        static InputAction Find(string name) => InputSystem.actions.FindAction("Explorer/" + name, true);

        static bool IsPressed(string action) => Find(action).IsPressed();

        static float Larger(float a, float b) => Mathf.Abs(b) > Mathf.Abs(a) ? b : a;

        internal static float ApplyDeadZone(float value) => Mathf.Abs(value) < StickDeadZone ? 0 : value;

        // The Move action's gamepad stick: unsmoothed, with a per-axis dead zone.
        static Vector2 Stick()
        {
            var result = Vector2.zero;
            foreach (var control in Find("Move").controls)
            {
                if (!(control is Vector2Control stick)) continue;
                var raw = stick.ReadUnprocessedValue();
                result.x = Larger(result.x, ApplyDeadZone(raw.x));
                result.y = Larger(result.y, ApplyDeadZone(raw.y));
            }
            return result;
        }

        // The -1/0/1 direction of the keys bound to Move.
        static Vector2 Keys()
        {
            bool up = false, down = false, left = false, right = false;
            var move = Find("Move");
            foreach (var control in move.controls)
            {
                if (!(control is ButtonControl key) || !key.isPressed) continue;
                var index = move.GetBindingIndexForControl(control);
                if (index < 0) continue;
                switch (move.bindings[index].name)
                {
                    case "up": up = true; break;
                    case "down": down = true; break;
                    case "left": left = true; break;
                    case "right": right = true; break;
                }
            }
            return new Vector2((right ? 1 : 0) - (left ? 1 : 0), (up ? 1 : 0) - (down ? 1 : 0));
        }
    }
}
