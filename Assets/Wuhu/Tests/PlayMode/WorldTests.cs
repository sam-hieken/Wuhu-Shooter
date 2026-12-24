using System.Collections;
using System.Linq;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.TestTools;

namespace Wuhu.Tests
{
    // The island's water, sound, traffic and currents.
    public class WorldTests : GameTest
    {
        static readonly Vector3 Town = new Vector3(182.46f, 16.32f, 95.73f);

        Player player;

        [UnitySetUp]
        public IEnumerator LoadIsland()
        {
            yield return LoadScene("Wuhu Island");
            yield return Seconds(1);
            player = Object.FindAnyObjectByType<Player>();
        }

        [UnityTest]
        public IEnumerator DivingBringsFogAndMufflesSound()
        {
            var view = Object.FindAnyObjectByType<WaterView>();
            var birds = Source("Ambient Sounds/Content/Birds");
            var underwater = Source("Ambient Sounds/Underwater");
            Assert.That(RenderSettings.fog, Is.False);

            player.Teleport(new Vector3(93.59f, -12, 500));
            yield return Until(() => view.Submerged, 10, "the camera to go under");
            Assert.That(RenderSettings.fog);
            Assert.That(birds.mute);
            Assert.That(underwater.mute, Is.False);

            player.Teleport(Town);
            yield return Until(() => !view.Submerged, 10, "the camera to surface");
            Assert.That(RenderSettings.fog, Is.False);
            Assert.That(birds.mute, Is.False);
            Assert.That(underwater.mute);
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator SoundsSwitchOnNearby()
        {
            var birds = Source("Ambient Sounds/Content/Birds (1)");
            Assert.That(birds.enabled, Is.False);

            player.Teleport(Town);
            yield return Until(() => birds.enabled, 10, "the birds to switch on");

            player.Teleport(new Vector3(93.59f, 3, 315));
            yield return Until(() => !birds.enabled, 10, "the birds to switch off");
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator CarsSlowDownInASlowZone()
        {
            var car = GameObject.Find("Vehicles/Content/DrivingCar");
            var path = car.GetComponent<FollowPath>();
            var zone = GameObject.Find("Vehicles/Content/CarSlower").transform;
            var fast = path.speed;

            // Put the zone where the car is about to be.
            yield return Until(() =>
            {
                zone.position += car.transform.position - zone.GetComponent<Collider>().bounds.center;
                return path.speed != fast;
            }, 10, "the car to enter the zone");
            yield return Seconds(1.5f);

            Assert.That(path.speed, Is.EqualTo(-5).Within(0.01f));
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator CurrentsCarryASwimmer()
        {
            var zone = GameObject.Find("Velocity Zones/Water Flow Zone (7)").GetComponent<Collider>(); // flows towards +Z

            player.Teleport(zone.bounds.center);
            yield return Seconds(1);
            var start = player.transform.position.z;
            yield return Seconds(1);

            Assert.That(player.WaterLevel, Is.GreaterThanOrEqualTo(2));
            Assert.That(player.transform.position.z - start, Is.EqualTo(0.07f * 50).Within(0.5f));
            AssertNoNewErrors();
        }

        static AudioSource Source(string path)
        {
            var parts = path.Split('/');
            var root = UnityEngine.SceneManagement.SceneManager.GetActiveScene().GetRootGameObjects().Single(r => r.name == parts[0]);
            return root.transform.Find(string.Join("/", parts.Skip(1))).GetComponent<AudioSource>();
        }
    }
}
