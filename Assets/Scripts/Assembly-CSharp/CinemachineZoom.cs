using Unity.Cinemachine;
using UnityEngine;
using UnityEngine.InputSystem;

public class CinemachineZoom : MonoBehaviour
{
	public float zoom1;

	public float zoom2;

	private CinemachineCamera vcam;

	private CinemachineInputAxisController input;

	private InputAction zoom;

	private void Start()
	{
		vcam = GetComponent<CinemachineCamera>();
		input = GetComponent<CinemachineInputAxisController>();
		zoom = InputSystem.actions.FindAction("Explorer/Fire3", true);
	}

	private void FixedUpdate()
	{
		bool zoomed = zoom.IsPressed();
		vcam.Lens.FieldOfView = zoomed ? zoom2 : zoom1;
		float speed = zoomed ? 45f : 300f;
		foreach (var controller in input.Controllers)
		{
			if (controller.Owner is CinemachinePanTilt)
			{
				// Keep the sign: the tilt axis is inverted with a negative gain.
				controller.Input.Gain = Mathf.Sign(controller.Input.Gain) * speed;
			}
		}
	}
}
