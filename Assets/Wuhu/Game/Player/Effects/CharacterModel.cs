using UnityEngine;

namespace Wuhu
{
    // Shows the character chosen on the menu.
    [RequireComponent(typeof(Player))]
    public class CharacterModel : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the prefab, and the session on the scene object
        [SerializeField] GameSession session;
        [Tooltip("In the order of the menu's characters")]
        [SerializeField] Animator[] characters;
#pragma warning restore 0649

        public Animator Chosen { get; private set; }

        void Start()
        {
            Chosen = characters[session ? session.Character : 0];
            Chosen.gameObject.SetActive(true);
            GetComponent<Player>().Character = Chosen;
        }
    }
}
