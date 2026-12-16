using UnityEngine;
using UnityEngine.Rendering;

public class ScaleLensFlare : MonoBehaviour
{
	public LensFlareComponentSRP flare;

	public float desiredSize;

	private void Update()
	{
		flare.scale = desiredSize;
	}
}
