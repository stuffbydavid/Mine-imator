function render_camera_crosses_cut(camera, first, last)
{
	if (camera = null || !camera.animated)
		return false

	var keyframes = camera.keyframe_list;
	var count = ds_list_size(keyframes);
	var start = tl_keyframe_index_after(keyframes, first);
	var loopstart = (timeline_region_start != null ? timeline_region_start : 0);
	var loopend = (timeline_region_start != null ? timeline_region_end : timeline_length);

	for (var i = start; i < count; i++)
	{
		var keyframe = keyframes[|i];

		if (keyframe.position > last)
			break

		// The cut happens at this keyframe when the previous one uses Instant
		var previous = (i > 0 ? keyframes[|i - 1] : null);

		if (timeline_seamless_repeat && keyframe.position > loopstart && keyframe.position <= loopend &&
			(previous = null || previous.position < loopstart))
			previous = keyframes[|tl_keyframe_index_after(keyframes, loopend) - 1]

		if (previous != null && previous != keyframe && previous.value[e_value.TRANSITION] = "instant")
			return true
	}

	return false
}
