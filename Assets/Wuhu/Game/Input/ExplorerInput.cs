using System;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.Controls;
using UnityEngine.InputSystem.LowLevel;

namespace Wuhu
{
    // Only for the old Visual Scripting graphs. New code should use InputSystem.actions.
    public static class ExplorerInput
    {
        const string Map = "Explorer/";
        const float StickDeadZone = 0.19f;

        static SmoothedAxis horizontal = new SmoothedAxis();
        static SmoothedAxis vertical = new SmoothedAxis();

        public static float GetAxis(string axisName)
        {
            switch (axisName)
            {
                case "Horizontal": return Larger(horizontal.Value, Stick().x);
                case "Vertical": return Larger(vertical.Value, Stick().y);
                default: throw new ArgumentException($"Input axis {axisName} is not set up");
            }
        }

        public static bool GetButton(string buttonName) => Find(buttonName).IsPressed();

        public static bool GetButtonDown(string buttonName) => Find(buttonName).WasPressedThisFrame();

        public static bool GetButtonUp(string buttonName) => Find(buttonName).WasReleasedThisFrame();

        public static bool GetMouseButton(int button)
        {
            switch (button)
            {
                case 0: return GetButton("MouseLeft");
                case 2: return GetButton("MouseMiddle");
                default: throw new ArgumentException($"Mouse button {button} is not set up");
            }
        }

        public static bool GetKey(KeyCode key) => Control(key)?.isPressed ?? false;

        public static bool GetKeyDown(KeyCode key) => Control(key)?.wasPressedThisFrame ?? false;

        public static bool GetKeyUp(KeyCode key) => Control(key)?.wasReleasedThisFrame ?? false;

        // Only keys that KeyCode and Key name alike (letters, F1-F12, Space...) are supported.
        static KeyControl Control(KeyCode key)
        {
            if (!Enum.TryParse(key.ToString(), out Key result) || result == Key.None)
                throw new ArgumentException($"Key {key} is not supported");
            return Keyboard.current?[result];
        }

        public static Vector2 mouseScrollDelta => new Vector2(0, Find("Scroll").ReadValue<float>());

        static InputAction Find(string name)
        {
            var action = InputSystem.actions.FindAction(Map + name);
            return action ?? throw new ArgumentException($"Input button {name} is not set up");
        }

        static float Larger(float a, float b) => Mathf.Abs(b) > Mathf.Abs(a) ? b : a;

        internal static float ApplyDeadZone(float value) => Mathf.Abs(value) < StickDeadZone ? 0 : value;

        // The Move action's gamepad stick: unsmoothed, with the old per-axis dead zone.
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

        // Don't touch InputSystem any earlier: in a player, the first access initializes it, and before
        // the preloaded actions asset exists that leaves the project-wide actions disabled.
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        static void Initialize()
        {
            horizontal = new SmoothedAxis();
            vertical = new SmoothedAxis();
            InputSystem.onAfterUpdate -= Tick;
            InputSystem.onAfterUpdate += Tick;
        }

        // The old axes advanced every frame, whether or not anything read them.
        static void Tick()
        {
            if (!Application.isPlaying || InputState.currentUpdateType == InputUpdateType.Editor
                || InputSystem.actions == null) return;
            var keys = Keys();
            horizontal.Update(Time.frameCount, keys.x, Time.unscaledDeltaTime);
            vertical.Update(Time.frameCount, keys.y, Time.unscaledDeltaTime);
        }
    }
}
