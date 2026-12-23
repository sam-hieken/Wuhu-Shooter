using System.Collections;
using NUnit.Framework;
using Unity.VisualScripting;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;
using UnityEngine.UI;

namespace Wuhu.Tests
{
    // The real game, driven through its own UI graphs.
    public class SmokeTests : GameTest
    {
        const string Island = "Wuhu Island";
        const float LoadSeconds = 60;

        static GameObject Player => GameObject.FindWithTag("Player");

        [UnityTest]
        public IEnumerator TitleToIslandLoads()
        {
            SceneManager.LoadScene("Title");
            yield return null;

            // The title screen ignores input while its intro plays.
            var end = Time.realtimeSinceStartup + LoadSeconds;
            while (SceneManager.GetActiveScene().name != "Menu")
            {
                Assert.That(Time.realtimeSinceStartup, Is.LessThan(end), "The title screen never continued.");
                yield return Tap(Key.Space);
            }

            yield return Trigger("Menu/MainMenu/FreeRoamButton/ToggleMenu");
            yield return Trigger("Menu/FreeRoamMenu/MiiButton1/SelectMiiAndGo");
            yield return Until(() => SceneManager.GetActiveScene().name == Island, LoadSeconds, "the island");
            yield return Seconds(2);

            Assert.That(Player, Is.Not.Null);
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator WalkingMovesThePlayer()
        {
            yield return LoadIsland();
            var start = Player.transform.position;

            Hold(Key.W);
            yield return Until(() => Flat(Player.transform.position - start) > 2, 10, "the player to walk");

            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator PauseAndResume()
        {
            yield return LoadIsland();

            yield return Pause();
            Assert.That(Time.timeScale, Is.Zero);

            yield return Click("UI/Pause/MainMenu/ContinueButton/Clicker", () => !SceneFlag("Paused"), "the game to resume");
            Assert.That(Time.timeScale, Is.EqualTo(1));
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator QuickTravelMovesThePlayer()
        {
            yield return LoadIsland();
            var destination = new Vector3(182.46f, 16.32f, 95.73f);
            Assert.That(Vector3.Distance(Player.transform.position, destination), Is.GreaterThan(20));

            yield return Pause();
            const string frame = "UI/Pause/QuickTravelMenu/Frame";
            yield return Click("UI/Pause/MainMenu/QuickTravelButton/Clicker",
                () => Visible(frame + "/TelePoints/TelePoint/Clicker"), "the quick travel menu");
            yield return Click(frame + "/TelePoints/TelePoint/Clicker", () => SceneFlag("GoingToTeleport"), "the destination to be picked");
            yield return Until(() => !SceneFlag("Paused"), 10, "the game to resume");
            yield return Seconds(0.5f);

            Assert.That(Vector3.Distance(Player.transform.position, destination), Is.LessThan(3));
            AssertNoNewErrors();
        }

        static float Flat(Vector3 v) => new Vector2(v.x, v.z).magnitude;

        static bool SceneFlag(string name) => Variables.ActiveScene.Get<bool>(name);

        IEnumerator LoadIsland()
        {
            SceneManager.LoadScene(Island);
            yield return null;
            yield return Seconds(1);
        }

        IEnumerator Pause()
        {
            yield return Until(() => SceneFlag("CanPause"), 30, "pausing to be allowed");
            var end = Time.realtimeSinceStartup + 10;
            while (!SceneFlag("Paused"))
            {
                Assert.That(Time.realtimeSinceStartup, Is.LessThan(end), "The game never paused.");
                yield return Tap(Key.Escape);
            }
        }

        // GameObject.Find can return a child of a hidden parent when given a path.
        static GameObject Visible(string path)
        {
            var found = GameObject.Find(path);
            return found && found.activeInHierarchy ? found : null;
        }

        // Menus slide in and ignore clicks until they arrive, so click until it takes effect.
        static IEnumerator Click(string path, System.Func<bool> done, string what)
        {
            var end = Time.realtimeSinceStartup + 15;
            while (!done())
            {
                Assert.That(Time.realtimeSinceStartup, Is.LessThan(end), $"Timed out waiting for {what}.");
                var button = Visible(path);
                if (button) button.GetComponent<Button>().onClick.Invoke();
                for (var next = Time.realtimeSinceStartup + 0.5f; !done() && Time.realtimeSinceStartup < next;)
                    yield return null;
            }
        }

        // What the menu's buttons send when clicked.
        static IEnumerator Trigger(string path)
        {
            yield return Until(() => Visible(path), 20, path);
            yield return new WaitForSecondsRealtime(1);
            CustomEvent.Trigger(Visible(path), "Trigger");
        }
    }
}
