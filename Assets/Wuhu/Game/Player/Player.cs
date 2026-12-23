using System;
using UnityEngine;

namespace Wuhu
{
    [RequireComponent(typeof(CharacterController))]
    public class Player : MonoBehaviour
    {
        const float GroundDistance = 0.1f;
        const float LavaLaunchSpeed = 20;
        const float TeleportFaceSeconds = 0.2f;

#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PlayerSettings settings = new PlayerSettings();
        [Tooltip("The camera that movement is relative to")]
        [SerializeField] Transform view;
        [SerializeField] Transform looker;
        [Tooltip("Parent of the character models, turned to face the way the player moves")]
        [SerializeField] Transform characters;
        [SerializeField] LayerMask ground;

        [Header("Sensors")]
        [SerializeField] TouchSensor[] buoys;
        [SerializeField] TouchSensor surfaceFloater;
        [SerializeField] TouchSensor frontChecker;
        [SerializeField] TouchSensor headBumper;

        [Header("Effects")]
        [SerializeField] AudioClip teleportSound;
        [SerializeField] AudioClip lavaSound;
        [SerializeField] ParticleSystem burnSmoke;
#pragma warning restore 0649

        readonly PlayerInputReader input = new PlayerInputReader();
        CharacterController controller;
        PlayerMotor motor;
        float facingTime;

        public PlayerSettings Settings => settings;
        public Animator Character { get; set; }
        public bool Paused { get; set; }

        public MoveMode Mode => motor.Mode;
        public float VerticalSpeed => motor.VerticalSpeed;
        public int WaterLevel { get; private set; }
        public bool NearGround { get; private set; }
        public bool AtLedge { get; private set; }
        public bool Grounded => controller.isGrounded;
        public Vector3 Velocity => controller.velocity;

        // Sensed: the surroundings above were just updated.
        public event Action Sensed, Jumped, Teleported, Burned;

        void Awake()
        {
            controller = GetComponent<CharacterController>();
            motor = new PlayerMotor(settings);
        }

        void OnEnable() => headBumper.Entered += HitCeiling;

        void OnDisable() => headBumper.Entered -= HitCeiling;

        void Start()
        {
            Cursor.lockState = CursorLockMode.Locked;
            Cursor.visible = false;
        }

        public void Teleport(Vector3 position)
        {
            controller.enabled = false;
            transform.position = position;
            motor.Stop();
            controller.enabled = true;
            facingTime = TeleportFaceSeconds;
            PlaySound(teleportSound, position, 0.75f, false);
            Teleported?.Invoke();
        }

        void HitCeiling() => motor.HitCeiling();

        void FixedUpdate()
        {
            if (Paused) return;
            float dt = Time.deltaTime;

            var around = Sense();
            Sensed?.Invoke();

            var move = input.Read(dt);
            var motion = motor.BeforeMove(move, around, view.rotation, dt);
            looker.rotation = motor.Look;
            controller.Move(motion);
            motor.AfterMove(move, around, motion, controller.isGrounded, dt);
            if (motor.Jumped) Jumped?.Invoke();

            Turn(move.Move, dt);
            Animate(PlayerMotor.Amount(move.Move));
        }

        Surroundings Sense()
        {
            // Keep the hit argument: without it, a ray against the island mesh also reports ground
            // that is about a metre away.
            NearGround = Physics.Raycast(transform.position, Vector3.down, out _, GroundDistance, ground);
            int level = 0;
            foreach (var buoy in buoys)
                if (buoy.Touching) level++;
            WaterLevel = level;
            AtLedge = frontChecker.Touching;
            return new Surroundings
            {
                NearGround = NearGround,
                AtSurface = surfaceFloater.Touching,
                AtLedge = AtLedge,
                WaterLevel = WaterLevel,
            };
        }

        void Turn(Vector2 move, float dt)
        {
            // Just after a teleport, face the camera's way; movement input then turns from there.
            if (facingTime > 0)
            {
                characters.rotation = looker.rotation;
                facingTime -= dt;
            }
            if (move == Vector2.zero) return;
            float rate = Mode == MoveMode.Land ? 7.5f : Mode == MoveMode.Swim ? 6 : 5.5f;
            var target = Quaternion.LookRotation(motor.Look * new Vector3(move.x, 0, move.y));
            characters.rotation = Quaternion.Slerp(characters.rotation, target, rate * dt);
        }

        void Animate(float amount)
        {
            if (!Character) return;
            Character.SetBool("Swim", Mode != MoveMode.Land);
            Character.SetBool("Dive", Mode == MoveMode.Dive);
            Character.SetFloat("ForwardBackward", Mathf.Clamp(amount, 0, 0.5f + motor.Run / 2));
            Character.SetFloat("YSpeed", Mathf.Clamp(VerticalSpeed / 4, -1, 1));
            if (Mode != MoveMode.Land) return;
            Character.SetBool("Grounded", controller.isGrounded);
            Character.SetFloat("RawYSpeed", Mathf.Abs(VerticalSpeed));
        }

        void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag("Lava")) return;
            motor.Launch(LavaLaunchSpeed);
            PlaySound(lavaSound, transform.position, 1, true);
            burnSmoke.Play();
            Burned?.Invoke();
        }

        static void PlaySound(AudioClip clip, Vector3 position, float volume, bool spatial)
        {
            if (!clip) return;
            var source = new GameObject(clip.name + " (sound)").AddComponent<AudioSource>();
            source.transform.position = position;
            source.clip = clip;
            source.volume = volume;
            source.spatialBlend = spatial ? 1 : 0;
            source.rolloffMode = AudioRolloffMode.Linear;
            source.minDistance = 1;
            source.maxDistance = 25;
            source.dopplerLevel = 0;
            source.Play();
            Destroy(source.gameObject, clip.length + 0.25f);
        }
    }
}
