/// @arg camera
/// @arg startframe
/// @arg endframe
/// @arg loopstart
/// @arg loopend
/// @arg wrapped

function render_camera_crosses_cut(cam, startframe, endframe, loopstart, loopend, wrapped)
{
	// Check parent hierarchy
	for (var tl = cam; tl != null && tl != app; tl = tl.parent)
	{
		if (tl.animated)
		{
			var kflist, count, start, nextindex;
			kflist = tl.keyframe_list
			count = ds_list_size(kflist)
			nextindex = tl_keyframe_index_after(kflist, startframe)

			// Include a keyframe exactly at the loop start when crossing the seam
			if (wrapped)
				start = max(0, tl_keyframe_index_after(kflist, loopstart) - 1)
			else
				start = nextindex

			for (var i = start; i < count; i++)
			{
				var kf, prev;
				kf = kflist[|i]

				if (kf.position > (wrapped ? loopend : endframe))
					break
				
				if (wrapped && kf.position < loopstart)
					continue

				// Skip the part of the loop outside the sampled interval
				if (wrapped && kf.position > endframe && i < nextindex)
				{
					i = nextindex - 1
					continue
				}

				// The cut happens at this keyframe when the previous one uses Instant
				prev = (i > 0 ? kflist[|i - 1] : null)
				if (loopstart != null && (prev = null || prev.position < loopstart))
					prev = kflist[|tl_keyframe_index_after(kflist, loopend) - 1]

				if (prev != null && prev != kf && prev.value[e_value.TRANSITION] = "instant")
					return true
			}
		}

		if (!tl.inherit_position && !tl.inherit_rotation && !tl.inherit_scale)
			break
	}

	return false
}
