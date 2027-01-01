/// @desc Returns the progress of a value using a cubic Hermite curve with monotone tangents, without overshooting the keyframes.
/// @arg valueid

function tl_update_values_auto_progress(vid)
{
	// Colors, text and objects can't be used for tangents
	if (vid > e_value.BEND_ANGLE_Z &&
		(tl_value_is_color(vid) || tl_value_is_string(vid) || tl_value_is_obj(vid) || vid = e_value.ITEM_NAME || vid = e_value.ENV_FOG_OBJECT_COLOR))
		return keyframe_progress_ease
	
	var curval, nextval, range, slope;
	curval = keyframe_current.value[vid]
	nextval = keyframe_next.value[vid]
	if (curval = nextval)
		return keyframe_progress_ease
	
	range = tl_update_values_auto_range(keyframe_current, keyframe_next)
	slope = (nextval - curval) / range
	
	// Flat at the first/last keyframe
	var tangentstart, tangentend, neighborslope, neighborrange;
	tangentstart = 0
	tangentend = 0
	
	if (keyframe_auto_prev != null)
	{
		neighborrange = tl_update_values_auto_range(keyframe_auto_prev, keyframe_current)
		neighborslope = (curval - keyframe_auto_prev.value[vid]) / neighborrange
		tangentstart = tl_update_values_auto_tangent(neighborslope / slope, range, neighborrange)
	}
	
	if (keyframe_auto_next != null)
	{
		neighborrange = tl_update_values_auto_range(keyframe_next, keyframe_auto_next)
		neighborslope = (keyframe_auto_next.value[vid] - nextval) / neighborrange
		tangentend = tl_update_values_auto_tangent(neighborslope / slope, range, neighborrange)
	}
	
	var t, t2, t3;
	t = keyframe_progress
	t2 = t * t
	t3 = t2 * t
	
	return tangentstart * (t3 - 2 * t2 + t) + (3 * t2 - 2 * t3) + tangentend * (t3 - t2)
}
