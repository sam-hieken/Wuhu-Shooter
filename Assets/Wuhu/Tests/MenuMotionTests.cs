using NUnit.Framework;
using UnityEngine;

namespace Wuhu.Tests
{
    public class MenuMotionTests
    {
        [Test]
        public void StepsAtItsOwnRateWhateverTheFrameRate()
        {
            var clock = new StepClock(50);
            int steps = 0;
            for (int frame = 0; frame < 144; frame++) steps += clock.Advance(1f / 144);

            Assert.That(steps, Is.InRange(49, 50));
        }

        [TestCase(PanelSide.Left, -1920, 0)]
        [TestCase(PanelSide.Right, 1920, 0)]
        [TestCase(PanelSide.Bottom, 0, -1080)]
        [TestCase(PanelSide.Top, 0, 1080)]
        public void PanelsTakeTenStepsToLeaveAndReturn(PanelSide side, float x, float y)
        {
            var position = Vector3.zero;

            for (int step = 1; step < 10; step++) Assert.That(PanelMotion.Step(ref position, side, false), Is.False);
            Assert.That(PanelMotion.Step(ref position, side, false));
            Assert.That(position, Is.EqualTo(new Vector3(x, y, 0)));

            for (int step = 1; step < 10; step++) Assert.That(PanelMotion.Step(ref position, side, true), Is.False);
            Assert.That(PanelMotion.Step(ref position, side, true));
            Assert.That(position, Is.EqualTo(Vector3.zero));
        }

        [Test]
        public void ButtonsGrowUnderThePointerAndShrinkAgain()
        {
            var motion = new ButtonMotion();

            for (int step = 0; step < 10; step++) motion.Step(true);
            Assert.That(motion.Scale, Is.EqualTo(1.1f).Within(0.001f));
            Assert.That(motion.Fade, Is.EqualTo(1));

            for (int step = 0; step < 10; step++) motion.Step(false);
            Assert.That(motion.Scale, Is.EqualTo(1).Within(0.001f));
            Assert.That(motion.Fade, Is.EqualTo(0));
        }

        [Test]
        public void AClickedButtonDipsAndComesBack()
        {
            var motion = new ButtonMotion();
            for (int step = 0; step < 10; step++) motion.Step(true);
            motion.Click();

            float smallest = motion.Scale;
            for (int step = 0; step < 20; step++)
            {
                motion.Step(true);
                smallest = Mathf.Min(smallest, motion.Scale);
            }

            Assert.That(smallest, Is.LessThan(1.05f));
            Assert.That(motion.Scale, Is.EqualTo(1.1f).Within(0.001f));
        }

        [TestCase(10, 10)]
        [TestCase(49.9f, 49.9f)]
        [TestCase(50, 12)]
        [TestCase(51, 12)]
        public void MusicJumpsBackAtTheEndOfItsLoop(float time, float expected)
        {
            Assert.That(LoopingMusic.Looped(time, 12, 50), Is.EqualTo(expected));
        }

        [TestCase(30, 60)]
        [TestCase(60, 90)]
        [TestCase(90, 120)]
        [TestCase(120, 30)]
        public void FrameRatesGoRound(int fps, int next)
        {
            Assert.That(ChangeFramerate.Next(fps), Is.EqualTo(next));
        }
    }
}
