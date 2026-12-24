using UnityEngine;

namespace Wuhu
{
    public class ChangeFramerate : SettingAction
    {
        public override void Run()
        {
            Settings.DesiredFps = Next(Settings.DesiredFps);
            Application.targetFrameRate = Settings.DesiredFps;
        }

        // 30, 60, 90, 120 and round again.
        public static int Next(int fps) => fps >= 120 ? 30 : Mathf.Clamp(fps + 30, 30, 120);

        protected override string Value => Settings.DesiredFps.ToString();
    }
}
