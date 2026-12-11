/// @desc Loads affected block variants and builds their render models after the texture sheets are ready.

function res_load_pack_block_models(loadtextures = false)
{
	var loadmodels = (is_cpp() && id != mc_res);
	if (loadmodels)
		res_clear_pack_block_models()

	if (!loadmodels || block_json_map = null || ds_map_empty(block_json_map))
	{
		if (loadtextures)
			res_load_pack_block_textures()
		
		return 0
	}

	block_json_affected = res_get_pack_blockstates()
	block_model_file_map = ds_map_create()
	block_model_load_list = ds_list_create()

	// Retain the parsed variants until the texture sheets are ready
	var blocks = [];
	for (var b = 0; b < ds_list_size(mc_assets.block_list); b++)
	{
		var block, basefile, aliases, statefiles;
		block = mc_assets.block_list[|b]
		basefile = null
		aliases = []
		statefiles = null

		if (block.filename != "" && ds_map_exists(block_json_affected, block_get_state_path(block.filename)))
			basefile = block_load_state_file(block.filename, block, [], id)

		// Overlay individual Minecraft IDs on bundled variant files such as torches
		if (block.filename != "" && !block.timeline && block.id_state_vars_map != null &&
			ds_map_exists(mc_res.block_json_map, mc_blockstates_added_directory + block.filename))
		{
			for (var i = 0; i < array_length(block.mc_ids); i++)
			{
				var file = block.mc_ids[i] + ".json";
				if (!ds_map_exists(block_json_map, mc_blockstates_directory + file))
					continue

				var aliasfile = block_load_state_file(file, block, block.id_state_vars_map[?"minecraft:" + block.mc_ids[i]], id, true);
				if (aliasfile != null)
					array_add(aliases, aliasfile)
			}
		}

		// Only load value-specific files affected by this pack
		if (block.states_map != null)
		{
			var key = ds_map_find_first(block.states_map);
			while (!is_undefined(key))
			{
				var stateobj = block.states_map[?key];
				for (var i = 0; i < stateobj.value_amount; i++)
				{
					var file = stateobj.value_filename[i];
					if (file != "" && ds_map_exists(block_json_affected, block_get_state_path(file)))
					{
						if (statefiles = null)
							statefiles = ds_map_create()

						var statefile = block_load_state_file(file, block, [ stateobj.name, stateobj.value_name[i] ], id);
						statefiles[?stateobj.name + "=" + stateobj.value_name[i]] = statefile
					}
				}
				
				key = ds_map_find_next(block.states_map, key)
			}
		}

		if (basefile = null && statefiles = null && array_length(aliases) = 0)
			continue

		array_add(blocks, [ block, basefile, aliases, statefiles ], false)
	}

	if (loadtextures)
	{
		res_load_pack_block_texture_slots(load_assets_dir)
		res_load_pack_block_textures()
	}

	for (var i = 0; i < ds_list_size(block_model_load_list); i++)
	{
		var data = block_model_load_list[|i];
		with (data[1])
		{
			var rendermodel = block_load_render_model(data[0], data[3], data[4], false, data[5], null, false, other.id, data[7]);
			if (data[6])
				rendermodel.opaque = block_load_render_model(data[0], data[3], data[4], true, data[5], null, false, other.id, data[7])

			model[data[2]] = rendermodel
		}
	}
	
	ds_list_destroy(block_model_load_list)
	block_model_load_list = null

	block_state_id_model_map = ds_int_map_create()
	
	// Use the finished models to apply aliases and fallbacks
	var loadedblocks = 0;
	for (var b = 0; b < array_length(blocks); b++)
	{
		var block, basefile, aliases, statefiles, defaultmodels;
		block = blocks[b][0]
		basefile = blocks[b][1]
		aliases = blocks[b][2]
		statefiles = blocks[b][3]
		defaultmodels = mc_res.block_state_id_model_map[?block.block_id]

		var models, changed;
		models = array_copy_1d(defaultmodels)
		changed = false
		
		for (var sid = 0; sid < block.state_id_amount; sid++)
		{
			var curfile = basefile;
			if (block.states_map != null && (basefile != null || statefiles != null))
			{
				var key = ds_map_find_first(block.states_map);
				while (!is_undefined(key))
				{
					var stateobj = block.states_map[?key];
					var valueid = (sid div stateobj.value_id) mod stateobj.value_amount;
					if (stateobj.value_filename[valueid] != "")
					{
						curfile = null
						if (statefiles != null)
						{
							curfile = statefiles[?stateobj.name + "=" + stateobj.value_name[valueid]]
							if (is_undefined(curfile))
								curfile = null
						}
					}
					
					key = ds_map_find_next(block.states_map, key)
				}
			}

			var modelstate = sid;
			if (block.tl_mesh)
				modelstate = block_set_state_id_value(block, sid, "visible", "true")
			
			if (block.type = "door")
			{
				modelstate = block_set_state_id_value(block, modelstate, "location", "north_west")
				modelstate = block_set_state_id_value(block, modelstate, "direction", "north")
			}

			var variant = undefined;
			if (curfile != null)
			{
				variant = curfile.state_id_map[?modelstate]
				if (is_undefined(variant))
					variant = curfile.state_fallback_variant
			}

			for (var i = 0; i < array_length(aliases); i++)
			{
				var aliasmodel = aliases[i].state_id_map[?modelstate];
				if (!is_undefined(aliasmodel) && aliasmodel != null && aliasmodel.model_amount > 0 && aliasmodel.model[0].block_mesh_has_faces)
				{
					variant = aliasmodel
					break
				}
			}

			if (is_undefined(variant) || variant = null)
				continue

			if (is_array(variant))
			{
				// Scripted single models need a single variant to apply offsets and transforms
				if (block.set_script > -1 && !is_array(defaultmodels[sid]))
					continue

				// Use the default state if a required multipart model failed to load
				var valid = true;
				for (var i = 0; i < array_length(variant) && valid; i++)
					valid = (variant[i].model_amount > 0)

				if (!valid)
					continue
			}

			models[@sid] = variant
			changed = true
		}

		if (statefiles != null)
			ds_map_destroy(statefiles)

		if (changed)
		{
			block_state_id_model_map[?block.block_id] = models
			loadedblocks++
		}
	}

	var path = ds_map_find_first(block_model_file_map);
	while (!is_undefined(path))
	{
		with (block_model_file_map[?path])
			instance_destroy()
		
		path = ds_map_find_next(block_model_file_map, path)
	}
	
	ds_map_destroy(block_model_file_map)
	ds_map_destroy(block_json_affected)
	
	block_json_affected = null
	block_model_file_map = null

	debug("res_load_pack_block_models", loadedblocks)
}
