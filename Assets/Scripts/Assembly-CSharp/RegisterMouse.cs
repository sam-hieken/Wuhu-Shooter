using UnityEngine;
using UnityEngine.InputSystem;

public class RegisterMouse : MonoBehaviour
{
	public Vector3 mousePos;

	private void Update()
	{
		if (Mouse.current != null)
		{
			mousePos = Mouse.current.position.ReadValue();
		}
	}
}
