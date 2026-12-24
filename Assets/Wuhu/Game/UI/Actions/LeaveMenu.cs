using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // Fades the menu and its sound out, then does something else. Once.
    public abstract class LeaveMenu : MenuAction
    {
        const float Before = 0.75f, Fading = 0.4f, After = 0.4f, AmbientVolume = 0.3f;

#pragma warning disable 0649 // Set on the scene object
        [SerializeField] Image fader;
        [SerializeField] AudioSource music, ambientSound;
#pragma warning restore 0649

        bool leaving;

        public override void Run()
        {
            if (leaving) return;
            leaving = true;
            StartCoroutine(FadeOut());
        }

        IEnumerator FadeOut()
        {
            yield return new WaitForSeconds(Before);
            Fade();
            yield return ScreenFade.Fade(fader, 0, 1, Fading, done =>
            {
                music.volume = 1 - done;
                ambientSound.volume = AmbientVolume * (1 - done);
            });
            yield return new WaitForSeconds(After);
            Leave();
        }

        // Called as the fade starts.
        protected virtual void Fade() { }

        protected abstract void Leave();
    }
}
