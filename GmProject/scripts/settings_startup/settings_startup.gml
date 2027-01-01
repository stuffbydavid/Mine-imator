function settings_startup()
{
	trial_startup()
	
	setting_advanced_mode = debug_advanced
	
	setting_minecraft_assets_version = minecraft_assets_version
	setting_minecraft_assets_new_version = ""
	setting_minecraft_assets_new_format = 0
	setting_minecraft_assets_new_changes = ""
	setting_minecraft_assets_new_image = ""
	
	setting_project_folder = projects_directory_get()
	directory_create_lib(setting_project_folder)
	setting_project_pack = ""
	
	closed_toast_list = ds_list_create()
	
	backup_text_ani = 0
	backup_next = 0
	setting_backup = true
	setting_backup_time = 3
	setting_backup_amount = 5
	setting_spawn_cameras = true
	setting_unlimited_values = false
	
	setting_watermark_custom = false
	setting_watermark_fn = ""
	setting_watermark_image = null
	setting_watermark_halign = "right"
	setting_watermark_valign = "bottom"
	setting_watermark_padding = 0
	setting_watermark_scale = .33
	setting_watermark_opacity = 1
	
	setting_theme = theme_classic
	if (debug_dark_theme)
		setting_theme = theme_dark
	
	setting_accent = 3
	setting_accent_custom = hex_to_color("03A9F4") //4367A3
	
	setting_language_filename = language_file
	
	setting_timeline_autoscroll = true
	setting_timeline_audio_scrub = true
	setting_timeline_compact = false
	setting_timeline_show_markers = true
	setting_timeline_select_jump = true
	setting_timeline_hide_nonanimated = false
	setting_timeline_hide_ghosts = false
	setting_timeline_frame_snap = false
	setting_z_is_up = false
	setting_separate_tool_modes = false
	setting_show_shortcuts_bar = true
	setting_work_camera_fov = 45
	setting_camera_lock_mouse = true
	setting_place_new = true
	setting_interface_scale_auto = true
	setting_interface_scale = interface_scale_default_get()
	setting_interface_compact = false
	setting_home_screen_fullscreen = false

	setting_bench_character_grid_view = true
	setting_bench_equipment_grid_view = true
	setting_bench_model_part_grid_view = true
	setting_bench_block_grid_view = true
	setting_bench_special_block_grid_view = true
	setting_object_editor_character_grid_view = true
	setting_object_editor_block_grid_view = true
	setting_object_editor_special_block_grid_view = true
	setting_object_editor_equipment_grid_view = true
	setting_object_editor_model_part_grid_view = true
	
	setting_build_tool_grid_view = true
	setting_build_hotbars = []
	
	setting_panel_left_bottom_size = panel_width
	setting_panel_right_bottom_size = panel_width
	setting_panel_bottom_size = panel_bottom_height
	setting_panel_top_size = panel_top_height
	setting_panel_left_top_size = panel_width
	setting_panel_right_top_size = panel_width
	setting_bench_width = bench_default_width
	setting_bench_height = bench_default_height
	
	setting_properties_location = "right"
	setting_renderer_settings_location = "right_secondary"
	setting_ground_editor_location = "right_secondary"
	setting_object_editor_location = "right_secondary"
	setting_build_tool_location = "right_secondary"
	setting_build_hotbars_location = "right_secondary"
	setting_timeline_editor_location = "right"
	setting_frame_editor_location = "right_secondary"
	setting_settings_location = "right_secondary"
	
	setting_view_split = 0.5
	
	setting_quick_mode_shading = true
	setting_quick_mode_aa = true
	
	setting_view_main_overlays = true
	setting_view_main_aspect_ratio = false
	setting_view_main_grid = false
	setting_view_main_gizmos = true
	setting_view_main_fog = true
	setting_view_main_effects = true
	setting_view_main_particles = true
	setting_view_main_transparent_background = false
	setting_view_main_location = "full"
	
	setting_view_second_show = false
	setting_view_second_overlays = true
	setting_view_second_aspect_ratio = true
	setting_view_second_grid = false
	setting_view_second_gizmos = false
	setting_view_second_fog = true
	setting_view_second_effects = true
	setting_view_second_particles = true
	setting_view_second_transparent_background = false
	setting_view_second_location = "right_bottom"
	setting_view_second_width = view_second_default_width
	setting_view_second_height = view_second_default_height
	
	setting_overlay_view_controls = true
	setting_overlay_view_shapes = true
	setting_overlay_view_guides = false
	
	setting_modelbench_popup_hidden = false
	
	setting_move_speed = 1
	setting_first_person_move_speed = 0.8
	setting_move_speed_scroll = 1
	setting_look_sensitivity = 1
	setting_fast_modifier = 3
	setting_slow_modifier = 0.25
	
	setting_first_person_minecraft_keybinds = false

	setting_scenery_remove_edges = true
	setting_scenery_replace_ground = true
	
	setting_export_movie_format = "mp4"
	setting_export_movie_frame_rate = 30
	setting_export_movie_framespersecond = 30
	setting_export_movie_renderer = trial_version ? e_renderer.STANDARD : e_renderer.REALISTIC
	setting_export_movie_include_audio = true
	setting_export_movie_remove_background = false
	setting_export_movie_include_hidden = false
	setting_export_movie_watermark = trial_version
	
	setting_export_image_remove_background = false
	setting_export_image_include_hidden = false
	setting_export_image_renderer = trial_version ? e_renderer.STANDARD : e_renderer.REALISTIC
	setting_export_image_watermark = trial_version
	
	project_render_pass = e_render_pass.COMBINED
	
	// World
	setting_world_unload_regions = true
	setting_world_filter_enabled = false
	setting_world_filter_mode = e_block_filter.REMOVE
	setting_world_filter_list = ds_list_create()
	
	// Viewport
	setting_snap = false
	setting_snap_absolute = true
	setting_snap_size_position = 1
	setting_snap_size_rotation = 15
	setting_snap_size_scale = 0.25
	
	setting_tool_select = false
	setting_tool_move = true
	setting_tool_rotate = true
	setting_tool_bend = true
	setting_tool_scale = false
	setting_tool_transform = false
	
	view_tool_move = setting_tool_move
	view_tool_rotate = setting_tool_rotate
	view_tool_bend = setting_tool_bend
	
	transform_space = e_transform_space.LOCAL
	
	setting_main_window_rect = null
	setting_main_window_maximized = true
	setting_main_window_fullscreen = false
	
	// New UI settings
	setting_reduced_motion = false
	setting_wind_enable = true
	
	settings_load()

	if (trial_version)
		setting_advanced_mode = false

	languages_load()
	interface_update_instant()
}
