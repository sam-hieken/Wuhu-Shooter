using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // Fades out and goes back to the menu, which then fades in.
    public class QuitToMenu : MenuAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] Image fader;
#pragma warning restore 0649

        bool leaving;

        public override void Run()
        {
            if (leaving) return;
            leaving = true;
            StartCoroutine(Leave());
        }

        // Real time, because the game is paused.
        IEnumerator Leave()
        {
            yield return new WaitForSecondsRealtime(0.75f);
            yield return ScreenFade.Fade(fader, 0, 1, 0.4f);
            yield return new WaitForSecondsRealtime(0.1f);
            Time.timeScale = 1;
            GameSession.Load(1, session => session.FadeIn = true);
        }
    }
}
