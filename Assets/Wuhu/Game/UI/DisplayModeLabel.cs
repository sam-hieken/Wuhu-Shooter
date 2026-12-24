using TMPro;
using UnityEngine;

namespace Wuhu
{
    [RequireComponent(typeof(TMP_Text))]
    public class DisplayModeLabel : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
#pragma warning restore 0649

        // The window can change mode without the game asking, so look every frame.
        void Update() => GetComponent<TMP_Text>().text = Localized.DisplayMode(Screen.fullScreen, session.Settings.Language);
    }
}
