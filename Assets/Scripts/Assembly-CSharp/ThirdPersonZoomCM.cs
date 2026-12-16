using Unity.Cinemachine;
using UnityEngine;

public class ThirdPersonZoomCM : MonoBehaviour
{
	private CinemachineOrbitalFollow orbitalFollow;

	private void Start()
	{
		orbitalFollow = GetComponent<CinemachineOrbitalFollow>();
	}

	public void ChangeOrbits(float distance)
	{
		orbitalFollow.Orbits.Top.Height = distance;
		orbitalFollow.Orbits.Center.Radius = distance;
		orbitalFollow.Orbits.Bottom.Height = 0f - distance;
	}
}
