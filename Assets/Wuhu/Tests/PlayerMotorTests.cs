using NUnit.Framework;
using UnityEngine;

namespace Wuhu.Tests
{
    public class PlayerMotorTests
    {
        const float Dt = 0.02f;

        static readonly MoveInput Idle = new MoveInput();
        static readonly MoveInput Forward = new MoveInput { Move = Vector2.up };

        static readonly Surroundings Land = new Surroundings { NearGround = true };
        static readonly Surroundings Shallow = new Surroundings { NearGround = true, WaterLevel = 1 };
        static readonly Surroundings Sea = new Surroundings { WaterLevel = 2 };
        static readonly Surroundings Deep = new Surroundings { WaterLevel = 3 };

        PlayerMotor motor;
        bool grounded;

        [SetUp]
        public void SetUp()
        {
            motor = new PlayerMotor(new PlayerSettings());
            grounded = true;
        }

        Vector3 Step(MoveInput input, Surroundings around, Quaternion camera)
        {
            var motion = motor.BeforeMove(input, around, camera, Dt);
            motor.AfterMove(input, around, motion, grounded, Dt);
            return motion;
        }

        Vector3 Step(MoveInput input, Surroundings around) => Step(input, around, Quaternion.identity);

        // The last step's movement, per second.
        Vector3 Steps(MoveInput input, Surroundings around, int count)
        {
            var motion = Vector3.zero;
            for (var i = 0; i < count; i++) motion = Step(input, around);
            return motion / Dt;
        }

        static float Flat(Vector3 v) => new Vector2(v.x, v.z).magnitude;

        static MoveInput Running => new MoveInput { Move = Vector2.up, Run = true };

        static MoveInput Jumping => new MoveInput { Move = Vector2.up, Jump = true };

        static MoveInput Diving => new MoveInput { Move = Vector2.up, Dive = true };

        [Test]
        public void WalksAtTwo()
        {
            Assert.That(Flat(Steps(Forward, Land, 50)), Is.EqualTo(2).Within(1e-4f));
        }

        [Test]
        public void RunBuildsUpToSix()
        {
            Assert.That(Flat(Steps(Running, Land, 6)), Is.InRange(2.1f, 5.9f));
            Assert.That(Flat(Steps(Running, Land, 20)), Is.EqualTo(6).Within(1e-4f));
        }

        [Test]
        public void DiagonalIsNotFaster()
        {
            var diagonal = new MoveInput { Move = Vector2.one };
            Assert.That(Flat(Steps(diagonal, Land, 50)), Is.EqualTo(2).Within(1e-4f));
        }

        [Test]
        public void JumpPeaksAtOnePointSeven()
        {
            Step(Jumping, Land);
            Assert.That(motor.Jumped);
            Assert.That(motor.VerticalSpeed, Is.EqualTo(8));

            grounded = false;
            float height = 0, peak = 0;
            for (var i = 0; i < 50; i++) peak = Mathf.Max(peak, height += Step(Idle, new Surroundings()).y);
            Assert.That(peak, Is.EqualTo(1.68f).Within(0.02f));
        }

        [Test]
        public void JumpsOnlyNearTheGround()
        {
            Step(Jumping, new Surroundings());
            Assert.That(motor.Jumped, Is.False);
            Assert.That(motor.VerticalSpeed, Is.EqualTo(-3));
        }

        [Test]
        public void FallSpeedStopsAtForty()
        {
            grounded = false;
            Steps(Idle, new Surroundings(), 10);
            Assert.That(motor.VerticalSpeed, Is.EqualTo(-4).Within(1e-4f));
            Steps(Idle, new Surroundings(), 200);
            Assert.That(motor.VerticalSpeed, Is.EqualTo(-40));
        }

        [Test]
        public void CeilingStopsAJump()
        {
            Step(Jumping, Land);
            motor.HitCeiling();
            Assert.That(motor.VerticalSpeed, Is.Zero);
        }

