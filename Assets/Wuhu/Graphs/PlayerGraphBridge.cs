using System;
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
        GameObject character;
        Action<CustomEventArgs> onCustomEvent;

        EventHook Hook => new EventHook(EventHooks.Custom, gameObject);

        void Awake()
        {
            player = GetComponent<Player>();
            onCustomEvent = OnCustomEvent;
        }

        void OnEnable()
        {
            player.Sensed += WriteSurroundings;
            player.Jumped += SendJump;
            EventBus.Register(Hook, onCustomEvent);
        }

        void OnDisable()
        {
            player.Sensed -= WriteSurroundings;
            player.Jumped -= SendJump;
            EventBus.Unregister(Hook, onCustomEvent);
        }

        void Start() => Variables.Scene(gameObject).Set("Player", gameObject);

        void FixedUpdate()
        {
            var scene = Variables.Scene(gameObject);
            if (scene.IsDefined("Paused")) player.Paused = scene.Get<bool>("Paused");
            if (scene.IsDefined("Gravity")) player.Settings.Gravity = scene.Get<float>("Gravity");

            // CharacterChooser picks the character at start.
            var variables = Variables.Object(gameObject);
            if (!variables.IsDefined("Character")) return;
            var chosen = variables.Get<GameObject>("Character");
            if (chosen == character) return;
            character = chosen;
            player.Character = chosen ? chosen.GetComponent<Animator>() : null;
        }

        void WriteSurroundings()
        {
            var variables = Variables.Object(gameObject);
            variables.Set("WaterLevel", player.WaterLevel);
            variables.Set("CanJump", player.NearGround);
            variables.Set("CanCoastJump", player.AtLedge);
        }

        void SendJump() => CustomEvent.Trigger(gameObject, "Jump");

        void OnCustomEvent(CustomEventArgs args)
        {
            if (args.name == "Teleport") player.Teleport((Vector3)args.arguments[0]);
        }
    }
}
