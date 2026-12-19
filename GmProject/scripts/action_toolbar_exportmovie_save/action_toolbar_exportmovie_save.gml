function action_toolbar_exportmovie_save()
{
	var fn;
	switch (popup_exportmovie.format)
	{
		case "mp4":	fn = file_dialog_save_movie_mp4(project_name); break
		case "mov":	fn = file_dialog_save_movie_mov(project_name); break
		case "wmv":	fn = file_dialog_save_movie_wmv(project_name); break
		default:	fn = file_dialog_save_movie_png(project_name); break
	}
	
	if (fn = "")
		return 0
	
	// Start rendering
	export_filename = fn
	exportmovie_marker_previous = timeline_marker
	exportmovie_format = popup_exportmovie.format
	exportmovie_framespersecond = popup_exportmovie.framespersecond
	exportmovie_renderer = popup_exportmovie.renderer
	exportmovie_current_sound = null
	
	if (timeline_region_start != null)
	{
		exportmovie_marker_start = timeline_region_start
		exportmovie_marker_end = timeline_region_end
	}
	else
	{
		exportmovie_marker_start = 0
		exportmovie_marker_end = timeline_length
	}
	
	if (exportmovie_format != "png")
	{
		// Video encoders require even dimensions for YUV 4:2:0
		exportmovie_width = ceil(project_video_width / 2) * 2
		exportmovie_height = ceil(project_video_height / 2) * 2

		var fmt = popup_exportmovie.format;
		if (fmt = "wmv")
			fmt = "asf"
		
		log("Export movie", fn)
		log("Format", exportmovie_format)
		log("Framerate", exportmovie_framespersecond)
		log("Audio", string_yes_no(popup_exportmovie.include_audio))
		log("Renderer", renderer_name_list[exportmovie_renderer])
		log("Size", exportmovie_width, exportmovie_height)
		
		movie_set(exportmovie_width, exportmovie_height, movie_bit_rate, exportmovie_framespersecond, popup_exportmovie.include_audio)
		
		var err = movie_start(fn, fmt);
		if (err < 0)
		{
			log("Error when exporting, error code", err)
			error("error/export_movie")
			
			render_hidden = false
			render_watermark = false
			return 0
		}
		
		// Add sounds
		if (popup_exportmovie.include_audio)
		{
			with (obj_resource)
			{
				if (type = e_res_type.SOUND && ready)
				{
					if (!is_cpp())
					{
						if (sound_buffer != null)
							buffer_save(sound_buffer, temp_file)
					}
					else
						app.exportmovie_current_sound = sound_index
					
					sound_file_id = movie_audio_file_add(temp_file)
					if (sound_file_id < 0)
					{
						movie_done()
						
						log("Error adding audio file, error code", sound_file_id)
						error("error/export_movie")
						return 0
					}
				}
			}
			
			with (obj_timeline)
			{
				if (type != e_tl_type.AUDIO_TRACK || (hide && !render_hidden))
					continue
				
				for (var k = 0; k < ds_list_size(keyframe_list); k++)
				{
					with (keyframe_list[|k])
					{
						if (value[e_value.SOUND_OBJ] != null && value[e_value.SOUND_OBJ].ready &&
							value[e_value.SOUND_VOLUME] > 0 && value[e_value.SOUND_PITCH] > 0 && tl_keyframe_length(id) > 0 &&
							position < app.exportmovie_marker_end &&
							position + tl_keyframe_length(id) >= app.exportmovie_marker_start)
						{
							var ret = movie_audio_sound_add(
								value[e_value.SOUND_OBJ].sound_file_id, 
								max(0, position - app.exportmovie_marker_start) / app.project_tempo, 
								value[e_value.SOUND_VOLUME], 
								value[e_value.SOUND_PITCH], 
								value[e_value.SOUND_START] + max(0, app.exportmovie_marker_start - position) / app.project_tempo, 
								value[e_value.SOUND_END]
							);
							
							if (ret < 0)
							{
								movie_done()
								
								log("Error adding sound, error code", ret)
								error("error/export_movie")
								return 0
							}
						}
					}
				}
			}
		}
		
		if (!is_cpp())
			exportmovie_buffer = buffer_create(exportmovie_width * exportmovie_height * 4, buffer_fixed, 4)
		
		render_background = true
	}
	else
	{
		log("Export image sequence", fn)
		log("Framerate", exportmovie_frame_rate)
		log("Renderer", renderer_name_list[exportmovie_renderer])
		log("Size", project_video_width, project_video_height)
		
		render_background = !popup_exportmovie.remove_background
	}
	
	render_hidden = popup_exportmovie.include_hidden
	render_watermark = popup_exportmovie.watermark
	
	exportmovie_start = get_timer()
	exportmovie_frame_last_time = exportmovie_start
	exportmovie_frame = 0
	export_start("export_movie")
	
	if (benchmark_exportmovie)
	{
		benchmark_mode = true
		exportmovie_benchmark_csv = "Frame,Animate_ms,Render_ms,Surface_ms,Export_ms\n"
	}
	
	timeline_marker = exportmovie_marker_start
	
	// Trigger/update animations
	action_tl_play_start()
	app_update_animate()
}
