using NUnit.Framework;

namespace Wuhu.Tests
{
    public class SpeedRampTests
    {
        // A car: forwards along its path is negative.
        static SpeedRamp Car() => new SpeedRamp(-5, -10, 1);

        [Test]
        public void DoesNothingUntilAsked() => Assert.That(Car().Tick(0.1f), Is.False);

        [Test]
        public void SlowsFromFastToSlow()
        {
            var ramp = Car();
            ramp.Start(false);

            Assert.That(ramp.Tick(0.5f));
            Assert.That(ramp.Speed, Is.EqualTo(-7.5f).Within(0.001f));
            Assert.That(ramp.Pitch, Is.EqualTo(0.85f).Within(0.001f));

            Assert.That(ramp.Tick(0.6f));
            Assert.That(ramp.Speed, Is.EqualTo(-5));
            Assert.That(ramp.Pitch, Is.EqualTo(SpeedRamp.SlowPitch).Within(0.001f));
            Assert.That(ramp.Tick(0.1f), Is.False);
        }

        [Test]
        public void SpeedsBackUp()
        {
            var ramp = Car();
            ramp.Start(true);
            ramp.Tick(1);

            Assert.That(ramp.Speed, Is.EqualTo(-10));
            Assert.That(ramp.Pitch, Is.EqualTo(SpeedRamp.FastPitch));
        }

        [Test]
        public void AskingAgainDoesNotRestart()
        {
            var ramp = Car();
            ramp.Start(false);
            ramp.Tick(0.5f);
            ramp.Start(false);
            ramp.Tick(0.5f);

            Assert.That(ramp.Speed, Is.EqualTo(-5));
        }
    }
}
