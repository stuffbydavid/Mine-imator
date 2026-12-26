/// @desc Returns the fraction of an animation to advance this frame.
/// @arg duration

function animation_step(duration)
{
	if (app.setting_reduced_motion)
		return 1
	
	// Don't skip animations on slow frames
	return min(delta_time / 1000, 25) / duration
}
