/// @desc Formats:
/// 		100 DEMO 4 = Initial
/// 		100 DEMO 5 = added spawn objects and camera
/// 		100 = added undo/redo shortcuts, project folder, ssao, shadows, dof, aa, grid size, even more shortcuts, panels, tabs, views, z is up, fps
/// 		103 = compact timeline, jump to select, real time render
/// 		106 = wave animation, exportmovie/image settings
/// 		106_2 = block brightness
/// 		106_3 = remove camera buffer size
/// 		CB 1.0.0 = Community Build format
/// 		CB 1.0.2 = custom interface and bloom
/// 		CB 1.1.0 = Community Build format
/// 		1.1.0 PRE 1 = remade in JSON, texture filtering level
/// 		1.1.0 = asset version metadata and named panel locations
/// 		1.1.3 = removed legacy bend settings
/// 		1.1.4 = bend pinch
/// 		1.2.0 = bend style, glow, light bleeding, noisy grass/water, custom watermark and vignette
/// 		2.0.0 = redesigned interface, window, tool, snapping, watermark and export settings.

function settings_load()
{
	var fn = settings_file;
	
	if (!file_exists_lib(fn))
		return 0
		
	if (filename_ext(fn) = ".midata")
	{
		log("Loading settings", fn)
		
		// Decode
		var map = json_load(fn);
		if (!ds_map_valid(map))
			return 0
		
		if (!is_real(map[?"format"]))
			return 0
		
		load_format = map[?"format"]
		if (load_format > settings_format)
			return 0
		
		log("load_format", load_format)
		
		// Assets
		var assetsmap = map[?"assets"];
		if (ds_map_valid(assetsmap))
		{
			var lastknown = value_get_string(assetsmap[?"lastknown"], "");
			if (lastknown = minecraft_assets_version) // No Mine-imator update
				setting_minecraft_assets_version = value_get_string(assetsmap[?"version"])
			
			var newmap = assetsmap[?"new"];
			if (ds_map_valid(newmap))
			{
				setting_minecraft_assets_new_version = value_get_string(newmap[?"version"])
				setting_minecraft_assets_new_format = value_get_real(newmap[?"format"])
				setting_minecraft_assets_new_changes = value_get_string(newmap[?"changes"])
				setting_minecraft_assets_new_image = value_get_string(newmap[?"image"])
			}
		}
		
		// Build hotbars
		var hotbarslist = map[?"hotbars"];
		if (ds_list_valid(hotbarslist))
		{
			setting_build_hotbars = []
			
			for (var h = 0; h < ds_list_size(hotbarslist); h++)
			{
				var entry = hotbarslist[|h];
				if (!ds_map_valid(entry))
					continue

				var blocklist = entry[?"blocks"];
				if (!ds_list_valid(blocklist))
					continue

				var name, blocks;
				name = value_get_string(entry[?"name"], "")
				blocks = []
				
				for (var i = 0; i < ds_list_size(blocklist); i++)
				{
					var block, assetname, states;
					block = blocklist[|i]
					assetname = ""
					states = []
					
					if (ds_list_valid(block) && ds_list_size(block) >= 2)
					{
						assetname = value_get_string(block[|0])
						states = string_get_state_vars(value_get_string(block[|1]))
						if (!is_array(states))
							states = []
					}

					array_add(blocks, [ assetname, states ], false)
				}

				if (array_length(blocks) = 0)
					array_add(blocks, [ "", [] ], false)
				
				array_add(setting_build_hotbars, [ name, blocks ], false)
			}
		}

		// Closed alerts
		var toastslist = map[?"closed_toasts"];
		if (ds_list_valid(toastslist))
			ds_list_copy(closed_toast_list, toastslist)
		
		// Program
		var programmap = map[?"program"];
		if (ds_map_valid(programmap))
		{
			setting_advanced_mode = value_get_real(programmap[?"advanced_mode"], setting_advanced_mode)
			
			// No interface setting, but custom fps can be loaded from file
			var targetfps = value_get_real(programmap[?"fps"], game_get_speed(gamespeed_fps));
			game_set_speed(gamespeed_fps, targetfps)
			
			if (!debug_mode)
				setting_project_folder = value_get_string(programmap[?"project_folder"], setting_project_folder)
			if (!directory_exists_lib(setting_project_folder))
				setting_project_folder = projects_directory_get()
			
			setting_project_pack = value_get_string(programmap[?"project_pack"], setting_project_pack)
			
			setting_backup = value_get_real(programmap[?"backup"], setting_backup)
			setting_backup_time = value_get_real(programmap[?"backup_time"], setting_backup_time)
			setting_backup_amount = value_get_real(programmap[?"backup_amount"], setting_backup_amount)
			setting_spawn_cameras = value_get_real(programmap[?"spawn_cameras"], setting_spawn_cameras)
			setting_unlimited_values = value_get_real(programmap[?"unlimited_values"], setting_unlimited_values)
			setting_scenery_remove_edges = value_get_real(programmap[?"scenery_remove_edges"], setting_scenery_remove_edges)
			setting_scenery_replace_ground = value_get_real(programmap[?"scenery_replace_ground"], setting_scenery_replace_ground)
			
			setting_watermark_custom = value_get_real(programmap[?"watermark_custom"], setting_watermark_custom)
			setting_watermark_fn = value_get_string(programmap[?"watermark_fn"], setting_watermark_fn)
			setting_watermark_halign = value_get_string(programmap[?"watermark_halign"], setting_watermark_halign)
			setting_watermark_valign = value_get_string(programmap[?"watermark_valign"], setting_watermark_valign)
			setting_watermark_padding = value_get_real(programmap[?"watermark_padding"], setting_watermark_padding)
			setting_watermark_scale = value_get_real(programmap[?"watermark_scale"], setting_watermark_scale)
			setting_watermark_opacity = value_get_real(programmap[?"watermark_opacity"], setting_watermark_opacity)
			
			if (setting_watermark_fn != "")
				setting_watermark_image = texture_create(setting_watermark_fn, false)
		}
		
		// Interface
		var interfacemap = map[?"interface"];
		if (ds_map_valid(interfacemap))
		{
			setting_language_filename = value_get_string(interfacemap[?"language_filename"], setting_language_filename)
			if (!file_exists_lib(setting_language_filename))
				setting_language_filename = language_file
			
			if (setting_language_filename != language_file)
				language_load(setting_language_filename, language_map)
			
			var themename = theme_classic.name;
			themename = value_get_string(interfacemap[?"theme"], themename)
			
			with (obj_theme)
			{
				if (themename = name)
				{
					app.setting_theme = id
					break
				}
			}
			
			setting_accent = value_get_real(interfacemap[?"accent"], setting_accent)
			setting_accent_custom = value_get_color(interfacemap[?"accent_custom"], setting_accent_custom)
			
			setting_timeline_autoscroll = value_get_real(interfacemap[?"timeline_autoscroll"], setting_timeline_autoscroll)
			setting_timeline_audio_scrub = value_get_real(interfacemap[?"timeline_audio_scrub"], setting_timeline_audio_scrub)
			setting_timeline_show_markers = value_get_real(interfacemap[?"timeline_show_markers"], setting_timeline_show_markers)
			setting_interface_compact = value_get_real(interfacemap[?"interface_compact"], setting_interface_compact)
			setting_home_screen_fullscreen = value_get_real(interfacemap[?"home_screen_fullscreen"], setting_home_screen_fullscreen)
			setting_timeline_compact = value_get_real(interfacemap[?"timeline_compact"], setting_timeline_compact)
			setting_reduced_motion = value_get_real(interfacemap[?"reduced_motion"], setting_reduced_motion)
			setting_timeline_select_jump = value_get_real(interfacemap[?"timeline_select_jump"], setting_timeline_select_jump)
			setting_timeline_hide_nonanimated = value_get_real(interfacemap[?"timeline_hide_nonanimated"], setting_timeline_hide_nonanimated)
			setting_timeline_hide_ghosts = value_get_real(interfacemap[?"timeline_hide_ghosts"], setting_timeline_hide_ghosts)
			setting_timeline_frame_snap = value_get_real(interfacemap[?"timeline_frame_snap"], setting_timeline_frame_snap)
			setting_z_is_up = value_get_real(interfacemap[?"z_is_up"], setting_z_is_up)
			setting_show_shortcuts_bar = value_get_real(interfacemap[?"show_shortcuts_bar"], setting_show_shortcuts_bar)

			setting_bench_character_grid_view = value_get_real(interfacemap[?"bench_character_grid_view"], true)
			setting_bench_equipment_grid_view = value_get_real(interfacemap[?"bench_equipment_grid_view"], true)
			setting_bench_model_part_grid_view = value_get_real(interfacemap[?"bench_model_part_grid_view"], true)
			setting_bench_block_grid_view = value_get_real(interfacemap[?"bench_block_grid_view"], true)
			setting_bench_special_block_grid_view = value_get_real(interfacemap[?"bench_special_block_grid_view"], true)
			setting_object_editor_character_grid_view = value_get_real(interfacemap[?"object_editor_character_grid_view"], true)
			setting_object_editor_block_grid_view = value_get_real(interfacemap[?"object_editor_block_grid_view"], true)
			setting_object_editor_special_block_grid_view = value_get_real(interfacemap[?"object_editor_special_block_grid_view"], true)
			setting_object_editor_equipment_grid_view = value_get_real(interfacemap[?"object_editor_equipment_grid_view"], true)
			setting_object_editor_model_part_grid_view = value_get_real(interfacemap[?"object_editor_model_part_grid_view"], true)
			setting_build_tool_grid_view = value_get_real(interfacemap[?"build_tool_grid_view"], true)

			setting_work_camera_fov = value_get_real(interfacemap[?"work_camera_fov"], setting_work_camera_fov)
			setting_camera_lock_mouse = value_get_real(interfacemap[?"camera_lock_mouse"], setting_camera_lock_mouse)
			window_mouse_set_permission(setting_camera_lock_mouse)
			setting_place_new = value_get_real(interfacemap[?"place_new"], setting_place_new)
			setting_interface_scale_auto = value_get_real(interfacemap[?"scale_auto"], setting_interface_scale_auto)
			
			if (setting_interface_scale_auto)
				setting_interface_scale = interface_scale_default_get()
			else
				setting_interface_scale = value_get_real(interfacemap[?"scale"], setting_interface_scale)
			interface_scale_set(setting_interface_scale)
			
			setting_separate_tool_modes = value_get_real(interfacemap[?"separate_tool_modes"], setting_separate_tool_modes)
			if (setting_separate_tool_modes)
			{
				action_tools_disable_all()
				setting_tool_select = true
			}
			
			setting_panel_left_bottom_size = value_get_real(interfacemap[?"panel_left_bottom_size"], setting_panel_left_bottom_size)
			setting_panel_right_bottom_size = value_get_real(interfacemap[?"panel_right_bottom_size"], setting_panel_right_bottom_size)
			setting_panel_bottom_size = value_get_real(interfacemap[?"panel_bottom_size"], setting_panel_bottom_size)
			setting_panel_top_size = value_get_real(interfacemap[?"panel_top_size"], setting_panel_top_size)
			setting_panel_left_top_size = value_get_real(interfacemap[?"panel_left_top_size"], setting_panel_left_top_size)
			setting_panel_right_top_size = value_get_real(interfacemap[?"panel_right_top_size"], setting_panel_right_top_size)
			setting_bench_width = clamp(value_get_real(interfacemap[?"bench_width"], setting_bench_width), bench_min_width, bench_max_width)
			setting_bench_height = max(bench_default_height, value_get_real(interfacemap[?"bench_height"], setting_bench_height))
			
			setting_properties_location = value_get_string(interfacemap[?"properties_location"], setting_properties_location)
			setting_renderer_settings_location = value_get_string(interfacemap[?"renderer_settings_location"], setting_renderer_settings_location)
			setting_ground_editor_location = value_get_string(interfacemap[?"ground_editor_location"], setting_ground_editor_location)
			setting_object_editor_location = value_get_string(interfacemap[?"template_editor_location"], setting_object_editor_location) // Legacy
			setting_object_editor_location = value_get_string(interfacemap[?"object_editor_location"], setting_object_editor_location)
			setting_build_tool_location = value_get_string(interfacemap[?"build_tool_location"], setting_object_editor_location)
			setting_build_hotbars_location = value_get_string(interfacemap[?"build_hotbars_location"], setting_object_editor_location)
			setting_timeline_editor_location = value_get_string(interfacemap[?"timeline_editor_location"], setting_timeline_editor_location)
			setting_frame_editor_location = value_get_string(interfacemap[?"frame_editor_location"], setting_frame_editor_location)
			setting_settings_location = value_get_string(interfacemap[?"settings_location"], setting_settings_location)
			
			if (ds_map_valid(interfacemap[?"timeline_window"]))
				window_state_restore(e_window.TIMELINE, interfacemap[?"timeline_window"])
			
			setting_view_split = value_get_real(interfacemap[?"view_split"], setting_view_split)
			
			setting_quick_mode_shading = value_get_real(interfacemap[?"quick_mode_shading"], setting_quick_mode_shading)
			setting_quick_mode_aa = value_get_real(interfacemap[?"quick_mode_aa"], setting_quick_mode_aa)
			
			setting_view_main_overlays = value_get_real(interfacemap[?"view_main_overlays"], setting_view_main_overlays)
			setting_view_main_aspect_ratio = value_get_real(interfacemap[?"view_main_aspect_ratio"], setting_view_main_aspect_ratio)
			setting_view_main_grid = value_get_real(interfacemap[?"view_main_grid"], setting_view_main_grid)
			setting_view_main_gizmos = value_get_real(interfacemap[?"view_main_gizmos"], setting_view_main_gizmos)
			setting_view_main_fog = value_get_real(interfacemap[?"view_main_fog"], setting_view_main_fog)
			setting_view_main_effects = value_get_real(interfacemap[?"view_main_effects"], setting_view_main_effects)
			setting_view_main_particles = value_get_real(interfacemap[?"view_main_particles"], setting_view_main_particles)
			setting_view_main_transparent_background = value_get_real(interfacemap[?"view_main_transparent_background"], setting_view_main_transparent_background)
			setting_view_main_location = value_get_string(interfacemap[?"view_main_location"], setting_view_main_location)
			
			setting_view_second_show = value_get_real(interfacemap[?"view_second_show"], setting_view_second_show)
			setting_view_second_overlays = value_get_real(interfacemap[?"view_second_overlays"], setting_view_second_overlays)
			setting_view_second_aspect_ratio = value_get_real(interfacemap[?"view_second_aspect_ratio"], setting_view_second_aspect_ratio)
			setting_view_second_grid = value_get_real(interfacemap[?"view_second_grid"], setting_view_second_grid)
			setting_view_second_gizmos = value_get_real(interfacemap[?"view_second_gizmos"], setting_view_second_gizmos)
			setting_view_second_fog = value_get_real(interfacemap[?"view_second_fog"], setting_view_second_fog)
			setting_view_second_effects = value_get_real(interfacemap[?"view_second_effects"], setting_view_second_effects)
			setting_view_second_particles = value_get_real(interfacemap[?"view_second_particles"], setting_view_second_particles)
			setting_view_second_transparent_background = value_get_real(interfacemap[?"view_second_transparent_background"], setting_view_second_transparent_background)
			setting_view_second_location = value_get_string(interfacemap[?"view_second_location"], setting_view_second_location)
			setting_view_second_width = value_get_real(interfacemap[?"view_second_width"], setting_view_second_width)
			setting_view_second_height = value_get_real(interfacemap[?"view_second_height"], setting_view_second_height)
			
			if (ds_map_valid(interfacemap[?"view_second_window"]))
				window_state_restore(e_window.VIEW_SECOND, interfacemap[?"view_second_window"])
			
			transform_space = value_get_real(interfacemap[?"transform_space"], transform_space)
			
			setting_overlay_view_controls = value_get_real(interfacemap[?"overlay_view_controls"], setting_overlay_view_controls)
			setting_overlay_view_shapes = value_get_real(interfacemap[?"overlay_view_shapes"], setting_overlay_view_shapes)
			setting_overlay_view_guides = value_get_real(interfacemap[?"overlay_view_guides"], setting_overlay_view_guides)
			
			setting_snap = value_get_real(interfacemap[?"snap"], setting_snap)
			setting_snap_absolute = value_get_real(interfacemap[?"snap_absolute"], setting_snap_absolute)
			setting_snap_size_position = value_get_real(interfacemap[?"snap_size_position"], setting_snap_size_position)
			setting_snap_size_rotation = value_get_real(interfacemap[?"snap_size_rotation"], setting_snap_size_rotation)
			setting_snap_size_scale = value_get_real(interfacemap[?"snap_size_scale"], setting_snap_size_scale)
			
			setting_modelbench_popup_hidden = value_get_real(interfacemap[?"modelbench_popup_hidden"], setting_modelbench_popup_hidden)
		}
		
		// Controls
		var controlsmap = map[?"controls"];
		if (ds_map_valid(controlsmap))
		{
			var legacymap = ds_map_create();
			for (var i = 0; i < e_keybind.amount; i++)
			{
				var keyname, legacyname;
				keyname = keybinds[i].name
				legacyname = string_replace_all(keyname, "camera/", "cam")
				legacyname = string_replace_all(legacyname, "/", "")
				legacyname = string_replace_all(legacyname, "_", "")
				
				if (legacyname != keyname)
					legacymap[?keyname] = legacyname
			}
			
			for (var i = 0; i < e_keybind.amount; i++)
			{
				var obj, saved;
				obj = keybinds[i]
				saved = controlsmap[?obj.name]
				if (is_undefined(saved) && ds_map_exists(legacymap, obj.name))
				{
					var legacyname = legacymap[?obj.name];
					saved = controlsmap[?legacyname]
				}
				
				obj.keybind = value_get_array(saved, obj.keybind)
			}
			
			ds_map_destroy(legacymap)
				
			if (is_undefined(controlsmap[?"tool/build"]) && array_equals(keybinds[e_keybind.TOOL_BEND].keybind, keybind_new("B")))
				keybinds[e_keybind.TOOL_BEND].keybind = keybind_new("B", false, true)

			if (is_undefined(controlsmap[?"tool/build_first_person"]) && array_equals(keybinds[e_keybind.SNAP].keybind, keybind_new("F")))
				keybinds[e_keybind.SNAP].keybind = keybind_new("S", false, true)

			setting_move_speed = value_get_real(controlsmap[?"move_speed"], setting_move_speed)
			setting_first_person_move_speed = value_get_real(controlsmap[?"first_person_move_speed"], setting_first_person_move_speed)
			setting_look_sensitivity = value_get_real(controlsmap[?"look_sensitivity"], setting_look_sensitivity)
			setting_fast_modifier = value_get_real(controlsmap[?"fast_modifier"], setting_fast_modifier)
			setting_slow_modifier = value_get_real(controlsmap[?"slow_modifier"], setting_slow_modifier)
			
			setting_first_person_minecraft_keybinds = value_get_real(controlsmap[?"first_person_minecraft_keybinds"], setting_first_person_minecraft_keybinds)
			
			keybinds_update_match()
		}
		
		// Export
		var exportmap = map[?"export"];
		if (ds_map_valid(exportmap))
		{
			setting_export_movie_format = value_get_string(exportmap[?"export_movie_format"], setting_export_movie_format)
			setting_export_movie_frame_rate = value_get_real(exportmap[?"export_movie_frame_rate"], setting_export_movie_frame_rate)
			setting_export_movie_framespersecond = value_get_real(exportmap[?"export_movie_framespersecond"], setting_export_movie_framespersecond)
			setting_export_movie_renderer = value_get_real(exportmap[?"export_movie_renderer"], setting_export_movie_renderer)
			setting_export_movie_include_audio = value_get_real(exportmap[?"export_movie_include_audio"], setting_export_movie_include_audio)
			setting_export_movie_remove_background = value_get_real(exportmap[?"export_movie_remove_background"], setting_export_movie_remove_background)
			setting_export_movie_include_hidden = value_get_real(exportmap[?"export_movie_include_hidden"], setting_export_movie_include_hidden)
			setting_export_movie_watermark = value_get_real(exportmap[?"export_movie_watermark"], setting_export_movie_watermark)
			setting_export_image_remove_background = value_get_real(exportmap[?"export_image_remove_background"], setting_export_image_remove_background)
			setting_export_image_include_hidden = value_get_real(exportmap[?"export_image_include_hidden"], setting_export_image_include_hidden)
			setting_export_image_renderer = value_get_real(exportmap[?"export_image_renderer"], setting_export_image_renderer)
			setting_export_image_watermark = value_get_real(exportmap[?"export_image_watermark"], setting_export_image_watermark)
		}
		
		// Collapsible content
		var collapsemap = map[?"collapse"];
		if (ds_map_valid(collapsemap))
		{
			var key = ds_map_find_first(collapse_map);
			
			while (!is_undefined(key))
			{
				collapse_map[?key] = value_get_real(collapsemap[?key], collapse_map[?key])
				key = ds_map_find_next(collapse_map, key)
			}
		}
		
		if (ds_map_valid(map[?"main_window"]))
		{
			var mainwindowmap, rectlist;
			mainwindowmap = map[?"main_window"]
			rectlist = mainwindowmap[?"rect"]
			
			if (ds_list_valid(rectlist) && ds_list_size(rectlist) = 4)
				setting_main_window_rect = [ rectlist[|0], rectlist[|1], rectlist[|2], rectlist[|3] ]
			
			setting_main_window_maximized = value_get_real(mainwindowmap[?"maximized"], setting_main_window_maximized)
			setting_main_window_fullscreen = value_get_real(mainwindowmap[?"fullscreen"], setting_main_window_fullscreen)
		}
		
		// World settings
		var worldmap = map[?"world"];
		if (ds_map_valid(worldmap))
		{
			setting_world_filter_enabled = value_get_real(worldmap[?"filter_enabled"], setting_world_filter_enabled)
			setting_world_filter_mode = value_get_real(worldmap[?"filter_mode"], setting_world_filter_mode)
			ds_list_merge(setting_world_filter_list, worldmap[?"filter_list"])
			setting_world_unload_regions = value_get_real(worldmap[?"unload_regions"], setting_world_unload_regions)
		}
	}
}
