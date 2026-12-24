using System.Collections;
using System.Linq;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.TestTools;

namespace Wuhu.Tests
{
    // What the player sounds and looks like on the island.
    public class EffectTests : GameTest
    {
        static Player Player => Object.FindAnyObjectByType<Player>();

        [UnityTest]
        public IEnumerator WalkingMakesStepSounds()
        {
            yield return LoadIsland();
            var steps = Object.FindAnyObjectByType<Footsteps>().GetComponent<AudioSource>();

            Hold(Key.W);
            yield return Until(() => steps.isPlaying && steps.clip.name.StartsWith("Step_"), 10, "a step");

            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator FallingIntoTheSeaSplashesAndBubbles()
        {
            yield return LoadIsland();

            Player.Teleport(new Vector3(93.59f, 25, 500));
            yield return Until(() => GameObject.Find("BigSplash(Clone)"), 10, "a splash");
            var splash = GameObject.Find("BigSplash(Clone)");
            yield return Until(() => !splash, 10, "the splash to end");

            Hold(Key.LeftCtrl);
            var bubbles = Player.Character.GetComponentInChildren<Bubbles>().GetComponent<ParticleSystem>();
            yield return Until(() => bubbles.isPlaying, 10, "bubbles");

            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator TheEyesBlink()
        {
            yield return LoadIsland();
            var face = Player.Character.GetComponentInChildren<Blinking>().GetComponent<SkinnedMeshRenderer>();
            var open = face.sharedMaterial;

            yield return Until(() => face.sharedMaterial != open, 15, "a blink");
            yield return Until(() => face.sharedMaterial == open, 5, "the eyes to open");

            AssertNoNewErrors();
        }

        // The clips call one method by name, which has to be there on every character.
        [UnityTest]
        public IEnumerator EveryCharacterHearsItsAnimations()
        {
            yield return LoadIsland();
            var characters = Player.GetComponentsInChildren<CharacterAnimationEvents>(true);

            Assert.That(characters.Length, Is.EqualTo(8));
            var events = characters.SelectMany(c => c.GetComponent<Animator>().runtimeAnimatorController.animationClips)
                .SelectMany(c => c.events).ToArray();
            Assert.That(events.Select(e => e.functionName).Distinct(), Is.EqualTo(new[] { "TriggerAnimationEvent" }));
            Assert.That(events.Select(e => e.stringParameter).Distinct(), Is.EquivalentTo(new[] { "Step", "Swim", "Crawl" }));
        }

        IEnumerator LoadIsland()
        {
            yield return LoadScene("Wuhu Island");
            yield return Seconds(1);
        }
    }
}
