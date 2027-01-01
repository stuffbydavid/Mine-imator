function menu_settings_draw()
{
	if (settings_menu_name != "" && settings_menu_ani_type != "hide")
	{
		// Popup has changed
		if (popup_current != settings_menu_popup)
			settings_menu_ani_type = "hide"
		
		// Block shortcuts while open
		if (window_busy = "settings/menu" || window_busy = window_busy_base())
			window_busy = (settings_menu_ani_type = "hide" ? window_busy_base() : "settings/menu")
	}
	
	if (settings_menu_window != window_get_current())
		return 0
	
	// Animation
	if (settings_menu_ani_type = "hide") //Hide
	{
		if (settings_menu_quick)
			settings_menu_ani = min(0.01, settings_menu_ani)
		
		settings_menu_ani -= animation_step(80)
		if (settings_menu_ani <= 0)
		{
			settings_menu_ani = 0
			settings_menu_name = ""
			settings_menu_ani_type = ""
			
			list_destroy(settings_menu_list)
			
			return 0
		}
	}
	else if (settings_menu_ani_type = "show") //Show
	{
		if (settings_menu_quick)
			settings_menu_ani = max(0.99, settings_menu_ani)
		
		// Start once the menu is visible
		if (settings_menu_steps >= 2)
			settings_menu_ani += animation_step(80)
		
		if (settings_menu_ani >= 1)
		{
			settings_menu_ani = 1
			settings_menu_ani_type = ""
		}
	}
	
	if (settings_menu_name = "")
		return 0
	
	// Ignore the mouse while closing
	var closing, busyprev;
	closing = (settings_menu_ani_type = "hide")
	busyprev = window_busy
	
	if (closing)
		window_busy = "settings/menu"
	else if (window_busy = "settings/menu")
		window_busy = ""
	
	content_x = settings_menu_x - (round(settings_menu_w/2) * settings_menu_primary)
	content_y = settings_menu_y
	content_width = settings_menu_w
	content_height = (settings_menu_script ? settings_menu_h : (28 * settings_menu_amount))
	
	if (settings_menu_above && content_y - content_height > 0)
		content_y -= content_height
	else
		content_y += settings_menu_button_h
	
	content_y = round(content_y)
	
	settings_menu_box_x = content_x
	settings_menu_box_y = content_y
	settings_menu_box_w = content_width
	settings_menu_box_h = content_height
	
	content_mouseon = app_mouse_box(content_x, content_y, content_width, content_height)
	
	if (settings_menu_steps < 2)
	{
		if (content_x + content_width > window_width)
		{
			settings_menu_x -= (settings_menu_w - settings_menu_button_w)
		}
		
		draw_set_alpha(0)
	}
	else
		draw_set_alpha(settings_menu_ani)
	
	draw_dropshadow(content_x, content_y, content_width, content_height, c_black, settings_menu_ani)
	draw_box(content_x, content_y, content_width, content_height, false, c_input_background, 1)
	draw_outline(content_x, content_y, content_width, content_height, 1, c_border, a_border * settings_menu_ani, true)
	
	if (settings_menu_script)
	{
		dx = content_x + 12
		dy = content_y + 12
		dw = settings_menu_w - 24
		
		if (textbox_jump)
			ds_list_clear(textbox_list)
		
		script_execute(settings_menu_script)
		
		dy += 4
		
		if (settings_menu_h_max = null)
			settings_menu_h = dy - content_y
		else
		{
			settings_menu_h = min(dy - content_y, settings_menu_h_max)
			
			if ((dy - content_y) > settings_menu_h_max)
			{
				scrollbar_draw(settings_menu_scroll, e_scroll.VERTICAL, content_x + content_width - 12, content_y, content_height, dy - content_y)
				
				if (content_mouseon)
					window_scroll_focus = string(settings_menu_scroll)
			}
		}
	}
	else
	{
		var itemx, itemy;
		itemx = content_x
		itemy = content_y
		
		for (var i = 0; i < settings_menu_amount; i++)
		{
			list_item_draw(settings_menu_list.item[|i], itemx, itemy, content_width, 28, false)
			itemy += 28
		}
	}
	
	// Draw arrow
	if (settings_menu_primary)
	{
		draw_image(spr_tooltip_arrow, 0, settings_menu_x, content_y, 1, 1, c_input_background, settings_menu_ani)
	
		// Highlight arrow with top item
		if (settings_menu_amount > 0 && settings_menu_list.item[|0].hover)
		{
			if (mouse_left)
				draw_image(spr_tooltip_arrow, 0, settings_menu_x, content_y, 1, 1, c_accent_overlay, a_accent_overlay * settings_menu_ani)
			else
				draw_image(spr_tooltip_arrow, 0, settings_menu_x, content_y, 1, 1, c_overlay, a_overlay * settings_menu_ani)
		}
		
		draw_image(spr_tooltip_arrow, 1, settings_menu_x, content_y, 1, 1, c_border, a_border * settings_menu_ani)
	}
	
	draw_set_alpha(1)
	
	// Flip
	if ((content_y + content_height) > window_height)
		settings_menu_above = true
	
	// Item clicked
	if (!closing && !settings_menu_script && content_mouseon && mouse_left_released)
	{
		settings_menu_ani_type = "hide"
		window_busy = window_busy_base()
		window_focus = ""
	}
	
	settings_menu_steps++
	
	if (closing)
		window_busy = busyprev
	else if (window_busy = "" && settings_menu_ani_type != "hide")
		window_busy = "settings/menu"
}
