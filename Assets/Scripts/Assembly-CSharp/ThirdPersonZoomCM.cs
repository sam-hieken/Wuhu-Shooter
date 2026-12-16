using Cinemachine;
using UnityEngine;

public class ThirdPersonZoomCM : MonoBehaviour
{
	private CinemachineFreeLook freeLookCam;

	private void Start()
	{
		freeLookCam = GetComponent<CinemachineFreeLook>();
	}

	public void ChangeOrbits(float distance)
	{
		freeLookCam.m_Orbits[0].m_Height = distance;
		freeLookCam.m_Orbits[1].m_Radius = distance;
		freeLookCam.m_Orbits[2].m_Height = 0f - distance;
	}
}
