using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // Starts the island from black, then allows pausing.
    [RequireComponent(typeof(Image))]
    public class IslandFadeIn : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PauseMenu pauseMenu;
        [Tooltip("Sounds that start as the picture appears")]
        [SerializeField] AudioSource[] sounds;
#pragma warning restore 0649

        IEnumerator Start()
        {
            yield return new WaitForSeconds(0.6f);
            foreach (var sound in sounds)
                if (sound.isActiveAndEnabled) sound.Play();
            yield return ScreenFade.Fade(GetComponent<Image>(), 1, 0, 0.4f);
            pauseMenu.AllowPausing();
        }
    }
}
