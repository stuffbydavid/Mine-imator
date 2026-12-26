/// @desc Closes the context menu if something else is used, returns whether it's using the mouse.
/// @arg used

function context_menu_update(used)
{
	if (context_menu_name = "" || context_menu_ani = "hide")
		return false
	
	var mouseon = !used;
	if (context_menu_window = window_get_current())
	{
		for (var i = 0; i < context_menu_level_amount; i++)
		{
			var level = context_menu_level[|i];
			if (app_mouse_box(level.level_x, max(0, level.level_y), level.level_width, level.level_height, window_busy))
				mouseon = true
		}
	}
	
	if (mouseon)
	{
		window_busy = "context_menu"
		return true
	}
	
	context_menu_ani = "hide"
	
	if (mouse_left_pressed)
		menu_name_closed = context_menu_name
	
	return false
}
