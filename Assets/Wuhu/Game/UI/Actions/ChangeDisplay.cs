using UnityEngine;

namespace Wuhu
{
    public class ChangeDisplay : MenuAction
    {
        public override void Run()
        {
            if (Screen.fullScreen) Screen.fullScreen = false;
            else Screen.SetResolution(Screen.currentResolution.width, Screen.currentResolution.height, true);
        }
    }
}
