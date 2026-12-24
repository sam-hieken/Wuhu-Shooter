using System.Collections;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace Wuhu.Tests
{
    // The real game, driven through its own UI.
    public class SmokeTests : GameTest
    {
        const string Island = "Wuhu Island";
        const float LoadSeconds = 60;

        static GameObject Player => GameObject.FindWithTag("Player");

        [UnityTest]
        public IEnumerator TitleToIslandLoads()
        {
            yield return LoadScene("Title");

            // The title screen ignores input while its intro plays.
            var end = Time.realtimeSinceStartup + LoadSeconds;
            while (SceneManager.GetActiveScene().name != "Menu")
            {
                Assert.That(Time.realtimeSinceStartup, Is.LessThan(end), "The title screen never continued.");
                yield return Tap(Key.Space);
            }

            yield return Run("Menu/MainMenu/FreeRoamButton/ToggleMenu");
            yield return Run("Menu/FreeRoamMenu/MiiButton1/SelectMiiAndGo");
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

        static float Flat(Vector3 v) => new Vector2(v.x, v.z).magnitude;

        IEnumerator LoadIsland()
        {
            yield return LoadScene(Island);
            yield return Seconds(1);
        }

        // GameObject.Find can return a child of a hidden parent when given a path.
        static GameObject Visible(string path)
        {
            var found = GameObject.Find(path);
            return found && found.activeInHierarchy ? found : null;
        }

        // What the menu's buttons do when clicked.
        static IEnumerator Run(string path)
        {
            yield return Until(() => Visible(path), 20, path);
            yield return new WaitForSecondsRealtime(1);
            Visible(path).GetComponent<MenuAction>().Run();
        }
    }
}
