function bench_draw_settings_particle_spawner()
{
	bench_edit_hidden = !setting_advanced_mode
	bench_edit_name = "bench/create_edit"
	bench_edit_button = e_bench_button.CREATE_AND_EDIT

	// Particles
	var listh = bench_get_list_height(ui_large_height + 56);
	tab_control(listh)
	sortlist_draw(bench_settings.particle_preset_list, dx, dy, dw, tab_control_h, bench_settings.particle_preset, false, text_get("bench/particle_preset"))
	tab_next()
	
	dy -= 4

	// Particles folder
	tab_control_togglebutton()
	for (var i = 0; i < array_length(particle_folders); i++)
	{
		var particlefolder = particle_folders[i];
		togglebutton_add("bench/particles/" + string_replace_all(string_lower(particlefolder), " ", "_"), null, particlefolder, bench_particle_preset_folder = particlefolder, action_bench_particles_folder)
	}
	togglebutton_add("bench/particles/project", null, "project", bench_particle_preset_folder = "project", action_bench_particles_folder)
	draw_togglebutton("bench/particle_preset", dx, dy, true, false)
	
	dy += ui_large_height + 6

	tab_control(24)

	// Import particles
	if (draw_button_icon("bench/particles/import", dx, dy, 24, 24, false, icons.PARTICLES_IMPORT, null, false, "tooltip/particles/import"))
		action_bench_particles_import()

	// Export particles
	if (draw_button_icon("bench/particles/export", dx + 28, dy, 24, 24, false, icons.PARTICLES_EXPORT, null, bench_settings.particle_preset = null, "tooltip/particles/export"))
		action_bench_particles_export()

	// Open folder
	if (draw_button_icon("bench/particles/openfolder", dx + 56, dy, 24, 24, false, icons.FOLDER, null, false, "tooltip/particles/open_folder"))
		action_bench_particles_open_folder()

	// Reload folder
	if (draw_button_icon("bench/particles/reload", dx + 84, dy, 24, 24, false, icons.REFRESH, null, false, "tooltip/particles/reload_folder"))
		action_bench_particles_folder(bench_particle_preset_folder)

	tab_next()

	bench_create_disabled = bench_settings.particle_preset = null
	window_scroll_focus = string(bench_settings.particle_preset_list.scroll)
}
