using System;
using UnityEngine;

namespace Wuhu
{
    // Step sounds matching the ground, and swimming strokes.
    [RequireComponent(typeof(AudioSource))]
    public class Footsteps : MonoBehaviour
    {
        const float Reach = 1.25f, SwimmingSpeed = 1.75f;
        // Water and Solid.
        const int Ground = 1 << 4 | 1 << 6;

        [Serializable]
        public struct Surface
        {
            public PhysicsMaterial material;
            public AudioClip[] steps;
        }

#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Player player;
        [SerializeField] CharacterModel model;
        [Tooltip("The first one is used until the player has stepped on another")]
        [SerializeField] Surface[] surfaces;
        [SerializeField] PhysicsMaterial water;
        [SerializeField] AudioClip[] swimStrokes, crawlStrokes;
#pragma warning restore 0649

        readonly StepSurface surface = new StepSurface();

        void OnEnable()
        {
            model.Step += Walk;
            model.Swim += Swim;
            model.Crawl += Crawl;
        }

        void OnDisable()
        {
            model.Step -= Walk;
            model.Swim -= Swim;
            model.Crawl -= Crawl;
        }

        void Walk() => Step(false);

        // forced: a landing, which is heard at full volume before the player counts as grounded.
        public void Step(bool forced)
        {
            if (!forced && !player.Grounded) return;
            if (!Physics.Raycast(transform.position, Vector3.down, out var hit, Reach, Ground)) return;
            var material = hit.collider.sharedMaterial;
            int found = Array.FindIndex(surfaces, s => s.material == material);
            int chosen = surface.Pick(found, Array.FindIndex(surfaces, s => s.material == water));
            Play(surfaces[chosen].steps, forced ? 1 : StepSurface.Volume(player.Velocity));
        }

        void Swim() => Stroke(swimStrokes, 0.5f);

        void Crawl() => Stroke(crawlStrokes, 0.7f);

        void Stroke(AudioClip[] clips, float volume)
        {
            var velocity = player.Velocity;
            if (player.WaterLevel == 2 && Mathf.Abs(velocity.x) + Mathf.Abs(velocity.z) > SwimmingSpeed) Play(clips, volume);
        }

        void Play(AudioClip[] clips, float volume)
        {
            var source = GetComponent<AudioSource>();
            source.clip = clips[UnityEngine.Random.Range(0, clips.Length)];
            source.volume = volume;
            source.Play();
        }
    }
}
