using System;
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
        Action then;

        public bool Moving => movingIn || then != null;

        public void SlideIn() => movingIn = true;

        public void SlideOut(MenuPanel next) => SlideOutThen(() =>
        {
            next.gameObject.SetActive(true);
            next.SlideIn();
        });

        // Slides out, hides itself and then does this.
        public void SlideOutThen(Action done) => then = done;

        // Puts it off screen at once, ready to slide in.
        public void MoveOffscreen()
        {
            movingIn = false;
            then = null;
            transform.localPosition = PanelMotion.Offscreen(side);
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
            var done = then;
            then = null;
            clickBlocker.SetActive(false);
            gameObject.SetActive(false);
            done();
        }
    }
}
