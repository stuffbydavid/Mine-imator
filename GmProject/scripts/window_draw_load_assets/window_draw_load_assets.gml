function window_draw_load_assets()
{
	// Load assets
	if (!minecraft_assets_load())
	{
		error("error/load_assets")
		game_end()
		return 0
	}
	
	// Background
	draw_clear(c_level_top)
	
	if (load_assets_stage = "exit")
	{
		window_taskbar_progress_state_set()
		window_flash()
		
		window_state = (setting_home_screen_fullscreen ? "startup" : "")
		app_startup_interface()
		window_set_min_height(100)
		
		// Deactivate instances for better performance
		instance_deactivate_object(obj_deactivate)
		
		return 0
	}

	window_taskbar_progress_state_set(e_window_taskbar_state.NORMAL)
	
	if (load_assets_stage = "done")
	{
		load_assets_progress = 1
		window_taskbar_progress_value_set(load_assets_progress)
	}

	var wid, hei, xoff, yoff;
	wid = load_assets_width
	hei = load_assets_height
	xoff = floor((window_width/2) - (wid/2))
	yoff = floor((window_height/2) - (hei/2))
	
	content_x = xoff
	content_y = yoff
	content_width = wid
	content_height = hei
	
	draw_box(xoff, yoff, wid, hei, false, c_level_top, 1)
	
	// Loading bar
	draw_loading_bar(xoff + 8, yoff + 8, wid - 16, 8, load_assets_progress, text_get("startup/loading_assets", app.setting_minecraft_assets_version), text_get("load_assets/" + load_assets_stage))
	
	draw_outline(xoff, yoff, wid, hei, 1, c_border, a_border, true)
	draw_dropshadow(xoff, yoff, wid, hei, c_black, 1)
	
	// Present the completed bar before restoring the main window
	if (load_assets_stage = "done")
		load_assets_stage = "exit"

	current_step++
}
