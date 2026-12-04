/// @desc Performs a sequence of tests and saves the rendered results in the project folder under runs/, along with CSV tables of benchmark timing data.
/// Render settings are overwritten during playback by text keyframes. A renderer is skipped entirely if the keyframe is invisible.

function tests_run()
{
	var framestart, frameend, singlerenderer, debugpass, debugpassall, argssettingsqueue;
	framestart = 0
	frameend = timeline_length
	singlerenderer = ""
	debugpass = -1
	debugpassall = false
	argssettingsqueue = []
	
	// Use region, if available
	if (!test_all_frames && timeline_region_start != null)
	{
		framestart = timeline_region_start
		frameend = timeline_region_end - 1
	}
	
	// Overwrite defaults by program arguments
	if (test_frame_start > -1)
		framestart = test_frame_start
	
	if (test_frame_end > -1)
		frameend = test_frame_end
	
	if (test_renderer != "")
	{
		singlerenderer = test_renderer
		if (!array_contains(renderer_name_list, singlerenderer))
		{
			log("Unknown test renderer", test_renderer)
			singlerenderer = ""
		}
	}
	
	if (test_debug_pass = "all")
		debugpassall = true
	else if (test_debug_pass != "")
	{
		debugpass = ds_list_find_index(render_pass_list, test_debug_pass)
		if (debugpass < e_render_pass.DIFFUSE)
		{
			log("Unknown test render pass", test_debug_pass)
			debugpass = -1
		}
	}
	
	log("Test project file", project_file)
	log("Test project start", framestart)
	log("Test project end", frameend)
	
	if (singlerenderer != "")
		log("Test project renderer", singlerenderer)
	
	if (test_render_settings != "")
		log("Test project render settings", test_render_settings)
	
	if (test_agent != "")
		log("Test project agent", test_agent)
	
	if (test_no_export)
		log("Test project export disabled")

	// Run the queued resource loaders without drawing their loading popup
	while (popup_loading.load_script != null)
	{
		with (popup_loading.load_object)
			script_execute(app.popup_loading.load_script)
	}
	startup_error = false
	log("Test project resources loaded")
	
	// Capture loaded project settings before applying test overrides
	json_save_start(temp_file)
	json_save_object_start()
	project_save_render()
	json_save_object_done()
	json_save_done()

	var basesettings, renderpreset;
	basesettings = json_load(temp_file)
	renderpreset = new_obj(obj_render_preset)
	render_preset_map[?"test"] = renderpreset
	
	// Argument settings are applied at the start of each frame after the current camera is resolved
	if (test_render_settings != "")
		argssettingsqueue = string_split_escaped(test_render_settings, " ")

	// Show objects under "TestEnabled" folder
	with (obj_timeline)
		if (parent != app && string_contains(parent.name, "TestEnabled"))
			hide = false
	
	render_view_current = view_main
	render_particles = view_main.particles
	render_effects = view_main.effects
	render_hidden = false
	render_background = true
	render_watermark = false

	var starttime, curdatetime, curyear, curmonth, curday, testname, testdir, agentname;
	starttime = get_timer()
	curdatetime = date_current_datetime()
	curyear = date_get_year(curdatetime)
	curmonth = date_get_month(curdatetime)
	curday = date_get_day(curdatetime)
	
	testname = string(curyear) + (curmonth < 10 ? "0" : "") + string(curmonth) + (curday < 10 ? "0" : "") + string(curday) + "_"
	testname += string_replace_all(date_time_string(date_current_datetime()), ":", "")
	testname += "_" + graphics_api_get()
	
	agentname = filename_get_valid(test_agent)
	if (agentname != "")
		testname += "_" + agentname
	
	testname += is_optimized()  ? "" : "_DEBUG"
	testdir = project_folder + "/runs/" + testname

	directory_create_lib(project_folder + "/runs")
	directory_create_lib(testdir)
	log("Test output folder", testdir)
	 
	var csv, csvfilename;
	csv = "Frame,Renderer,Setting,Samples,Animate_ms,Total_ms,Render_ms,Surface_ms,Export_ms,Other_ms,render_world_calls,vertex_buffer_tris,vertex_buffer_submits\n"
	csvfilename = testdir + "/benchmark_" + testname + ".csv"
	
	for (timeline_marker = framestart; timeline_marker <= min(timeline_length, frameend); timeline_marker++)
	{
		// Animate
		benchmark_animate_total_time = 0
		timeline_marker_previous = timeline_marker - 1
		app_update_animate()
		csv += string(timeline_marker) + ",,,," + string_format(benchmark_animate_total_time / 1000, 0, 3) + ",,,,,,\n"
		
		// Save camera values
		if (timeline_camera)
			renderpreset.cam_value = timeline_camera.value
		
		// Get effects
		var fxscope = (timeline_camera != null ? timeline_camera : app);
		with (fxscope)
			renderpreset.camfx_value = tl_camera_effects_get()
		
		var camfxenabled = array_copy_1d(fxscope.camera_effect_enabled);
		if (renderpreset.camfx_value != null)
			renderpreset.camfx_value = array_copy_1d(renderpreset.camfx_value)
			
		for (renderer_current = e_renderer.QUICK; renderer_current <= e_renderer.REALISTIC; renderer_current++)
		{
			var renderername, settingsqueue;
			renderername = renderer_name_list[renderer_current]
			settingsqueue = []
			project_render_preset[renderer_current] = "test"

			// Only test a specific renderer
			if (singlerenderer != "" && singlerenderer != renderername)
				continue
				
			// Restore settings and camera to the base state for each renderer
			with (renderpreset)
				render_preset_load_settings(basesettings[?"render"])
			
			render_apply_settings(renderpreset, e_renderer.COMMON)

			if (timeline_camera)
				timeline_camera.value = renderpreset.cam_value
			
			fxscope.camera_effect_value = null
			fxscope.camera_effect_enabled = array_copy_1d(camfxenabled)
			if (renderpreset.camfx_value != null)
				fxscope.camera_effect_value = array_copy_1d(renderpreset.camfx_value)

			if (array_length(argssettingsqueue) > 0)
			{
				// Apply custom render settings one-by-one from program arguments
				settingsqueue = argssettingsqueue
			}
			else if (array_length(argssettingsqueue) = 0)
			{
				// Apply custom render settings one-by-one from text objects on the marker with a name matching the renderer
				var skiprenderer = false;
				with (obj_timeline)
				{
					if (name != renderername ||
						type != e_tl_type.TEXT)
						continue
					
					if (!value[e_value.VISIBLE])
					{
						skiprenderer = true
						continue
					}
					
					if (keyframe_current = null ||
						keyframe_current.position != app.timeline_marker ||
						string_pos("=", keyframe_current.value[e_value.TEXT]) <= 0)
						continue
					
					settingsqueue = string_split_escaped(keyframe_current.value[e_value.TEXT], "\n")
					break
				}

				// Skip renderer for hidden keyframes
				if (skiprenderer)
					continue
			}
			
			do
			{
				var cursetting;
				if (array_length(settingsqueue) > 0)
				{
					// Apply next settings in the queue
					cursetting = array_shift(settingsqueue)
					log("Test frame", timeline_marker, renderername, cursetting)
					
					with (renderpreset)
						render_preset_apply_settings(cursetting, renderer_current)
					
					render_apply_settings(renderpreset, e_renderer.COMMON)
				}
				else
				{
					cursetting = test_render_settings
					log("Test frame", timeline_marker, renderername)
				}

				// Create filename from frame, renderer and current settings
				var exportbasename;
				if (!test_no_export)
				{
					exportbasename = testdir + "/" + string(timeline_marker) + "_" + renderername
					if (cursetting != "")
						exportbasename += "_" + filename_get_valid(cursetting)

					export_filename = exportbasename + ".png"
					popup_exportimage.renderer = renderer_current
				}

				render_lights = (renderer_current != e_renderer.QUICK || setting_quick_mode_shading)
			
				benchmark_render_total_time = 0
				benchmark_surface_total_time = 0
				benchmark_export_total_time = 0

				var renderstarttime, testtime, othertime, rendersurf, waitstart;
				renderstarttime = get_timer()
				rendersurf = null
				
				render_active = "image"
				render_effects = true
				render_samples = -1
				
				// Render all samples
				do
				{
					render_start(rendersurf, timeline_camera, render_active, project_video_width, project_video_height)
					if (renderer_current = e_renderer.QUICK)
						render_low()
					else
						render_high()

					rendersurf = render_done()
				}
				until (renderer_current != e_renderer.REALISTIC || render_samples_done || render_samples >= project_render_samples)

				// Count GPU completion as rendering time rather than image export
				waitstart = get_timer()
				render_wait_gpu()
				benchmark_render_total_time += get_timer() - waitstart

				if (!test_no_export)
				{
					var exportstart = get_timer();
					surface_save_lib(rendersurf, export_filename, !render_background)
					benchmark_export_total_time = get_timer() - exportstart
				}

				// Release the completed render after optional image export
				render_active = null
				render_samples = -1
				render_free()
				surface_free(rendersurf)

				testtime = get_timer() - renderstarttime
				othertime = testtime - benchmark_render_total_time - benchmark_surface_total_time - benchmark_export_total_time

				gpu_profile_collect()
			
				// Create CSV row with data
				csv += string(timeline_marker) + ","
				csv += renderername + ","
				csv += string_replace_all(cursetting, ",", " ") + ","
				
				if (renderer_current = e_renderer.REALISTIC)
					csv += string(project_render_samples) + ",,"
				else
					csv += "1,,"
					
				csv += string_format((testtime + benchmark_animate_total_time) / 1000, 0, 3) + ","
				csv += string_format(benchmark_render_total_time / 1000, 0, 3) + ","
				csv += string_format(benchmark_surface_total_time / 1000, 0, 3) + ","
				
				if (test_no_export)
					csv += "N/A,N/A,"
				else
				{
					csv += string_format(benchmark_export_total_time / 1000, 0, 3) + ","
					csv += string_format(othertime / 1000, 0, 3) + ","
				}
				
				csv += string(render_world_count) + ","
				csv += string(get_vbuffer_triangles()) + ","
				csv += string(get_vbuffer_render_calls()) + "\n"
			
				if (test_no_export)
					log("Test render", timeline_marker, renderername, string_format(testtime / 1000, 0, 3) + " msec")
				else
				{
					log("Test image", export_filename, string_format(testtime / 1000, 0, 3) + " msec")
					if (renderer_current = e_renderer.REALISTIC) // != e_renderer.QUICK later on
					{
						if (debugpassall)
						{
							for (var pass = e_render_pass.DIFFUSE; pass < e_render_pass.amount; pass++)
								tests_export_pass(exportbasename, pass)
						}
						else if (debugpass >= e_render_pass.DIFFUSE)
							tests_export_pass(exportbasename, debugpass)
					}
				}
			}
			until (array_length(settingsqueue) = 0)
		}
	}

	ds_map_destroy(basesettings)

	// Save run data
	var totaltime = get_timer() - starttime;
	log("Tests complete", string_format(totaltime / 1000, 0, 3) + " msec")
	csv += "All_ms," + string_format(totaltime / 1000, 0, 3)
	
	var f = file_text_open_write(temp_file);
	if (f > -1)
	{
		file_text_write_string(f, csv)
		file_text_close(f)
		file_copy_lib(temp_file, csvfilename)
	}
	
	if (is_cpp())
		file_copy_lib(log_file_get(), testdir + "/log.txt")
	
	game_end()
	
	return true
}
