/// @desc Finds the visible picker entry without changing the selected block.

function asset_picker_get_build_value(value, state = null)
{
	if (value = null)
		return null

	var picker, asset, vars;
	picker = app.build_tool.build_picker
	asset = value[0]

	if (array_length(value) > 2 && ds_list_find_index(picker.display_list, value) >= 0)
		return value
	
	if (state = null)
		state = (asset.object_index = obj_model ? app.build_settings.model_state : app.build_settings.block_state)
	
	vars = minecraft_asset_get_state(asset, state, true)

	var best, selected;
	best = -1
	selected = value
	for (var i = 0; i < ds_list_size(picker.display_list); i++)
	{
		var entry = picker.display_list[|i];
		if (entry[0] != asset)
			continue
		
		if (picker.build_list_active = "all")
			return entry

		var selectors = entry[1];
		if (array_length(selectors) <= best)
			continue

		var matches = true;
		for (var s = 0; s < array_length(selectors); s += 2)
		{
			if (state_vars_get_value(vars, selectors[s]) != selectors[s + 1])
			{
				matches = false
				break
			}
		}

		if (matches)
		{
			best = array_length(selectors)
			selected = entry
		}
	}

	return selected
}
