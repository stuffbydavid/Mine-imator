function action_bench_sound_export()
{
	var slist, selected, src, filename;
	slist = bench_settings.sound_list_current
	selected = slist.selected
	if (selected = null)
		return 0

	filename = slist.selected_name
	if (filename = "")
	{
		for (var i = 0; i < ds_list_size(slist.display_list); i++)
		{
			var row = slist.display_list[|i];
			if (row[2] = selected)
			{
				filename = row[1]
				break
			}
		}
	}

	// Export Minecraft sound
	if (is_string(selected))
	{
		src = minecraft_game_asset_file_get(selected)
		
		var split = string_split_escaped(filename, " / ");
		filename = filename_get_valid(split[array_length(split) - 1]) + ".ogg"
	}
	
	// Export resource
	else if (instance_exists(selected) && selected.type = e_res_type.SOUND)
	{
		src = project_folder + "/" + selected.filename
		filename = selected.filename
	}
	else
		return 0

	if (!file_exists_lib(src))
		return 0

	var ext, fn;
	ext = filename_ext(filename)
	fn = file_dialog_save_resource(filename_new_ext(filename, ""), ext)
	if (fn = "")
		return 0

	file_copy_lib(src, filename_new_ext(fn, ext))
}
