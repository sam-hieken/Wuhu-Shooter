using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    [RequireComponent(typeof(Scrollbar))]
    public class VolumeSlider : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
#pragma warning restore 0649

        void Awake() => GetComponent<Scrollbar>().onValueChanged.AddListener(Change);

        void OnEnable() => GetComponent<Scrollbar>().value = session.Settings.GameVolume;

        void Change(float volume)
        {
            session.Settings.GameVolume = volume;
            AudioListener.volume = volume;
        }
    }
}
