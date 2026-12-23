using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    public class PlayerInputReader
    {
        readonly SmoothedAxis horizontal = new SmoothedAxis();
        readonly SmoothedAxis vertical = new SmoothedAxis();

        // deltaTime advances the keyboard smoothing.
        public MoveInput Read(float deltaTime)
        {
            var keys = ExplorerInput.Keys();
            var stick = ExplorerInput.Stick();
            horizontal.Update(keys.x, deltaTime);
            vertical.Update(keys.y, deltaTime);
            return new MoveInput
            {
                Move = new Vector2(ExplorerInput.Larger(horizontal.Value, stick.x), ExplorerInput.Larger(vertical.Value, stick.y)),
                Run = IsPressed("Run"),
                Jump = IsPressed("Jump"),
                Dive = IsPressed("Fire1"),
            };
        }

        static bool IsPressed(string action) => InputSystem.actions.FindAction("Explorer/" + action, true).IsPressed();
    }
}
