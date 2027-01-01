/// @arg resource
/// @arg [record]

function action_project_pack(res, record = true)
{
	if (record)
	{
		if (history_undo)
			res = history_undo_res()
		else if (history_redo)
			res = history_redo_res()
		else
		{
			var fn = "";
	
			if (res = e_option.BROWSE)
			{
				fn = file_dialog_open_pack()
				if (!file_exists_lib(fn))
					return 0

				action_res_pack_load(fn, false)
				
				return 0
			}

			if (is_string(res))
			{
				if (res = "")
					res = mc_res
				else
				{
					var pack = null;
					with (obj_resource)
					{
						if (type = e_res_type.PACK && filename = res)
						{
							pack = id
							break
						}
					}
					
					if (pack = null)
					{
						fn = packs_directory_get() + res
						if (!file_exists_lib(fn))
							return 0
						
						action_res_pack_load(fn, false)
						
						return 0
					}
					
					res = pack
				}
			}

			if (project_pack != res)
				history_set_res(action_project_pack, fn, project_pack, res)
		}
	}

	project_pack = res
	project_update_counts()
	
	if (!res.ready)
		return 0

	// Check for custom models
	var custommodels, reloadmodels;
	custommodels = (is_cpp() && res != mc_res && res.block_state_id_model_map != null && !ds_map_empty(res.block_state_id_model_map))
	reloadmodels = (project_pack_has_models || custommodels)
	project_pack_has_models = custommodels

	// Invalidate all cached block preview textures across resources
	with (obj_resource)
		res_clear_asset_picker_textures()

	env_ground_update_texture()
	env_ground_update_texture_material()
	env_ground_update_texture_normal()
	env_sky_update_clouds()
	
	render_update_item()
	render_update_text()
	
	with (obj_template)
	{
		if (type = e_temp_type.BLOCK)
			temp_update_block()
		
		temp_update_model_shape()
		temp_update_armor(id)
	}

	with (bench_settings)
		if (type = e_temp_type.BLOCK)
			temp_update_block()

	with (build_settings)
		if (type = e_temp_type.BLOCK)
			temp_update_block()

	// Reload scenery resources
	if (reloadmodels)
	{
		var start = (ds_priority_size(load_queue) = 0);
		with (obj_resource)
		{
			if (!ready || (type != e_res_type.SCHEMATIC && type != e_res_type.FROM_WORLD))
				continue

			if (!file_exists_lib(app.project_folder + "/" + filename))
				continue

			ready = false
			scenery_instant = false
			scenery_models_reload = true
			load_directory = app.project_folder
			
			ds_priority_add(load_queue, id, 1)
		}

		if (start && ds_priority_size(load_queue) > 0)
			load_start(ds_priority_find_max(load_queue), res_load_start)
	}

	// Update timeline block meshes
	with (obj_timeline)
	{
		if (type = e_tl_type.BLOCK && temp = id)
			temp_update_block()
		else if (type = e_tl_type.STRUCTURE && (array_length(blocks_added) > 0 || array_length(block_meshes_edit) > 0))
			tl_update_block_meshes()
		
		tl_update_render_res()
	}
	
	with (obj_particle_type)
		ptype_update_sprite_vbuffers()

	lib_preview.update = true
	res_preview.update = true
	bench_settings.preview.update = true
	
	render_world_changed()
}
