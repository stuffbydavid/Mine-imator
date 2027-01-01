/// @desc Loads the different block variants from the state file.
/// @arg filename
/// @arg block
/// @arg state
/// @arg [packresource]
/// @arg [alias]
/// @arg [usepackstate]

function block_load_state_file(fn, block, state, packres = null, alias = false, usepackstate = true)
{
	var path, jsontypemap, map, jsonstr, packstate;
	path = block_get_state_path(fn)
	if (alias)
		path = mc_blockstates_directory + fn

	jsontypemap = ds_int_map_create()
	jsonstr = undefined
	
	if (packres != null && usepackstate)
		jsonstr = packres.block_json_map[?path]
	
	packstate = is_string(jsonstr)
	if (!packstate && mc_res.block_json_map != null)
		jsonstr = mc_res.block_json_map[?path]

	if (is_string(jsonstr))
		map = json_load_from_string(jsonstr, jsontypemap)
	else if (file_exists_lib(load_assets_startup_dir + path))
		map = json_load(load_assets_startup_dir + path, jsontypemap)
	else
		map = -1

	if (!ds_map_valid(map))
	{
		log("Could not parse state file", filename_name(fn))
		ds_map_destroy(jsontypemap)
		return null
	}
	
	var variantsmap, multipartlist;
	variantsmap = map[?"variants"]
	multipartlist = map[?"multipart"]
	
	if (!ds_map_valid(variantsmap) && (alias || !ds_list_valid(multipartlist)))
	{
		log("No models in the states file", fn)
		ds_map_destroy(map)
		ds_map_destroy(jsontypemap)
		return null
	}
	
	with (new_obj(obj_block_load_state_file))
	{
		name = filename_name(fn)
		state_id_map = ds_map_create()
		state_default_variant_id = 0
		state_fallback_variant = null
		state_file_variants = []
		state_file_valid = true

		if (is_cpp())
		{
			var res = mc_res;
			if (packres != null)
				res = packres

			if (res.block_state_file_list = null)
				res.block_state_file_list = ds_list_create()
			
			ds_list_add(res.block_state_file_list, id)
		}
		
		model_preview_color = array_create(block_faces, -1)
		model_preview_alpha = array_create(block_faces, -1)
		
		// Read colors from assets for block JSON (used to modify undesired block colors/alpha)
		if (ds_map_valid(mc_assets.block_texture_preview_map[?name]))
		{
			var blockmap = mc_assets.block_texture_preview_map[?name];
			
			// Top color
			if (!is_undefined(blockmap[?"colorY"]))
			{
				if (is_string(blockmap[?"colorY"]))
					model_preview_color[ZP] = hex_to_color(blockmap[?"colorY"])
				else
					model_preview_color[ZP] = null
			}
			
			// Side color
			if (!is_undefined(blockmap[?"colorZ"]))
			{
				if (is_string(blockmap[?"colorZ"]))
					model_preview_color[YP] = hex_to_color(blockmap[?"colorZ"])
				else
					model_preview_color[YP] = null
			}
			
			// If one side has defined color and the other doesn't, both sides use the one color
			if (model_preview_color[ZP] < 0 && model_preview_color[YP] != -1)
				model_preview_color[ZP] = model_preview_color[YP]
			else if (model_preview_color[YP] < 0 && model_preview_color[ZP] != -1)
				model_preview_color[YP] = model_preview_color[ZP]
			/*
			else if (model_preview_color[ZP] = null && model_preview_color[YP] = null)
			{
				model_preview_color[ZP] = hex_to_color("000000")
				model_preview_color[YP] = hex_to_color("000000")
				model_preview_alpha[ZP] = 0
				model_preview_alpha[YP] = 0
			}*/
			
			if (!is_undefined(blockmap[?"alphaY"]) && is_real(blockmap[?"alphaY"]))
				model_preview_alpha[ZP] = blockmap[?"alphaY"]
			if (!is_undefined(blockmap[?"alphaZ"]) && is_real(blockmap[?"alphaZ"]))
				model_preview_alpha[YP] = blockmap[?"alphaZ"]
			
			if (model_preview_color[ZP] >= 0 && model_preview_color[YP] >= 0 && model_preview_alpha[ZP] < 0 && model_preview_alpha[YP] < 0)
			{
				model_preview_alpha[ZP] = 1
				model_preview_alpha[YP] = 1
			}
			else if (model_preview_alpha[ZP] < 0 && model_preview_alpha[YP] >= 0)
				model_preview_alpha[ZP] = model_preview_alpha[YP]
			else if (model_preview_alpha[YP] < 0 && model_preview_alpha[ZP] >= 0)
				model_preview_alpha[YP] = model_preview_alpha[ZP]
		}
		
		var firststate, usebundled;
		firststate = true
		usebundled = false
		
		// Load variants
		if (ds_map_valid(variantsmap))
		{
			var expands, statepropcounts;
			expands = (packres != null && !alias)
			statepropcounts = []
			if (expands)
				statepropcounts = array_create(block.state_id_amount, -1)

			for (var variant = ds_map_find_first(variantsmap); !is_undefined(variant); variant = ds_map_find_next(variantsmap, variant))
			{
				var generic, vars;
				generic = (variant = "" || variant = "normal")
				vars = []
				if (!generic)
					vars = string_get_state_vars(variant)

				if (vars = null)
					continue

				if (alias)
				{
					var aliasvars = array_copy_1d(state);
					state_vars_add(aliasvars, vars)
					vars = aliasvars
				}
				else if (!generic)
					state_vars_add(vars, state)

				var modelstate, modelstates, propcount;
				modelstate = block_get_state_id(block, vars)
				modelstates = [ modelstate ]
				propcount = 0

				if (expands && !generic && block.states_map != null)
				{
					// Expand omitted properties and keep the default state ID mapping for bundled files
					for (var key = ds_map_find_first(block.states_map); !is_undefined(key); key = ds_map_find_next(block.states_map, key))
					{
						var stateobj, value;
						stateobj = block.states_map[?key]
						value = state_vars_get_value(vars, key)
						if (value != null)
						{
							if (packstate && !ds_map_exists(stateobj.value_map, value))
							{
								modelstates = []
								break
							}

							propcount++
						}
						else
						{
							var count = array_length(modelstates);
							for (var v = 1; v < stateobj.value_amount; v++)
								for (var i = 0; i < count; i++)
									array_add(modelstates, modelstates[i] + v * stateobj.value_id)
						}
					}
				}

				if (array_length(modelstates) = 0)
					continue

				with (new_obj(obj_block_load_variant))
				{
					array_add(other.state_file_variants, id)
					model_amount = 0
					total_weight = 0

					// Keep usable choices in a weighted model list
					if (ds_map_find_value(jsontypemap[?variantsmap], variant) = e_json_type.ARRAY)
					{
						var modellist = variantsmap[?variant];
						for (var i = 0; i < ds_list_size(modellist); i++)
							if (!block_load_variant_model(modellist[|i], block, packres) && packres = null)
								other.state_file_valid = false
					}
					else
						if (!block_load_variant_model(variantsmap[?variant], block, packres) && packres = null)
							other.state_file_valid = false

					if (packres = null || model_amount > 0)
					{
						if (expands && generic)
							other.state_fallback_variant = id
						else
						{
							for (var i = 0; i < array_length(modelstates); i++)
							{
								var sid = modelstates[i];
								if (!expands || propcount >= statepropcounts[sid])
								{
									other.state_id_map[?sid] = id
									if (expands)
										statepropcounts[@sid] = propcount
								}
							}
						}

						if (firststate)
							other.state_default_variant_id = modelstate
						
						firststate = false
					}
				}
			}
		}

		// Load multipart
		else if (ds_list_valid(multipartlist))
		{
			for (var c = 0; c < ds_list_size(multipartlist); c++)
			{
				var mcase = multipartlist[|c];
				if (!ds_map_valid(mcase))
				{
					state_file_valid = false
					continue
				}

				with (new_obj(obj_block_load_multipart_case))
				{
					array_add(other.state_file_variants, id)
					hide_model = false
					
					var apply = mcase[?"apply"];
					if (ds_map_valid(apply))
						hide_model = (apply[?"model"] = block.tl_hide_model)

					// Condition
					var matched, whenmap;
					matched = false
					whenmap = mcase[?"when"]
					
					if (ds_map_valid(whenmap) && ds_map_size(whenmap) > 0)
					{
						var orlist, andlist;
						orlist = whenmap[?"OR"]
						andlist = whenmap[?"AND"]
						
						// OR, one of multiple sets of conditions must match
						if (ds_list_valid(orlist))
						{
							for (var oc = 0; oc < ds_list_size(orlist); oc++)
							{
								var curcondmap, condvars, cond;
								curcondmap = orlist[|oc]
								condvars = []
								cond = ds_map_find_first(curcondmap)
								
								while (!is_undefined(cond))
								{
									var val = curcondmap[?cond];
									if (ds_map_find_value(jsontypemap[?curcondmap], cond) = e_json_type.BOOL) // Booleans must be string
										val = (val ? "true" : "false")
									
									if (string_contains(val, "|")) // OR
										state_vars_set_value(condvars, cond, string_split_escaped(val, "|"))
									else
										state_vars_set_value(condvars, cond, val)
									
									cond = ds_map_find_next(curcondmap, cond)
								}
								
								// Apply to matching state IDs, only with this file's state value
								var stateids = block_get_matching_state_ids(block, [ condvars, state ]);
								for (var s = 0; s < array_length(stateids); s++)
								{
									var i = stateids[s];
									if (!is_array(other.state_id_map[?i]))
										other.state_id_map[?i] = []
									
									array_add(other.state_id_map[?i], id)
									matched = true
								}
							}
						}
						else if (ds_list_valid(andlist)) // AND, all of multiple sets of conditions must match
						{
							var condarr = [];
							
							for (var oc = 0; oc < ds_list_size(andlist); oc++)
							{
								var curcondmap, condvars, cond;
								curcondmap = andlist[|oc]
								condvars = []
								cond = ds_map_find_first(curcondmap)
								
								while (!is_undefined(cond))
								{
									var val = curcondmap[?cond];
									if (ds_map_find_value(jsontypemap[?curcondmap], cond) = e_json_type.BOOL) // Booleans must be string
										val = (val ? "true" : "false")
									
									if (string_contains(val, "|")) // OR
										state_vars_set_value(condvars, cond, string_split_escaped(val, "|"))
									else
										state_vars_set_value(condvars, cond, val)
									
									cond = ds_map_find_next(curcondmap, cond)
								}
								
								array_add(condarr, condvars, false)
							}
							array_add(condarr, state, false)
							
							// Apply to matching state IDs, only with this file's state value
							var stateids = block_get_matching_state_ids(block, condarr);
							for (var s = 0; s < array_length(stateids); s++)
							{
								var i = stateids[s];
								if (!is_array(other.state_id_map[?i]))
									other.state_id_map[?i] = []
								
								array_add(other.state_id_map[?i], id)
								matched = true
							}
						}
						
						// Single condition
						else
						{
							var condvars, cond;
							condvars = []
							cond = ds_map_find_first(whenmap)
							
							while (!is_undefined(cond))
							{
								var val = whenmap[?cond];
								if (ds_map_find_value(jsontypemap[?whenmap], cond) = e_json_type.BOOL) // Booleans must be string
									val = (val ? "true" : "false")
								
								if (string_contains(val, "|")) // OR
									state_vars_set_value(condvars, cond, string_split_escaped(val, "|"))
								else
									state_vars_set_value(condvars, cond, val)
								
								cond = ds_map_find_next(whenmap, cond)
							}
							
							// Apply to matching state IDs, only with this file's state value
							var stateids = block_get_matching_state_ids(block, [ condvars, state ]);
							for (var s = 0; s < array_length(stateids); s++)
							{
								var i = stateids[s];
								if (!is_array(other.state_id_map[?i]))
									other.state_id_map[?i] = []
								
								array_add(other.state_id_map[?i], id)
								matched = true
								
								if (firststate)
								{
									other.state_default_variant_id = i
									firststate = false
								}
							}
						}
					}
					else
					{
						// Always applies, to every state ID with this file's state value
						var stateids = block_get_matching_state_ids(block, [ state ]);
						for (var s = 0; s < array_length(stateids); s++)
						{
							var i = stateids[s];
							if (!is_array(other.state_id_map[?i]))
								other.state_id_map[?i] = []
							
							array_add(other.state_id_map[?i], id)
							matched = true
							
							if (firststate)
							{
								other.state_default_variant_id = i
								firststate = false
							}
						}
					}
					
					// Load model(s)
					model_amount = 0
					total_weight = 0

					if (packstate && !matched)
						continue
					
					// Check if a list of models
					if (ds_map_find_value(jsontypemap[?mcase], "apply") = e_json_type.ARRAY)
					{
						var modellist = mcase[?"apply"];
						for (var i = 0; i < ds_list_size(modellist); i++)
							if (!block_load_variant_model(modellist[|i], block, packres) && packres = null)
								other.state_file_valid = false
					}
					
					// Single model
					else
						if (!block_load_variant_model(mcase[?"apply"], block, packres) && packres = null)
							other.state_file_valid = false
				}
			}

			// Keep the pack's model overrides if none of its multipart conditions match
			usebundled = (packstate && ds_map_empty(state_id_map))
		}
		
		if (packres = null)
			load_assets_state_file_map[?filename_name(fn)] = id
		
		if (is_cpp())
			ds_map_destroy(map)
		
		ds_map_destroy(jsontypemap)

		if (!state_file_valid)
			return null

		if (usebundled)
			return block_load_state_file(fn, block, state, packres, false, false)
		
		return id
	}
}
