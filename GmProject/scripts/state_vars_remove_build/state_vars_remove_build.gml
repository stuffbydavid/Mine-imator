/// @desc Copies state values without build tool-provided states
/// @arg states

function state_vars_remove_build(states)
{
	var vars = [];
	for (var i = 0; i < array_length(states); i += 2)
	{
		if (ds_list_find_index(mc_assets.build_state_list, states[i]) >= 0)
			continue

		array_add(vars, states[i])
		array_add(vars, states[i + 1])
	}

	return vars
}
