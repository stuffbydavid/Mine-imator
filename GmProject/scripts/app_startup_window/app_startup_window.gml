function app_startup_window()
{
	globalvar window_list, window_debug_current;
	globalvar current_step, minute_steps, delta;
	
	window_list = ds_list_create()
	window_debug_current = e_window.MAIN
	
	current_step = 0
	minute_steps = 60 * 60
	delta = 1
	
	log("Window startup")
	
	http_assets = null
	http_download_assets_file = null
	http_download_assets_zip = null
	http_alert_news = null
	http_downloadskin = null
	
	window_width = 1
	window_height = 1
	
	window_set_focus()
	window_set_min_width(100)
	window_set_min_height(100)
	window_set_caption("Mine-imator")
	
	window_scroll_focus = ""
	window_scroll_focus_prev = ""
	window_state = ""
	window_busy = ""
	window_focus = ""
	window_place = false
	
	mouse_cursor = cr_default
	mouse_current_x = 0
	mouse_current_y = 0
	mouse_previous_x = 0
	mouse_previous_y = 0
	mouse_move = 0
	mouse_still = 0
	mouse_wrap_x = 0
	mouse_wrap_y = 0
	mouse_click_timer = 0
	mouse_click_count = 0
	mouse_wheel_dx = 0
	mouse_wheel_dy = 0
	mouse_wheel_d = 0
	mouse_wheel_step = 0
	mouse_wheel_step_acc = 0
	mouse_wheel_step_timer = 0
	mouse_wheel_step_mods = 0
	app_mouse_clear()
	
	dragger_drag_value = 0
	meter_drag_value = 0
	wheel_drag_value = 0
	wheel_drag_moon = false
	
	handle_drag_offset_x = 0
	handle_drag_offset_y = 0
	
	dragger_multiplier = 1
	dragger_snap = false
	
	sortlist_resize = null
	sortlist_resize_column = 0
	sortlist_resize_column_x = 0
	
	content_name = ""
	content_text = ""
	content_capwid = 0

	content_x = 0
	content_y = 0
	content_width = 0
	content_height = 0
	content_mouseon = false
	content_tab = null
	content_direction = null
	
	dx = 0
	dy = 0
	dw = 0
	dh = 0
	dx_start = 0
	dy_start = 0
	dw_start = 0
	dh_start = 0
	
	tab = null
	tab_control_h = 0
	tab_collapse = false
	
	tab_columns = false
	tab_columns_index = 0
	tab_columns_width = 0
	tab_columns_count = 2
	tab_columns_start_x = 0
	
	// Tips
	tip_show = false
	tip_window = e_window.MAIN
	tip_alpha = 0
	tip_text = ""
	tip_text_wrap = ""
	tip_x = 0
	tip_y = 0
	tip_final_x = -1
	tip_final_y = -1
	tip_arrow_final_x = -1
	tip_arrow_final_y = -1
	tip_w = 0
	tip_h = 0
	tip_box_x = 0
	tip_box_y = 0
	tip_location_x = 0
	tip_location_y = 0
	tip_position = "bottom"
	tip_position_last = ""
	tip_wrap = true
	tip_keybind_draw = false
	tip_arrow_x = 0
	tip_arrow_y = 0
	tip_arrow_xscale = 1
	tip_arrow_yscale = 1
	tip_arrow = 0
	tip_text_array = []
	tip_force_right = false
	tip_right = false
	tip_keybind = null
	
	// Popups
	popup_current = null
	popup_ani = 0
	popup_block_ani = 0
	popup_block_ani_ease = "easeoutcirc"
	popup_ani_type = ""
	popup_switch_to = null
	popup_switch_from = null
	popup_mouseon = false

	// Place
	place_tl = null
	place_tl_render = true
	place_tl_parent = app
	place_tl_parent_index = -1
	place_target_tl = null
	place_target_tl_root = null
	place_spawn = false
	place_selection = false
	place_snap = true
	place_hobj = null
	place_build = false
	place_busy = "place"
	place_pos = null
	place_rot = vec3(0)
	place_sca = vec3(1)
	place_block_pos = null
	place_view_block_pos = null
	place_view_block_bounds = null
	place_content_mouseon = null
	
	// Compact
	ui_large_height = 32
	ui_small_height = 24
	window_compact = false
	panel_compact = false
	
	// Set garbage collector
	gc_target_frame_time(0)
}
