using Cinemachine;
using UnityEngine;

public class CinemachineZoom : MonoBehaviour
{
	public float zoom1;

	public float zoom2;

	private CinemachineVirtualCamera vcam;

	private void Start()
	{
		vcam = GetComponent<CinemachineVirtualCamera>();
	}

	private void FixedUpdate()
	{
		if (Input.GetButton("Fire3"))
		{
			vcam.m_Lens.FieldOfView = zoom2;
			vcam.GetCinemachineComponent<CinemachinePOV>().m_HorizontalAxis.m_MaxSpeed = 45f;
			vcam.GetCinemachineComponent<CinemachinePOV>().m_VerticalAxis.m_MaxSpeed = 45f;
		}
		else
		{
			vcam.m_Lens.FieldOfView = zoom1;
			vcam.GetCinemachineComponent<CinemachinePOV>().m_HorizontalAxis.m_MaxSpeed = 300f;
			vcam.GetCinemachineComponent<CinemachinePOV>().m_VerticalAxis.m_MaxSpeed = 300f;
		}
	}
}
