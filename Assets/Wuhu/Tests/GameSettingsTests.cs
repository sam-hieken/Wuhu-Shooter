using NUnit.Framework;
using UnityEngine;

namespace Wuhu.Tests
{
    public class GameSettingsTests
    {
        const string Prefix = "Test.";

        [SetUp, TearDown]
        public void Forget()
        {
            foreach (Option option in System.Enum.GetValues(typeof(Option))) PlayerPrefs.DeleteKey(Prefix + GameSettings.Key(option));
            PlayerPrefs.DeleteKey(Prefix + GameSettings.LanguageKey);
            PlayerPrefs.DeleteKey(Prefix + GameSettings.DesiredFpsKey);
            PlayerPrefs.DeleteKey(Prefix + GameSettings.GameVolumeKey);
        }

        [Test]
        public void StartsAtSixtyFramesFullVolumeAndEverythingOn()
        {
            var settings = new GameSettings(Prefix);

            Assert.That(settings.DesiredFps, Is.EqualTo(60));
            Assert.That(settings.GameVolume, Is.EqualTo(1));
            foreach (Option option in System.Enum.GetValues(typeof(Option))) Assert.That(settings.Get(option), option.ToString());
        }

        [TestCase(SystemLanguage.English, GameSettings.English)]
        [TestCase(SystemLanguage.German, GameSettings.German)]
        [TestCase(SystemLanguage.French, GameSettings.French)]
        [TestCase(SystemLanguage.Japanese, GameSettings.English)]
        public void StartsInTheSystemsLanguageIfSupported(SystemLanguage system, int expected)
        {
            Assert.That(new GameSettings(Prefix, system).Language, Is.EqualTo(expected));
        }

        [Test]
        public void RemovesTheOldSettings()
        {
            PlayerPrefs.SetString(Prefix + "LudiqSavedVariables", "old");

            new GameSettings(Prefix);

            Assert.That(PlayerPrefs.HasKey(Prefix + "LudiqSavedVariables"), Is.False);
        }

        [Test]
        public void KeepsChangesAndReportsThem()
        {
            var settings = new GameSettings(Prefix, SystemLanguage.German);
            int changes = 0;
            settings.Changed += () => changes++;

            settings.Language = GameSettings.English;
            settings.DesiredFps = 90;
            settings.GameVolume = 0.25f;
            settings.Set(Option.Wildlife, false);

            Assert.That(changes, Is.EqualTo(4));
            var reloaded = new GameSettings(Prefix, SystemLanguage.German);
            Assert.That(reloaded.Language, Is.EqualTo(GameSettings.English));
            Assert.That(reloaded.DesiredFps, Is.EqualTo(90));
            Assert.That(reloaded.GameVolume, Is.EqualTo(0.25f));
            Assert.That(reloaded.Get(Option.Wildlife), Is.False);
            Assert.That(reloaded.Get(Option.Music));
        }
    }
}
