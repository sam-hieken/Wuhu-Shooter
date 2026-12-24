using UnityEngine;

namespace Wuhu
{
    public class TurnPage : MenuAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] PagedInfo pages;
        [SerializeField] bool forth;
#pragma warning restore 0649

        public override void Run() => pages.Turn(forth);
    }
}
