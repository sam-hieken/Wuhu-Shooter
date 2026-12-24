using UnityEngine;

namespace Wuhu
{
    public class BloomSwitch : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
        [SerializeField] GameObject withBloom, withoutBloom;
#pragma warning restore 0649

        void OnEnable() => session.Settings.Changed += Apply;

        void OnDisable() => session.Settings.Changed -= Apply;

        void Start() => Apply();

        void Apply()
        {
            bool bloom = session.Settings.Get(Option.Bloom);
            withBloom.SetActive(bloom);
            withoutBloom.SetActive(!bloom);
        }
    }
}
