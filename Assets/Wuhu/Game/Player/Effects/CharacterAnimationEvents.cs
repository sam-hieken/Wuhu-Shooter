using System;
using UnityEngine;

namespace Wuhu
{
    // Receives the events placed in a character's animation clips.
    public class CharacterAnimationEvents : MonoBehaviour
    {
        public event Action Step, Swim, Crawl;

        // The method name the clips call.
        public void TriggerAnimationEvent(AnimationEvent animationEvent) => Raise(animationEvent.stringParameter);

        public void Raise(string name)
        {
            switch (name)
            {
                case "Step": Step?.Invoke(); break;
                case "Swim": Swim?.Invoke(); break;
                case "Crawl": Crawl?.Invoke(); break;
            }
        }
    }
}
