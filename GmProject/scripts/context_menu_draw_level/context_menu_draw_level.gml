function context_menu_draw_level(levelindex)
{
	var level = context_menu_level[|levelindex];
	context_menu_current = level
	
	// Animation
	if (context_menu_ani = "" || context_menu_ani = "open")
		level.ani = min(1, level.ani + animation_step(100))
	else
		level.ani = max(0, level.ani - animation_step(100))
	
	dw = level.level_width
	dh = level.level_height
	dx = level.level_x
	dy = max(0, level.level_y)
	
	content_x = dx
	content_y = dy
	content_width = dw
	content_height = dh
	content_mouseon = app_mouse_box(dx, dy, dw, dh) && (levelindex >= context_menu_mouseon_level)
	
	context_menu_min_x = min(dx, context_menu_min_x)
	context_menu_min_y = min(dy, context_menu_min_y)
	context_menu_max_x = max(dx + dw, context_menu_max_x)
	context_menu_max_y = max(dy + dh, context_menu_max_y)
	
	if (content_mouseon)
		context_menu_mouseon = true
	
	if (content_mouseon && levelindex > context_menu_mouseon_level)
		context_menu_mouseon_level = levelindex
	
	// Reset mouseon level to base
	if (!content_mouseon && (levelindex >= context_menu_mouseon_level))
		context_menu_mouseon_reset = true
	
	draw_set_alpha(level.ani)
	
	draw_dropshadow(dx, dy, dw, dh, c_black, 1)
	draw_box(dx, dy, dw, dh, false, c_input_background, 1)
	draw_outline(dx, dy, dw, dh, 1, c_border, a_border, true)
	
	if (level.level_list != null)
	{
		dy += 4
		
		for (var i = 0; i < ds_list_size(level.level_list.item); i++)
		{
			var item = level.level_list.item[|i];
			if (item.divider)
				dy += 8
			
			if (list_item_draw(item, dx, dy + 24 * i, dw, 24, false))
			{
				if (context_menu_name = "context_menu/value" || context_menu_name = "context_menu/category")
				{
					list_item_camera_effect_edit_type = context_menu_camera_effect_type_edit
					list_item_temp_edit = context_menu_temp_edit
				}
				item.context_menu_active = true
				item.hovertime = 99999
			}
			
			if (item.context_menu_active)
				current_microani.active.value = true
			
			if (app_mouse_box(dx, dy + 24 * i, dw, 24))
				context_menu_mouseon_item = item
		}
	}
	else
	{
		if (script_execute(level.level_script, dx, dy, dw, dh))
		{
			draw_set_alpha(1)
			
			return 0
		}
		
		if (!level.flip && level.level_y + level.level_height > window_height)
		{
			level.level_y = window_height - level.level_height
			level.flip = true
		}
	}
	
	draw_set_alpha(1)
}
