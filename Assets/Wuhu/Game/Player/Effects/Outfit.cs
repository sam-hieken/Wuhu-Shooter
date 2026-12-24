using UnityEngine;

namespace Wuhu
{
    // A character's two sets of clothes.
    public class Outfit : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the prefab
        [SerializeField] GameObject normalWear, swimsuit;
        [SerializeField] AudioClip changeSound;
#pragma warning restore 0649

        public bool Swimwear => swimsuit.activeSelf;

        public void Wear(bool swimwear, bool withSound)
        {
            swimsuit.SetActive(swimwear);
            normalWear.SetActive(!swimwear);
            if (withSound) UiSound.Play(changeSound, 1, ignorePause: false, bypassEffects: false);
        }
    }
}
