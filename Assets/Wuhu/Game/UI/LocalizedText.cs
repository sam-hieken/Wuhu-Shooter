using TMPro;
using UnityEngine;

namespace Wuhu
{
    [RequireComponent(typeof(TMP_Text))]
    public class LocalizedText : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
        [SerializeField] string[] text;
        [Tooltip("Optional, per language: the box's width, and a horizontal scale")]
        [SerializeField] Vector2[] widthAndScale;
#pragma warning restore 0649

        void OnEnable()
        {
            session.Settings.Changed += Show;
            Show();
        }

        void OnDisable() => session.Settings.Changed -= Show;

        void Show()
        {
            int language = session.Settings.Language;
            GetComponent<TMP_Text>().text = text[language];
            if (widthAndScale.Length == 0) return;
            var rect = (RectTransform)transform;
            rect.localScale = new Vector3(widthAndScale[language].y, 1, 1);
            rect.sizeDelta = new Vector2(widthAndScale[language].x, rect.sizeDelta.y);
        }
    }
}
