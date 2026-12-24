using NUnit.Framework;
using UnityEngine;

namespace Wuhu.Tests
{
    public class StepSurfaceTests
    {
        const int Metal = 0, Grass = 2, Water = 8, Unknown = -1;

        [Test]
        public void UnknownGroundSoundsLikeTheLastKnownLand()
        {
            var surface = new StepSurface();

            Assert.That(surface.Pick(Unknown, Water), Is.EqualTo(Metal));
            Assert.That(surface.Pick(Grass, Water), Is.EqualTo(Grass));
            Assert.That(surface.Pick(Unknown, Water), Is.EqualTo(Grass));
        }

        [Test]
        public void WadingDoesNotChangeTheLastLand()
        {
            var surface = new StepSurface();
            surface.Pick(Grass, Water);

            Assert.That(surface.Pick(Water, Water), Is.EqualTo(Water));
            Assert.That(surface.Pick(Unknown, Water), Is.EqualTo(Grass));
        }

        [TestCase(0, 0, 0.2f)]
        [TestCase(2, 0, 0.3f)]
        [TestCase(-3, 3, 0.9f)]
        [TestCase(6, 6, 1)]
        public void FasterStepsAreLouder(float x, float z, float volume)
        {
            Assert.That(StepSurface.Volume(new Vector3(x, -10, z)), Is.EqualTo(volume).Within(0.001f));
        }
    }
}
