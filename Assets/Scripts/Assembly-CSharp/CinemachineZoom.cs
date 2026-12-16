using Unity.Cinemachine;
using UnityEngine;

public class CinemachineZoom : MonoBehaviour
{
	public float zoom1;

	public float zoom2;

	private CinemachineCamera vcam;

	private CinemachineInputAxisController input;

	private void Start()
	{
		vcam = GetComponent<CinemachineCamera>();
		input = GetComponent<CinemachineInputAxisController>();
	}

	private void FixedUpdate()
	{
		bool zoomed = Input.GetButton("Fire3");
		vcam.Lens.FieldOfView = zoomed ? zoom2 : zoom1;
		float speed = zoomed ? 45f : 300f;
		foreach (var controller in input.Controllers)
		{
			if (controller.Owner is CinemachinePanTilt)
			{
				// Keep the sign: the tilt axis is inverted with a negative gain.
				controller.Input.LegacyGain = Mathf.Sign(controller.Input.LegacyGain) * speed;
			}
		}
	}
}
