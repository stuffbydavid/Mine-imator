/// @desc Finds the visible picker entry without changing the selected block.

function asset_picker_get_build_value(value, state = null)
{
	if (value = null)
		return null

	var picker, asset, vars;
	picker = app.build_tool.build_picker
	asset = value[0]
	
	if (state = null)
		state = (asset.object_index = obj_model ? app.build_settings.model_state : app.build_settings.block_state)
	
	vars = minecraft_asset_get_state(asset, state, true)

	for (var i = 0; i < ds_list_size(picker.display_list); i++)
	{
		var entry = picker.display_list[|i];
		if (entry[0] != asset)
			continue
		
		if (picker.build_list_active = "all" || array_equals(vars, minecraft_asset_get_state(asset, entry[1], true)))
			return entry
	}

	return value
}
