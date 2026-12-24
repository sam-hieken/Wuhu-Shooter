using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // A puff at each step while sprinting: dust on dry ground, spray in shallow water.
    [RequireComponent(typeof(TouchSensor), typeof(ParticleSystem))]
    public class RunParticles : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Player player;
        [SerializeField] CharacterModel model;
        [SerializeField] bool forWater;
#pragma warning restore 0649

        void OnEnable() => model.Step += Puff;

        void OnDisable() => model.Step -= Puff;

        void Puff()
        {
            if (GetComponent<TouchSensor>().Touching != forWater) return;
            var direction = PlayerInputReader.RawDirection();
            var velocity = player.Velocity;
            if (InputSystem.actions.FindAction("Explorer/Run", true).IsPressed()
                && Mathf.Abs(direction.x) + Mathf.Abs(direction.y) >= 0.5f
                && player.NearGround && player.WaterLevel < 1
                && Mathf.Abs(velocity.x) + Mathf.Abs(velocity.z) > 5.5f)
                GetComponent<ParticleSystem>().Emit(1);
        }
    }
}
