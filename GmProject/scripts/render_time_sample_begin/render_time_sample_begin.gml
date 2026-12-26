function render_time_sample_begin(owner, offset)
{
	var isviewport, center, marker, cam;
	isviewport = (owner = view_main || owner = view_second)
	center = timeline_marker
	marker = center + offset
	cam = render_camera

	var loopstart, loopend, wrapped;
	if (timeline_region_start != null)
	{
		loopstart = timeline_region_start
		loopend = timeline_region_end
	}
	else
	{
		loopstart = 0
		loopend = timeline_length
	}

	// Only wrap samples when the playhead is inside the seamless region
	wrapped = false
	if (timeline_seamless_repeat && center >= loopstart && center < loopend)
	{
		wrapped = (marker < loopstart || marker >= loopend)
		if (wrapped)
			marker = loopstart + mod_fix(marker - loopstart, loopend - loopstart)
	}
	else
	{
		loopstart = null
		marker = clamp(marker, 0, timeline_length)
		offset = marker - center
	}

	if (marker = center)
		return null

	// Check cuts in playback order, including both sides of a wrapped interval
	var startframe, endframe;
	if (offset < 0)
	{
		startframe = marker
		endframe = center
	}
	else
	{
		startframe = center
		endframe = marker
	}

	if (wrapped && abs(offset) >= loopend - loopstart)
		startframe = endframe

	if (render_camera_crosses_cut(cam, startframe, endframe, loopstart, loopend, wrapped))
		return null

	var fogshow, savedenv;
	fogshow = env_fog_show

	timeline_marker = marker
	savedenv = app_update_animate(true)

	if ((!isviewport || owner.camera = view_camera_active) && timeline_camera != cam)
	{
		render_time_sample_end(owner, center, [ fogshow, savedenv ])

		return null
	}

	if (isviewport)
		env_fog_show = (env_fog_show && owner.fog)

	render_setup(render_target, cam, owner, render_width, render_height)

	return [ fogshow, savedenv, abs(offset) ]
}
