function action_build_first_person(enabled, exitbuild = false)
{
	if (enabled && !place_build)
		return 0

	if (build_first_person = enabled)
		return 0

	build_first_person = enabled
	build_first_person_fast = false
	
	if (enabled)
	{
		action_tl_play_break()

		build_first_person_exit = exitbuild
		build_first_person_lock = false
		build_first_person_move_speed_scroll = setting_move_speed_scroll
		setting_move_speed_scroll = 1
		
		// Disable second view on main window
		build_first_person_second = view_second.show && !window_exists(e_window.VIEW_SECOND)
		if (build_first_person_second)
			view_second.show = false

		place_busy = "first_person"
		window_busy = place_busy
		window_focus = string(view_main)
		
		// Save mouse position
		build_first_person_mouse_previous_x = display_mouse_get_x()
		build_first_person_mouse_previous_y = display_mouse_get_y()
		
		mouse_cursor = cr_none
		window_set_cursor(mouse_cursor)
	}
	else
	{
		setting_move_speed_scroll = build_first_person_move_speed_scroll
		place_busy = ""
		window_busy = place_busy
		
		mouse_cursor = cr_default
		window_set_cursor(mouse_cursor)
		
		// Restore mouse position
		if (build_first_person_lock)
		{
			display_mouse_set(build_first_person_mouse_previous_x, build_first_person_mouse_previous_y)
			window_mouse_set_permission(setting_camera_lock_mouse)
		}
		
		if (build_first_person_second)
			view_second.show = true
		
		build_first_person_second = false
		build_first_person_exit = false
		build_first_person_lock = false
	}

	view_changed()
	app_mouse_clear()
}
