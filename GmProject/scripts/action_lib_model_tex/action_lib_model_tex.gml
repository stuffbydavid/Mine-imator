/// @desc Sets the model texture of the given library item.
/// @arg resource

function action_lib_model_tex(res)
{
	if (history_undo)
		res = history_undo_res()
	else if (history_redo)
		res = history_redo_res()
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
				if (temp_edit.type = e_tl_type.MODEL && temp_edit.model != null &&
					temp_edit.model.model_format = e_model_format.BLOCK) // Load as block sheet if the selected model is in .json format
					type = e_res_type.BLOCK_SHEET
				
				res = new_res(fn, type)
				if (temp_edit.model_file != null)
					res.player_skin = temp_edit.model_file.player_skin
				
				with (res)
					res_load()
				
				break
			}
			
			case e_option.DOWNLOAD_SKIN: // Download, start
			{
				popup_download_skin_show(action_lib_model_tex)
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
		
		history_set_res(action_lib_model_tex, fn, temp_edit.model_tex, res)
	}
	
	with (temp_edit)
	{
		model_tex = res
		
		if (pattern_type != "")
			array_add(pattern_update, id)
		
		temp_update_model_shape()
		temp_update_armor(id)
	}
	
	project_update_counts()
	
	lib_preview.update = true
}
