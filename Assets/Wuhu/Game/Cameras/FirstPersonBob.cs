using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // The first person view's height: lower while crouching, and bobbing while walking.
    public class FirstPersonBob : MonoBehaviour
    {
        const float EyeHeight = 1.24f, Lowest = 0.5f, CrouchStep = 0.05f, BobStep = 0.2f, Bob = 0.03f;

#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Player player;
#pragma warning restore 0649

        float crouch = 1, phase;

        void FixedUpdate()
        {
            bool onLand = player.Grounded && player.WaterLevel < 2;
            bool crouching = onLand && InputSystem.actions.FindAction("Explorer/Fire1", true).IsPressed()
                && !InputSystem.actions.FindAction("Explorer/Run", true).IsPressed();
            crouch = Mathf.Clamp(crouch + (crouching ? -CrouchStep : CrouchStep), Lowest, 1);

            var velocity = player.Velocity;
            float bob = onLand ? Bob * Mathf.Clamp(Mathf.Abs(velocity.x) + Mathf.Abs(velocity.z), 0, 5) : 0;
            transform.localPosition = new Vector3(0, EyeHeight * crouch + Mathf.Sin(phase) * bob, 0);
            phase += BobStep;
        }
    }
}
