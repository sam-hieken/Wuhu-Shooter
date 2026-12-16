using PathCreation;
using UnityEngine;

public class FollowPath : MonoBehaviour
{
	public PathCreator pathCreator;

	public float speed = 5f;

	public bool xRotation = true;

	public float offset;

	private float distanceTravelled;

	private void Update()
	{
		distanceTravelled += speed * Time.deltaTime;
		base.transform.position = pathCreator.path.GetPointAtDistance(offset + distanceTravelled);
		if (xRotation)
		{
			base.transform.rotation = Quaternion.Euler(pathCreator.path.GetRotationAtDistance(offset + distanceTravelled).eulerAngles.x, pathCreator.path.GetRotationAtDistance(offset + distanceTravelled).eulerAngles.y, 0f);
		}
		else
		{
			base.transform.rotation = Quaternion.Euler(0f, pathCreator.path.GetRotationAtDistance(offset + distanceTravelled).eulerAngles.y, 0f);
		}
	}
}
