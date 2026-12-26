/// @desc Closes dropdown menus if something else is used, returns whether one is using the mouse.
/// @arg used

function menu_update(used)
{
	for (var i = ds_list_size(menu_list) - 1; i >= 0; i--)
	{
		var m = menu_list[|i];
		if (m.menu_ani_type = "hide")
			continue
		
		if (m.menu_window = window_get_current())
		{
			var mouseon = app_mouse_box(m.menu_x, m.menu_box_y, m.menu_w, m.menu_box_h, window_busy);
			
			// Search bar
			if (m.menu_type != e_menu.CONTENT && m.menu_type != e_menu.TRANSITION_LIST)
				mouseon = mouseon || app_mouse_box(m.menu_x, m.menu_y, m.menu_w, m.menu_button_h, window_busy)
			
			if (mouseon)
			{
				window_busy = "menu"
				return true
			}
		}
		
		if (used)
		{
			m.menu_ani_type = "hide"
			window_focus = ""
			
			if (mouse_left_pressed)
				menu_name_closed = m.menu_name
		}
	}
	
	return false
}
