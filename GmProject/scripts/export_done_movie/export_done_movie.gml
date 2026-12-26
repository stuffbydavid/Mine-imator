function export_done_movie()
{
	render_free()
	
	if (exportmovie_format != "png")
	{
		movie_done()
		buffer_delete(exportmovie_buffer)
	}
	
	surface_free(export_surface)
	surface_free(exportmovie_preview_surface)

	export_surface = null
	exportmovie_preview_surface = null
	window_state = ""
	
	window_taskbar_progress_state_set(e_window_taskbar_state.NOPROGRESS)
	
	render_watermark = false
	render_background = true
	render_hidden = false
	
	timeline_marker = exportmovie_marker_previous
	
	var fn;
	if (exportmovie_format = "png")
		fn = filename_new_ext(export_filename, "") + "_1.png"
	else
		fn = export_filename
		
	// Save optional benchmark results
	if (benchmark_exportmovie)
	{
		var totaltime, file;
		totaltime = get_timer() - export_start_time
		exportmovie_benchmark_csv += "All_ms," + string_format(totaltime / 1000, 0, 3)
	
		file = file_text_open_write(temp_file)
		if (file > -1)
		{
			file_text_write_string(file, exportmovie_benchmark_csv)
			file_text_close(file)
			file_copy_lib(temp_file, export_filename + ".csv")
		}
		
		exportmovie_benchmark_csv = ""
		benchmark_mode = false
	}
	
	// Alert user
	toast_new(e_toast.POSITIVE, text_get("alert/export_movie"))
	toast_add_action("alert/export_movie_view", open_url, fn)
	toast_last.dismiss_time = 10
}