        [Test]
        public void CeilingDoesNotStopAFall()
        {
            grounded = false;
            Step(Idle, new Surroundings());
            var speed = motor.VerticalSpeed;
            motor.HitCeiling();
            Assert.That(motor.VerticalSpeed, Is.EqualTo(speed));
        }

        [Test]
        public void CannotRunInShallowWater()
        {
            Assert.That(Flat(Steps(Running, Shallow, 50)), Is.EqualTo(2).Within(1e-4f));
        }

        [Test]
        public void SwimsFastAtTheSurface()
        {
            Assert.That(Flat(Steps(Running, Sea, 50)), Is.EqualTo(6).Within(1e-4f));
            Assert.That(motor.Mode, Is.EqualTo(MoveMode.Swim));
        }

        [Test]
        public void FloatsUpAndStops()
        {
            grounded = false;
            var under = Sea;
            under.AtSurface = true;
            Steps(Idle, under, 10);
            Assert.That(motor.VerticalSpeed, Is.GreaterThan(0));
            Steps(Idle, under, 100);
            Assert.That(motor.VerticalSpeed, Is.EqualTo(4));
            Step(Idle, Sea);
            Assert.That(motor.VerticalSpeed, Is.Zero);
        }

        [TestCase(true, true, 8)]
        [TestCase(false, true, 0)]
        [TestCase(true, false, 0)]
        public void JumpsOutAtALedgeOnlyWhileMoving(bool ledge, bool moving, float speed)
        {
            var around = Sea;
            around.AtLedge = ledge;
            Step(new MoveInput { Move = moving ? Vector2.up : Vector2.zero, Jump = true }, around);
            Assert.That(motor.VerticalSpeed, Is.EqualTo(speed));
        }

        [Test]
        public void DivesAndComesBackUp()
        {
            Step(Diving, Sea);
            Assert.That(motor.Mode, Is.EqualTo(MoveMode.Dive));
            Step(Idle, Deep);
            Assert.That(motor.Mode, Is.EqualTo(MoveMode.Dive), "Stays under without the button");
            Step(Idle, Sea);
            Assert.That(motor.Mode, Is.EqualTo(MoveMode.Swim));
        }

        [Test]
        public void CannotDiveNearTheBottomFromTheSurface()
        {
            var around = Sea;
            around.NearGround = true;
            Step(Diving, around);
            Assert.That(motor.Mode, Is.EqualTo(MoveMode.Swim));
        }

        [Test]
        public void DiveSteersWithTheCameraPitch()
        {
            var down = Quaternion.Euler(45, 0, 0);
            Vector3 motion = Vector3.zero;
            for (var i = 0; i < 20; i++) motion = Step(Diving, Deep, down) / Dt;
            Assert.That(motion.magnitude, Is.EqualTo(2.5f).Within(0.3f));
            Assert.That(motion.y, Is.LessThan(-1.5f));
        }

        [Test]
        public void SwimmingIgnoresTheCameraPitch()
        {
            var motion = Step(Forward, Sea, Quaternion.Euler(45, 0, 0));
            Assert.That(motion.y, Is.EqualTo(0).Within(1e-5f));
        }

        [Test]
        public void SinksWhenIdleUnderWater()
        {
            Step(Diving, Deep);
            var motion = Steps(Idle, Deep, 50);
            Assert.That(motion.y, Is.EqualTo(-0.25f).Within(1e-4f));
        }

        [Test]
        public void StopEndsAFall()
        {
            grounded = false;
            Steps(Idle, new Surroundings(), 20);
            motor.Stop();
            Assert.That(motor.VerticalSpeed, Is.Zero);
        }

        [Test]
        public void LaunchSetsTheVerticalSpeed()
        {
            motor.Launch(20);
            Assert.That(motor.VerticalSpeed, Is.EqualTo(20));
        }
    }
}
