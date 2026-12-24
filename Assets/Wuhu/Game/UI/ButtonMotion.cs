using UnityEngine;

namespace Wuhu
{
    // How a menu button grows on hover, dips when clicked and fades its colour.
    public class ButtonMotion
    {
        const float ScaleStep = 0.02f, FadeStep = 0.2f, DipStep = 0.04f, Dip = -0.1f;

        float extra;
        int click; // 0 resting, 1 dipping, 2 coming back

        public float Scale { get; private set; } = 1;
        public float Fade { get; private set; }
        public float Guy { get; private set; }

        public void Reset()
        {
            Scale = 1;
            extra = Fade = Guy = 0;
        }

        public void Click() => click = 1;

        public void Step(bool hover)
        {
            Scale = Mathf.Clamp(Scale + (hover ? ScaleStep : -ScaleStep) + extra, 1, 1.1f);
            Fade = Mathf.Clamp01(Fade + (hover ? FadeStep : -FadeStep));
            Guy = Mathf.Clamp01(Guy + (hover ? FadeStep : -FadeStep));
            if (click == 1)
            {
                extra = Mathf.Clamp(extra - DipStep, Dip, 0);
                if (extra <= Dip) click = 2;
            }
            else if (click == 2)
            {
                extra = Mathf.Clamp(extra + DipStep, Dip, 0);
                if (extra >= 0) click = 0;
            }
        }
    }
}
