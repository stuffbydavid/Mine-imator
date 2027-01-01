function render_motion_blur_camera(owner, strength)
{
	if (render_camera = null && (render_camera_effect_enabled = null || !render_camera_effect_enabled[e_cam_fx.SHAKE]))
		return null

	var center, interval, offset, state;
	center = timeline_marker
	interval = render_frame_interval(owner)
	offset = (center < interval ? interval : -interval)
	state = render_time_sample_begin(owner, offset, true)

	if (state = null)
		return null

	// Use elapsed sample time even when the marker wrapped across the loop
	strength *= interval / state[2]

	render_world_start()

	var samplemat, transform;
	samplemat = view_proj_matrix

	render_world_done()
	render_time_sample_end(owner, center, state)

	if (array_equals(samplemat, view_proj_matrix))
		return null

	transform = matrix_multiply(matrix_inverse_ext(view_matrix), samplemat)

	return [ transform, strength ]
}
