using UnityEngine;

namespace Wuhu
{
    // Water thrown up by each crawl stroke.
    [RequireComponent(typeof(ParticleSystem))]
    public class CrawlSplash : MonoBehaviour
    {
#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Player player;
        [SerializeField] CharacterModel model;
#pragma warning restore 0649

        void OnEnable() => model.Crawl += Splash;

        void OnDisable() => model.Crawl -= Splash;

        void Splash()
        {
            var velocity = player.Velocity;
            if (player.WaterLevel == 2 && Mathf.Abs(velocity.x) + Mathf.Abs(velocity.z) > 4)
                GetComponent<ParticleSystem>().Play();
        }
    }
}
