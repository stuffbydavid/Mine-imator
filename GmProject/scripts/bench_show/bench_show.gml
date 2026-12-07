function bench_show()
{
	if (place_build)
		app_place_stop(false, false)

	action_tl_play_break()
	
	window_busy = "bench"
	
	bench_show_ani_type = "show"
	bench_open = false
	
	bench_settings_ani = 1
	bench_settings.preview.update = true
	
	if (bench_list_focus != "")
		window_focus = bench_list_focus
		
	// Refresh schematic project folder
	if (bench_tab = e_bench_tab.SCHEMATIC && bench_schematic_folder = "project")
		action_bench_schematic_folder(bench_schematic_folder)
		
	// Select audio track
	else if (bench_tab = e_bench_tab.SOUND)
		bench_audio_track_update()

	// Select the active camera for new effects
	else if (bench_tab = e_bench_tab.CAMERA_EFFECT)
		action_bench_camera_effect_camera()
		
	// Load particle folder
	else if (bench_tab = e_bench_tab.PARTICLE_SPAWNER)
		action_bench_particles_folder(bench_particle_preset_folder)
			
	// Adjust zoom and highlight text on tab click
	else if (bench_tab = e_bench_tab.TEXT)
	{
		preview_zoom_text(bench_settings.preview, bench_settings.text, bench_settings.text_font)
		
		if (!keybinds[e_keybind.WORKBENCH].pressed)
			window_focus = string(bench_settings.tbx_text)
	}
}
