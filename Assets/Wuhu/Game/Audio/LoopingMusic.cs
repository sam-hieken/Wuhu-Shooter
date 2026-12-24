using UnityEngine;

namespace Wuhu
{
    // Music with an intro: at the loop's end, jumps back to its start.
    [RequireComponent(typeof(AudioSource))]
    public class LoopingMusic : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] GameSession session;
        [SerializeField] float loopStart, loopEnd;
#pragma warning restore 0649

        AudioSource source;

        void Awake() => source = GetComponent<AudioSource>();

        void Start()
        {
            if (session.Settings.Get(Option.Music)) source.Play();
        }

        void Update()
        {
            if (!source.isPlaying) return;
            float time = Looped(source.time, loopStart, loopEnd);
            if (time != source.time) source.time = time;
        }

        public static float Looped(float time, float start, float end) => time >= end ? start : time;
    }
}
