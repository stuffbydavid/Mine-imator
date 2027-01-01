/// @desc Copies the file into the project directory.

function res_save()
{
	var fn, newfn, packfn;
	fn = load_folder + "/" + filename
	newfn = save_folder + "/" + filename

	if (type = e_res_type.PACK || type = e_res_type.PACK_UNZIPPED)
	{
		if (!file_exists_lib(fn))
			fn = packs_directory_get() + filename

		directory_create_lib(packs_directory_get())
		
		packfn = packs_directory_get() + filename
		if (fn != packfn && !file_copy_lib(fn, packfn))
			return 0

		if (file_get_size(fn) > pack_copy_threshold)
		{
			// Remove a stale project copy after preserving the replacement in Packs/
			if (fn != newfn && file_exists_lib(newfn))
				file_delete_lib(newfn)

			return 0
		}
	}

	if (fn != newfn)
		file_copy_lib(fn, newfn)
	
	// Save model's own textures
	if (type = e_res_type.MODEL)
	{
		var name, key;
		name = filename_new_ext(filename, "")
		
		if (model_texture_map != null)
		{
			key = ds_map_find_first(model_texture_map)
			while (!is_undefined(key))
			{
				var fn = key;
				if (model_format = e_model_format.BLOCK) // Export to a folder with the model's name
					fn = name + "/" + key + ".png"
			
				directory_create_lib(save_folder + "/" + filename_dir(fn))
				texture_export(model_texture_map[?key], save_folder + "/" + fn)
			
				key = ds_map_find_next(model_texture_map, key)
			}
		}
		
		if (model_texture_material_map != null)
		{
			key = ds_map_find_first(model_texture_material_map)
			while (!is_undefined(key))
			{
				var fn = key;
				if (model_format = e_model_format.BLOCK) // Export to a folder with the model's name
					fn = name + "/" + key + ".png"
			
				directory_create_lib(save_folder + "/" + filename_dir(fn))
				texture_export(model_texture_material_map[?key], save_folder + "/" + fn)
			
				key = ds_map_find_next(model_texture_material_map, key)
			}
		}
		
		if (model_texture_normal_map != null)
		{
			key = ds_map_find_first(model_texture_normal_map)
			while (!is_undefined(key))
			{
				var fn = key;
				if (model_format = e_model_format.BLOCK) // Export to a folder with the model's name
					fn = name + "/" + key + ".png"
			
				directory_create_lib(save_folder + "/" + filename_dir(fn))
				if (model_texture_normal_map[?key] != null)
					texture_export(model_texture_normal_map[?key], save_folder + "/" + fn)
			
				key = ds_map_find_next(model_texture_normal_map, key)
			}
		}
	}
}
