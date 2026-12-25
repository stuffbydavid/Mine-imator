/// @arg view
/// @arg radius
/// @arg [control]
/// @arg [position3d]

function view_control_move_pan(view, radius, control = e_view_control.POS_PAN, pos3d = null)
{
	var pos2d, end2d, radius2d, normal, pending;
	if (pos3d = null)
		pos3d = tl_edit.world_pos

	pos2d = view_shape_project(pos3d)
	end2d = view_shape_project(point3D_add(pos3d, point3D(0, 0, radius)))
	
	radius2d = ((radius / point3D_distance(pos3d, cam_from)) * content_height) / (cam_fov / 60)
	
	if (point3D_project_error)
		return 0
	
	normal = vec3_normalize(point3D_sub(cam_from, pos3d))
	pending = (window_busy = "render/control_click" && view_control_edit = control && view_control_edit_view = view)
	
	// Check state
	if (window_busy = "render/control")
	{
		if (view_control_edit != control || view_control_edit_view != view)
			return 0
		
		view_control_plane_update()
		
		if (mouse_left_released)
		{
			window_busy = ""
			view_control_edit = null
		}
	}
	else if (pending || view.control_mouseon_last = control)
	{
		// Left click
		if (mouse_left_pressed || (pending && mouse_move > 5))
		{
			view_control_edit = control
			view_control_edit_view = view

			if (control = e_view_control.POS_PAN && !pending && (tl_edit.type != e_tl_type.MODEL_PART || tl_edit.part_of = null) &&
				!tl_edit.parent_is_selected && !tl_edit.lock && tl_edit.value_type[e_value_type.TRANSFORM_POS])
				window_busy = "render/control_click"
			else
			{
				window_busy = "render/control"

				if (control = e_view_control.BEND_END_POS)
				{
					action_tl_play_break()
					view_control_value = point3D_copy(pos3d)
					ds_map_clear(view_control_bend_values)
				}
				else
					with (tl_edit)
						app.view_control_value = tl_value_get_vec3(e_value.POS_X)

				// Track from the start of panning
				view_control_plane_start(pos3d, normal)
			}
		}
		
		// Right click
		if (!pending && mouse_right_pressed && keyboard_check(vk_shift) && control != e_view_control.BEND_END_POS)
		{
			tl_value_set_start(action_tl_frame_pos_xyz, true)
			
			for (var i = X; i <= Z; i++)
				tl_value_set(e_value.POS_X + i, tl_value_default(e_value.POS_X + i), false)
			
			tl_value_set_done()
			
			app_mouse_clear()
		}
	}
	else
		draw_set_alpha(.6)
	
	view_shape_circle(pos3d, radius, null, view_3d_control_line_width)
	
	draw_set_alpha(1)
	
	if (place_tl = null && content_mouseon && (point_distance(pos2d[X], pos2d[Y], mouse_x - content_x, mouse_y - content_y) < radius2d))
		view.control_mouseon = control
}
