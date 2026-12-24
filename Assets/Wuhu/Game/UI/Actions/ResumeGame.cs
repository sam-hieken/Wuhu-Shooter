using UnityEngine;

namespace Wuhu
{
    public class ResumeGame : MenuAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PauseMenu pauseMenu;
#pragma warning restore 0649

        public override void Run() => pauseMenu.Resume();
    }
}
