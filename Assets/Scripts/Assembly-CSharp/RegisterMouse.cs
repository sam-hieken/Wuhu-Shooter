using UnityEngine;

public class RegisterMouse : MonoBehaviour
{
	public Vector3 mousePos;

	private void Update()
	{
		mousePos = Input.mousePosition;
	}
}
