/// @desc Draws a pan handle for posing a model part through its endpoint.

function view_control_bend_move(view)
{
	var part, moving, bend, pos3d, radius, mat;
	part = tl_edit.model_part
	if (part = null || !part.bend_end_valid ||
		(!part.bend_axis[X] && !part.bend_axis[Y] && !part.bend_axis[Z]) || tl_edit.value[e_value.IK_TARGET] != null)
		return 0
	
	if (window_busy = "render/control" && view_control_edit != e_view_control.BEND_END_POS)
		return 0

	with (tl_edit)
		bend = vec3(value_inherit[e_value.BEND_ANGLE_X], value_inherit[e_value.BEND_ANGLE_Y], value_inherit[e_value.BEND_ANGLE_Z])

	// Keep the handle attached to the posed local endpoint
	pos3d = point3D_mul_matrix(model_part_get_bend_end(part, bend), tl_edit.matrix_render)
	radius = point3D_distance(cam_from, pos3d) * view_3d_control_size * view_control_ratio / 10
	moving = (window_busy = "render/control" && view_control_edit_view = view && view_control_edit = e_view_control.BEND_END_POS)
	mat = view_control_get_matrix()
	if (moving && view_control_matrix != null)
		mat = matrix_copy(view_control_matrix)

	view_control_move_pan(view, radius, e_view_control.BEND_END_POS, pos3d)

	var pos = view_shape_project(pos3d);
	if (!point3D_project_error)
		draw_circle_ext(pos[X] + 1, pos[Y] + 1, 6, false, 64, c_white, 1)

	if (window_busy = "render/control" && view_control_edit_view = view && view_control_edit = e_view_control.BEND_END_POS)
	{
		if (!moving)
			view_control_matrix = matrix_copy(mat)
		
		mouse_cursor = cr_handpoint

		if (!mouse_still)
		{
			var move = ray_plane_intersect(cam_from, view_control_ray_dir, view_control_plane_origin, view_control_plane_normal);
			move = vec3_mul_matrix(vec3_sub(move, view_control_plane_origin), matrix_inverse_ext(mat))
			view_control_bend_apply(move, mat)
		}
	}

	if (moving && !mouse_left)
	{
		view_control_matrix = null
		view_control_plane = false
	}
}
