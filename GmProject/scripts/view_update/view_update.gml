/// @arg view
/// @arg camera

function view_update(view, cam)
{
	if (timeline_move_obj != null)
		return 0
	
	// Camera object disabled while placing or object locked
	var editcamobj, buildedited;
	editcamobj = false
	buildedited = false
	
	if (cam)
		editcamobj = (place_tl = null && !place_build && !cam.lock)

	if (mouse_left_pressed || mouse_right_pressed)
		view.navgizmo_dragged = false
		
	// Real-time view setting
	if (debug_realtime_views)
	{
		view.update = true
		view.update_gizmos = true
	}
	
	// Refresh when the viewport size, camera or display options change
	if (!surface_exists(view.surface) ||
		view.surface_width != content_width || view.surface_height != content_height ||
		view.surface_renderer != view.renderer || view.surface_camera_last != cam ||
		view.surface_particles != view.particles || view.surface_effects != view.effects ||
		view.surface_fog_enabled != view.fog ||
		view.surface_gizmos_enabled != view.gizmos || view.surface_transparent_background != view.transparent_background)
	{
		view_changed(view)
	}
	
	// Mouse enters or leaves view in build mode
	if (place_build)
	{
		if (!build_first_person && view.surface_mouseon != content_mouseon)
			view_changed(view)
	
		view.surface_mouseon = content_mouseon
	}
	
	// Work camera changed
	if (!cam && (!build_first_person || view = view_main) &&
		(!vec3_equals(view.surface_cam_work_from, cam_work_from) ||
		view.surface_cam_work_angle[@ X] != cam_work_angle_look_xy || view.surface_cam_work_angle[@ Y] != cam_work_angle_look_z ||
		view.surface_cam_work_angle[@ Z] != cam_work_roll))
	{
		view_changed(view)
	}
	
	// Mouse press
	if (!window_place && content_mouseon && (mouse_left_pressed || mouse_right_pressed || mouse_left_released || mouse_right_released))
		view_changed(view)
	
	// Refresh gizmo hover only when the mouse moves or enters/leaves the view
	var mousechanged = (view.surface_mouseon != content_mouseon || (content_mouseon &&
		(view.surface_mouse_x != mouse_x - content_x || view.surface_mouse_y != mouse_y - content_y)));
	
	// Update gizmos
	if (view.overlay_mouseon)
		view.control_mouseon_last = null

	if (!surface_exists(view.surface_gizmos) ||
		view.surface_tool_move != setting_tool_move || view.surface_tool_rotate != setting_tool_rotate ||
		view.surface_tool_scale != setting_tool_scale || view.surface_tool_bend != setting_tool_bend ||
		view.surface_tool_transform != setting_tool_transform ||
		(view.gizmos && view.surface_control_edit != view_control_edit) ||
		(view.gizmos && mousechanged))
	{
		view.update_gizmos = true
	}
	
	// Update only the overlay while dragging until object values change
	if (window_busy = "render/control" && view_control_edit_view = view && (!mouse_still || !mouse_left))
		view.update_gizmos = true
	
	// Update surface
	if (view.update && !place_build)
		view_update_surface(view, cam)
	
	// Update gizmo surface
	if (view.update_gizmos && !place_build)
		view_update_gizmos(view, cam)

	// Pick the block under the cursor before changing the build selection
	if (place_build && mouse_middle_pressed && content_mouseon && !view.overlay_mouseon && window_busy = place_busy &&
		(!build_first_person || view = view_main))
	{
		place_view_pos = null
		view_place(view)
		
		if (place_view_pos != null)
		{
			app_place_update()
			
			if (action_build_pick())
				view_changed(view)
		}
	}

	// First-person build controls
	if (place_build && build_first_person && view = view_main)
	{
		place_content_mouseon = view
		mouse_cursor = cr_none
		shortcut_bar_state = "first_person"
		
		// Lock cursor
		if (build_first_person_lock)
			camera_control_move(cam, build_first_person_mouse_x, build_first_person_mouse_y, false)
		else
			window_mouse_set_permission(true)

		window_mouse_set(floor(view_area_x + view_area_width / 2), floor(view_area_y + view_area_height / 2))
		build_first_person_mouse_x = display_mouse_get_x()
		build_first_person_mouse_y = display_mouse_get_y()
		build_first_person_lock = true
		
		if (mouse_left_pressed)
			buildedited = action_build_remove()
		
		else if (mouse_right_pressed && place_pos != null)
			buildedited = action_build_place()

		if (!window_has_focus())
			action_build_first_person(false)

		if (buildedited || view.update)
			view_update_surface(view, cam, buildedited)
		
		return 0
	}
	
	// Cursor while interacting with gizmos
	if (window_busy = "render/control" && view_control_edit_view = view)
		mouse_cursor = cr_handpoint
	
	// Click
	if (content_mouseon && (window_busy = "" || window_busy = place_busy))
	{
		place_content_mouseon = view
		mouse_cursor = (place_tl != null ? cr_drag : cr_handpoint)
		
		if (mouse_left_pressed)
		{
			window_busy = "view/click"
			window_focus = string(view)
			view_click_right = false
		}
		
		if (mouse_right_pressed)
		{
			window_busy = "view/click"
			window_focus = string(view)
			view_click_right = true
		}
	}
	
	// Jump to object or build structure
	var focustl, focusview;
	focustl = place_build ? build_structure : tl_edit
	
	// Focus on structure block
	if (place_build && tl_edit != null && instance_exists(tl_edit) && tl_edit.parent = build_structure &&
		(tl_edit.type = e_tl_type.BLOCK || tl_edit.type = e_tl_type.SPECIAL_BLOCK))
		focustl = tl_edit

	focusview = view_main
	if (view_second.show && (view_second.mouseon || view_main.surface_camera_last != view_camera_work))
		focusview = view_second

	if (window_state = "" && window_busy = "" && !textbox_isediting && view = focusview &&
		focustl != null && instance_exists(focustl) && focustl.value_type[e_value_type.TRANSFORM_POS] &&
		focustl != cam && !cam && keybinds[e_keybind.CAM_VIEW_OBJECT].pressed)
	{
		tl_focus = focustl
		cam_work_angle_xy = cam_work_angle_look_xy
		cam_work_angle_z = -cam_work_angle_look_z
		cam_work_angle_goal_xy = cam_work_angle_xy
		cam_work_angle_goal_z = cam_work_angle_z
		cam_work_angle_goal_look_xy = cam_work_angle_look_xy
		cam_work_angle_goal_look_z = cam_work_angle_look_z
		
		var bounds = null;
		with (focustl)
			bounds = tl_get_bounds(true)

		if (bounds != null)
		{
			cam_work_focus = vec3_mul(vec3_add(bounds[0], bounds[1]), 0.5)
			
			// Project the bounds onto the view axes
			var halfsize, viewmat, fovtan, aspect;
			halfsize = vec3_mul(vec3_sub(bounds[1], bounds[0]), 0.5)
			viewmat = array_copy_1d(view.surface_view_matrix)
			for (var i = 0; i < 12; i++)
				viewmat[@i] = abs(viewmat[@i])

			halfsize = vec3_mul_matrix(halfsize, viewmat)
			fovtan = tan(degtorad(45 * 0.5))
			aspect = content_width / content_height

			// Fit width and height while keeping the nearest face in view
			cam_work_zoom_goal = (halfsize[Z] + max(halfsize[X] / (fovtan * aspect), halfsize[Y] / fovtan, clip_near)) * 1.25
		}
		else
			cam_work_focus = focustl.world_pos

		cam_work_zoom_goal = max(block_size, cam_work_zoom_goal)
		cam_work_focus_last = point3D_copy(cam_work_focus)
		
		camera_work_set_from()
		
		cam_work_jump = true
	}
	
	// Mousewheel
	if (mouse_wheel <> 0 &&
		(!keyboard_check(vk_control) || !place_build) &&
		(((window_busy = "" || window_busy = place_busy) && content_mouseon) ||
		 (window_busy = "view/rotate_camera" && window_focus = string(view))))
	{
		if (!cam)
			cam_work_zoom_goal = clamp(cam_work_zoom_goal * (1 + 0.25 * mouse_wheel), cam_near, cam_far)
		
		else if (cam.value[e_value.CAM_ROTATE] && editcamobj)
		{
			action_tl_select_single(cam)
			if (cam.cam_goalzoom < 0) // Reset
				cam.cam_goalzoom = cam.value[e_value.CAM_ROTATE_DISTANCE]
			cam.cam_goalzoom = max(1, cam.cam_goalzoom * (1 + 0.25 * mouse_wheel))
		}
	}
	
	if (window_focus = string(view))
	{
		if (!cam && (window_busy = "view/rotate_camera" || window_busy = "view/move_camera") && keybinds[e_keybind.CAM_RESET].pressed)
			setting_move_speed_scroll = 1

		// Select or move camera
		if (window_busy = "view/click")
		{
			mouse_cursor = (place_tl != null ? cr_drag : cr_handpoint)
			
			if (place_build && cam = null)
				shortcut_bar_state = "viewport/build"
			else
				shortcut_bar_state = "viewport" + (cam = null ? "" : "/camera")
			
			if (view_click_right && (!cam || editcamobj) && mouse_move > 5)
			{
				view_click_x = display_mouse_get_x()
				view_click_y = display_mouse_get_y()
				window_busy = "view/move_camera"
				view.navgizmo_dragged = true
				
				if (cam)
					action_tl_select_single(cam)
			}
			else if ((!cam || editcamobj) && mouse_move > 5)
			{
				if (keyboard_check(vk_shift))
				{
					window_busy = "view/pan_camera"
					window_focus = string(view)
					view.navgizmo_dragged = true
					
					if (cam)
						action_tl_select_single(cam)
				}
				else
				{
					view_click_x = display_mouse_get_x()
					view_click_y = display_mouse_get_y()
					window_busy = "view/rotate_camera"
					view.navgizmo_dragged = true
					
					if (cam)
						action_tl_select_single(cam)
				}
			}
			
			if ((view_click_right && !mouse_right) || (!view_click_right && !mouse_left))
			{
				if (place_build)
				{
					window_busy = place_busy

					if (view.overlay_mouseon)
						place_target_tl = null
					else if (view_click_right)
					{
						if (place_pos != null)
							buildedited = action_build_place()
					}
					else
						buildedited = action_build_remove()
				}
				else if (place_tl = null)
				{
					if (!view.overlay_mouseon)
						view_click(view, cam, view_click_right)

					window_busy = ""
				}
				else // Stop placing
					app_place_stop(true)
			}
		}
		
		// Rotate camera
		if (window_busy = "view/rotate_camera")
		{
			if (place_build && cam = null)
				shortcut_bar_state = "viewport/build"

			if (cam != null)
				render_samples = -1
			
			if (setting_camera_lock_mouse)
				mouse_cursor = cr_none
			
			if (!cam || cam.value[e_value.CAM_ROTATE])
				camera_control_rotate(cam, view_click_x, view_click_y, setting_camera_lock_mouse)
			else
				camera_control_move(cam, view_click_x, view_click_y, setting_camera_lock_mouse)
			
			if (!setting_camera_lock_mouse)
			{
				view_click_x = display_mouse_get_x()
				view_click_y = display_mouse_get_y()
			}
			
			if (!mouse_left)
			{
				view_changed(view)
				window_busy = (place_build || place_tl != null) ? place_busy : ""
			}
		}
		
		// Move camera
		if (window_busy = "view/move_camera")
		{
			if (cam = null)
				shortcut_bar_state = "camera_move"
			else
			{
				shortcut_bar_state = "tl_camera_move"
				render_samples = -1
			}
			
			// Scroll to slow down movement
			if (mouse_wheel <> 0)
			{
				if (mouse_wheel < 0)
					setting_move_speed_scroll += (setting_move_speed_scroll / 5)
				else
					setting_move_speed_scroll -= (setting_move_speed_scroll / 5)
					
				setting_move_speed_scroll = clamp(setting_move_speed_scroll, 0.01, 10)
			}
			
			if (setting_camera_lock_mouse)
				mouse_cursor = cr_none
			
			camera_control_move(cam, view_click_x, view_click_y, setting_camera_lock_mouse)
			
			if (!setting_camera_lock_mouse)
			{
				view_click_x = display_mouse_get_x()
				view_click_y = display_mouse_get_y()
			}
			
			if (!mouse_right)
			{
				camera_work_set_focus()
				view_changed(view)
				window_busy = (place_build || place_tl != null) ? place_busy : ""
			}
			
		}
		
		// Pan camera
		if (window_busy = "view/pan_camera")
		{
			if (place_build && cam = null)
				shortcut_bar_state = "viewport/build"
			
			mouse_cursor = cr_size_all
			camera_control_pan(cam)
			
			if (!mouse_left)
			{
				camera_work_set_focus()
				view_changed(view)
				window_busy = (place_build || place_tl != null) ? place_busy : ""
			}
		}
	}
	
	// Update from new build action
	if (place_build && (buildedited || view.update))
		view_update_surface(view, cam, buildedited)
	
	// Clear busy
	if (window_busy = "view/path_point_click")
		window_busy = ""
}
