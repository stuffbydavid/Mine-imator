function render_time_sample_begin(owner, offset)
{
	var isviewport = (owner = view_main || owner = view_second);
	var center = timeline_marker;
	var marker = clamp(center + offset, 0, timeline_length);
	var camera = render_camera;

	if (marker = center || render_camera_crosses_cut(camera, min(center, marker), max(center, marker)))
		return null

	var keyframe = (camera != null ? camera.keyframe_current : null);
	var instant = (camera != null && camera.value[e_value.TRANSITION] = "instant");
	var fogshow = env_fog_show;

	timeline_marker = marker

	var savedenv = app_update_animate(true);

	var followcamera = (!isviewport || owner.camera = view_camera_active);

	// Seamless loops can change the evaluated keyframe pair
	var loopcut = (timeline_seamless_repeat && camera != null && keyframe != camera.keyframe_current &&
		(marker < center ? camera.value[e_value.TRANSITION] = "instant" : instant));

	if ((followcamera && timeline_camera != camera) || loopcut)
	{
		render_time_sample_end(owner, center, [fogshow, savedenv])

		return null
	}

	if (isviewport)
		env_fog_show = (env_fog_show && owner.fog)

	render_setup(render_target, camera, owner, render_width, render_height)

	return [fogshow, savedenv]
}
