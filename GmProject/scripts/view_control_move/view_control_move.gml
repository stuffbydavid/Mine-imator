function view_control_move(view)
{
	var len, arrowstart, arrowend, mat, moving;
	
	// Arrow length
	len = point3D_distance(cam_from, tl_edit.world_pos) * view_3d_control_size * view_control_ratio
	
	arrowstart = ((setting_tool_scale || setting_tool_transform) ? len - len/4 : len/7)
	arrowend = len
	
	// Create matrix
	moving = (window_busy = "render/control" && view_control_edit_view = view && view_control_edit >= e_view_control.POS_X && view_control_edit <= e_view_control.POS_PAN)
	mat = view_control_get_matrix()
	
	// Keep the movement axes fixed while IK changes the object's rotation
	if (moving && view_control_matrix != null)
	{
		mat = matrix_copy(view_control_matrix)
		mat[MAT_X] = tl_edit.matrix[MAT_X]
		mat[MAT_Y] = tl_edit.matrix[MAT_Y]
		mat[MAT_Z] = tl_edit.matrix[MAT_Z]
	}
	
	// Draw axis arrows
	view_control_move_axis(view, e_view_control.POS_X, e_value.POS_X, c_control_red, control_pos(arrowstart, arrowend, X, mat, true), control_pos(arrowstart, arrowend, X, mat, false))
	view_control_move_axis(view, e_view_control.POS_Y, e_value.POS_Y, (setting_z_is_up ? c_control_green : c_control_blue), control_pos(arrowstart, arrowend, Y, mat, true), control_pos(arrowstart, arrowend, Y, mat, false))
	view_control_move_axis(view, e_view_control.POS_Z, e_value.POS_Z, (setting_z_is_up ? c_control_blue : c_control_green), control_pos(arrowstart, arrowend, Z, mat, true), control_pos(arrowstart, arrowend, Z, mat, false))
	
	// Draw each plane
	var ps, pe;
	ps = (len / 7)
	pe = ps + (len / 7.5)
	
	view_control_move_pan(view, len / 10)
	view_control_move_plane(view, e_view_control.POS_XY, point3D(1, 1, 0), (setting_z_is_up ? c_control_blue : c_control_green), mat, vec3(0, 0, 1), point3D(ps, ps, 0), point3D(pe, ps, 0), point3D(pe, pe, 0), point3D(ps, pe, 0)) // XY
	view_control_move_plane(view, e_view_control.POS_XZ, point3D(1, 0, 1), (setting_z_is_up ? c_control_green : c_control_blue), mat, vec3(0, 1, 0), point3D(ps, 0, ps), point3D(pe, 0, ps), point3D(pe, 0, pe), point3D(ps, 0, pe)) // XZ
	view_control_move_plane(view, e_view_control.POS_YZ, point3D(0, 1, 1), c_control_red, mat, vec3(1, 0, 0), point3D(0, ps, ps), point3D(0, pe, ps), point3D(0, pe, pe), point3D(0, ps, pe)) // YZ
	
	if (!moving && window_busy = "render/control" && view_control_edit_view = view && view_control_edit >= e_view_control.POS_X && view_control_edit <= e_view_control.POS_PAN)
		view_control_matrix = matrix_copy(mat)
	
	// Dragging plane
	if (window_busy = "render/control" && view_control_edit_view = view && view_control_edit >= e_view_control.POS_XY && view_control_edit <= e_view_control.POS_PAN)
	{
		mouse_cursor = cr_handpoint
		
		// Move
		if (!mouse_still)
		{
			var move, pos, snapval;
			move = ray_plane_intersect(cam_from, view_control_ray_dir, view_control_plane_origin, view_control_plane_normal)
			move = point3D_sub(move, view_control_plane_origin)
			move = vec3_mul_matrix(move, matrix_inverse_ext(mat))
			
			if (transform_space != e_transform_space.GIMBAL)
			{
				var axes = vec3(view_control_edit != e_view_control.POS_YZ, view_control_edit != e_view_control.POS_XZ, view_control_edit != e_view_control.POS_XY);
				view_control_move_apply(move, mat, axes)
			}
			else
			{
				pos = point3D(0)
				snapval = (dragger_snap ? setting_snap_size_position : snap_min)

				for (var i = X; i <= Z; i++)
				{
					if (i = Z && view_control_edit = e_view_control.POS_XY)
						continue
					else if (i = Y && view_control_edit = e_view_control.POS_XZ)
						continue
					else if (i = X && view_control_edit = e_view_control.POS_YZ)
						continue

					// Snap distance? (Local snap)
					if (!setting_snap_absolute && dragger_snap)
						move[i] = snap(move[i], snapval)

					move[i] /= tl_edit.value_inherit[e_value.SCA_X + axis_edit]

					// Add object value
					pos[i] = view_control_value[i] + move[i]

					// Clamp value
					pos[i] = tl_value_clamp(e_value.POS_X + i, pos[i])

					// Snap final value? (Absolute snap)
					if (setting_snap_absolute || !dragger_snap)
						pos[i] = snap(pos[i], snapval)

					// Get difference
					pos[i] -= tl_edit.value[e_value.POS_X + i]
				}

				// Update
				tl_value_set_start(action_tl_frame_pos_xyz, true)
				tl_value_set(e_value.POS_X, pos[X], true)
				tl_value_set(e_value.POS_Y, pos[Y], true)
				tl_value_set(e_value.POS_Z, pos[Z], true)
				tl_value_set_done()
			}
		}
		
		// Release
		if (!mouse_left)
		{
			window_busy = ""
			view_control_edit = null
			view_control_plane = false
		}
	}
	else if (window_busy = "render/control" && view_control_edit_view = view && view_control_edit >= e_view_control.POS_X && view_control_edit <= e_view_control.POS_Z) // Dragging axis arrow
	{
		mouse_cursor = cr_handpoint
		
		// Move
		var veclen = vec2_length(view_control_vec);
		if (veclen > 0 && !mouse_still)
		{
			var vecmouse, vecdot, move, snapval, newval;
			move = vec3(0)
			axis_edit = view_control_edit - e_view_control.POS_X
			
			// Find move factor
			vecmouse = vec2(mouse_dx, mouse_dy)
			vecdot = vec2_dot(vec2_normalize(view_control_vec), vec2_normalize(vecmouse))
			view_control_move_distance += (vec2_length(vecmouse) / veclen) * len * vecdot * dragger_multiplier * negate(view_control_flip)
			
			snapval = (dragger_snap ? setting_snap_size_position : snap_min)
			
			if (!setting_snap_absolute && dragger_snap)
				move[axis_edit] = snap(view_control_move_distance, snapval)
			else
				move[axis_edit] = view_control_move_distance
			
			if (transform_space != e_transform_space.GIMBAL)
			{
				var axes = vec3(axis_edit = X, axis_edit = Y, axis_edit = Z);
				view_control_move_apply(move, mat, axes)
			}
			else
			{
				for (var i = X; i <= Z; i++)
				{
					move[i] /= tl_edit.value_inherit[e_value.SCA_X + axis_edit]

					newval[i] = view_control_value[i] + move[i]
					newval[i] = tl_value_clamp(e_value.POS_X + i, newval[i])

					if ((setting_snap_absolute && move[i] != 0) || !dragger_snap)
						newval[i] = snap(newval[i], snapval)

					newval[i] -= tl_edit.value[e_value.POS_X + i]
				}

				// Update
				tl_value_set_start(action_tl_frame_pos_xyz, true)
				tl_value_set(e_value.POS_X, newval[X], true)
				tl_value_set(e_value.POS_Y, newval[Y], true)
				tl_value_set(e_value.POS_Z, newval[Z], true)
				tl_value_set_done()
			}
		}
		
		// Release
		if (!mouse_left)
		{
			window_busy = ""
			view_control_edit = null
			view_control_value = 0
			view_control_flip = false
			view_control_move_distance = 0
		}
	}
	
	if (moving && !mouse_left)
		view_control_matrix = null
}
