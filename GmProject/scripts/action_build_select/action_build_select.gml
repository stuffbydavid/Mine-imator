function action_build_select(value, state = null)
{
	if (!place_build)
		return 0

	var asset, previous, previousstate, currentstate;
	asset = value[0]
	previous = build_tool.build_selected

	if (state = null && array_length(value) > 2)
		state = asset_picker_get_state(asset, true, "", value[1])
	else if (state != null)
		state = minecraft_asset_get_state(asset, state, true)
	
	// Special block
	if (asset.object_index = obj_model)
	{
		previousstate = build_settings.model_state
		build_type = e_tl_type.SPECIAL_BLOCK
		build_settings.type = e_temp_type.SPECIAL_BLOCK
		
		action_bench_model_name(asset.name, state)
		currentstate = build_settings.model_state
	}
	
	// Block
	else
	{
		previousstate = build_settings.block_state
		build_type = e_tl_type.BLOCK
		build_settings.type = e_temp_type.BLOCK
		
		action_bench_block_name(asset.name, state)
		currentstate = build_settings.block_state
		
		with (build_settings)
			temp_update_rot_point()
	}

	build_tool.build_selected = asset_picker_get_build_value(value, state)
	build_update_timeline(previous = null || previous[0] != asset || !array_equals(previousstate, currentstate))
	view_build_hotbar_update(true)

	place_pos = null
	place_view_pos = null
}
