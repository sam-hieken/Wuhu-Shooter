using UnityEngine;

public class Rotate : MonoBehaviour
{
	public GameObject model;

	public Vector3 eulers;

	private void FixedUpdate()
	{
		if (model.activeSelf)
		{
			model.transform.Rotate(eulers);
		}
	}
}
