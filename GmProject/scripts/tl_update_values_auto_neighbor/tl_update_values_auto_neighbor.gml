/// @desc Returns the closest keyframe before (-1) or after (1) another, or null if there is none or a cut is in between.
/// @arg keyframe
/// @arg direction

function tl_update_values_auto_neighbor(kf, dir)
{
	var kfcount, index;
	kfcount = ds_list_size(keyframe_list)
	index = tl_keyframe_index_after(keyframe_list, kf.position) - 1
	
	for (var k = 0; k < kfcount; k++)
	{
		index += dir
		if (keyframe_loop_start != null)
			index = (index + kfcount) mod kfcount
		else if (index < 0 || index >= kfcount)
			return null
		
		var otherkf, kffrom, kfto;
		otherkf = keyframe_list[|index]
		if (keyframe_loop_start != null && (otherkf.position < keyframe_loop_start || otherkf.position > keyframe_loop_end))
			continue
		
		kffrom = (dir < 0 ? otherkf : kf)
		kfto = (dir < 0 ? kf : otherkf)
		
		// Keyframes at the loop start and end share the same point in time
		if (tl_update_values_auto_range(kffrom, kfto) = 0)
		{
			kf = otherkf
			continue
		}
		
		return (kffrom.value[e_value.TRANSITION] = "instant" ? null : otherkf)
	}
	
	return null
}
