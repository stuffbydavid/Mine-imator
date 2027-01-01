function view_control_rotate(view)
{
	var len, xrot, yrot, zrot;
	len = point3D_distance(cam_from, tl_edit.world_pos) * view_3d_control_size * 0.6
	
	// Create matrices
	zrot = view_control_get_matrix()
	if (transform_space = e_transform_space.GIMBAL)
	{
		xrot = matrix_multiply(matrix_build(0, 0, 0, 0, -90, tl_edit.value[e_value.ROT_Z], 1, 1, 1), zrot)
		yrot = matrix_multiply(matrix_build(0, 0, 0, tl_edit.value[e_value.ROT_X] + 90, 0, tl_edit.value[e_value.ROT_Z], 1, 1, 1), zrot)
	}
	else
	{
		xrot = matrix_multiply(matrix_build(0, 0, 0, 0, -90, 0, 1, 1, 1), zrot)
		yrot = matrix_multiply(matrix_build(0, 0, 0, 90, 0, 0, 1, 1, 1), zrot)
	}
	
	// Draw each axis
	view_control_rotate_axis(view, e_view_control.ROT_X, e_value.ROT_X, c_control_red, xrot, len)
	view_control_rotate_axis(view, e_view_control.ROT_Y, e_value.ROT_Y, (setting_z_is_up ? c_control_green : c_control_blue), yrot, len)
	view_control_rotate_axis(view, e_view_control.ROT_Z, e_value.ROT_Z, (setting_z_is_up ? c_control_blue : c_control_green), zrot, len)
	
	// Is dragging
	if (window_busy = "render/control" && view_control_edit_view = view && view_control_edit >= e_view_control.ROT_X && view_control_edit <= e_view_control.ROT_Z)
	{
		mouse_cursor = cr_handpoint
		
		if (!mouse_still)
		{
			var ang, prevang, rot, snapval, axesang, newval;
			axis_edit = view_control_edit - e_view_control.ROT_X
			
			// Find rotate amount
			ang = point_direction(mouse_x - content_x, mouse_y - content_y, view_control_pos[X], view_control_pos[Y])
			prevang = point_direction(mouse_previous_x - content_x, mouse_previous_y - content_y, view_control_pos[X], view_control_pos[Y])
			rot = angle_difference_fix(ang, prevang) * negate(view_control_flip)
			view_control_move_distance += rot * dragger_multiplier
			
			snapval = (dragger_snap ? setting_snap_size_rotation : snap_min)
			axesang = view_control_move_distance
			
			if (!setting_snap_absolute && dragger_snap)
				axesang = snap(axesang, snapval)
			
			newval = view_control_value + axesang
			newval = tl_value_clamp(e_value.ROT_X + axis_edit, newval)
			
			if (setting_snap_absolute || !dragger_snap)
				newval = snap(newval, snapval)
			
			if (transform_space = e_transform_space.GIMBAL)
			{
				newval -= tl_edit.value[e_value.ROT_X + axis_edit]

				// Update the original Euler channel
				tl_value_set_start(action_tl_frame_rot, true)
				tl_value_set(e_value.ROT_X + axis_edit, newval, true)
				tl_value_set_done()
			}
			else
				view_control_rotate_apply(newval - view_control_value)
		}
		
		// Release
		if (!mouse_left)
		{
			window_busy = ""
			view_control_edit = null
			view_control_matrix = null
			view_control_length = null
			view_control_move_distance = 0
			view_control_value = 0
		}
	}
}
