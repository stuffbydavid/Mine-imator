/// @arg view
/// @arg control
/// @arg valueid
/// @arg color
/// @arg matrix
/// @arg length

function view_control_rotate_axis(view, control, vid, color, mat, len)
{
	var detail, pos3d, pos2d, facevec, camvec, anglevis;
	detail = 64
	
	if (view_control_length != null)
		len = view_control_length
	
	// Get middle
	pos3d = point3D_mul_matrix(point3D(0), mat)
	pos2d = view_shape_project(pos3d)
	if (point3D_project_error)
		return 0
	
	facevec = vec3_normalize(vec3_mul_matrix(vec3(0, 0, 1), mat))
	camvec = vec3_normalize(point3D_sub(cam_from, pos3d))
	anglevis = abs(vec3_dot(facevec, camvec))
	
	var alpha = percent(anglevis, .05, .1);
	
	if ((window_busy = "render/control" && view_control_edit = control) || view.control_mouseon_last = control)
		alpha = 1
	
	if (alpha = 0)
		return 0
	
	draw_set_alpha(alpha)
	
	// Check state
	if (window_busy = "render/control")
	{
		if (view_control_edit != control || view_control_edit_view != view)
		{
			draw_set_color(c_white)
			draw_set_alpha(1)
			return 0
		}
		
		// Invert input and update the active wheel
		view_control_flip = (vec3_dot(facevec, camvec) < 0)
		view_control_pos = pos2d
		
		draw_set_color(c_white)
	}
	else if (view.control_mouseon_last = control)
	{
		// Left click
		if (mouse_left_pressed)
		{
			window_busy = "render/control"
			view_control_edit = control
			view_control_edit_view = view
			view_control_value = tl_edit.value[vid]
			view_control_flip = (vec3_dot(facevec, camvec) < 0)
			view_control_pos = pos2d
			view_control_matrix = mat
			view_control_length = len
			view_control_move_distance = 0
			view_control_history_started = false

			if (control >= e_view_control.ROT_X && control <= e_view_control.ROT_Z && transform_space != e_transform_space.GIMBAL)
			{
				view_control_rotation_angle = 0
				view_control_value = 0
				
				if (transform_space = e_transform_space.GLOBAL)
				{
					var orientation, axis1, axis2;
					orientation = tl_edit.matrix_rotation
					axis1 = (vid - e_value.ROT_X + 1) mod 3
					axis2 = (vid - e_value.ROT_X + 2) mod 3
					
					// Project onto the rotation plane, falling back when the first axis is perpendicular to it
					if (sqr(orientation[axis1 * 4 + axis1]) + sqr(orientation[axis1 * 4 + axis2]) > 0.000001)
						view_control_value = radtodeg(arctan2(-orientation[axis1 * 4 + axis2], orientation[axis1 * 4 + axis1]))
					else
						view_control_value = radtodeg(arctan2(orientation[axis2 * 4 + axis1], orientation[axis2 * 4 + axis2]))
				}
			}
		}
		
		// Right click
		if (mouse_right_pressed && keyboard_check(vk_shift))
		{
			if (control = e_view_control.ROT_X || control = e_view_control.ROT_Y || control = e_view_control.ROT_Z)
			{
				axis_edit = vid - e_value.ROT_X
				action_tl_frame_rot(0, false)
			}
			else if (control = e_view_control.BEND_X || control = e_view_control.BEND_Y || control = e_view_control.BEND_Z)
			{
				axis_edit = vid - e_value.BEND_ANGLE_X
				action_tl_frame_bend_angle(0, false)
			}
			else if (control = e_view_control.ROT_ANGLE_XY) 
				action_tl_frame_cam_rotate_angle_xy(0, false) 
			else if (control = e_view_control.ROT_ANGLE_Z) 
				action_tl_frame_cam_rotate_angle_z(0, false) 
			
			app_mouse_clear()
		}
		
		draw_set_color(c_white)
	}
	else
		draw_set_color(color)
	
	// Hide the half behind the center, opening up to a full circle when viewed from the front
	var hidden, start, points;
	hidden = 0
	if (view_control_edit != control)
	{
		hidden = pi / 2 * percent(radtodeg(arccos(min(1, anglevis))), 10, 40)
		
		// Hide slightly more from the side, where the ends would curl over themselves
		hidden += degtorad(10) * percent(anglevis, .3, .1)
	}
	
	// Start where the hidden part ends, with its middle at the point furthest away
	start = arctan2(-vec3_dot(vec3_mul_matrix(vec3(0, 1, 0), mat), camvec), -vec3_dot(vec3_mul_matrix(vec3(1, 0, 0), mat), camvec)) + hidden
	points = []
	
	for (var i = 0; i <= detail; i++)
	{
		var angle, point2d;
		angle = start + (pi - hidden) * 2 * i / detail
		
		// Convert position to screen
		point2d = view_shape_project(point3D_mul_matrix(point3D(cos(angle) * len, sin(angle) * len, 0), mat))
		if (point3D_project_error)
			break
		
		// Check mouse
		if (i > 0 && place_tl = null && content_mouseon && point_line_distance(points[i - 1][X], points[i - 1][Y], point2d[X], point2d[Y], mouse_x - content_x, mouse_y - content_y) < view_3d_control_width / 2)
			view.control_mouseon = control
		
		array_push(points, point2d)
	}
	
	view_shape_polyline(points, view_3d_control_line_width, true)
	
	draw_set_color(c_white)
	draw_set_alpha(1)
}
