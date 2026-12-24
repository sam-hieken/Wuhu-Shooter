using UnityEngine;

namespace Wuhu
{
    // A menu that slides in, and slides out to make way for the next one.
    public class MenuPanel : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PanelSide side;
        [Tooltip("Blocks clicks while menus change")]
        [SerializeField] GameObject clickBlocker;
        [SerializeField] bool movingIn;
        [SerializeField] float stepsPerSecond = 50;
#pragma warning restore 0649

        StepClock clock;
        MenuPanel next;
        bool movingOut;

        public bool Moving => movingIn || movingOut;

        public void SlideIn() => movingIn = true;

        public void SlideOut(MenuPanel then)
        {
            next = then;
            movingOut = true;
        }

        void Update()
        {
            clock ??= new StepClock(stepsPerSecond);
            for (int steps = clock.Advance(Time.unscaledDeltaTime); steps > 0 && gameObject.activeSelf; steps--) Step();
        }

        void Step()
        {
            if (!Moving) return;
            var position = transform.localPosition;
            bool arrived = PanelMotion.Step(ref position, side, movingIn);
            transform.localPosition = position;
            if (!arrived) return;

            if (movingIn)
            {
                movingIn = false;
                return;
            }
            movingOut = false;
            next.gameObject.SetActive(true);
            next.SlideIn();
            clickBlocker.SetActive(false);
            gameObject.SetActive(false);
        }
    }
}
