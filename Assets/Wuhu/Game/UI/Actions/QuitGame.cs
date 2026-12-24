using UnityEngine;

namespace Wuhu
{
    public class QuitGame : LeaveMenu
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameObject seagull;
#pragma warning restore 0649

        protected override void Fade() => seagull.SetActive(false);

        protected override void Leave()
        {
            Application.Quit();
            Debug.Break(); // Quitting does nothing in the Editor, so pause there.
        }
    }
}
