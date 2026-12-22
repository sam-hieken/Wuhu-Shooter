using System;
using System.Linq;
using NUnit.Framework;
using UnityEngine.InputSystem;

namespace Wuhu.Tests
{
    public class ExplorerInputTests
    {
        [TestCase("Move", "<Keyboard>/w <Keyboard>/s <Keyboard>/a <Keyboard>/d <Keyboard>/upArrow <Keyboard>/downArrow <Keyboard>/leftArrow <Keyboard>/rightArrow <Gamepad>/leftStick")]
        [TestCase("Look", "<Mouse>/delta <Gamepad>/rightStick")]
        [TestCase("Scroll", "<Mouse>/scroll/y")]
        [TestCase("Run", "<Keyboard>/leftShift <Gamepad>/buttonWest")]
        [TestCase("Jump", "<Keyboard>/space <Gamepad>/buttonSouth")]
        [TestCase("Fire1", "<Keyboard>/leftCtrl <Gamepad>/buttonEast")]
        [TestCase("Fire2", "<Keyboard>/tab <Gamepad>/rightShoulder")]
        [TestCase("Fire3", "<Mouse>/rightButton <Gamepad>/leftShoulder")]
        [TestCase("Submit", "<Keyboard>/enter <Keyboard>/numpadEnter <Keyboard>/space <Gamepad>/buttonSouth")]
        [TestCase("Cancel", "<Keyboard>/escape <Gamepad>/buttonEast")]
        [TestCase("MouseLeft", "<Mouse>/leftButton")]
        [TestCase("MouseMiddle", "<Mouse>/middleButton")]
        public void ActionHasItsBindings(string name, string paths)
        {
            var action = InputSystem.actions.FindAction("Explorer/" + name, true);
            var actual = action.bindings.Where(b => !b.isComposite).Select(b => b.path);
            Assert.That(actual, Is.EquivalentTo(paths.Split(' ')));
        }

        [Test]
        public void AxisRampsAtThreePerSecondAndStopsAtOne()
        {
            var axis = new SmoothedAxis();
            axis.Update(1, 1, 0.1f);
            Assert.That(axis.Value, Is.EqualTo(0.3f).Within(1e-5f));
            axis.Update(2, 1, 1f);
            Assert.That(axis.Value, Is.EqualTo(1f));
            axis.Update(3, 0, 0.1f);
            Assert.That(axis.Value, Is.EqualTo(0.7f).Within(1e-5f));
            axis.Update(4, 0, 1f);
            Assert.That(axis.Value, Is.EqualTo(0f));
        }

        [Test]
        public void AxisSnapsToZeroOnReversal()
        {
            var axis = new SmoothedAxis();
            axis.Update(1, 1, 1f);
            axis.Update(2, -1, 0.1f);
            Assert.That(axis.Value, Is.EqualTo(-0.3f).Within(1e-5f));
        }

        [Test]
        public void AxisUpdatesOncePerFrame()
        {
            var axis = new SmoothedAxis();
            axis.Update(1, 1, 0.1f);
            axis.Update(1, 1, 0.1f);
            Assert.That(axis.Value, Is.EqualTo(0.3f).Within(1e-5f));
        }

        [TestCase(0.18f, 0f)]
        [TestCase(-0.18f, 0f)]
        [TestCase(0.2f, 0.2f)]
        [TestCase(-1f, -1f)]
        public void StickDeadZone(float raw, float expected)
        {
            Assert.That(ExplorerInput.ApplyDeadZone(raw), Is.EqualTo(expected));
        }

        [Test]
        public void UnsupportedKeyThrows()
        {
            Assert.Throws<ArgumentException>(() => ExplorerInput.GetKeyDown(UnityEngine.KeyCode.Mouse0));
        }

        [Test]
        public void UnknownNamesThrow()
        {
            Assert.Throws<ArgumentException>(() => ExplorerInput.GetButton("Nope"));
            Assert.Throws<ArgumentException>(() => ExplorerInput.GetAxis("Nope"));
        }
    }
}
