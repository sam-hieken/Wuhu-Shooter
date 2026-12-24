using UnityEngine;

namespace Wuhu
{
    // Objects that the player can switch off in the settings.
    public class OptionObjects : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
        [SerializeField] Option option;
        [SerializeField] GameObject content;
#pragma warning restore 0649

        void Start() => content.SetActive(session.Settings.Get(option));
    }
}
