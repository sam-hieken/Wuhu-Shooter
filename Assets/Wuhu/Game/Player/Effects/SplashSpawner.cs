using UnityEngine;

namespace Wuhu
{
    // A big splash when the player hits water fast.
    [RequireComponent(typeof(TouchSensor))]
    public class SplashSpawner : MonoBehaviour
    {
        const float Lasts = 4.5f, Pause = 1;

#pragma warning disable 0649 // Set on the prefab
        [SerializeField] Player player;
        [SerializeField] GameObject splash;
#pragma warning restore 0649

        float again;

        void OnEnable()
        {
            var water = GetComponent<TouchSensor>();
            water.Entered += Check;
            water.Exited += Check;
        }

        void OnDisable()
        {
            var water = GetComponent<TouchSensor>();
            water.Entered -= Check;
            water.Exited -= Check;
        }

        void Update() => again -= Time.deltaTime;

        void Check()
        {
            if (!GetComponent<TouchSensor>().Touching || player.Velocity.y > -8 || again > 0) return;
            again = Pause;
            Destroy(Instantiate(splash, transform.position, Quaternion.identity), Lasts);
        }
    }
}
