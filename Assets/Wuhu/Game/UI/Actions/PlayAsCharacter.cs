using UnityEngine;

namespace Wuhu
{
    // Goes to the island as this character.
    public class PlayAsCharacter : LeaveMenu
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] int character;
        [SerializeField] GameObject loadingText;
#pragma warning restore 0649

        public int Character => character;

        protected override void Leave()
        {
            loadingText.SetActive(true);
            int chosen = character;
            GameSession.Load(2, session => session.Character = chosen);
        }
    }
}
