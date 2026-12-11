function view_control_scale(view)
{
	var len, arrowstart, arrowend, mat;
	
	// Arrow length
	len = point3D_distance(cam_from, tl_edit.world_pos) * view_3d_control_size * view_control_ratio
	
	arrowstart = ((setting_tool_move || setting_tool_rotate || setting_tool_transform) ? len/4 : 0)
	arrowend = len * .45
	
	// Create matrix
	mat = view_control_get_matrix(true)
	
	if (view_control_matrix != null && view_control_edit >= e_view_control.SCA_X && view_control_edit <= e_view_control.SCA_XYZ)
		mat = view_control_matrix
	
	// All axes
	view_control_scale_all(view, mat, len * .65)
	
	if (!frame_editor.transform.scale_all)
	{
		// Draw each axis
		view_control_scale_axis(view, e_view_control.SCA_X, e_value.SCA_X, c_control_red, arrowstart, arrowend, mat, X, vec3(0, -90, 0))
		view_control_scale_axis(view, e_view_control.SCA_Y, e_value.SCA_Y, (setting_z_is_up ? c_control_green : c_control_blue), arrowstart, arrowend, mat, Y, vec3(90, 0, 0))
		view_control_scale_axis(view, e_view_control.SCA_Z, e_value.SCA_Z, (setting_z_is_up ? c_control_blue : c_control_green), arrowstart, arrowend, mat, Z, vec3(0))
	
		// Draw each plane
		if (!setting_tool_move && !setting_tool_transform)
		{
			var ps, pe;
			ps = (len / 7)
			pe = ps + (len / 7.5)
	
			view_control_scale_plane(view, e_view_control.SCA_XY, point3D(1, 1, 0), (setting_z_is_up ? c_control_blue : c_control_green), mat, vec3(0, 0, 1), point3D(ps, ps, 0), point3D(pe, ps, 0), point3D(pe, pe, 0), point3D(ps, pe, 0)) // XY
			view_control_scale_plane(view, e_view_control.SCA_XZ, point3D(1, 0, 1), (setting_z_is_up ? c_control_green : c_control_blue), mat, vec3(0, 1, 0), point3D(ps, 0, ps), point3D(pe, 0, ps), point3D(pe, 0, pe), point3D(ps, 0, pe)) // XZ
			view_control_scale_plane(view, e_view_control.SCA_YZ, point3D(0, 1, 1), c_control_red, mat, vec3(1, 0, 0), point3D(0, ps, ps), point3D(0, pe, ps), point3D(0, pe, pe), point3D(0, ps, pe)) // YZ
	}
	}
	
	// Dragging plane
	if (window_busy = "render/control" && view_control_edit_view = view && view_control_edit >= e_view_control.SCA_XY && view_control_edit <= e_view_control.SCA_YZ)
	{
		mouse_cursor = cr_handpoint
		
		// Move
		if (!mouse_still)
		{
			var move, scale, snapval;
			move = ray_plane_intersect(cam_from, view_control_ray_dir, view_control_plane_origin, view_control_plane_normal)
			move = point3D_mul(point3D_sub(move, view_control_plane_origin), .125)
			move = vec3_mul_matrix(move, matrix_inverse_ext(mat))
			
			for (var i = 0; i <= Z; i++)
				move[i] *= (!view_control_move_flip_axis[i] ? 1 : -1)
			
			scale = vec3(0)
			if (transform_space != e_transform_space.GIMBAL)
				scale = point3D_copy(view_control_value_scale)
			
			snapval = (dragger_snap ? setting_snap_size_scale : snap_min)
			
			for (var i = X; i <= Z; i++)
			{
				if (i = Z && view_control_edit = e_view_control.SCA_XY)
					continue
				else if (i = Y && view_control_edit = e_view_control.SCA_XZ)
					continue
				else if (i = X && view_control_edit = e_view_control.SCA_YZ)
					continue
				
				// Snap distance? (Local snap)
				if (!setting_snap_absolute && dragger_snap)
					move[i] = snap(move[i], snapval)
				
				// Add object value
				scale[i] = view_control_value[i] + move[i]
				
				// Clamp value
				scale[i] = tl_value_clamp(e_value.SCA_X + i, scale[i])
				
				// Snap final value? (Absolute snap)
				if (setting_snap_absolute || !dragger_snap)
					scale[i] = snap(scale[i], snapval)
				
				// Get difference
				if (transform_space = e_transform_space.GIMBAL)
					scale[i] -= tl_edit.value[e_value.SCA_X + i]
			}
			
			// Update
			if (transform_space = e_transform_space.GIMBAL)
			{
				tl_value_set_start(action_tl_frame_scale_xyz, true)
				tl_value_set(e_value.SCA_X, scale[X], true)
				tl_value_set(e_value.SCA_Y, scale[Y], true)
				tl_value_set(e_value.SCA_Z, scale[Z], true)
				tl_value_set_done()
			}
			else
				view_control_scale_apply(scale, mat)
		}
		
		// Release
		if (!mouse_left)
		{
			window_busy = ""
			
			view_control_edit = null
			view_control_plane = false
			view_control_matrix = null
			
			ds_map_clear(view_control_scale_values)
		}
	}
	else if (window_busy = "render/control" && view_control_edit_view = view && view_control_edit >= e_view_control.SCA_X && view_control_edit <= e_view_control.SCA_Z) // Dragging single axis
	{
		mouse_cursor = cr_handpoint
		
		// Move
		var veclen = vec2_length(view_control_vec);
		if (veclen > 0 && !mouse_still)
		{
			var vecmouse, vecdot, move, snapval, newval;
			axis_edit = view_control_edit - e_view_control.SCA_X
			
			// Find move factor
			vecmouse = vec2(mouse_dx, mouse_dy)
			vecdot = vec2_dot(vec2_normalize(view_control_vec), vec2_normalize(vecmouse))
			view_control_move_distance += ((vec2_length(vecmouse) / veclen) * len * vecdot) * .05 * dragger_multiplier
			
			snapval = (dragger_snap ? setting_snap_size_scale : snap_min)
			move = view_control_move_distance
			
			if (!setting_snap_absolute && dragger_snap)
				move = snap(move, snapval)
			
			newval = view_control_value + move
			newval = tl_value_clamp(e_value.SCA_X + axis_edit, newval)
			
			if (setting_snap_absolute || !dragger_snap)
				newval = snap(newval, snapval)
			
			if (transform_space = e_transform_space.GIMBAL)
			{
				newval -= tl_edit.value[e_value.SCA_X + axis_edit]

				// Update the original scale channel
				tl_value_set_start(action_tl_frame_scale, true)
				tl_value_set(e_value.SCA_X + axis_edit, newval, true)
				tl_value_set_done()
			}
			else
			{
				var scale = point3D_copy(view_control_value_scale);
				scale[axis_edit] = newval
				view_control_scale_apply(scale, mat)
			}
		}
		
		// Release
		if (!mouse_left)
		{
			window_busy = ""
			
			view_control_edit = null
			view_control_matrix = null
			view_control_length = null
			view_control_move_distance = 0
			
			ds_map_clear(view_control_scale_values)
		}
	}
	
	// Is dragging(XYZ scale)
	if (view_control_edit_view = view && view_control_edit = e_view_control.SCA_XYZ)
	{
		mouse_cursor = cr_handpoint
		
		// Move
		if (!mouse_still)
		{
			var snapval, scaleval;
			snapval = (dragger_snap ? setting_snap_size_scale : snap_min)
			scaleval = view_control_scale_amount
			
			if (!setting_snap_absolute && dragger_snap)
				scaleval = snap(scaleval, snapval)
			
			scaleval = view_control_value_scale[X] * scaleval
			scaleval = tl_value_clamp(e_value.SCA_X, scaleval)
			
			if (setting_snap_absolute || !dragger_snap)
				scaleval = snap(scaleval, snapval)
			
			scaleval -= tl_edit.value[e_value.SCA_X]
			
			// Update
			axis_edit = X
			action_tl_frame_scale_all_axis(scaleval, true)
		}
		
		// Release
		if (!mouse_left)
		{
			// End dragging
			axis_edit = X
			action_tl_frame_scale_all_axis(0, false)
			
			window_busy = ""
			view_control_edit = null
			view_control_scale_amount = 1
			view_control_matrix = null
			view_control_length = null
			view_control_value = 0
		}
	}
}
