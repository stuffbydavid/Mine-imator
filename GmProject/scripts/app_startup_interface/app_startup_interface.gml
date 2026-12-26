function app_startup_interface()
{
	app_startup_shortcut_bar()
	
	app_startup_interface_bench()
	app_startup_interface_build()
	app_startup_interface_timeline()
	app_startup_interface_export()
	app_startup_interface_asset_picker()
	app_startup_interface_menus()
	app_startup_interface_settings_menus()
	app_startup_interface_popups()
	app_startup_interface_panels()
	app_startup_interface_tabs()
	app_startup_interface_toolbar()
	app_startup_interface_views()
	app_startup_interface_world_import()
	app_startup_interface_context_menu()
	
	togglebutton_group = []
	togglebutton_columns = null
	textfield_group = []
	
	textbox_startup()
	history_startup()
	
	env_ground_startup()
	env_sky_startup()
	
	texture_page_reset()
	
	// Run headless tests
	if (test_project != "")
	{
		if (!project_load(test_project))
		{
			error("error/test")
			game_end()
		}
		else
			tests_run()
		
		return 0
	}
	
	// Shortcut to a debugging project
	else if (debug_mode)
	{
		popup_new_project_clear()
		
		if (debug_project != "")
		{
			project_reset()
			
			if (!file_exists_lib(debug_project))
			{
				setting_project_folder = filename_dir(filename_dir(debug_project)) + "/"
				popup_new_project.folder = filename_name(filename_dir(debug_project))
				popup_new_project.tbx_name.text = string_replace(filename_name(debug_project), filename_ext(debug_project), "")
				project_create()
			}
			project_load(debug_project)
		}
		else
		{
			var projfile = setting_project_folder + popup_new_project.folder + "/New Project.miproject";
			if (!file_exists_lib(projfile))
				project_create()
			
			project_load(projfile)
		}
		
		window_state = ""
	}
	
	// Show welcome screen
	else
	{
		// Start server request for new assets
		http_assets = http_get(link_assets_versions)
	
		project_reset()

		// Choose startup popup
		var startup = null;
		if (!file_exists_lib(settings_file))
			startup = popup_welcome
		else if (!setting_home_screen_fullscreen)
			startup = popup_startup

		// Expired key
		if (key_expired && !key_expired_dismissed)
		{
			message_set_caption("Error")
			show_message(text_get("upgrade/expired_key"))
			popup_show(popup_upgrade)
			popup_upgrade.revert_to = startup
		}
		else if (startup != null)
			popup_show(startup)
	}
	
	window_main_restore(setting_main_window_rect, setting_main_window_maximized)
	
	if (setting_main_window_fullscreen)
		window_set_fullscreen(true)
}
