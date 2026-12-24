using Unity.VisualScripting;
using UnityEngine;

namespace Wuhu.Graphs
{
    // The only link between the player and the graphs that haven't been replaced yet.
    [DefaultExecutionOrder(-100)] // Read the graphs' state before the player moves.
    [RequireComponent(typeof(Player))]
    public sealed class PlayerGraphBridge : MonoBehaviour
    {
        Player player;

        void Awake() => player = GetComponent<Player>();

        void OnEnable()
        {
            player.Sensed += WriteSurroundings;
            player.Jumped += SendJump;
        }

        void OnDisable()
        {
            player.Sensed -= WriteSurroundings;
            player.Jumped -= SendJump;
        }

        void WriteSurroundings()
        {
            var variables = Variables.Object(gameObject);
            variables.Set("WaterLevel", player.WaterLevel);
            variables.Set("CanJump", player.NearGround);
            variables.Set("CanCoastJump", player.AtLedge);
        }

        void SendJump() => CustomEvent.Trigger(gameObject, "Jump");
    }
}
