using System.Collections;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;
using UnityEngine.UI;

namespace Wuhu.Tests
{
    // The pause menu, cameras and HUD on the island.
    public class PauseTests : GameTest
    {
        const string Main = "UI/Pause/MainMenu", QuickTravel = "UI/Pause/QuickTravelMenu/Frame";

        static PauseMenu PauseMenu => Object.FindAnyObjectByType<PauseMenu>();
        static Player Player => Object.FindAnyObjectByType<Player>();

        [UnityTest]
        public IEnumerator PauseAndResume()
        {
            yield return LoadIsland();

            yield return Pause();
            Assert.That(Time.timeScale, Is.Zero);
            Assert.That(AudioListener.pause);
            Assert.That(Player.Paused);
            Assert.That(Cursor.lockState, Is.EqualTo(CursorLockMode.None));

            yield return Resume();
            Assert.That(Time.timeScale, Is.EqualTo(1));
            Assert.That(AudioListener.pause, Is.False);
            Assert.That(Player.Paused, Is.False);
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator QuickTravelMovesThePlayer()
        {
            yield return LoadIsland();
            var destination = new Vector3(182.46f, 16.32f, 95.73f);
            Assert.That(Vector3.Distance(Player.transform.position, destination), Is.GreaterThan(20));

            yield return Pause();
            yield return Click(Main + "/QuickTravelButton/Clicker",
                () => Visible(QuickTravel + "/TelePoints/TelePoint/Clicker"), "the quick travel menu");
            yield return Click(QuickTravel + "/TelePoints/TelePoint/Clicker", () => PauseMenu.Teleporting, "the destination to be picked");
            yield return Until(() => !PauseMenu.Paused, 10, "the game to resume");
            yield return Seconds(0.5f);

            Assert.That(Vector3.Distance(Player.transform.position, destination), Is.LessThan(3));
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator TheChosenOutfitIsWornAfterTheMenuCloses()
        {
            yield return LoadIsland();
            var outfit = Player.Character.GetComponentInChildren<Outfit>();
            Assert.That(outfit.Swimwear, Is.False);

            yield return Pause();
            Object.FindAnyObjectByType<ToggleOutfit>().Run();
            Assert.That(outfit.Swimwear, Is.False);
            yield return Resume();

            Assert.That(outfit.Swimwear);
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator QuittingGoesToTheMenuWhichFadesIn()
        {
            yield return LoadIsland();
            yield return Pause();

            Object.FindAnyObjectByType<QuitToMenu>().Run();
            yield return Until(() => SceneManager.GetActiveScene().name == "Menu", 30, "the menu");

            var fade = Object.FindAnyObjectByType<MenuFadeIn>().GetComponent<Image>();
            Assert.That(fade.color.a, Is.GreaterThan(0.5f));
            Assert.That(Time.timeScale, Is.EqualTo(1));
            yield return Until(() => fade.color.a == 0, 10, "the menu to appear");
            Assert.That(AudioListener.pause, Is.False);
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator SwitchesToFirstPersonAndBack()
        {
            yield return LoadIsland();
            var view = Object.FindAnyObjectByType<CameraSwitch>();

            yield return Tap(Key.Tab);
            Assert.That(view.FirstPerson);
            Assert.That(Camera.main.cullingMask, Is.EqualTo(119));
            Assert.That(GameObject.Find("Virtual Camera"), Is.Not.Null);

            yield return Tap(Key.Tab);
            Assert.That(view.FirstPerson, Is.False);
            Assert.That(Camera.main.cullingMask, Is.EqualTo(-1));
            Assert.That(GameObject.Find("FreeLook Camera"), Is.Not.Null);
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator HidesAndShowsTheHud()
        {
            yield return LoadIsland();
            var hud = GameObject.Find("UI/HUD");

            yield return Tap(Key.F1);
            Assert.That(hud.activeSelf, Is.False);
            yield return Tap(Key.F1);
            Assert.That(hud.activeSelf);
            AssertNoNewErrors();
        }

        IEnumerator LoadIsland()
        {
            yield return LoadScene("Wuhu Island");
            yield return Seconds(1);
        }

        IEnumerator Pause()
        {
            yield return Until(() => PauseMenu.CanPause, 30, "pausing to be allowed");
            var end = Time.realtimeSinceStartup + 10;
            while (!PauseMenu.Paused)
            {
                Assert.That(Time.realtimeSinceStartup, Is.LessThan(end), "The game never paused.");
                yield return Tap(Key.Escape);
            }
        }

        IEnumerator Resume() => Click(Main + "/ContinueButton/Clicker", () => !PauseMenu.Paused, "the game to resume");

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
    }
}
