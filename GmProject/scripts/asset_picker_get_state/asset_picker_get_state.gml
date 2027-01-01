/// @desc Returns the current asset state with optional search and Minecraft ID overrides.

function asset_picker_get_state(asset, build = false, search = "", selectors = [])
{
	var vars = asset_picker_state_map[?asset];
	if (is_undefined(vars))
	{
		vars = array_copy_1d(asset.default_state)
		asset_picker_state_map[?asset] = vars
	}

	vars = minecraft_asset_get_state(asset, vars, build, search)
	if (array_length(selectors) > 0)
		state_vars_add(vars, selectors)

	return vars
}
