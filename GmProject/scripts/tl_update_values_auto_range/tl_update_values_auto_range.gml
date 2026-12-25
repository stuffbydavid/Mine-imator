/// @desc Returns the frames between two keyframes, which may cross the loop seam.
/// @arg keyframefrom
/// @arg keyframeto

function tl_update_values_auto_range(kffrom, kfto)
{
	var range = kfto.position - kffrom.position;
	if (keyframe_loop_start != null && range <= 0)
		range += keyframe_loop_end - keyframe_loop_start
	
	return range
}
