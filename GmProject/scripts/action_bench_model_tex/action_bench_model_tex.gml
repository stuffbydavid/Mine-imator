/// @desc Sets the character skin of the workbench settings.
/// @arg resource

function action_bench_model_tex(res)
{
	var texname, custom;
	texname = bench_settings.model_name
	custom = (bench_settings.type = e_temp_type.MODEL)

	if (history_undo)
	{
		res = history_undo_res()
		texname = history_data.old_model_tex_name
		custom = history_data.model_tex_custom
	}
	else if (history_redo)
	{
		res = history_redo_res()
		texname = history_data.new_model_tex_name
		custom = history_data.model_tex_custom
	}
	else
	{
		var fn = "";
		switch (res)
		{
			case e_option.BROWSE: // Load new
			{
				fn = file_dialog_open_image_pack()
				if (!file_exists_lib(fn))
					return 0
				
				var type = e_res_type.SKIN;
				if (bench_tab = e_bench_tab.MODEL && bench_settings.model != null &&
					bench_settings.model.model_format = e_model_format.BLOCK) // Load as block sheet if the selected model is in .json format
					type = e_res_type.BLOCK_SHEET
				
				res = new_res(fn, type)
				if (bench_settings.model_file != null)
					res.player_skin = bench_settings.model_file.player_skin
				
				with (res)
					res_load()
				
				break
			}
			
			case e_option.DOWNLOAD_SKIN: // Download, start
			{
				popup_download_skin_show(action_bench_model_tex)
				return 0
			}
			
			case e_option.DOWNLOAD_SKIN_DONE: // Download, done
			{
				directory_create_lib(skins_directory_get())
				fn = skins_directory_get() + popup_download_skin.username + ".png"
				file_copy_lib(download_image_file, fn)
				
				res = new_res(fn, e_res_type.DOWNLOADED_SKIN)
				res.player_skin = true
				
				with (res)
					res_load()
				
				break
			}
		}
		
		var prevres, hobj;
		prevres = custom ? bench_settings.model_tex : bench_settings.model_tex_saved
		hobj = history_set_res(action_bench_model_tex, fn, prevres, res)
		hobj.old_model_tex_name = bench_settings.model_tex_name
		hobj.new_model_tex_name = texname
		hobj.model_tex_custom = custom
	}
	
	with (bench_settings)
	{
		if (custom)
		{
			if (self.type = e_temp_type.MODEL)
				model_tex = res
		}
		else
		{
			model_tex_name = texname
			model_tex_saved = res
			if (self.type != e_temp_type.MODEL)
				model_tex = (model_name = model_tex_name ? model_tex_saved : project_pack_res)
		}
		temp_update_model_shape()
		
		with (preview)
			update = true
		
		if (pattern_type != "")
			array_add(pattern_update, id)
		
		temp_update_armor(id)
	}
}
