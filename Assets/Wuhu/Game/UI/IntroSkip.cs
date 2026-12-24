using UnityEngine;
using UnityEngine.Playables;

namespace Wuhu
{
    // Jumps ahead in the title's intro when a button is pressed.
    [RequireComponent(typeof(PlayableDirector))]
    public class IntroSkip : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] float skipTo;
#pragma warning restore 0649

        void Start() => Cursor.visible = false;

        void Update()
        {
            var director = GetComponent<PlayableDirector>();
            if (director.time < skipTo && MenuInput.AnyPressed()) director.time = skipTo;
        }
    }
}
