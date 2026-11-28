/// @desc Returns the state used by a timeline's render model.
/// @arg block
/// @arg stateid

function block_get_timeline_render_state(block, stateid)
{
	var vars = block_get_state_id_state_vars(block, stateid);
	if (block.tl_model_name = "")
	{
		var defstate = block_get_state_id(block, block.default_state);
		
		for (var s = 0; s < ds_list_size(mc_assets.build_state_list); s++)
		{
			var state, val;
			state = mc_assets.build_state_list[|s]
			val = block_get_state_id_value(block, defstate, state)
			if (!is_undefined(val))
				state_vars_set_value(vars, state, val)
		}
	}

	return vars
}
