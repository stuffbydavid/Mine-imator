function app_startup_interface_popups()
{
	// Welcome
	popup_welcome = new_popup("welcome", popup_welcome_draw, 420, 159, true, false, false, false)
	
	// Startup
	popup_startup = new_popup("startup", popup_startup_draw, 760, 548, true, true, false, false)
	with (popup_startup)
	{
		splash = null
		recent_scrollbar = new_obj(obj_scrollbar)
	}
	
	if (file_exists_lib(splash_directory + "splashes.json"))
	{
		var map = json_load(splash_directory + "splashes.json");
		if (ds_map_valid(map))
		{
			var splashlist = map[?"splashes"];
			if (ds_list_valid(splashlist) && ds_list_size(splashlist) > 0)
			{
				var splashmap, splashfile;
				splashmap = splashlist[|irandom(ds_list_size(splashlist) - 1)]
				splashfile = splash_directory + splashmap[?"file"]
				
				if (file_exists_lib(splashfile))
					popup_startup.splash = texture_create(splashfile, false, false)
			}
			ds_map_destroy(map)
		}
	}

	// Recent projects
	popup_recent = new_popup("recent", popup_recent_draw, 640, null, true)
	with (popup_recent)
		recent_scrollbar = new_obj(obj_scrollbar)
	
	// About
	popup_about = new_popup("about", popup_about_draw, 542, 480, true, true, true, true)
	
	// New project
	popup_newproject = new_popup("new_project", popup_newproject_draw, 380, null, true, false, true)
	with (popup_newproject)
	{
		folder = ""
		
		tbx_name = new_textbox(true, 0, "")
		tbx_author = new_textbox(true, 0, "")
		tbx_description = new_textbox(false, 0, "")
	}
	
	// Save as
	popup_saveas = new_popup("save_as", popup_saveas_draw, 380, null, true)
	with (popup_saveas)
	{
		folder = ""
		
		tbx_name = new_textbox(true, 0, "")
		tbx_author = new_textbox(true, 0, "")
		tbx_description = new_textbox(false, 0, "")
	}
	
	// Loading
	popup_loading = new_popup("loading", popup_loading_draw, 400, null, true, true)
	with (popup_loading)
	{
		load_object = null
		load_script = null
		load_wait = false
		progress = 0
		text = ""
	}
	
	// Download skin
	popup_downloadskin = new_popup("download_skin", popup_downloadskin_draw, 300, null, true)
	with (popup_downloadskin)
	{
		value_script = null
		username = ""
		texture = null
		fail_message = ""
		start_time = 0
		
		tbx_username = new_textbox(true, 0, "")
	}
	
	// Import image
	popup_importimage = new_popup("import_image", popup_importimage_draw, 477, null, true) //236
	with (popup_importimage)
	{
		filename = ""
		filenames = ds_list_create()
		do_all = false
		texture = null
		type = e_res_type.SKIN
		value_script = null
		is_sheet = true
		sheet_size = vec2(16, 16)
		sheet_size_def = sheet_size
		
		tbx_sheet_width = new_textbox_integer()
		tbx_sheet_height = new_textbox_integer()
	}
	
	// Import item sheet
	popup_importitemsheet = new_popup("import_item_sheet", popup_importitemsheet_draw, 288, null, true)
	with (popup_importitemsheet)
	{
		filename = ""
		value_script = null
		texture = null
		is_sheet = true
		sheet_size = vec2(minecraft_item_sheet_size[e_item_sheet.SIZE16][X], minecraft_item_sheet_size[e_item_sheet.SIZE16][Y])
		sheet_size_def = sheet_size
		
		tbx_sheet_width = new_textbox_integer()
		tbx_sheet_height = new_textbox_integer()
	}
	
	// Block settings
	popup_block_settings = new_popup("block_settings", popup_block_settings_draw, 560, null, true, false, false, true)
	with (popup_block_settings)
	{
		resource = null
		during_load = false

		create_tl = null
		create_hobj = null
		create_place = false

		tl_all_types = false
		tl_types = []
		
		tbx_scenery_integrity = new_textbox_integer()
		tbx_scenery_integrity.suffix = "%"
		
		filter_enabled = false
		filter_mode = e_block_filter.REMOVE

		block_select = null
		block_list = new_obj(obj_sortlist)
		block_list.height_items = 6
		block_list.can_deselect = true
		block_list.script = action_block_settings_block_select

		sortlist_column_add(block_list, "block_filter", 0)
		sortlist_column_add(block_list, "block_count", 0.65)

		filter_select = null
		filter_list = new_obj(obj_sortlist)
		filter_list.height_items = 6
		filter_list.can_deselect = true
		filter_list.script = action_block_settings_filter_select

		sortlist_column_add(filter_list, "block_filter", 0)
		sortlist_column_add(filter_list, "block_count", 0.65)
	}

	// World settings
	popup_world_settings = new_popup("world_settings", popup_world_settings_draw, 560, null, true, false, false, true, action_world_settings_confirm)
	with (popup_world_settings)
	{
		unload_regions = app.setting_world_unload_regions

		filter_enabled = app.setting_world_filter_enabled
		filter_mode = app.setting_world_filter_mode
		filter_array = []
		for (var i = 0; i < ds_list_size(app.setting_world_filter_list); i++)
			array_add(filter_array, app.setting_world_filter_list[|i])

		offset_y = filter_enabled ? 0 : -app.window_height * 0.3
		
		block_select = null
		block_list = new_obj(obj_sortlist)
		block_list.height_items = 8
		block_list.can_deselect = true
		block_list.script = action_block_settings_block_select

		sortlist_column_add(block_list, "block_filter", 0)

		for (var b = 0; b < ds_list_size(mc_assets.block_list); b++)
			if (!array_contains(filter_array, b)) // Not filtered
				sortlist_add(block_list, b)

		filter_select = null
		filter_list = new_obj(obj_sortlist)
		filter_list.height_items = 8
		filter_list.can_deselect = true
		filter_list.script = action_block_settings_filter_select

		sortlist_column_add(filter_list, "block_filter", 0)

		for (var i = 0; i < array_length(filter_array); i++) // Add indices from filter list
			sortlist_add(filter_list, filter_array[i])
	}

	// Export movie
	popup_exportmovie = new_popup("export_movie", popup_exportmovie_draw, 400, null, true)
	with (popup_exportmovie)
	{
		renderer = app.setting_export_movie_renderer
		if (trial_version && renderer = e_renderer.REALISTIC)
			renderer = e_renderer.STANDARD
		
		format = app.setting_export_movie_format
		frame_rate = app.setting_export_movie_frame_rate
		framespersecond = app.setting_export_movie_framespersecond
		include_audio = app.setting_export_movie_include_audio
		remove_background = app.setting_export_movie_remove_background
		include_hidden = app.setting_export_movie_include_hidden
		watermark = app.setting_export_movie_watermark
		
		tbx_video_size_custom_width = new_textbox_integer()
		tbx_video_size_custom_height = new_textbox_integer()
		tbx_framespersecond = new_textbox_integer()
	}
	
	// Export image
	popup_exportimage = new_popup("export_image", popup_exportimage_draw, 400, null, true)
	with (popup_exportimage)
	{
		renderer = app.setting_export_image_renderer
		if (trial_version && renderer = e_renderer.REALISTIC)
			renderer = e_renderer.STANDARD
		
		remove_background = app.setting_export_image_remove_background
		include_hidden = app.setting_export_image_include_hidden
		watermark = app.setting_export_image_watermark
		
		tbx_image_size_custom_width = new_textbox_integer()
		tbx_image_size_custom_height = new_textbox_integer()
	}
	
	// Upgrade
	popup_upgrade = new_popup("upgrade", popup_upgrade_draw, 420, null, true, false, true)
	with (popup_upgrade)
	{
		tbx_key = new_textbox(true, 8, "")
		warntext = ""
		if (key_expired)
			warntext = "error/key_expired"
		
		page = 0
		page_ani = 1
		page_ani_type = "right"
		
		open_advanced = false
	}
	
	// "Advanced mode" popup
	popup_advanced = new_popup("advanced", popup_advanced_draw, 420, null, true)
	
	// Modelbench ad
	popup_modelbench = new_popup("modelbench", popup_modelbench_draw, 420, null, true)
	with (popup_modelbench)
	{
		hidden = app.setting_modelbench_popup_hidden
		not_now = false
	}
	
	// Pattern editor
	popup_pattern_editor = new_popup("pattern_editor", popup_pattern_editor_draw, 550, null, true, false, false, false)
	with (popup_pattern_editor)
	{
		preview = new_obj(obj_preview)
		preview.fov = 25
		preview.xy_lock = true
		
		layer_scrollbar = new_obj(obj_scrollbar)
		
		layer_remove = null
		layer_edit = null
		
		pattern_edit = null
		pattern_edit_preview = null
		
		pattern_list_edit = ds_list_create()
		pattern_color_list_edit = ds_list_create()
		
		pattern_sprites = []
		
		res_ratio = 1
		pattern_resource = project_pack_res
		
		update = false
		layer_move = null
		layer_move_x = 0
		layer_move_y = 0
	}
	
	// Armor editor
	popup_armor_editor = new_popup("armor_editor", popup_armor_editor_draw, 550, null, true, false, false, true)
	with (popup_armor_editor)
	{
		preview = new_obj(obj_preview)
		preview.fov = 25
		preview.xy_lock = true
		preview.zoom = 0.5
		preview.goalzoom = 0.5
		
		piece_current = 0
		piece_data_id = 0
		
		armor_edit = null
	}
}
