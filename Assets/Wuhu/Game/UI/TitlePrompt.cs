using System.Collections;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace Wuhu
{
    // The waving "press any button" text. Pressing one squashes it and continues to the menu.
    public class TitlePrompt : MonoBehaviour
    {
        const float IgnoreSeconds = 0.25f, SquashSeconds = 0.075f, LoadAfter = 1.5f, Drop = -18, Squashed = 0.6f;

#pragma warning disable 0649 // Set on the scene object
        [SerializeField] Image backdrop;
        [SerializeField] Sprite pressedBackdrop;
        [SerializeField] AudioSource sound;
#pragma warning restore 0649

        readonly StepClock clock = new StepClock(50);
        float startY, sine, offset;
        bool ready, pressed;

        void Start() => startY = transform.localPosition.y;

        void OnEnable() => StartCoroutine(IgnoreAtFirst());

        IEnumerator IgnoreAtFirst()
        {
            yield return new WaitForSeconds(IgnoreSeconds);
            ready = true;
        }

        void Update()
        {
            if (ready && !pressed && MenuInput.AnyPressed()) StartCoroutine(Press());

            for (int steps = clock.Advance(Time.deltaTime); steps > 0; steps--)
            {
                transform.localPosition = new Vector3(0, offset + (pressed ? 0 : Mathf.Sin(sine) * 3) + startY, 0);
                sine += 0.25f;
            }
        }

        IEnumerator Press()
        {
            pressed = true;
            backdrop.sprite = pressedBackdrop;
            sound.Play();
            yield return Squash(0, Drop, 1, Squashed);
            yield return Squash(Drop, 0, Squashed, 1);
            yield return new WaitForSeconds(LoadAfter);
            SceneManager.LoadScene(1);
        }

        IEnumerator Squash(float fromOffset, float toOffset, float fromHeight, float toHeight)
        {
            for (float elapsed = 0; elapsed < SquashSeconds;)
            {
                yield return null;
                elapsed += Time.deltaTime;
                float done = Mathf.Clamp01(elapsed / SquashSeconds);
                offset = Mathf.Lerp(fromOffset, toOffset, done);
                transform.localScale = new Vector3(1, Mathf.Lerp(fromHeight, toHeight, done), 1);
            }
        }
    }
}
