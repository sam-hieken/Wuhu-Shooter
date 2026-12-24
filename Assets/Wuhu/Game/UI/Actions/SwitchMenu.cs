using UnityEngine;

namespace Wuhu
{
    public class SwitchMenu : MenuAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] MenuPanel close, open;
#pragma warning restore 0649

        public override void Run() => close.SlideOut(open);
    }
}
