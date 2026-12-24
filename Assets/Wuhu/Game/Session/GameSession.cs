using System;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Wuhu
{
    // One per scene: the settings, and what the previous scene passed on.
    [DefaultExecutionOrder(-200)]
    public class GameSession : MonoBehaviour
    {
        GameSettings settings;

        public GameSettings Settings => settings ??= new GameSettings("", Application.systemLanguage);

        // The character chosen on the menu.
        public int Character { get; set; }
        // Whether this scene should fade in from black.
        public bool FadeIn { get; set; }

        void Start()
        {
            Apply();
            AudioListener.pause = false;
        }

        // The settings that live in the engine rather than in a scene object.
        public void Apply()
        {
            Application.targetFrameRate = Settings.DesiredFps;
            AudioListener.volume = Settings.GameVolume;
        }

        // Loads a scene and hands its session what it needs, before any Start there runs.
        public static void Load(int buildIndex, Action<GameSession> pass)
        {
            void Loaded(Scene scene, LoadSceneMode mode)
            {
                SceneManager.sceneLoaded -= Loaded;
                foreach (var root in scene.GetRootGameObjects())
                {
                    var session = root.GetComponentInChildren<GameSession>(true);
                    if (!session) continue;
                    pass(session);
                    return;
                }
                Debug.LogError($"No GameSession in {scene.name}");
            }

            SceneManager.sceneLoaded += Loaded;
            SceneManager.LoadScene(buildIndex);
        }
    }
}
