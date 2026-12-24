using UnityEngine;
using UnityEngine.InputSystem;

namespace Wuhu
{
    // The drawn hand that stands in for the system's mouse cursor.
    public class MenuCursor : MonoBehaviour
    {
        void Update()
        {
            if (Mouse.current != null)
            {
                var mouse = Mouse.current.position.ReadValue();
                transform.position = new Vector3(mouse.x, mouse.y, 0);
            }
            Cursor.visible = false;
        }
    }
}
