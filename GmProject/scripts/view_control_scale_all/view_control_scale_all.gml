/// @arg view
/// @arg matrix
/// @arg length

function view_control_scale_all(view, mat, len)
{
	var coord, size, cornerlen;
	coord = point3D_project(matrix_position(mat), view_proj_matrix, content_width, content_height)
	
	if (point3D_project_error)
		return 0
	
	// Match the projected size of the other controls
	size = len * abs(proj_matrix[5]) * content_height / (vec3_dot(point3D_sub(matrix_position(mat), cam_from), vec3_direction(cam_from, cam_to)) * 2)
	cornerlen = size * .3
	
	// Check state
	if (window_busy = "render/control")
	{
		if (view_control_edit != e_view_control.SCA_XYZ || view_control_edit_view != view)
			return 0
		
		coord = view_control_scale_coords
		view_control_scale_amount = point_distance((mouse_wrap_x * content_width) + mouse_x - content_x, (mouse_wrap_y * content_height) + mouse_y - content_y, view_control_scale_coords[X], view_control_scale_coords[Y]) / view_control_scale_start
	}
	else if (view.control_mouseon_last = e_view_control.SCA_XYZ)
	{
		// Left click
		if (mouse_left_pressed)
		{
			window_busy = "render/control"
			view_control_value_scale[X] = tl_edit.value[e_value.SCA_X]
			view_control_value_scale[Y] = tl_edit.value[e_value.SCA_Y]
			view_control_value_scale[Z] = tl_edit.value[e_value.SCA_Z]
			view_control_edit = e_view_control.SCA_XYZ
			view_control_edit_view = view
			view_control_scale_start = point_distance(mouse_x - content_x, mouse_y - content_y, coord[X], coord[Y])
			view_control_scale_amount = 1
			view_control_scale_coords[X] = coord[X]
			view_control_scale_coords[Y] = coord[Y]
			view_control_matrix = mat
		}
		
		// Right click
		if (mouse_right_pressed && keyboard_check(vk_shift))
		{
			axis_edit = X
			tl_value_set_start(action_tl_frame_scale, true)
			
			for (var i = X; i <= Z; i++)
				tl_value_set(e_value.SCA_X + i, tl_value_default(e_value.SCA_X + i), false)
			
			tl_value_set_done()
			app_mouse_clear()
		}
	}
	
	draw_set_color(c_control_white)
	
	if (view_control_edit = e_view_control.SCA_XYZ)
	{
		// Get the resulting scale, including snapping and limits
		var amount = view_control_scale_amount;
		if (view_control_value_scale[X] != 0)
			amount = tl_edit.value[e_value.SCA_X] / view_control_value_scale[X]
		
		// Original size
		draw_set_alpha(.35)
		view_shape_frame_draw(coord, size, cornerlen)
		
		// Distance from the center
		view_shape_line_draw(coord, point2D((mouse_wrap_x * content_width) + mouse_x - content_x, (mouse_wrap_y * content_height) + mouse_y - content_y))
		
		// New size
		draw_set_alpha(1)
		view_shape_frame_draw(coord, size * amount, cornerlen * amount)
	}
	else
	{
		draw_set_alpha(view.control_mouseon_last = e_view_control.SCA_XYZ ? 1 : .6)
		view_shape_frame_draw(coord, size, cornerlen)
	}
	
	// Check mouse, the corners are mirrored around the center
	if (place_tl = null && content_mouseon)
	{
		var mx, my;
		mx = abs(mouse_x - content_x - coord[X])
		my = abs(mouse_y - content_y - coord[Y])
		
		if (min(point_line_distance(size - cornerlen, size, size, size, mx, my), point_line_distance(size, size - cornerlen, size, size, mx, my)) < view_3d_control_width / 2)
			view.control_mouseon = e_view_control.SCA_XYZ
	}
	
	draw_set_color(c_white)
	draw_set_alpha(1)
}
