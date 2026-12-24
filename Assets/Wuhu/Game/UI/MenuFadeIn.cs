using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace Wuhu
{
    // Fades the menu in from black, when coming back from the island.
    [RequireComponent(typeof(Image))]
    public class MenuFadeIn : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
#pragma warning restore 0649

        IEnumerator Start()
        {
            if (!session.FadeIn) yield break;
            var image = GetComponent<Image>();
            image.color = Color.black;
            yield return new WaitForSeconds(0.2f);
            yield return ScreenFade.Fade(image, 1, 0, 0.4f);
            session.FadeIn = false;
        }
    }
}
