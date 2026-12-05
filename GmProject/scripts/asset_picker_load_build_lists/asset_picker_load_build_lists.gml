/// @desc Resolves creative inventory IDs to unique picker assets and states.

function asset_picker_load_build_lists(picker)
{
	var assets, ids, aliases;
	assets = ds_map_create()
	ids = ds_map_create()
	aliases = mc_assets.block_build_map[?"ids"]
	picker.build_lists = ds_map_create()

	for (var i = 0; i < ds_list_size(picker.list); i++)
	{
		var entry = picker.list[|i];
		assets[?entry[0].name] = entry[0]
	}

	for (var b = 0; b < ds_list_size(mc_assets.block_list); b++)
	{
		var block = mc_assets.block_list[|b];
		for (var i = 0; i < array_length(block.mc_ids); i++)
		{
			var key = "minecraft:" + block.mc_ids[i];
			if (ds_map_exists(ids, key))
			{
				ids[?key] = null
				continue
			}
			ids[?key] = null

			var asset, vars, valid, idvars, selectors;
			asset = assets[?block.name]
			if (is_undefined(asset))
				continue
			
			vars = array_copy_1d(block.default_state)
			valid = true
			idvars = []

			if (block.id_state_vars_map != null)
			{
				idvars = block.id_state_vars_map[?key]
				if (!is_array(idvars))
					continue
				
				for (var s = 0; s < array_length(idvars); s += 2)
				{
					if (block.states_map = null || !ds_map_exists(block.states_map, idvars[s]) ||
						!array_contains(block.states_map[?idvars[s]].value_name, idvars[s + 1]))
					{
						valid = false
						break
					}
				}
				
				state_vars_add(vars, idvars)
			}
			
			if (!valid)
				continue

			selectors = state_vars_remove_build(idvars)

			// Model-only picker assets must also have a timeline mapping
			if (asset.object_index = obj_model && block.tl_has_model_state)
			{
				if (block.tl_model_state_amount = 0)
					vars = array_copy_1d(block.tl_model_state)
				else
				{
					var stateid, mapped;
					stateid = block_get_state_id(block, vars)
					mapped = null
					
					for (var m = 0; m < block.tl_model_state_amount; m++)
					{
						var rule = block.tl_model_state[m];
						if (!array_contains(rule.state_id, stateid))
							continue
						
						var candidate = minecraft_asset_get_state(asset, rule.value, true);
						if (mapped != null && !array_equals(mapped, candidate))
							valid = false
						
						mapped = candidate
						if (array_length(idvars) > 0)
							selectors = state_vars_remove_build(rule.value)
					}
					if (mapped = null || !valid)
						continue
					
					vars = mapped
				}
			}

			vars = minecraft_asset_get_state(asset, vars, true)
			if (asset.object_index = obj_block && !state_vars_match_state_id(selectors, block, block_get_state_id(block, vars)))
				continue
			
			if (asset.object_index = obj_model && !block.tl_has_model_state)
			{
				for (var s = 0; s < array_length(idvars); s += 2)
					if (ds_list_find_index(mc_assets.build_state_list, idvars[s]) < 0 && state_vars_get_value(vars, idvars[s]) != idvars[s + 1])
						valid = false
			}
			
			if (!valid)
				continue
			
			// Keep the ID selectors separate from editable picker states
			ids[?key] = [ asset, selectors, key ]
		}
	}

	// Special blocks provide IDs independently of block timeline mappings
	for (var m = 0; m < ds_list_size(mc_assets.special_block_list); m++)
	{
		var asset = mc_assets.special_block_list[|m];
		for (var i = 0; i < array_length(asset.mc_ids); i++)
		{
			var key = "minecraft:" + asset.mc_ids[i];
			if (ds_map_exists(ids, key))
			{
				ids[?key] = null
				continue
			}
			ids[?key] = null

			var selectors, vars, valid;
			selectors = []
			if (asset.id_state_vars_map != null)
				selectors = asset.id_state_vars_map[?key]
			
			if (!is_array(selectors))
				continue

			vars = minecraft_asset_get_state(asset, selectors, true)
			valid = true
			for (var s = 0; s < array_length(selectors); s += 2)
				if (state_vars_get_value(vars, selectors[s]) != selectors[s + 1])
					valid = false

			if (valid && assets[?asset.name] = asset)
				ids[?key] = [ asset, state_vars_remove_build(selectors), key ]
		}
	}

	for (var c = 0; c < array_length(block_build_lists); c++)
	{
		var name, source, list;
		name = block_build_lists[c]
		source = mc_assets.block_build_map[?name]
		list = ds_list_create()
		
		ds_map_add_list(picker.build_lists, name, list)
		
		if (!ds_list_valid(source))
			continue

		for (var i = 0; i < ds_list_size(source); i++)
		{
			var key, blockkey;
			key = source[|i]
			if (!is_string(key))
				continue

			blockkey = key
			if (ds_map_valid(aliases) && ds_map_exists(aliases, key))
				blockkey = aliases[?key]

			if (!is_string(blockkey) || !ds_map_exists(ids, blockkey))
				continue
			
			var entry = ids[?blockkey];
			if (entry != null)
				ds_list_add(list, entry)
		}
	}

	ds_map_destroy(assets)
	ds_map_destroy(ids)
}
