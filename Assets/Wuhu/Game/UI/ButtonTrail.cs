using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // The outline that grows and fades from a clicked button.
    [RequireComponent(typeof(Image))]
    public class ButtonTrail : MonoBehaviour
    {
        const float Step = 0.025f, End = 0.5f, Alpha = 0.3764706f;

        [SerializeField] float growth = 0.6f;
        [Tooltip("Degrees it turns while growing")]
        [SerializeField] float rotation;
        [SerializeField] float stepsPerSecond = 50;

        StepClock clock;
        bool started;
        float progress;

        void OnEnable()
        {
            started = false;
            progress = 0;
            SetAlpha(0);
        }

        public void Play()
        {
            SetAlpha(Alpha);
            transform.localScale = new Vector3(1.1f, 1.1f, 1);
            started = true;
        }

        void Update()
        {
            clock ??= new StepClock(stepsPerSecond);
            for (int steps = clock.Advance(Time.unscaledDeltaTime); steps > 0 && started; steps--) Advance();
        }

        void Advance()
        {
            if (progress >= End)
            {
                started = false;
                progress = 0;
                SetAlpha(0);
                return;
            }
            progress = Mathf.Clamp(progress + Step, 0, End);
            float scale = 1.1f + growth * progress;
            transform.localScale = new Vector3(scale, scale, 1);
            SetAlpha(Mathf.Lerp(Alpha, 0, progress * 2));
            if (rotation != 0) transform.localRotation = Quaternion.Euler(0, 0, Mathf.Lerp(0, rotation, progress * 2));
        }

        void SetAlpha(float alpha) => GetComponent<Image>().color = new Color(1, 1, 1, alpha);
    }
}
