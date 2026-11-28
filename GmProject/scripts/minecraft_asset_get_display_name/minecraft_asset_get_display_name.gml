/// @desc Returns the translated Minecraft ID name for an asset and state.

function minecraft_asset_get_display_name(asset, state = [])
{
	if (is_undefined(asset) || asset = null)
		return ""

	if (!is_array(state))
		state = []

	if (asset.object_index = obj_model)
	{
		var data = null;
		if (ds_list_find_index(mc_assets.special_block_list, asset) >= 0)
			data = block_get_from_timeline(asset.name, minecraft_asset_get_state(asset, state))
		
		if (data = null)
			return minecraft_asset_get_name("model", asset.name)

		asset = block_objs[data[0]]
		state = block_get_state_id_state_vars(asset, data[1])
	}

	var stateid, name, maxval;
	stateid = block_get_state_id(asset, minecraft_asset_get_state(asset, state, true))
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
			var idvars = asset.id_state_vars_map[?key];
			if (is_array(idvars))
				vars = state_vars_remove_build(idvars)
		}
		
		if (!state_vars_match_state_id(vars, asset, stateid))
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

	if (text_exists("block/" + name))
		return minecraft_asset_get_name("block", name)
	else
		return minecraft_asset_get_name("block/state/value", name)
}
