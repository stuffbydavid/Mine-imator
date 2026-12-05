function res_load_pack_model_textures()
{
	res_clear_model_textures()

	// Create new
	debug_timer_start()
	
	log("Model textures", "load")
	model_texture_map = ds_map_create()
	model_texture_material_map = ds_map_create()
	model_texture_normal_map = ds_map_create()
	
	var sharedtextures = ds_map_create();
	for (var t = 0; t < ds_list_size(mc_assets.model_texture_list); t++)
	{
		var name, fname, matfname, norfname, tex;
		name = mc_assets.model_texture_list[|t]
		fname = load_assets_dir + mc_textures_directory + name + ".png"
		matfname = load_assets_dir + mc_textures_directory + name + "_s.png"
		norfname = load_assets_dir + mc_textures_directory + name + "_n.png"
		
		// Diffuse
		if (file_exists_lib(fname))
		{
			if (name = "entity/steve")
				tex = res_load_player_skin(fname)
			else
				tex = res_load_pack_model_texture(fname, sharedtextures)
		}
		else if (id != mc_res)
			tex = texture_duplicate(mc_res.model_texture_map[?name])
		else
		{
			if (debug_mode)
				log("Model texture not found", mc_assets.model_texture_list[|t])
			tex = texture_create_missing()
		}
		
		model_texture_map[?name] = tex
		
		// Material
		if (file_exists_lib(matfname))
		{
			if (matfname = "entity/steve_s")
				tex = res_load_player_skin(matfname)
			else
				tex = res_load_pack_model_texture(matfname, sharedtextures)
			
			pack_has_materials = true
		}
		else
			tex = null
		
		model_texture_material_map[?name] = tex
		
		// Normal
		if (file_exists_lib(norfname))
		{
			if (norfname = "entity/steve_n")
				tex = res_load_player_skin(norfname)
			else
				tex = res_load_pack_model_texture(norfname, sharedtextures)
			
			pack_has_normals = true
		}
		else 
			tex = null
		
		model_texture_normal_map[?name] = tex
	}
	
	ds_map_destroy(sharedtextures)

	log("Model textures", "done")
	debug_timer_stop("Model textures")
}
