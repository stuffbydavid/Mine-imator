/// @desc Stores the current build selection and state in the selected hotbar slot.
/// @arg [value]

function view_build_hotbar_update(value = null)
{
	if (build_hotbar_current = null)
		return 0

	if (build_hotbar_slot < 0 || build_hotbar_slot >= array_length(build_hotbar_current.blocks))
		return 0

	var asset, states;
	if (build_settings.type = e_temp_type.SPECIAL_BLOCK)
	{
		asset = mc_assets.model_name_map[?build_settings.model_name]
		states = build_settings.model_state
	}
	else
	{
		asset = mc_assets.block_name_map[?build_settings.block_name]
		states = build_settings.block_state
	}

	var block = build_hotbar_current.blocks[build_hotbar_slot];
	if (value != null || block[0] = asset)
		build_hotbar_current.blocks[build_hotbar_slot] = [ asset, state_vars_remove_build(states) ]
}
