/// @desc Closes the settings menu if something else is used.
/// @arg used

function menu_settings_update(used)
{
	if (settings_menu_name = "" || settings_menu_ani_type = "hide")
		return 0
	
	// The menu isn't positioned in the first steps
	var mouseon;
	if (settings_menu_steps < 3)
		mouseon = used
	else
		mouseon = (settings_menu_window = window_get_current() && app_mouse_box(settings_menu_box_x, settings_menu_box_y, settings_menu_box_w, settings_menu_box_h, window_busy))
	
	if (mouseon)
		window_busy = "settings/menu"
	else if (used)
	{
		settings_menu_ani_type = "hide"
		window_focus = ""
		
		if (mouse_left_pressed)
			menu_name_closed = settings_menu_name
	}
}
