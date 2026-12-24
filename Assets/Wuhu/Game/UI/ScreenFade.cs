using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // Fading a black image in or out over a scene.
    public static class ScreenFade
    {
        // From one opacity of black to another, also reporting how far along it is (0 to 1).
        public static IEnumerator Fade(Image image, float from, float to, float seconds, System.Action<float> progress = null)
        {
            for (float elapsed = 0; elapsed < seconds;)
            {
                yield return null;
                elapsed += Time.unscaledDeltaTime;
                float done = Mathf.Clamp01(elapsed / seconds);
                image.color = new Color(0, 0, 0, Mathf.Lerp(from, to, done));
                progress?.Invoke(done);
            }
        }
    }
}
