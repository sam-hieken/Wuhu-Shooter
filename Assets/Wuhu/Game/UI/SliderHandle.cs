using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // The volume slider's handle grows while the pointer is on it.
    public class SliderHandle : MonoBehaviour, IPointerEnterHandler, IPointerExitHandler
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] Transform graphic;
        [SerializeField] AudioClip hoverSound;
#pragma warning restore 0649

        readonly StepClock clock = new StepClock(50);
        bool hover;
        float scale = 1;

        void OnEnable()
        {
            hover = false;
            scale = 1;
        }

        public void OnPointerEnter(PointerEventData eventData)
        {
            hover = true;
            // Not while dragging the handle.
            if (Mouse.current == null || !Mouse.current.leftButton.isPressed) UiSound.Play(hoverSound, 1, false);
        }

        public void OnPointerExit(PointerEventData eventData) => hover = false;

        void Update()
        {
            for (int steps = clock.Advance(Time.unscaledDeltaTime); steps > 0; steps--)
                scale = Mathf.Clamp(scale + (hover ? 0.1f : -0.1f), 1, 1.5f);
            graphic.localScale = new Vector3(scale, scale, 1);
        }
    }
}
