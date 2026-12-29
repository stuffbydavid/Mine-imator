/// @arg owner
/// @arg offset
/// @arg [cameraonly]

function render_time_sample_begin(owner, offset, cameraonly = false)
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
		marker = max(marker, 0)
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

	var checkactive, state;
	checkactive = (!isviewport || owner.camera = view_camera_active)
	cameraonly = (cameraonly && render_camera_only(cam, marker, checkactive))
	state = [ env_fog_show, null, abs(offset), cameraonly ]
	timeline_marker = marker

	// Skip animating the full project when only the camera is needed
	if (cameraonly)
		render_time_sample_camera(cam)
	else
		state[1] = app_update_animate(true)

	if (checkactive && timeline_camera != cam)
	{
		render_time_sample_end(owner, center, state)

		return null
	}

	if (!cameraonly)
	{
		if (isviewport)
			env_fog_show = (env_fog_show && owner.fog)

		render_setup(render_target, cam, owner, render_width, render_height)
	}

	return state
}
