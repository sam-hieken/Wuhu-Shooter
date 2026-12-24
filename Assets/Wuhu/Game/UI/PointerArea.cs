using System;
using UnityEngine;
using UnityEngine.EventSystems;

namespace Wuhu
{
    // Reports the pointer coming and going over this object.
    public class PointerArea : MonoBehaviour, IPointerEnterHandler, IPointerExitHandler
    {
        public event Action Entered, Exited;

        public void OnPointerEnter(PointerEventData eventData) => Entered?.Invoke();

        public void OnPointerExit(PointerEventData eventData) => Exited?.Invoke();
    }
}
