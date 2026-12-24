using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using NUnit.Framework;
using Unity.VisualScripting;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.LowLevel;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace Wuhu.Tests
{
    // Shared setup for Play Mode tests: a virtual keyboard, and putting back everything the game changes
    // outside the scene. The graphs write Saved variables to the user's real settings when Play Mode ends.
    public abstract class GameTest
    {
        // Errors the game already logged before these tests existed.
        static readonly IReadOnlyList<string> KnownErrors = new[]
        {
            "CursorWin",
            "InvalidCastException",
        };

        readonly List<string> errors = new List<string>();
        Keyboard keyboard;
        Key[] held = new Key[0];
        Dictionary<string, object> saved, application;
        InputSettings.BackgroundBehavior background;
        InputSettings.EditorInputBehaviorInPlayMode editorInput;
        readonly Dictionary<string, int> intPrefs = new Dictionary<string, int>();
        float? volume;
        CursorLockMode cursorLock;
        bool cursorVisible;

        [SetUp]
        public void SetUpGame()
        {
            saved = Snapshot(SavedVariables.merged);
            application = Snapshot(ApplicationVariables.runtime);
            SavePrefs();
            cursorLock = Cursor.lockState;
            cursorVisible = Cursor.visible;

            background = InputSystem.settings.backgroundBehavior;
            editorInput = InputSystem.settings.editorInputBehaviorInPlayMode;
            InputSystem.settings.backgroundBehavior = InputSettings.BackgroundBehavior.IgnoreFocus;
            InputSystem.settings.editorInputBehaviorInPlayMode =
                InputSettings.EditorInputBehaviorInPlayMode.AllDeviceInputAlwaysGoesToGameView;
            keyboard = InputSystem.AddDevice<Keyboard>("TestKeyboard");

            held = new Key[0];
            InputSystem.onBeforeUpdate += SendHeldKeys;

            errors.Clear();
            Application.logMessageReceived += Collect;
        }

        [TearDown]
        public void TearDownGame()
        {
            Application.logMessageReceived -= Collect;
            InputSystem.onBeforeUpdate -= SendHeldKeys;
            InputSystem.RemoveDevice(keyboard);
            InputSystem.settings.backgroundBehavior = background;
            InputSystem.settings.editorInputBehaviorInPlayMode = editorInput;

            Restore(SavedVariables.merged, saved);
            Restore(ApplicationVariables.runtime, application);
            RestorePrefs();
            Time.timeScale = 1;
            AudioListener.pause = false;
            Cursor.lockState = cursorLock;
            Cursor.visible = cursorVisible;
        }

        static IEnumerable<string> IntPrefs => ((Option[])Enum.GetValues(typeof(Option))).Select(GameSettings.Key)
            .Append(GameSettings.LanguageKey).Append(GameSettings.DesiredFpsKey);

        // The tests use the real settings, so they are put back afterwards.
        void SavePrefs()
        {
            intPrefs.Clear();
            foreach (var key in IntPrefs.Where(PlayerPrefs.HasKey)) intPrefs[key] = PlayerPrefs.GetInt(key);
            volume = PlayerPrefs.HasKey(GameSettings.GameVolumeKey) ? PlayerPrefs.GetFloat(GameSettings.GameVolumeKey) : (float?)null;
        }

        void RestorePrefs()
        {
            foreach (var key in IntPrefs) PlayerPrefs.DeleteKey(key);
            foreach (var pair in intPrefs) PlayerPrefs.SetInt(pair.Key, pair.Value);
            PlayerPrefs.DeleteKey(GameSettings.GameVolumeKey);
            if (volume.HasValue) PlayerPrefs.SetFloat(GameSettings.GameVolumeKey, volume.Value);
            PlayerPrefs.Save();
        }

        static Dictionary<string, object> Snapshot(VariableDeclarations variables) =>
            variables.ToDictionary(v => v.name, v => v.value);

        static void Restore(VariableDeclarations variables, Dictionary<string, object> values)
        {
            foreach (var pair in values) variables.Set(pair.Key, pair.Value);
        }

        void Collect(string message, string stackTrace, LogType type)
        {
            if (type != LogType.Error && type != LogType.Exception && type != LogType.Assert) return;
            if (!KnownErrors.Any(message.Contains)) errors.Add(message);
        }

        // Errors are checked by AssertNoNewErrors instead, so the known ones don't fail a test.
        // Set here because the test framework doesn't carry it over from SetUp.
        protected static IEnumerator LoadScene(string name)
        {
            LogAssert.ignoreFailingMessages = true;
            SceneManager.LoadScene(name);
            yield return null;
        }

        protected void AssertNoNewErrors() => Assert.That(errors, Is.Empty, "The game logged errors.");

        // Holds exactly these keys until the next call.
        protected void Hold(params Key[] keys)
        {
            held = keys;
            InputSystem.QueueStateEvent(keyboard, new KeyboardState(keys));
        }

        // The Input System releases every key of a device like this one when the Editor becomes the
        // active window, so switching windows during a test would otherwise let go of the held keys.
        void SendHeldKeys()
        {
            if (InputState.currentUpdateType == InputUpdateType.Dynamic)
                InputSystem.QueueStateEvent(keyboard, new KeyboardState(held));
        }

        protected IEnumerator Tap(Key key)
        {
            Hold(key);
            yield return null;
            yield return null;
            Hold();
            yield return null;
        }

        protected static IEnumerator Until(Func<bool> condition, float seconds, string what)
        {
            var end = Time.realtimeSinceStartup + seconds;
            while (!condition())
            {
                if (Time.realtimeSinceStartup > end) Assert.Fail($"Timed out after {seconds} s waiting for {what}.");
                yield return null;
            }
        }

        // Physics time, so it doesn't depend on the frame rate.
        protected static IEnumerator Seconds(float seconds)
        {
            var end = Time.fixedTime + seconds;
            while (Time.fixedTime < end) yield return new WaitForFixedUpdate();
        }
    }
}
