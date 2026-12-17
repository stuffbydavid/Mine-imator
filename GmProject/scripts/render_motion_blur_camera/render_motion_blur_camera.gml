function render_motion_blur_camera(owner, shutter)
{
	if (render_camera = null && (render_camera_effect_enabled = null || !render_camera_effect_enabled[e_cam_fx.SHAKE]))
		return null

	var center = timeline_marker;
	var interval = render_frame_interval(owner);
	var offset = (center < interval ? interval : -interval);
	var state = render_time_sample_begin(owner, offset);

	if (state = null)
		return null

	var strength = shutter / 360 * interval / abs(timeline_marker - center);

	render_world_start()

	var samplematrix = view_proj_matrix;

	render_world_done()
	render_time_sample_end(owner, center, state)

	if (array_equals(samplematrix, view_proj_matrix))
		return null

	var transform = matrix_multiply(matrix_inverse_ext(view_matrix), samplematrix);

	return [transform, strength]
}
