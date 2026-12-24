using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // A spot on the quick travel map: a pulsing dot.
    public class TravelPoint : MonoBehaviour
    {
        const float TravelAfter = 0.6f;

#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PauseMenu pauseMenu;
        [SerializeField] Vector3 destination;
        [Tooltip("The child that the pointer touches")]
        [SerializeField] PointerArea clicker;
        [SerializeField] Image dot;
        [SerializeField] AudioClip hoverSound, clickSound;
        [SerializeField] float hoverVolume = 1, clickVolume = 1;
        [SerializeField] GameObject clickBlocker;

        [Header("Optional")]
        [SerializeField] ButtonTrail trail;
        [SerializeField] GameSession session;
        [SerializeField] TMP_Text namePlate;
        [SerializeField] string[] names;
#pragma warning restore 0649

        readonly StepClock clock = new StepClock(60);
        bool hover, clicked, fading;
        float scale = 1, highlight, pulse = 0.5f, travelIn;

        public Vector3 Destination => destination;

        void Awake()
        {
            clicker.Entered += Enter;
            clicker.Exited += Exit;
            clicker.GetComponent<Button>().onClick.AddListener(Click);
        }

        void OnEnable()
        {
            hover = clicked = fading = false;
            scale = 1;
            travelIn = 0;
        }

        void Enter()
        {
            if (clicked) return;
            UiSound.Play(hoverSound, hoverVolume);
            hover = true;
            ShowName(true);
        }

        void Exit()
        {
            if (clicked) return;
            hover = false;
            ShowName(false);
        }

        void ShowName(bool show)
        {
            if (!namePlate || names.Length == 0) return;
            namePlate.SetText(show ? names[names.Length == 1 ? 0 : session.Settings.Language] : "");
        }

        void Click()
        {
            if (clicked) return;
            clicked = true;
            clickBlocker.SetActive(true);
            UiSound.Play(clickSound, clickVolume);
            if (trail) trail.Play();
            travelIn = TravelAfter;
        }

        void Update()
        {
            if (travelIn > 0)
            {
                travelIn -= Time.unscaledDeltaTime;
                if (travelIn <= 0) pauseMenu.TravelTo(destination);
            }
            for (int steps = clock.Advance(Time.unscaledDeltaTime); steps > 0; steps--) Step();
        }

        void Step()
        {
            scale = Mathf.Clamp(scale + (hover ? 0.2f : -0.2f), 1, 2);
            highlight = Mathf.Clamp01(highlight + (hover ? 0.2f : -0.2f));
            dot.transform.localScale = new Vector3(scale, scale, 1);
            dot.color = new Color(1, 1, 1, Mathf.Clamp(pulse + highlight, 0.25f, 1));

            pulse += fading ? -0.02f : 0.02f;
            if (pulse >= 0.75f) fading = true;
            else if (pulse <= 0.25f) fading = false;
        }
    }
}
