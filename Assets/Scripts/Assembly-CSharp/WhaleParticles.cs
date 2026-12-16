using UnityEngine;

public class WhaleParticles : MonoBehaviour
{
	public ParticleSystem waterTrails;

	public ParticleSystem gush;

	public ParticleSystem splash;

	public ParticleSystem flipperTrails;

	public void waterTrailOn()
	{
		waterTrails.Play();
	}

	public void waterTrailOff()
	{
		waterTrails.Stop();
	}

	public void doGush()
	{
		gush.Play();
	}

	public void doSplash()
	{
		splash.Play();
	}

	public void flipperTrailOn()
	{
		flipperTrails.Play();
	}

	public void flipperTrailOff()
	{
		flipperTrails.Stop();
	}
}
