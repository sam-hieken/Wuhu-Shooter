using UnityEngine;

namespace Wuhu
{
    public enum MoveMode { Land, Swim, Dive }

    public struct Surroundings
    {
        public bool NearGround, AtSurface, AtLedge;
        public int WaterLevel; // 0 (dry) to 3 (under)
    }

    // All movement rules. Call BeforeMove, move by the result, then AfterMove.
    public class PlayerMotor
    {
        readonly PlayerSettings settings;
        float run, pitch, sinking;

        public PlayerMotor(PlayerSettings settings)
        {
            this.settings = settings;
            MaxSpeed = settings.WalkSpeed;
        }

        public MoveMode Mode { get; private set; }
        public float VerticalSpeed { get; private set; }
        public float MaxSpeed { get; private set; }
        public float Run => run;
        public bool Diving { get; private set; }
        public bool Jumped { get; private set; }
        public Quaternion Look { get; private set; } = Quaternion.identity;

        public static float Amount(Vector2 move) => Mathf.Abs(move.x) + Mathf.Abs(move.y);

        public Vector3 BeforeMove(MoveInput input, Surroundings around, Quaternion camera, float dt)
        {
            // Only diving follows the camera's pitch, eased in and out.
            pitch = Mathf.Clamp01(pitch + (Diving ? 6 : -6) * dt) * Mathf.Clamp01(Amount(input.Move));
            Look = Quaternion.Normalize(new Quaternion(camera.x * pitch, camera.y, camera.z * pitch, camera.w));

            if (around.WaterLevel < 2) Diving = false;
            else
            {
                if (!around.NearGround && input.Dive) Diving = true;
                if (around.WaterLevel < 3 && (!input.Dive || around.NearGround)) Diving = false;
            }
            Mode = around.WaterLevel < 2 ? MoveMode.Land : Diving ? MoveMode.Dive : MoveMode.Swim;
            if (Mode != MoveMode.Dive) sinking = 0;

            float speed = Mode == MoveMode.Dive ? settings.DiveSpeed : MaxSpeed;
            var flat = Vector3.ClampMagnitude(new Vector3(input.Move.x, 0, input.Move.y) * speed, speed);
            var up = Vector3.up * (Mode == MoveMode.Dive ? sinking : VerticalSpeed);
            return (Mode == MoveMode.Dive ? Look * flat + up : Look * (flat + up)) * dt;
        }

        public void AfterMove(MoveInput input, Surroundings around, Vector3 motion, bool grounded, float dt)
        {
            Jumped = false;
            float amount = Amount(input.Move);
            switch (Mode)
            {
                case MoveMode.Land:
                    VerticalSpeed = Mathf.Clamp(grounded ? (around.NearGround && input.Jump ? settings.JumpSpeed : -3)
                        : VerticalSpeed + settings.Gravity * dt, -40, 40);
                    Jumped = input.Jump && VerticalSpeed > settings.JumpSpeed - 0.1f;
                    run = Mathf.Clamp01(run + (input.Run && around.WaterLevel == 0 ? 4 : -4) * dt);
                    break;
                case MoveMode.Swim:
                    VerticalSpeed = VerticalSpeed < 0 || around.AtSurface ? Mathf.Clamp(VerticalSpeed + 9 * dt, -4, 4)
                        : input.Jump && amount > 0 && around.AtLedge ? settings.JumpSpeed : 0;
                    run = Mathf.Clamp01(run + (input.Run ? 3 : -3) * dt);
                    break;
                case MoveMode.Dive:
                    // The displacement, not a speed: surfacing starts from almost zero, as it always has.
                    VerticalSpeed = motion.y;
                    run = Mathf.Clamp01(run - 3 * dt);
                    sinking = Mathf.Clamp(sinking + (amount > 0.5f ? 3 : -1) * dt, -0.25f, 0);
                    return;
            }
            MaxSpeed = Mathf.Lerp(settings.WalkSpeed, settings.RunSpeed, run);
        }

        public void Stop() => VerticalSpeed = 0;

        public void Launch(float speed) => VerticalSpeed = speed;

        public void HitCeiling()
        {
            if (VerticalSpeed > 0 && Mode == MoveMode.Land) VerticalSpeed = 0;
        }
    }
}
