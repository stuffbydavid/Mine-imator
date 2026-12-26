/// @desc Lets the mouse use the interface around open menus, closing them when something else is used.

function window_menus_update()
{
	// Menus are created after loading assets
	if (window_state = "new_assets" || window_state = "load_assets" || !window_mouse_is_active(window_get_current()))
		return 0
	
	if (mouse_left_pressed)
		menu_name_closed = ""
	
	// A control inside of a menu is in use
	var busyprev, busybase;
	busyprev = window_busy
	busybase = window_busy_base()
	if (busyprev != "context_menu" && busyprev != "menu" && busyprev != "settings/menu" && busyprev != busybase)
		return 0
	
	// Each menu blocks the interface if it's using the mouse, topmost first
	var used = (mouse_left_pressed || mouse_right_pressed || mouse_middle_pressed || mouse_wheel_d != 0);
	window_busy = busybase
	if (!context_menu_update(used) && !menu_update(used))
		menu_settings_update(used)
	
	// Don't place blocks when closing a menu
	if (used && place_build && window_busy != busyprev && window_busy = busybase &&
		((view_main.mouseon && !view_main.overlay_mouseon) || (view_second.mouseon && !view_second.overlay_mouseon)))
		app_mouse_clear()
}
