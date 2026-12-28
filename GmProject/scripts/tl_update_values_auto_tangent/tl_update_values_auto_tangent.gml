/// @desc Returns the tangent at a keyframe without overshooting, relative to the current slope.
/// @arg sloperatio
/// @arg range
/// @arg neighborrange

function tl_update_values_auto_tangent(sloperatio, range, neighborrange)
{
	// Flat at peaks and holds
	if (sloperatio <= 0)
		return 0
	
	return 3 * (range + neighborrange) * sloperatio / (2 * range + neighborrange + (range + 2 * neighborrange) * sloperatio)
}
