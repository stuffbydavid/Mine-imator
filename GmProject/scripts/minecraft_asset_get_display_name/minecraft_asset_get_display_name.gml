/// @desc Returns the translated Minecraft ID name for an asset and state.

function minecraft_asset_get_display_name(asset, state = [])
{
	if (is_undefined(asset) || asset = null)
		return ""

	if (!is_array(state))
		state = []

	var ismodel = (asset.object_index = obj_model);
	if (ismodel && array_length(asset.mc_ids) = 0)
	{
		var data = null;
		if (ds_list_find_index(mc_assets.special_block_list, asset) >= 0)
			data = block_get_from_timeline(asset.name, minecraft_asset_get_state(asset, state))
		
		if (data = null)
			return minecraft_asset_get_name("model", asset.name)

		asset = block_objs[data[0]]
		state = block_get_state_id_state_vars(asset, data[1])
		ismodel = false
	}

	var stateid, currentstate, name, maxval;
	currentstate = minecraft_asset_get_state(asset, state, true)
	stateid = 0
	if (!ismodel)
		stateid = block_get_state_id(asset, currentstate)
	name = asset.name
	maxval = -1

	// Prefer creative inventory IDs, then specific selectors and canonical IDs
	for (var i = 0; i < array_length(asset.mc_ids); i++)
	{
		var key, vars, val;
		key = "minecraft:" + asset.mc_ids[i]
		vars = []
		
		if (asset.id_state_vars_map != null)
		{
			vars = asset.id_state_vars_map[?key]
			if (!is_array(vars))
				continue
			
			if (!ismodel)
				vars = state_vars_remove_build(vars)
		}

		if (ismodel)
		{
			var matches = true;
			for (var s = 0; s < array_length(vars); s += 2)
				if (state_vars_get_value(currentstate, vars[s]) != vars[s + 1])
					matches = false
			if (!matches)
				continue
		}
		else if (!state_vars_match_state_id(vars, asset, stateid))
			continue

		val = array_length(vars)
		
		if (asset.mc_ids[i] = asset.name)
			val++
		
		if (ds_map_exists(mc_assets.block_build_id_map, key))
			val += 1000
		
		if (val > maxval)
		{
			name = asset.mc_ids[i]
			maxval = val
		}
	}

	// Prefer a translated block name
	if (text_exists("block/" + name))
		return minecraft_asset_get_name("block", name)
	
	// Use block variant names, formatting the ID for untranslated blocks
	if (!ismodel || text_exists("block/state/value/" + name))
		return minecraft_asset_get_name("block/state/value", name)
	
	// Use special model variant names, such as paintings
	if (text_exists("model/state/value/" + name))
		return minecraft_asset_get_name("model/state/value", name)
	
	// Fall back to the base model name
	return minecraft_asset_get_name("model", asset.name)
}
