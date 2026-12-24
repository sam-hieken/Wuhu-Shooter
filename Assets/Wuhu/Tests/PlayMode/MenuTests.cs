using System.Collections;
using NUnit.Framework;
using TMPro;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;
using UnityEngine.UI;

namespace Wuhu.Tests
{
    public class MenuTests : GameTest
    {
        const float LoadSeconds = 60;

        static GameSettings Settings => Object.FindAnyObjectByType<GameSession>().Settings;

        [UnityTest]
        public IEnumerator ClickingAButtonSlidesToTheNextMenu()
        {
            yield return LoadScene("Menu");
            var main = GameObject.Find("Menu/MainMenu");
            var clicker = GameObject.Find("Menu/MainMenu/FreeRoamButton/Clicker").GetComponent<Button>();

            yield return new WaitForSecondsRealtime(1);
            clicker.onClick.Invoke();

            yield return Until(() => !main.activeSelf && GameObject.Find("Menu/FreeRoamMenu"), 10, "the next menu");
            var next = GameObject.Find("Menu/FreeRoamMenu");
            yield return Until(() => next.transform.localPosition == Vector3.zero, 10, "the next menu to arrive");
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator ChangingTheLanguageUpdatesTheText()
        {
            yield return LoadScene("Menu");
            Settings.Language = GameSettings.English;
            var text = Object.FindAnyObjectByType<LocalizedText>().GetComponent<TMP_Text>();
            string english = text.text;

            Object.FindAnyObjectByType<ChangeLanguage>(FindObjectsInactive.Include).Run();

            Assert.That(Settings.Language, Is.EqualTo(GameSettings.German));
            var changed = 0;
            foreach (var localized in Object.FindObjectsByType<LocalizedText>())
                if (localized.GetComponent<TMP_Text>().text != english) changed++;
            Assert.That(changed, Is.GreaterThan(0));
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator SettingsAreUsedByTheNextScene()
        {
            yield return LoadScene("Menu");
            Settings.Set(Option.Vehicles, false);
            Settings.Set(Option.Bloom, false);

            yield return LoadScene("Wuhu Island");

            Assert.That(GameObject.Find("Vehicles/Content"), Is.Null);
            Assert.That(Settings.Get(Option.Bloom), Is.False);
            AssertNoNewErrors();
        }

        [UnityTest]
        public IEnumerator TheChosenCharacterAppearsOnTheIsland()
        {
            yield return LoadScene("Menu");
            var choice = Object.FindObjectsByType<PlayAsCharacter>(FindObjectsInactive.Include)[0];
            var menu = choice.GetComponentInParent<MenuPanel>(true);
            menu.gameObject.SetActive(true);
            yield return null;
            choice = menu.GetComponentInChildren<PlayAsCharacter>();
            int chosen = choice.Character;

            choice.Run();
            yield return Until(() => SceneManager.GetActiveScene().name == "Wuhu Island", LoadSeconds, "the island");
            yield return Seconds(1);

            var model = Object.FindAnyObjectByType<CharacterModel>();
            Assert.That(Object.FindAnyObjectByType<GameSession>().Character, Is.EqualTo(chosen));
            Assert.That(model.Chosen.gameObject.activeInHierarchy);
            Assert.That(model.GetComponent<Player>().Character, Is.SameAs(model.Chosen));
            AssertNoNewErrors();
        }
    }
}
