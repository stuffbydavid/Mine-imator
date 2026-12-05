function action_bench_block_state(value)
{
	var state, settings;
	state = menu_block_state.name
	settings = place_build ? build_settings : bench_settings
	
	if (place_build && ds_list_find_index(mc_assets.build_state_list, state) >= 0)
		return 0
	
	with (settings)
	{
		if (state_vars_get_value(block_state, state) = value)
			return 0
		
		state_vars_set_value(block_state, state, value)
		asset_picker_set_state(state, value)
		
		temp_update_block()
		
		if (preview != null)
			preview.update = true
	}

	if (place_build)
	{
		build_update_timeline(false)
		view_build_hotbar_update()
	}
}
