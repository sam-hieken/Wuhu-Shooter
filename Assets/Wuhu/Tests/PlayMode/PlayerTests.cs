#if UNITY_EDITOR // The test scene isn't in the build, so it can only be loaded in the Editor.
using System.Collections;
using NUnit.Framework;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace Wuhu.Tests
{
    // The player prefab in a small scene. The camera faces +Z, so W is +Z and D is +X.
    public class PlayerTests : GameTest
    {
        const string Scene = "Assets/Wuhu/Tests/PlayMode/PlayerTest.unity";

        Player player;

        Vector3 Position => player.transform.position;

        [UnitySetUp]
        public IEnumerator LoadTestScene()
        {
            yield return EditorSceneManager.LoadSceneAsyncInPlayMode(Scene, new LoadSceneParameters(LoadSceneMode.Single));
            player = Object.FindAnyObjectByType<Player>();
            yield return Until(() => player.Grounded && player.NearGround, 5, "the player to land");
        }

        [UnityTest]
        public IEnumerator Walks()
        {
            Hold(Key.W);
            yield return Seconds(2);

            Assert.That(Position.z, Is.InRange(3f, 4.1f));
            Assert.That(Flat(player.Velocity), Is.EqualTo(2).Within(0.1f));
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator Runs()
        {
            Hold(Key.W, Key.LeftShift);
            yield return Seconds(1.5f);

            Assert.That(Flat(player.Velocity), Is.EqualTo(6).Within(0.2f));
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator Jumps()
        {
            var jumped = false;
            player.Jumped += () => jumped = true;
            var ground = Position.y;
            var peak = ground;

            Hold(Key.Space);
            yield return Until(() => !player.NearGround, 2, "take-off");
            Hold();
            yield return Until(() =>
            {
                peak = Mathf.Max(peak, Position.y);
                return player.Grounded && player.NearGround;
            }, 3, "landing");

            Assert.That(jumped);
            Assert.That(peak - ground, Is.EqualTo(1.7f).Within(0.15f));
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator IsStoppedByAWall()
        {
            yield return PutAt(new Vector3(10, 0.05f, 2));

            Hold(Key.W, Key.LeftShift);
            yield return Seconds(2);

            Assert.That(Position.z, Is.InRange(4.5f, 5.5f)); // the wall's face is at 5.5
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator IsStoppedByALowCeiling()
        {
            yield return PutAt(new Vector3(-10, 0.05f, 0));
            var peak = Position.y;

            Hold(Key.Space);
            yield return Until(() => !player.NearGround, 2, "take-off");
            Hold();
            yield return Until(() =>
            {
                peak = Mathf.Max(peak, Position.y);
                return player.Grounded && player.NearGround;
            }, 3, "landing");

            Assert.That(peak, Is.LessThan(1)); // a free jump peaks near 1.7
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator Swims()
        {
            yield return FloatAt(new Vector3(45, -0.8f, 0));
            var start = Position.x;

            Hold(Key.D, Key.LeftShift);
            yield return Seconds(2);

            Assert.That(player.Mode, Is.EqualTo(MoveMode.Swim));
            Assert.That(Position.x - start, Is.GreaterThan(8));
            Assert.That(Position.y, Is.InRange(-1.2f, -0.4f));
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator DivesAndSurfaces()
        {
            yield return FloatAt(new Vector3(45, -0.8f, 0));

            // Looking down, so swimming forward goes under.
            Camera.main.transform.rotation = Quaternion.Euler(45, 0, 0);
            Hold(Key.W, Key.LeftCtrl);
            yield return Until(() => Position.y < -3, 10, "the player to dive");
            Assert.That(player.Mode, Is.EqualTo(MoveMode.Dive));

            Hold();
            Camera.main.transform.rotation = Quaternion.Euler(-45, 0, 0);
            Hold(Key.W);
            yield return Until(() => player.Mode == MoveMode.Swim && Position.y > -1.2f, 15, "the player to surface");
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator JumpsOutOntoALedge()
        {
            yield return FloatAt(new Vector3(68, -0.8f, 0));

            Hold(Key.D);
            yield return Until(() => player.AtLedge, 10, "the ledge");
            Hold(Key.D, Key.Space);
            yield return Until(() => Position.y > 0.1f && player.WaterLevel == 0, 5, "the player to leave the water");
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator BouncesOffLava()
        {
            var burned = false;
            player.Burned += () => burned = true;

            player.Teleport(new Vector3(-20, 2, 0));
            yield return Until(() => burned, 3, "the lava");
            yield return Until(() => Position.y > 4, 3, "the bounce");
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator Teleports()
        {
            var teleported = false;
            player.Teleported += () => teleported = true;

            player.Teleport(new Vector3(5, 0.05f, -5));
            yield return Seconds(0.5f);

            Assert.That(teleported);
            Assert.That(Vector3.Distance(Position, new Vector3(5, 0, -5)), Is.LessThan(0.2f));
            AssertNoNewErrors();
        }

        static float Flat(Vector3 v) => new Vector2(v.x, v.z).magnitude;

        IEnumerator PutAt(Vector3 position)
        {
            player.Teleport(position);
            yield return Seconds(0.3f);
            yield return Until(() => player.Grounded && player.NearGround, 5, "the player to land");
        }

        IEnumerator FloatAt(Vector3 position)
        {
            player.Teleport(position);
            yield return Seconds(1);
            Assert.That(player.Mode, Is.EqualTo(MoveMode.Swim));
        }
    }
}
#endif
