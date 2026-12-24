using System.Collections;
using UnityEngine;

namespace Wuhu
{
    // A one-off 2D sound on a temporary source.
    public class UiSound : MonoBehaviour
    {
        // ignorePause: still heard while the game is paused, and skips the effects.
        public static void Play(AudioClip clip, float volume = 1, bool ignorePause = true, bool bypassEffects = true)
        {
            if (!clip) return;
            var sound = new GameObject(clip.name + " (sound)").AddComponent<UiSound>();
            var source = sound.gameObject.AddComponent<AudioSource>();
            source.playOnAwake = false;
            source.spatialBlend = 0;
            source.dopplerLevel = 0;
            source.clip = clip;
            source.volume = volume;
            source.ignoreListenerPause = ignorePause;
            source.bypassEffects = source.bypassReverbZones = source.bypassListenerEffects = bypassEffects;
            source.Play();
            sound.StartCoroutine(sound.DestroyAfter(clip.length + 0.25f));
        }

        // Real time, so it also goes while the game is paused.
        IEnumerator DestroyAfter(float seconds)
        {
            yield return new WaitForSecondsRealtime(seconds);
            Destroy(gameObject);
        }
    }
}
