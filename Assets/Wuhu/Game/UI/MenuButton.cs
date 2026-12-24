using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // A button's looks, sounds and timing. What it does is a MenuAction.
    public class MenuButton : MonoBehaviour
    {
        const float ActAfter = 0.5f, ClickableAfter = 0.3f;

#pragma warning disable 0649 // Set on the scene object
        [Tooltip("The child that the pointer touches")]
        [SerializeField] PointerArea clicker;
        [SerializeField] Transform graphic;
        [SerializeField] AudioClip hoverSound, clickSound;
        [SerializeField] float hoverVolume = 1, clickVolume = 1;
        [SerializeField] bool clickable;
        [Tooltip("Can be clicked again, and acts at once")]
        [SerializeField] bool multiClick;
        [SerializeField] MenuAction action;

        [Header("Optional")]
        [SerializeField] Image background;
        [SerializeField] Color buttonColor, mouseoverColor;
        [SerializeField] Transform guy;
        [SerializeField] ButtonTrail trail;
        [SerializeField] GameObject clickBlocker;
        [SerializeField] GameSession session;
        [SerializeField] TMP_Text namePlate;
        [Tooltip("Shown on the name plate: one for all languages, or one per language")]
        [SerializeField] string[] names;
        [SerializeField] float stepsPerSecond = 50;
#pragma warning restore 0649

        readonly ButtonMotion motion = new ButtonMotion();
        StepClock clock;
        bool hover, pointerOver, clicked;
        // Seconds until the pending step, or 0. These only run while the button is active.
        float actIn, clickableIn;

        void Awake()
        {
            clicker.Entered += Enter;
            clicker.Exited += Exit;
            clicker.GetComponent<Button>().onClick.AddListener(Click);
        }

        void OnEnable()
        {
            hover = clicked = false;
            motion.Reset();
        }

        void Enter()
        {
            pointerOver = true;
            if (clicked) return;
            UiSound.Play(hoverSound, hoverVolume);
            hover = true;
            ShowName(true);
        }

        void Exit()
        {
            pointerOver = false;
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
            if (!clickable || clicked) return;
            clicked = true;
            UiSound.Play(clickSound, clickVolume);
            motion.Click();
            if (trail) trail.Play();
            if (clickBlocker) clickBlocker.SetActive(true);

            if (!multiClick)
            {
                actIn = ActAfter;
                return;
            }
            clickableIn = ClickableAfter;
            if (action) action.Run();
        }

        void Update()
        {
            if (Due(ref actIn) && action) action.Run();
            if (Due(ref clickableIn))
            {
                clicked = false;
                hover = pointerOver;
            }

            clock ??= new StepClock(stepsPerSecond);
            for (int steps = clock.Advance(Time.unscaledDeltaTime); steps > 0; steps--) motion.Step(hover);
            Show();
        }

        static bool Due(ref float remaining)
        {
            if (remaining <= 0) return false;
            remaining -= Time.unscaledDeltaTime;
            return remaining <= 0;
        }

        void Show()
        {
            graphic.localScale = new Vector3(motion.Scale, motion.Scale, 1);
            if (background) background.color = Color.Lerp(buttonColor, mouseoverColor, motion.Fade);
            if (guy) guy.localScale = new Vector3(1, motion.Guy, 1);
        }
    }
}
