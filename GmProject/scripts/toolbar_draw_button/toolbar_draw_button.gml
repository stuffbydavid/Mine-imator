/// @arg name
/// @arg x
/// @arg y
/// @arg width
/// @arg [menu]

function toolbar_draw_button(name, xx, yy, wid, hasmenu = true)
{
	var trigger, font, click;
	trigger = false
	click = false
	
	if (window_busy = "context_menu")
		window_busy = ""
	
	if (draw_button_label(name, xx, yy, wid, null, e_button.TOOLBAR, null, e_anchor.LEFT))
	{
		click = true
		trigger = (menu_name_closed != name)
	}
	
	if (context_menu_name != "" && context_menu_ani != "hide" && context_menu_name != name && app_mouse_box(xx, yy, wid, 28) && toolbar_menu_active)
		trigger = true
	
	if (trigger && hasmenu)
	{
		var prevani;
		
		if (toolbar_menu_active = true && ds_list_size(context_menu_level) > 0)
			prevani = context_menu_level[|0].ani
		else
			prevani = 0
		
		context_menu_close()
		app_mouse_clear()
		
		toolbar_menu_active = true
		context_menu_name = name
		context_menu_copy_axis_edit = axis_edit
		window_busy = "context_menu"
		context_menu_group = context_menu_group_temp
		context_menu_ani = ""
		
		// Get current font
		font = draw_get_font()
		
		var menu = context_menu_add_level(name, xx - 1, yy + toolbar_size - 1);
		menu.ani = prevani
		
		if (font != draw_get_font())
			draw_set_font(font)
	}
	
	if (context_menu_name = name)
		current_microani.hover.value = true
	
	if (context_menu_name != "" && context_menu_ani != "hide")
		window_busy = "context_menu"
	
	return click
}
