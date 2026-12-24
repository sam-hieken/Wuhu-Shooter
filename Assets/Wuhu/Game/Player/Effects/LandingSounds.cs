using UnityEngine;

namespace Wuhu
{
    // The sound of jumping, and the thud, dust or splash of landing.
    [RequireComponent(typeof(AudioSource))]
    public class LandingSounds : MonoBehaviour
    {
        const float Pause = 0.2f;

#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Player player;
        [SerializeField] Footsteps footsteps;
        [SerializeField] AudioClip jumpSound;
        [SerializeField] ParticleSystem smoke, splash;
#pragma warning restore 0649

        int water;
        float jumpAgain, landAgain;

        void OnEnable() => player.Jumped += Jumped;

        void OnDisable() => player.Jumped -= Jumped;

        void Jumped()
        {
            if (player.WaterLevel <= 1 && player.NearGround) PlayJump();
        }

        void Update()
        {
            jumpAgain -= Time.deltaTime;
            landAgain -= Time.deltaTime;

            // Jumping out of the water onto a shore.
            var direction = PlayerInputReader.RawDirection();
            if (player.WaterLevel == 2 && player.AtLedge && player.Velocity.y > 6 && direction != Vector2.zero
                && UnityEngine.InputSystem.InputSystem.actions.FindAction("Explorer/Jump", true).IsPressed())
                PlayJump();
        }

        void PlayJump()
        {
            if (jumpAgain > 0) return;
            jumpAgain = Pause;
            var source = GetComponent<AudioSource>();
            source.clip = jumpSound;
            source.volume = 1;
            source.Play();
        }

        // Counted here, because both of this object's colliders report.
        void OnTriggerEnter(Collider other)
        {
            if (other.CompareTag("Water")) water++;
        }

        void OnTriggerExit(Collider other)
        {
            if (other.CompareTag("Water")) water--;
        }

        void OnCollisionEnter(Collision collision)
        {
            if (!collision.collider.CompareTag("Solid")) return;
            float fall = player.Velocity.y;
            if (fall >= -2 || landAgain > 0 || player.WaterLevel >= 2) return;
            if (fall < -6) (water > 0 ? splash : smoke).Play();
            footsteps.Step(true);
            landAgain = Pause;
        }
    }
}
