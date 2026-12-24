using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // The trail behind a player swimming fast.
    [RequireComponent(typeof(ParticleSystem))]
    public class SwimParticles : MonoBehaviour
    {
        const float CheckEvery = 0.1f;

#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Player player;
#pragma warning restore 0649

        float next;
        bool emitting;

        void Update()
        {
            next -= Time.deltaTime;
            if (next > 0) return;
            next = CheckEvery;

            var velocity = player.Velocity;
            bool fast = Mathf.Abs(velocity.x) + Mathf.Abs(velocity.z) > 3 && player.WaterLevel == 2
                && !InputSystem.actions.FindAction("Explorer/Fire1", true).IsPressed()
                && InputSystem.actions.FindAction("Explorer/Run", true).IsPressed();
            if (fast == emitting) return;
            emitting = fast;
            if (fast) GetComponent<ParticleSystem>().Play();
            else GetComponent<ParticleSystem>().Stop();
        }
    }
}
