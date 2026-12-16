using UnityEngine;

public class BoatFloat : MonoBehaviour
{
	public GameObject model;

	public Vector3 speed;

	public Vector3 multiplicator;

	public Vector3 offset;

	private Vector3 oldRotation;

	private Vector3 sinStep;

	private void Start()
	{
		oldRotation = model.transform.rotation.eulerAngles;
		sinStep = offset;
	}

	private void FixedUpdate()
	{
		sinStep += speed;
		model.transform.rotation = Quaternion.Euler(oldRotation.x + Mathf.Sin(sinStep.x) * multiplicator.x, oldRotation.y + Mathf.Sin(sinStep.y) * multiplicator.y, oldRotation.z + Mathf.Sin(sinStep.z) * multiplicator.z);
	}
}
