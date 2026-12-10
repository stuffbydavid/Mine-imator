/// @desc Rotates an object or camera orbit by dragging inside its rotation wheels.

function view_control_rotate_free(view, camera = false)
{
	var control;
	if (camera)
		control = e_view_control.ROT_ANGLE_FREE
	else
		control = e_view_control.ROT_FREE

	if (window_busy = "render/control")
	{
		if (view_control_edit != control || view_control_edit_view != view)
			return 0

		mouse_cursor = cr_handpoint

		// Derive one axis-angle rotation from the total drag
		if (!mouse_still && !mouse_left_pressed)
		{
			var axis, angle, rotmat;
			view_control_vec = vec2_add(view_control_vec, vec2_mul(vec2(mouse_dy, mouse_dx), .01 * dragger_multiplier))
			axis = vec3(view_control_vec[X], view_control_vec[Y], 0)

			if (dragger_snap)
				for (var i = X; i <= Y; i++)
					axis[i] = snap(axis[i], degtorad(setting_snap_size_rotation))

			angle = vec3_length(axis)
			rotmat = matrix_copy(MAT_IDENTITY)
			if (angle > 0)
			{
				rotmat = matrix_copy(matrix_create_axis_angle(vec3_mul(axis, 1 / angle), cos(angle)))

				// The cosine-only helper needs the sine sign to preserve direction across full turns
				if (sin(angle) > 0)
					rotmat = matrix_transpose(rotmat)
			}

			rotmat = matrix_multiply(matrix_multiply(matrix_inverse_ext(view_control_matrix), rotmat), view_control_matrix)

			// Replace the previous total rotation
			var change = matrix_multiply(matrix_inverse_ext(view_control_rotation_matrix), rotmat);
			if (camera)
				view_control_camera_apply(change)
			else
				view_control_rotate_apply(0, change)
			
			view_control_rotation_matrix = rotmat
		}

		if (!mouse_left)
		{
			window_busy = ""
			view_control_edit = null
			view_control_matrix = null
		}

		return 0
	}

	if (window_busy != "" || window_state != "" || place_tl != null || !content_mouseon || view.control_mouseon != null)
		return 0

	// Match the projected size of the rotation wheels
	var pos3d, pos, len, camdepth, radius, dis;
	if (camera)
	{
		pos3d = tl_edit.world_pos_rotate
		len = point3D_distance(cam_from, pos3d) * view_3d_control_size * 0.7
	}
	else
	{
		pos3d = tl_edit.world_pos
		len = point3D_distance(cam_from, pos3d) * view_3d_control_size * 0.6
	}

	pos = view_shape_project(pos3d)
	if (point3D_project_error)
		return 0

	camdepth = vec3_dot(point3D_sub(pos3d, cam_from), vec3_direction(cam_from, cam_to))
	radius = len * abs(proj_matrix[5]) * content_height / (camdepth * 2)
	dis = point_distance(pos[X], pos[Y], mouse_x - content_x, mouse_y - content_y)
	
	if (radius <= 0 || dis >= radius)
		return 0

	// Choose the closer center when the camera and orbit circles overlap
	if (camera && (setting_tool_rotate || setting_tool_transform) && !tl_edit.world_pos_2d_error)
	{
		var otherdis, otherdepth, otherradius;
		otherdis = point_distance(tl_edit.world_pos_2d[X], tl_edit.world_pos_2d[Y], mouse_x - content_x, mouse_y - content_y)
		otherdepth = vec3_dot(point3D_sub(tl_edit.world_pos, cam_from), vec3_direction(cam_from, cam_to))
		otherradius = point3D_distance(cam_from, tl_edit.world_pos) * view_3d_control_size * 0.6 * abs(proj_matrix[5]) * content_height / (otherdepth * 2)
		
		if (otherdis < min(otherradius, dis))
			return 0
	}

	view.control_mouseon = control

	if (!mouse_left_pressed)
	{
		draw_circle_ext(pos[X], pos[Y], radius, false, 64, c_white, .15)
		return 0
	}

	// Capture the camera axes with the projection's horizontal and vertical signs
	view_control_matrix = matrix_inverse_ext(view_matrix)
	for (var i = X; i <= Z; i++)
	{
		view_control_matrix[i] *= sign(proj_matrix[0])
		view_control_matrix[4 + i] *= sign(proj_matrix[5])
		view_control_matrix[8 + i] *= sign(proj_matrix[0] * proj_matrix[5])
		view_control_matrix[MAT_X + i] = 0
	}

	window_busy = "render/control"
	
	view_control_edit = control
	view_control_edit_view = view
	view_control_vec = vec2(0)
	view_control_rotation_matrix = matrix_copy(MAT_IDENTITY)
	view_control_history_started = false
	
	axis_edit = X
}
